-- Guia de Itens da Sodoma: Criar para vender (mercado das profissões)
-- 1) Quando você abre a janela de uma profissão, o addon lê as receitas que você sabe
--    (produto, quantos faz, materiais) e passa para a rede. Assim todo mundo vê o mercado
--    de Alquimia, Ferraria, Alfaiataria... mesmo sem ter a profissão.
-- 2) Com os preços (scan, vendedores), calcula para cada receita: quanto custa fazer,
--    quanto vende (leilão já sem taxa e depósito, ou vendedor) e o lucro.
-- 3) Janela "Criar para vender": o que vale a pena fazer agora, por profissão.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local CORTE_LEILAO = 0.95
local DEPOSITO = 0.60

-- Nome da profissão (inglês ou português) -> nome no addon, código para a rede e categoria no Guia
local PROFISSOES = {
    { "Alquimia", "a", "Alquimia", { "Alchemy", "Alquimia" } },
    { "Ferraria", "f", "Criações", { "Blacksmithing", "Ferraria" } },
    { "Alfaiataria", "t", "Criações", { "Tailoring", "Alfaiataria" } },
    { "Couraria", "c", "Criações", { "Leatherworking", "Couraria", "Coureria" } },
    { "Engenharia", "e", "Criações", { "Engineering", "Engenharia" } },
    { "Culinária", "u", "Culinária", { "Cooking", "Culinária" } },
    { "Primeiros Socorros", "s", "Criações", { "First Aid", "Primeiros Socorros" } },
    { "Mineração", "m", "Metal e Pedra", { "Mining", "Smelting", "Mineração", "Fundição" } },
}
local POR_NOME, POR_CODIGO = {}, {}
for _, p in ipairs(PROFISSOES) do
    for _, n in ipairs(p[4]) do POR_NOME[n] = p end
    POR_CODIGO[p[2]] = p
end

local DIGITOS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function B36(n)
    n = math.floor(n or 0)
    if n <= 0 then return "0" end
    local s = ""
    while n > 0 do
        local r = n % 36
        s = DIGITOS:sub(r + 1, r + 1) .. s
        n = math.floor(n / 36)
    end
    return s
end

-- Hotfix de 11/dez/2026: Alquimia pede menos ervas (e Frasco de Cristal no lugar do Imbued Vial).
-- Receitas guardadas antes disso (catálogo e rede) ficavam com os materiais antigos para sempre.
-- [produto] = { [material] = quantidade nova }; [18256] = false tira o Imbued Vial e põe o Crystal Vial.
local CORRECAO_ALQUIMIA = {
    [13510] = { [8846] = 20, [13423] = 6 },  -- Flask of the Titans
    [13511] = { [13463] = 20, [13467] = 6 }, -- Flask of Distilled Wisdom
    [13512] = { [13463] = 20, [13465] = 6 }, -- Flask of Supreme Power
    [13513] = { [13467] = 20, [13465] = 6 }, -- Flask of Chromatic Resistance
    [13447] = { [13463] = 3, [18256] = false }, -- Elixir of Sages
    [9264] = { [8845] = 2 },                 -- Elixir of Shadow Power
    [13454] = { [13463] = 2 },               -- Greater Arcane Elixir
    [13444] = { [13463] = 2, [13467] = 1 },  -- Major Mana Potion
    [13443] = { [8838] = 1, [8839] = 1 },    -- Superior Mana Potion
    [13442] = { [8846] = 2 },                -- Mighty Rage Potion
}

-- O resto da lista do hotfix de 11/dez: receita inteira como está agora (conferido em 30/12/2026).
local ALQUIMIA_ATUAL = {
    [250347] = { { 8836, 2 }, { 8831, 2 }, { 8925, 1 } },   -- Elixir of Greater Spirit
    [250341] = { { 8839, 2 }, { 8836, 1 }, { 8925, 1 } },   -- Greater Mageblood Elixir
    [250333] = { { 8836, 2 }, { 8831, 1 }, { 8925, 1 } },   -- Greater Cleric's Elixir
    [250335] = { { 8838, 3 }, { 8925, 1 } },                -- Elixir of Greater Fortitude
    [250329] = { { 13464, 2 }, { 8838, 2 }, { 8925, 1 } },  -- Elixir of the Phalanx
    [246948] = { { 3819, 4 }, { 8846, 1 }, { 3372, 1 } },   -- Distilled Firewater
    [250328] = { { 13463, 3 }, { 8846, 1 }, { 8925, 1 } },  -- Elixir of Cunning
    [250350] = { { 8846, 2 }, { 8845, 1 }, { 8925, 1 } },   -- Elixir of Ferocity
    [250338] = { { 13463, 3 }, { 13464, 2 }, { 8925, 1 } }, -- Elixir of Sages
    [250348] = { { 13463, 2 }, { 8846, 1 }, { 8925, 1 } },  -- Elixir of the Whale
    [250337] = { { 13463, 3 }, { 13465, 2 }, { 8925, 1 } }, -- Elixir of the Owl
    [250949] = { { 13463, 2 }, { 8838, 1 }, { 8925, 1 } },  -- Major Mender's Potion
    [250343] = { { 13464, 3 }, { 8838, 1 }, { 8925, 1 } },  -- Elixir of Nature Power
    [250336] = { { 13464, 3 }, { 13463, 1 }, { 8925, 1 } }, -- Elixir of Wicked Regeneration
    [250937] = { { 13463, 2 }, { 13465, 1 }, { 8925, 1 } }, -- Major Spellblasting Potion
    [250943] = { { 13466, 2 }, { 8839, 2 }, { 8925, 1 } },  -- Major Frenzy Potion
    [250351] = { { 8846, 2 }, { 8839, 1 }, { 8925, 1 } },   -- Elixir of the Grizzly
}
local HOTFIX_ALQUIMIA = 1797033600  -- 12/dez/2026 00:00 UTC
local HOTFIX_RECEITAS = 1797552000  -- 18/dez/2026 00:00 UTC (8/dez: 191 receitas mais baratas; 17/dez: Culinária)

-- receitas[produto] = { prof = "Alquimia", n = quantos faz, r = { {id, qtd}, ... }, t = quando }
local function Receitas()
    local db = GPSProfissaoDB
    db.receitas = db.receitas or {}
    if (db.receitasVersao or 0) < 2 then
        db.receitasVersao = 2
        for produto, rec in pairs(db.receitas) do
            local fix = CORRECAO_ALQUIMIA[produto]
            if fix and rec.r then
                for _, g in ipairs(rec.r) do
                    if fix[g[1]] then g[2] = fix[g[1]]
                    elseif fix[g[1]] == false then g[1] = 8925 end
                end
            end
            -- receitas de Alquimia que vieram do catálogo ou da rede podem ter mudado no hotfix:
            -- a próxima leitura (sua ou de um amigo) substitui
            if rec.prof == "Alquimia" and (rec.cat or rec.rede) then rec.velha = true end
        end
    end
    if (db.receitasVersao or 0) < 3 then
        db.receitasVersao = 3
        for produto, rec in pairs(db.receitas) do
            local nova = ALQUIMIA_ATUAL[produto]
            if nova and (rec.cat or rec.rede or (rec.t or 0) < HOTFIX_ALQUIMIA) then
                local r = {}
                for i, g in ipairs(nova) do r[i] = { g[1], g[2] } end
                rec.r = r
            end
            -- receita de qualquer profissão guardada antes dos hotfixes: a próxima leitura substitui
            if (rec.cat or rec.rede) and (rec.t or 0) < HOTFIX_RECEITAS then rec.velha = true end
        end
    end
    return db.receitas
end

-- Os materiais mudaram? (hotfix muda quantidades e às vezes troca um material)
local function MateriaisDiferentes(a, b)
    if not a or not b or #a ~= #b then return true end
    local qtd = {}
    for _, g in ipairs(a) do qtd[g[1]] = g[2] end
    for _, g in ipairs(b) do
        if qtd[g[1]] ~= g[2] then return true end
    end
    return false
end
-- minhas[produto] = dificuldade ("optimal", "medium", "easy", "trivial")
local function Minhas()
    -- versões antigas podiam anotar receitas que o personagem não sabe: começa do zero uma vez
    if (GPSProfissaoChar.minhasVersao or 0) < 3 then
        GPSProfissaoChar.minhasReceitas = {}
        GPSProfissaoChar.minhasVersao = 3
    end
    GPSProfissaoChar.minhasReceitas = GPSProfissaoChar.minhasReceitas or {}
    return GPSProfissaoChar.minhasReceitas
end

function GPS:CategoriaDaReceita(id)
    local r = Receitas()[id]
    local p = r and POR_NOME[r.prof]
    return p and p[3]
end

----------------------------------------------------------------------
-- 1) Ler as receitas da janela da profissão
----------------------------------------------------------------------

local filaRede = {}

-- Receitas com recarga (só dá para fazer de tempos em tempos). Lista conhecida do Classic/Forever;
-- além disso, o addon descobre sozinho: receita "Transmute..." ou que o jogo mostra em recarga.
-- Valor = horas de recarga (estimadas; o jogo corrige quando a receita entra em recarga).
local RECARGA_CONHECIDA = {
    Alquimia = {
        [7076] = 24, [7078] = 24, [7080] = 24, [7082] = 24, [12803] = 24, [12808] = 24, -- essências (transmutar)
        [3577] = 24, [6037] = 24,  -- Ferro em Ouro, Mithril em Truesilver
        [12360] = 48,              -- Arcanite
    },
    Alfaiataria = { [14342] = 96 },   -- Mooncloth
    Couraria = { [15407] = 72 },      -- Cured Rugged Hide
}

local function Recargas()
    GPSProfissaoChar.recargaPronta = GPSProfissaoChar.recargaPronta or {}
    return GPSProfissaoChar.recargaPronta
end

-- Horas de recarga da receita (nil = sem recarga)
function GPS:RecargaDaReceita(produto)
    local r = Receitas()[produto]
    if not r then return nil end
    if r.cd then return r.cd end
    local lista = RECARGA_CONHECIDA[r.prof]
    return lista and lista[produto]
end

-- Segundos até poder fazer de novo (0 = pode agora; nil = sem recarga)
function GPS:RecargaFalta(produto)
    if not self:RecargaDaReceita(produto) then return nil end
    local pronta = Recargas()[produto]
    if not pronta then return 0 end
    return math.max(0, pronta - time())
end

local function AnotarRecarga(produto, nomeReceita, faltaSeg)
    local r = Receitas()[produto]
    if not r then return end
    local eTransmute = nomeReceita and (nomeReceita:find("^Transmute") or nomeReceita:find("^Transmutar"))
    if faltaSeg and faltaSeg > 0 then
        Recargas()[produto] = time() + faltaSeg
        -- aprende a duração: o maior tempo restante já visto, arredondado para cima em horas
        local horas = math.ceil(faltaSeg / 3600)
        local conhecida = (RECARGA_CONHECIDA[r.prof] or {})[produto] or 0
        r.cd = math.max(r.cd or 0, conhecida, horas)
    elseif eTransmute and not r.cd then
        r.cd = (RECARGA_CONHECIDA[r.prof] or {})[produto] or 24
    end
    if faltaSeg == 0 or faltaSeg == nil then
        local pronta = Recargas()[produto]
        if pronta and pronta <= time() then Recargas()[produto] = nil end
    end
end

local vistasNaLeitura -- receitas lidas agora na janela (para tirar as que o personagem não sabe mais)
local function Guardar(prof, produto, n, reagentes, dificuldade)
    if not prof or not produto or #reagentes == 0 then return end
    local R = Receitas()
    local antes = R[produto]
    local mudou = antes and MateriaisDiferentes(antes.r, reagentes)
    -- "t" só muda quando a receita é nova ou mudou (a sincronia manda o que é novo desde a última vez)
    local t = (antes and not antes.rede and not mudou and antes.t) or GPS:Agora()
    R[produto] = { prof = prof[1], n = n or 1, r = reagentes, t = t, cd = antes and antes.cd }
    Minhas()[produto] = dificuldade or "trivial"
    if vistasNaLeitura then vistasNaLeitura[produto] = true end
    if not antes or mudou then filaRede[produto] = true end
end

-- Receita que o personagem NÃO sabe: entra só no catálogo da profissão (para "Todas as receitas"),
-- sem marcar como "sei fazer"
local function GuardarCatalogo(prof, produto, n, reagentes)
    if not prof or not produto or #reagentes == 0 then return end
    local R = Receitas()
    local antes = R[produto]
    if antes and antes.prof == prof[1] then
        -- já conhecida: só atualiza se um hotfix mudou os materiais
        if not antes.velha and not MateriaisDiferentes(antes.r, reagentes) then return end
        antes.r, antes.n, antes.t, antes.velha = reagentes, n or antes.n, GPS:Agora(), nil
        filaRede[produto] = true
        return
    end
    R[produto] = { prof = prof[1], n = n or 1, r = reagentes, t = GPS:Agora(), cat = true }
    filaRede[produto] = true
end
local catalogoLido = {} -- [profissão] = quantas receitas a janela tinha (lê as não aprendidas 1x por sessão)
-- Leitura das receitas não aprendidas: ~2 ms por quadro, para não travar ao abrir a profissão
local filaCatalogo = {}
local leitorCatalogo = CreateFrame("Frame")
leitorCatalogo:Hide()
leitorCatalogo:SetScript("OnUpdate", function(self)
    local ok = pcall(function()
        local T = C_TradeSkillUI
        local inicio = debugprofilestop()
        while #filaCatalogo > 0 and debugprofilestop() - inicio < 2 do
            local item = table.remove(filaCatalogo)
            local esq = T.GetRecipeSchematic(item[2], false)
            if esq and esq.outputItemID then
                local reag = {}
                for _, slot in ipairs(esq.reagentSlotSchematics or {}) do
                    local r = slot.reagents and slot.reagents[1]
                    if r and r.itemID then table.insert(reag, { r.itemID, slot.quantityRequired or 1 }) end
                end
                GuardarCatalogo(item[1], esq.outputItemID, ((esq.quantityMin or 1) + (esq.quantityMax or 1)) / 2, reag)
            end
        end
    end)
    if not ok or #filaCatalogo == 0 then
        wipe(filaCatalogo)
        self:Hide()
        GPS.catalogo = nil
        if GPS.janelaCriar and GPS.janelaCriar:IsShown() then GPS:AtualizarCriar() end
    end
end)

local function LerJanelaAntiga()
    if not GetNumTradeSkills or not GetTradeSkillLine then return 0 end
    local nome = GetTradeSkillLine()
    local prof = nome and POR_NOME[nome]
    if not prof then return 0 end
    local lidas = 0
    for i = 1, GetNumTradeSkills() do
        local nomeReceita, tipo = GetTradeSkillInfo(i)
        if tipo and tipo ~= "header" and tipo ~= "subheader" then
            local link = GetTradeSkillItemLink(i)
            local produto = link and tonumber(link:match("item:(%d+)"))
            local min, max = GetTradeSkillNumMade(i)
            local reag = {}
            for r = 1, (GetTradeSkillNumReagents(i) or 0) do
                local l = GetTradeSkillReagentItemLink(i, r)
                local _, _, qtd = GetTradeSkillReagentInfo(i, r)
                local id = l and tonumber(l:match("item:(%d+)"))
                if id and qtd then table.insert(reag, { id, qtd }) end
            end
            if produto then
                Guardar(prof, produto, ((min or 1) + (max or min or 1)) / 2, reag, tipo)
                AnotarRecarga(produto, nomeReceita, GetTradeSkillCooldown and GetTradeSkillCooldown(i) or 0)
                lidas = lidas + 1
            end
        end
    end
    return lidas
end

local DIFICULDADE = { [0] = "trivial", [1] = "easy", [2] = "medium", [3] = "optimal" }
local function LerJanelaModerna()
    local T = C_TradeSkillUI
    if not T or not T.GetAllRecipeIDs or not T.GetRecipeSchematic then return 0 end
    local info = T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
    local nome = info and (info.professionName or info.parentProfessionName)
    local prof = nome and POR_NOME[nome]
    if not prof then return 0 end
    local lidas = 0
    -- confirmação extra: se a janela tem a lista "aprendidas", a receita precisa estar nela também
    local aprendidas
    if T.GetFilteredRecipeIDs and T.GetShowLearned == nil then
        -- sem filtro de aprendidas/não aprendidas no cliente: não dá para confirmar por aqui
    elseif T.GetShowLearned and T.GetShowUnlearned and T.GetShowLearned() and not T.GetShowUnlearned() and T.GetFilteredRecipeIDs then
        aprendidas = {}
        for _, id in ipairs(T.GetFilteredRecipeIDs() or {}) do aprendidas[id] = true end
        if next(aprendidas) == nil then aprendidas = nil end
    end
    local todas = T.GetAllRecipeIDs() or {}
    -- as não aprendidas (catálogo da profissão) só são lidas 1x por sessão, ou se a lista mudar
    local lerCatalogo = catalogoLido[prof[1]] ~= #todas
    catalogoLido[prof[1]] = #todas
    -- O cliente do Forever traz também receitas do Season of Discovery (feitiços 400.000-999.999)
    -- que não existem no Forever. Testado no jogo (Ferraria, 6/dez/2026): 507 receitas, 66 do SoD.
    -- Fora do catálogo: essas receitas e os grupos (categorias) onde elas estão.
    local function DoSoD(rid) return rid >= 400000 and rid < 1000000 end
    local gruposSoD = {}
    if lerCatalogo then
        for _, rid in ipairs(todas) do
            if DoSoD(rid) then
                local ri = T.GetRecipeInfo(rid)
                if ri and ri.categoryID then gruposSoD[ri.categoryID] = true end
            end
        end
    end
    for _, rid in ipairs(todas) do
        local ri = T.GetRecipeInfo(rid)
        local sabe = ri and ri.learned == true and not ri.isDummyRecipe
        if sabe and T.IsRecipeLearned then sabe = T.IsRecipeLearned(rid) ~= false end
        if sabe and aprendidas and not aprendidas[rid] and not GPS:JanelaFiltrada() then sabe = false end
        if sabe then
            local esq = T.GetRecipeSchematic(rid, false)
            if esq and esq.outputItemID then
                local reag = {}
                for _, slot in ipairs(esq.reagentSlotSchematics or {}) do
                    local r = slot.reagents and slot.reagents[1]
                    if r and r.itemID then table.insert(reag, { r.itemID, slot.quantityRequired or 1 }) end
                end
                Guardar(prof, esq.outputItemID, ((esq.quantityMin or 1) + (esq.quantityMax or 1)) / 2, reag,
                    DIFICULDADE[ri.relativeDifficulty or 0])
                local falta = T.GetRecipeCooldown and T.GetRecipeCooldown(rid)
                AnotarRecarga(esq.outputItemID, ri.name, falta or 0)
                lidas = lidas + 1
            end
        elseif lerCatalogo and ri and not ri.isDummyRecipe and not DoSoD(rid)
            and (ri.categoryID or 0) ~= 0 and not gruposSoD[ri.categoryID] then
            table.insert(filaCatalogo, { prof, rid }) -- lida aos poucos (sem queda de FPS)
        end
    end
    if #filaCatalogo > 0 then leitorCatalogo:Show() end
    return lidas
end

function GPS:LerReceitas()
    -- A janela moderna diz se a receita foi aprendida; a antiga (compatibilidade) pode listar todas.
    -- Por isso a moderna vem primeiro e a antiga só entra se a moderna não existir.
    vistasNaLeitura = {}
    local ok, n = pcall(LerJanelaModerna)
    GPS.leituraReceitas = "moderna"
    if not ok or (n or 0) == 0 then
        vistasNaLeitura = {}
        ok, n = pcall(LerJanelaAntiga)
        GPS.leituraReceitas = "antiga"
    end
    GPS.receitasLidas = ok and n or 0
    -- A lista "Minhas" desta profissão passa a ser exatamente o que a janela mostrou
    -- (só quando a janela não está filtrada, para não apagar receitas escondidas pelo filtro)
    local vistas = vistasNaLeitura
    vistasNaLeitura = nil
    if ok and (n or 0) > 0 and not self:JanelaFiltrada() then
        local profLida
        for produto in pairs(vistas) do profLida = Receitas()[produto] and Receitas()[produto].prof break end
        if profLida then
            for produto in pairs(Minhas()) do
                local r = Receitas()[produto]
                if r and r.prof == profLida and not vistas[produto] then Minhas()[produto] = nil end
            end
        end
    end
    if ok and (n or 0) > 0 then
        self.catalogo = nil -- os produtos entram no Guia de Itens
        if self.janelaCriar and self.janelaCriar:IsShown() then self:AtualizarCriar() end
    end
end

-- A janela da profissão está com busca/filtro? (aí ela esconde receitas que você sabe)
function GPS:JanelaFiltrada()
    local filtrada = false
    pcall(function()
        if GetTradeSkillItemNameFilter and (GetTradeSkillItemNameFilter() or "") ~= "" then filtrada = true end
        if TradeSkillFrameAvailableFilterCheckButton and TradeSkillFrameAvailableFilterCheckButton:GetChecked() then filtrada = true end
        if C_TradeSkillUI then
            local T = C_TradeSkillUI
            if T.GetRecipeItemNameFilter and (T.GetRecipeItemNameFilter() or "") ~= "" then filtrada = true end
            if T.GetOnlyShowMakeableRecipes and T.GetOnlyShowMakeableRecipes() then filtrada = true end
            if T.GetOnlyShowSkillUpRecipes and T.GetOnlyShowSkillUpRecipes() then filtrada = true end
        end
    end)
    return filtrada
end

local agendado
local function LerDepois()
    if agendado then return end
    agendado = true
    C_Timer.After(0.5, function() agendado = nil; GPS:LerReceitas(); GPS:BotaoNaProfissao() end)
end
GPS.TRADE_SKILL_SHOW = function(...)
    -- abertura automática do login: a janela fica invisível desde o primeiro quadro
    if GPS.abrindoProfissaoSozinho and GPS.abrindoProfissaoSozinho() then
        local f = ProfessionsFrame or TradeSkillFrame
        if f and f.SetAlpha then f:SetAlpha(0) end
    end
    return LerDepois(...)
end
GPS.TRADE_SKILL_UPDATE = LerDepois
GPS.TRADE_SKILL_LIST_UPDATE = LerDepois
for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "TRADE_SKILL_LIST_UPDATE" }) do
    pcall(GPS.eventos.RegisterEvent, GPS.eventos, ev)
end

----------------------------------------------------------------------
-- Receitas na rede: quem abre a profissão ensina o addon dos outros
----------------------------------------------------------------------

-- Uma receita no formato da rede (a sincronia depois do scan usa)
function GPS:LinhaDeReceita(produto)
    local r = Receitas()[produto]
    local prof = r and POR_NOME[r.prof]
    if not prof then return nil end
    local partes = { B36(produto), B36(math.floor(r.n * 10)), prof[2] }
    for _, g in ipairs(r.r) do table.insert(partes, B36(g[1]) .. "-" .. B36(g[2])) end
    local cd = GPS:RecargaDaReceita(produto)
    if cd then table.insert(partes, "c" .. B36(cd)) end
    return table.concat(partes, ".")
end

local function MandarReceitas()
    if GPSProfissaoDB.semPrecosRede or not GPS.EnviarParaRede then wipe(filaRede); return end
    local msg = "C:"
    for produto in pairs(filaRede) do
        local r = Receitas()[produto]
        local prof = r and POR_NOME[r.prof]
        if prof then
            local partes = { B36(produto), B36(math.floor(r.n * 10)), prof[2] }
            for _, g in ipairs(r.r) do table.insert(partes, B36(g[1]) .. "-" .. B36(g[2])) end
            local cd = GPS:RecargaDaReceita(produto)
            if cd then table.insert(partes, "c" .. B36(cd)) end
            local item = table.concat(partes, ".")
            if #msg + #item + 1 > 240 then GPS:EnviarParaRede(msg); msg = "C:" end
            msg = msg .. (msg == "C:" and "" or ",") .. item
        end
    end
    wipe(filaRede)
    if msg ~= "C:" then GPS:EnviarParaRede(msg) end
end
if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(45, function() pcall(MandarReceitas) end) end

local relatos = {}
function GPS:ReceberReceitas(msg, remetente, confiavel)
    local corpo = msg:match("^C:(.+)$")
    if not corpo then return end
    local quem = Ambiguate(remetente, "short")
    local novas = false
    for item in corpo:gmatch("[^,]+") do
        local campos = {}
        for c in item:gmatch("[^%.]+") do table.insert(campos, c) end
        local produto, n, prof = tonumber(campos[1] or "", 36), tonumber(campos[2] or "", 36), POR_CODIGO[campos[3] or ""]
        local antes = produto and Receitas()[produto]
        -- receita nova, ou uma que veio da rede / ficou velha com hotfix e agora chega diferente
        local podeTrocar = antes and (antes.rede or antes.velha)
        if produto and n and prof and (not antes or podeTrocar) then
            local reag = {}
            local cd
            for i = 4, #campos do
                local id, q = campos[i]:match("^(%w+)%-(%w+)$")
                id, q = tonumber(id or "", 36), tonumber(q or "", 36)
                if id and q then table.insert(reag, { id, q }) end
                local c = campos[i]:match("^c(%w+)$")
                if c then cd = tonumber(c, 36) end
            end
            -- de quem não é da guilda/amigos, só vale com 2 relatos iguais
            local chave = item
            relatos[chave] = relatos[chave] or {}
            relatos[chave][quem] = true
            local n2 = 0
            for _ in pairs(relatos[chave]) do n2 = n2 + 1 end
            if antes and not MateriaisDiferentes(antes.r, reag) then
                -- igual ao que já temos: nada a trocar
            elseif #reag > 0 and (confiavel or n2 >= 2) then
                Receitas()[produto] = { prof = prof[1], n = n / 10, r = reag, t = self:Agora(), rede = true, cd = cd }
                novas = true
            end
        end
    end
    if novas then self.catalogo = nil end
end

local antigoMensagem = GPS.MensagemPrecos
function GPS:MensagemPrecos(msg, canal, remetente)
    if msg and msg:sub(1, 2) == "C:" then
        if not remetente or GPS:SouEu(remetente) then return end
        if GPSProfissaoDB.semPrecosRede or not self:PodeOuvir(remetente, canal) then return end
        return self:ReceberReceitas(msg, remetente, self:Confiavel(remetente, canal))
    end
    return antigoMensagem(self, msg, canal, remetente)
end

----------------------------------------------------------------------
-- 2) Conta de cada receita
----------------------------------------------------------------------

-- Quanto custa conseguir um material agora: o mais barato entre vendedor e leilão
local FRESCO = 8 * 3600
local function CustoMaterial(id, quantos)
    local vend, limitado = nil, nil
    if GPS.PrecoDeCompra then vend, limitado = GPS:PrecoDeCompra(id) end
    -- vendedor com estoque limitado (poucas unidades, demora para repor) não serve de preço
    -- para fazer várias: vale o leilão, se tiver preço
    if vend and limitado and GPS:Preco(id) then vend = nil end
    local ah, _, tipo = GPS:Preco(id)
    -- com scan recente: o preço médio das 20 unidades mais baratas (é o que você paga comprando de verdade)
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    local fresco = p and p.t and GPS:Agora() - p.t <= FRESCO
    if fresco then
        ah = math.max(p.c or p.min, p.min)
        -- mais de 20: o preço sobe conforme você compra os mais baratos (de 20 a 100, na proporção)
        if quantos and quantos > 20 and p.d and p.d > ah then
            ah = math.floor(ah + (p.d - ah) * math.min(1, (quantos - 20) / 80))
        end
    end
    if vend and (not ah or vend <= ah) then return vend, "vendedor", false end
    if ah then return ah, "leilão", not fresco end
    return nil
end

function GPS:ReceitaDe(produto) return Receitas()[produto] end
function GPS:SeiFazer(produto) return Minhas()[produto] ~= nil end

-- Este item é material de alguma receita que ESTE personagem sabe? (ex.: carne para Culinária)
local usoMeuCache, usoMeuEm = nil, 0
function GPS:UsadoNasMinhasReceitas(id)
    if not usoMeuCache or GetTime() - usoMeuEm > 60 then
        usoMeuCache, usoMeuEm = {}, GetTime()
        for produto in pairs(Minhas()) do
            local r = Receitas()[produto]
            for _, g in ipairs(r and r.r or {}) do usoMeuCache[g[1]] = produto end
        end
    end
    return usoMeuCache[id]
end

-- "direta" (opcional): receita lida agora na janela da profissão, no mesmo formato do catálogo.
-- Com ela, "produto" pode ser nil (encantamento: só tem custo, não vira item para vender).
-- "vezes" (opcional): quantas criações você vai fazer; o custo de cada uma sobe se for comprar muito material.
function GPS:AnalisarReceita(produto, direta, vezes)
    local rec = direta or Receitas()[produto]
    if not rec then return nil end
    local a = { id = produto, prof = rec.prof, n = rec.n, custo = 0, materiais = {}, sabe = produto and Minhas()[produto] }
    local pode = math.huge
    for _, g in ipairs(rec.r) do
        local id, q = g[1], g[2]
        local unit, fonte, est = CustoMaterial(id, q * (vezes or 1))
        table.insert(a.materiais, { id = id, qtd = q, unit = unit, fonte = fonte, estimado = est })
        if unit then a.custo = a.custo + unit * q else a.faltaPreco = true end
        if est then a.estimado = true end
        pode = math.min(pode, math.floor(self:Quantidade(id) / q))
    end
    a.pode = pode == math.huge and 0 or pode
    if not produto then
        a.semVenda, a.receita, a.lucro = true, 0, -a.custo
        return a
    end

    -- Venda: leilão (anúncio mais barato -1c, sem taxa e depósito) ou vendedor
    local venda = select(11, GetItemInfo(produto)) or 0
    local seguro = self.PrecoDeVendaSeguro and self:PrecoDeVendaSeguro(produto)
    local unitAH, estAH = seguro, false
    if not unitAH then
        local p = self:Preco(produto)
        unitAH, estAH = p, p ~= nil
    end
    a.vendedor = venda
    a.brutoUnit = seguro and seguro + 1 or unitAH -- preço real do anúncio mais barato
    a.leilao = unitAH and GPS:LiquidoLeilao(unitAH, venda) or nil
    if a.leilao and a.leilao > venda then
        a.onde, a.recebeUnit = "leilão", a.leilao
        if estAH then a.estimado = true end
    else
        a.onde, a.recebeUnit = "vendedor", venda
    end
    a.semVenda = not unitAH and venda == 0
    a.receita = math.floor(a.recebeUnit * a.n)
    a.lucro = a.receita - a.custo
    a.margem = a.custo > 0 and (a.lucro / a.custo) or nil
    a.alta = self.EmAlta and self:EmAlta(produto)
    local pp = GPSProfissaoDB.precos and GPSProfissaoDB.precos[produto]
    a.aVenda = pp and pp.q
    a.temHistorico = self.PrecoNormal and self:PrecoNormal(produto) ~= nil
    -- quantos vendem por hora (estimado comparando scans)
    local giro = self.GiroDoItem and self:GiroDoItem(produto)
    a.porHora = giro and giro.porHora
    a.giroAmostras = giro and giro.amostras or 0
    a.recarga = self:RecargaDaReceita(produto)          -- horas (nil = sem recarga)
    a.recargaFalta = a.recarga and self:RecargaFalta(produto) or nil
    local normal = self.PrecoNormal and self:PrecoNormal(produto)
    a.baixa = normal and unitAH and unitAH < normal * 0.75
    -- "lucro certo": tudo com preço de scan recente
    a.certo = not a.estimado and not a.faltaPreco and not a.semVenda and (a.onde == "vendedor" or seguro ~= nil)
    return a
end

-- Melhor uso de um reagente: vender cru ou transformar em algo que vale mais?
-- Para cada receita que usa o reagente: (o que o produto rende - custo dos OUTROS materiais) / quantos deste vão.
-- Compara com vender o reagente cru (leilão sem taxa e depósito, ou vendedor). Só preços de scan recente.
local usosCache, usosEm = nil, 0
local function ReceitasQueUsam()
    if usosCache and GetTime() - usosEm < 60 then return usosCache end
    usosCache, usosEm = {}, GetTime()
    for produto, rec in pairs(Receitas()) do
        for _, g in ipairs(rec.r) do
            usosCache[g[1]] = usosCache[g[1]] or {}
            table.insert(usosCache[g[1]], produto)
        end
    end
    return usosCache
end

local melhorCache = {}
function GPS:MelhorUso(id)
    local c = melhorCache[id]
    if c and GetTime() - c.t < 10 then return c.r end
    local res
    local usos = ReceitasQueUsam()[id]
    if usos then
        -- valor de vender cru
        local venda = select(11, GetItemInfo(id)) or 0
        local seguro = self.PrecoDeVendaSeguro and self:PrecoDeVendaSeguro(id)
        local cru = venda
        if seguro then cru = math.max(cru, GPS:LiquidoLeilao(seguro, venda)) end
        local melhores = {}
        for _, produto in ipairs(usos) do
            local a = self:AnalisarReceita(produto)
            local parado = a and a.porHora and a.giroAmostras >= 2 and a.porHora < 0.05 -- ninguém compra: não é uso melhor
            if a and a.certo and not a.baixa and not parado then
                local q, outros, ok = 0, 0, true
                for _, m in ipairs(a.materiais) do
                    if m.id == id then q = q + m.qtd
                    elseif m.unit then outros = outros + m.unit * m.qtd
                    else ok = false end
                end
                if ok and q > 0 then
                    local porUnidade = math.floor((a.receita - outros) / q)
                    -- só vale mostrar se rende pelo menos 10% e 1 cobre a mais por unidade
                    if porUnidade > cru * 1.10 and porUnidade > cru then
                        table.insert(melhores, { produto = produto, porUnidade = porUnidade, cru = cru, q = q, n = a.n,
                            sabe = a.sabe and true or false, porHora = a.porHora, onde = a.onde, prof = a.prof })
                    end
                end
            end
        end
        -- primeiro as receitas que você sabe; depois a de maior valor
        table.sort(melhores, function(x, y)
            if x.sabe ~= y.sabe then return x.sabe end
            return x.porUnidade > y.porUnidade
        end)
        if #melhores > 0 then res = { melhor = melhores[1], todas = melhores, cru = cru } end
    end
    melhorCache[id] = { t = GetTime(), r = res }
    return res
end

-- Plano para o "Vender agora": com N unidades deste reagente que dá para vender, vale mais criar o quê,
-- quantas vezes, o que falta comprar e quanto rende A MAIS do que vender cru.
--   * só receitas que você sabe, com preço de scan recente e sem recarga pendente;
--   * quantidade limitada pelo que o produto vende (meio dia de vendas; sem dados de vendas: até 5 itens);
--   * os outros materiais entram no custo pelo preço de compra, mesmo os que você já tem (eles também valem dinheiro).
function GPS:PlanoDeTransformar(id, n, cruUnit)
    local r = self:MelhorUso(id)
    if not r or not n or n <= 0 then return nil end
    -- testa todas as receitas que você sabe e fica com a que rende MAIS no total
    -- (uma receita com valor por unidade menor pode render mais se vende mais por hora)
    local melhor
    for _, m in ipairs(r.todas) do
        if m.sabe then
            local a = self:AnalisarReceita(m.produto)
            if a and a.certo and not ((a.recargaFalta or 0) > 0)
                and not (self.Encalhou and self:Encalhou(m.produto, 72)) then
                local vezes = math.floor(n / m.q)
                local limiteItens = a.porHora and math.max(1, math.floor(a.porHora * 12)) or 5
                vezes = math.min(vezes, math.max(1, math.ceil(limiteItens / math.max(1, a.n))))
                if a.recarga then vezes = math.min(vezes, 1) end
                if vezes > 0 then
                    local p = { produto = m.produto, reagente = id, vezes = vezes, usa = vezes * m.q, gera = math.floor(vezes * a.n),
                        recebeUnit = a.recebeUnit, onde = a.onde, comprar = {}, custoOutros = 0, custoComprar = 0,
                        semDadosVenda = not a.porHora, porHora = a.porHora, prof = a.prof }
                    for _, mat in ipairs(a.materiais) do
                        if mat.id ~= id then
                            local precisa = mat.qtd * vezes
                            p.custoOutros = p.custoOutros + (mat.unit or 0) * precisa
                            local falta = math.max(0, precisa - self:Quantidade(mat.id))
                            if falta > 0 then
                                table.insert(p.comprar, { id = mat.id, qtd = falta, unit = mat.unit, fonte = mat.fonte })
                                p.custoComprar = p.custoComprar + (mat.unit or 0) * falta
                            end
                        end
                    end
                    p.recebe = p.recebeUnit * p.gera
                    -- quanto a mais do que vender as mesmas pedras cruas
                    p.ganhoExtra = p.recebe - p.custoOutros - (cruUnit or r.cru) * p.usa
                    if p.ganhoExtra > 0 and (not melhor or p.ganhoExtra > melhor.ganhoExtra) then melhor = p end
                end
            end
        end
    end
    return melhor
end

-- Linha pronta para dica e ficha: "virar Coarse Grinding Stone: 45c por pedra (cru: 32c, +40%)"
function GPS:TextoMelhorUso(id)
    local r = self:MelhorUso(id)
    if not r then return nil end
    local m = r.melhor
    local nome = GetItemInfo(m.produto) or ("item " .. m.produto)
    local ganho = r.cru > 0 and string.format(", |cff4dff66+%d%%|r", math.floor((m.porUnidade / r.cru - 1) * 100)) or ""
    local t = string.format("virar |cffffffff%s|r (%d por unid.): |cff4dff66%s|r cada (cru: %s%s)",
        nome, m.q, self:Ouro(m.porUnidade), self:Ouro(r.cru), ganho)
    if not m.sabe then t = t .. " |cff66bbff(receita que você não sabe)|r" end
    if not m.porHora then t = t .. " |cff999999- vendas ainda sem dados|r" end
    return t
end

function GPS:MercadoDasProfissoes(prof, soMinhas)
    local lista = {}
    for produto, rec in pairs(Receitas()) do
        if (not prof or rec.prof == prof) and (not soMinhas or Minhas()[produto]) then
            -- tudo pelo analisador em segundo plano (centenas de receitas): sem queda de FPS
            local a = self:AnaliseRapida(produto)
            if a then table.insert(lista, a) end
        end
    end
    table.sort(lista, function(x, y)
        local px = (x.faltaPreco or x.semVenda) and 1 or 0
        local py = (y.faltaPreco or y.semVenda) and 1 or 0
        if px ~= py then return px < py end
        return x.lucro > y.lucro
    end)
    return lista
end

-- Profissões que têm receitas conhecidas
-- Profissões do seu personagem (pelos nomes do jogo) + as das receitas que você sabe
function GPS:MinhasProfissoes()
    local res = {}
    pcall(function()
        if GetProfessions and GetProfessionInfo then
            for _, i in ipairs({ GetProfessions() }) do
                if i then
                    local nome = GetProfessionInfo(i)
                    local p = nome and POR_NOME[nome]
                    if p then res[p[1]] = true end
                end
            end
        end
        if GetNumSkillLines and GetSkillLineInfo then
            for i = 1, GetNumSkillLines() do
                local nome = GetSkillLineInfo(i)
                local p = nome and POR_NOME[nome]
                if p then res[p[1]] = true end
            end
        end
    end)
    -- só se o jogo não disse nada sobre as profissões, usa as receitas anotadas
    if next(res) == nil then
        for produto in pairs(Minhas()) do
            local r = Receitas()[produto]
            if r then res[r.prof] = true end
        end
    end
    return res
end

-- O que vale a pena FAZER E VENDER HOJE com as suas profissões:
-- comprar os materiais (vendedor ou leilão) e vender o produto no leilão dá lucro certo.
local LUCRO_MIN, MARGEM_MIN = 500, 0.10   -- pelo menos 5 prata por criação e 10% de margem
local cacheHoje, cacheHojeEm = nil, 0
function GPS:FazerHoje()
    if cacheHoje and GetTime() - cacheHojeEm < 30 then return cacheHoje end
    cacheHoje, cacheHojeEm = self:CalcularFazerHoje(), GetTime()
    return cacheHoje
end
function GPS:InvalidarFazerHoje()
    cacheHoje = nil
    if GPS.InvalidarListaHoje then GPS:InvalidarListaHoje() end
    if GPS.NovosPrecosParaAnalise then GPS:NovosPrecosParaAnalise() end
end

function GPS:CalcularFazerHoje()
    local profs = self:MinhasProfissoes()
    local lista = {}
    local minhas = Minhas()
    for produto, rec in pairs(Receitas()) do
        -- só receitas que ESTE personagem sabe fazer (lidas da janela da profissão dele)
        if profs[rec.prof] and minhas[produto] then
            local a = self:AnalisarReceita(produto)
            -- voltou do leilão sem vender nos últimos 3 dias: não manda fazer de novo
            if a and self.Encalhou and self:Encalhou(produto, 72) then a = nil end
            -- se os scans mostram que quase não vende, não é lucro certo (você não vai conseguir vender)
            local parado = a and a.porHora and a.giroAmostras >= 2 and a.porHora < 0.05
            if a and a.certo and not a.baixa and not parado and a.onde == "leilão" and a.lucro >= LUCRO_MIN
                and (a.margem or 0) >= MARGEM_MIN and (a.aVenda == nil or a.aVenda >= 1) then
                local itens
                if a.porHora then
                    -- quantas fazer: o que dá para vender em ~1 dia (metade das vendas, você divide com os outros)
                    itens = math.min(20 * math.max(1, a.n), a.porHora * 24 * 0.5)
                    a.sugestaoPorVendas = true
                else
                    -- sem dados de vendas ainda: no máximo 2 (não dá para saber se alguém compra)
                    itens = math.min(2, (a.aVenda or 3) / 3) * a.n
                end
                local sugestao = math.max(1, math.floor(itens / math.max(1, a.n))) -- a receita pode fazer mais de 1 item
                -- não passa do material que existe: o que você tem + o que está à venda no leilão
                for _, m in ipairs(a.materiais) do
                    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[m.id]
                    if m.fonte == "leilão" and p and p.q then
                        sugestao = math.min(sugestao, math.floor((p.q + self:Quantidade(m.id)) / m.qtd))
                    end
                end
                -- receita com recarga: só 1 por vez (e nada se ainda está em recarga)
                if a.recarga then sugestao = math.min(sugestao, 1) end
                -- refaz a conta comprando material para TODAS: se o lote não dá lucro, tenta um menor
                while sugestao > 1 do
                    local lote = self:AnalisarReceita(produto, nil, sugestao)
                    if lote and lote.lucro >= LUCRO_MIN and (lote.margem or 0) >= MARGEM_MIN then
                        a.materiais, a.custo, a.lucro, a.margem = lote.materiais, lote.custo, lote.lucro, lote.margem
                        break
                    end
                    sugestao = math.floor(sugestao / 2)
                end
                if sugestao >= 1 and not (a.recarga and (a.recargaFalta or 0) > 0) then
                    a.sugestao = sugestao
                    -- lucro que cabe em um dia: item que vende menos de 2 por dia conta só a parte que vende
                    a.lucroDia = a.lucro * math.min(sugestao, a.porHora and itens / math.max(1, a.n) or sugestao)
                    table.insert(lista, a)
                end
            end
        end
    end
    table.sort(lista, function(x, y)
        if (x.sabe and true or false) ~= (y.sabe and true or false) then return x.sabe and true or false end
        return x.lucroDia > y.lucroDia
    end)
    return lista
end

-- Lista completa da aba "Fazer hoje": primeiro as que dão lucro certo, depois todas as outras
-- receitas das suas profissões com preço (lucro menor ou prejuízo), para você comparar.
----------------------------------------------------------------------
-- Analisador em segundo plano: calcula o custo/lucro das receitas aos poucos,
-- no máximo ~2 ms por quadro, para nunca derrubar o FPS (centenas de receitas no catálogo).
----------------------------------------------------------------------
local analises = {}        -- [produto] = { a = análise, v = versão dos preços }
local versaoPrecos = 1     -- muda quando preços ou bolsa mudam
local filaAnalise, naFila = {}, {}
local ORCAMENTO_ANALISE = 2 -- ms por quadro
local trabalhador = CreateFrame("Frame")
trabalhador:Hide()
trabalhador:SetScript("OnUpdate", function(self)
    local ok, err = pcall(function()
        local inicio = debugprofilestop()
        while #filaAnalise > 0 and debugprofilestop() - inicio < ORCAMENTO_ANALISE do
            local produto = table.remove(filaAnalise)
            naFila[produto] = nil
            analises[produto] = { a = GPS:AnalisarReceita(produto), v = versaoPrecos }
        end
    end)
    if not ok then GPSProfissaoDB.ultimoErro = tostring(err) end
    if #filaAnalise == 0 or not ok then
        wipe(filaAnalise); wipe(naFila)
        self:Hide()
        GPS:InvalidarListaHoje()
        if GPS.janelaCriar and GPS.janelaCriar:IsShown() then GPS:AtualizarCriar() end
    end
end)
-- Análise pronta (mesmo que de preços um pouco antigos) ou nil; se precisar, entra na fila
function GPS:AnaliseRapida(produto)
    local c = analises[produto]
    if (not c or c.v ~= versaoPrecos) and not naFila[produto] then
        naFila[produto] = true
        table.insert(filaAnalise, produto)
        trabalhador:Show()
    end
    return c and c.a
end
function GPS:AnalisesPendentes() return #filaAnalise end
function GPS:NovosPrecosParaAnalise() versaoPrecos = versaoPrecos + 1 end

local cacheLista, cacheListaEm = nil, 0
function GPS:InvalidarListaHoje() cacheLista = nil end
function GPS:ListaHoje()
    if cacheLista and GetTime() - cacheListaEm < 5 then return cacheLista end
    local certas = {}
    for _, a in ipairs(self:FazerHoje()) do certas[a.id] = a end
    local profs = self:MinhasProfissoes()
    local minhas = Minhas()
    local lista = {}
    for produto, rec in pairs(Receitas()) do
        if profs[rec.prof] and minhas[produto] then
            local a = certas[produto]
            if a then
                a.ok = true
            else
                a = self:AnalisarReceita(produto)
                if a and (a.faltaPreco or a.semVenda) then a = nil end
            end
            -- só o que dá lucro (as com prejuízo ficam em "Todas as receitas")
            if a and (a.ok or (a.lucro or 0) > 0) then table.insert(lista, a) end
        end
    end
    table.sort(lista, function(x, y)
        if (x.ok and true or false) ~= (y.ok and true or false) then return x.ok and true or false end
        -- as certas pelo que rendem num dia de vendas (vender 10 com lucro médio ganha de vender 1 com lucro alto)
        if x.ok and x.lucroDia ~= y.lucroDia then return x.lucroDia > y.lucroDia end
        return x.lucro > y.lucro
    end)
    -- No fim: receitas das suas profissões que você NÃO sabe, mas dariam lucro (as 5 melhores)
    local aprender = {}
    for produto, rec in pairs(Receitas()) do
        if profs[rec.prof] and not minhas[produto] then
            local a = self:AnaliseRapida(produto) -- calculada aos poucos, sem travar
            if a and a.certo and not a.faltaPreco and not a.semVenda and a.onde == "leilão"
                and a.lucro >= LUCRO_MIN and (a.margem or 0) >= MARGEM_MIN then
                a.aprender = true
                a.fonteReceita = self:FonteDaReceita(produto)
                table.insert(aprender, a)
            end
        end
    end
    table.sort(aprender, function(x, y) return x.lucro > y.lucro end)
    for i = 1, math.min(5, #aprender) do table.insert(lista, aprender[i]) end
    -- Itens de receita na bolsa: aprender ou vender?
    for _, r in ipairs(self:ReceitasNaBolsa()) do
        local c = r.criacao
        table.insert(lista, { id = r.id, n = 1, custo = 0, receita = r.venda or 0, materiais = {}, prof = r.prof,
            lucro = (r.vale == "aprender" and c and c.lucro) or r.venda or 0,
            porHora = r.giro and r.giro.porHora, giroAmostras = r.giro and r.giro.amostras or 0,
            pode = r.qtd or 1, aVenda = r.aVenda, receitaBolsa = r, semVenda = not r.venda and r.vale ~= "aprender" })
    end
    cacheLista, cacheListaEm = lista, GetTime()
    return lista
end

-- /gps receitas: o que o addon acha que você sabe, por profissão
function GPS:DiagnosticoReceitas()
    local porProf = {}
    for produto in pairs(Minhas()) do
        local r = Receitas()[produto]
        local p = r and r.prof or "?"
        porProf[p] = porProf[p] or {}
        table.insert(porProf[p], GetItemInfo(produto) or ("item " .. produto))
    end
    self:Print("receitas que você sabe (última leitura: " .. (self.leituraReceitas or "nenhuma") .. ", " .. (self.receitasLidas or 0) .. " lidas):")
    for p, nomes in pairs(porProf) do
        table.sort(nomes)
        print("  " .. p .. " (" .. #nomes .. "): " .. table.concat(nomes, ", "))
    end
    if next(porProf) == nil then print("  nenhuma: abra a janela de cada profissão uma vez.") end
end

-- Onde aprender uma receita: plano/receita vendido no leilão (com preço) ou treinador/drop
local PREFIXOS = { "Plans: ", "Recipe: ", "Pattern: ", "Formula: ", "Schematic: ", "Manual: " }
local itemDaReceita
function GPS:FonteDaReceita(produto)
    if not itemDaReceita then
        itemDaReceita = {}
        for id, _, nome in (GPS.ITENS_NOMES or ""):gmatch("(%d+);(%d);([^\n]+)") do
            for _, pre in ipairs(PREFIXOS) do
                if nome:sub(1, #pre) == pre then itemDaReceita[nome:sub(#pre + 1)] = tonumber(id) break end
            end
        end
    end
    local nome = GetItemInfo(produto)
    local id = nome and itemDaReceita[nome]
    if not id then return { tipo = "treinador", texto = "Treinador da profissão (ou plano raro de drop)" } end
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    local fresco = p and p.min and p.t and self:Agora() - p.t < 8 * 3600
    return { tipo = "item", id = id, preco = fresco and math.min(p.min, p.b or p.min) or nil,
        texto = (GetItemInfo(id) or ("Item " .. id)) .. (fresco and (": " .. self:Ouro(math.min(p.min, p.b or p.min)) .. " no leilão") or ": procure no leilão ou em vendedores") }
end

-- Depois do scan: avisa (uma linha no chat) as receitas novas que valem a pena hoje
function GPS:AvisarFazerHoje()
    cacheHoje, cacheLista = nil, nil -- preços novos do scan
    if GPSProfissaoDB.semAvisoCriar then return end
    local lista = self:FazerHoje()
    if #lista == 0 then return end
    GPSProfissaoDB.avisoCriar = GPSProfissaoDB.avisoCriar or {}
    local hoje = math.floor(self:Agora() / 86400)
    for id, d in pairs(GPSProfissaoDB.avisoCriar) do if d < hoje then GPSProfissaoDB.avisoCriar[id] = nil end end
    local novos = {}
    for _, a in ipairs(lista) do
        if a.sabe and GPSProfissaoDB.avisoCriar[a.id] ~= hoje then table.insert(novos, a) end
    end
    if #novos == 0 then return end
    for _, a in ipairs(novos) do GPSProfissaoDB.avisoCriar[a.id] = hoje end
    local _, link = GetItemInfo(novos[1].id)
    self:Print(string.format("|cffffd100Fazer e vender hoje:|r %s |cff4dff66+%s|r por criação%s. Veja em \"Fazer hoje\" no Guia ou /gps hoje.",
        link or ("item " .. novos[1].id), self:Ouro(novos[1].lucro), #novos > 1 and (" e mais " .. (#novos - 1)) or ""))
end

local antigoDepoisScan = GPS.DepoisDoScanAltas
function GPS:DepoisDoScanAltas(...)
    if antigoDepoisScan then antigoDepoisScan(self, ...) end
    pcall(self.AvisarFazerHoje, self)
end

function GPS:ProfissoesComReceitas()
    local tem = {}
    for _, rec in pairs(Receitas()) do tem[rec.prof] = true end
    local res = {}
    for _, p in ipairs(PROFISSOES) do if tem[p[1]] then table.insert(res, p[1]) end end
    return res
end

----------------------------------------------------------------------
-- 3) Janela "Criar para vender"
----------------------------------------------------------------------

local LARGURA_C, LINHAS_C, ALTURA_L = 836, 21, 24 -- largura do Guia; 21 linhas usam a altura toda
local COLUNAS = {
    { "Item", 282 }, { "Custo", 100 }, { "Vende por", 100 }, { "Lucro", 106 }, { "Margem", 64 }, { "Vende", 76 }, { "Dá p/ fazer", 76 },
} -- soma 804 = largura da tabela (812) menos a margem de 8: a última coluna não passa da borda

local function Cinza(t) return "|cff999999" .. t .. "|r" end

local function CriarJanela()
    local UI = GPS.UI
    local COR, M = UI.Cores(), 12
    local j = UI.CriarJanela("GPSProfissaoCriar", LARGURA_C, "Criar para vender")
    j:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    j:SetClampedToScreen(true)
    j.fechar:SetScript("OnClick", function() j:Hide() end)

    j.sub = UI.Texto(j, "GameFontHighlightSmall", LARGURA_C - 2 * M - 210)
    j.sub:SetPoint("TOPLEFT", M, -42)
    if j.sub.SetWordWrap then j.sub:SetWordWrap(false) end -- uma linha só (não empurra os botões)
    -- Modos: "Hoje" (o que vale fazer e vender agora com as suas profissões) e "Todas as receitas"
    j.bTodas = UI.Botao(j, "Todas as receitas", 120, 22)
    j.bTodas:SetPoint("TOPRIGHT", -M, -36)
    j.bTodas:SetScript("OnClick", function() GPS.criarModo = "todas"; GPS.criarPagina = 0; GPS:AtualizarCriar() end)
    j.bHoje = UI.Botao(j, "Hoje", 70, 22)
    j.bHoje:SetPoint("RIGHT", j.bTodas, "LEFT", -4, 0)
    j.bHoje:SetScript("OnClick", function() GPS.criarModo = "hoje"; GPS.criarPagina = 0; GPS:AtualizarCriar() end)
    j.sub:SetTextColor(0.8, 0.8, 0.8)

    -- Filtros: profissões + "só as que eu sei"
    j.filtros = {}
    j.so = CreateFrame("CheckButton", nil, j, "UICheckButtonTemplate")
    j.so:SetSize(22, 22)
    j.so:SetPoint("TOPRIGHT", -M - 110, -58)
    j.so.texto = UI.Texto(j, "GameFontHighlightSmall")
    j.so.texto:SetPoint("LEFT", j.so, "RIGHT", 2, 0)
    j.so.texto:SetText("Só as que eu sei")
    j.so:SetScript("OnClick", function(b) GPS.criarSoMinhas = b:GetChecked(); GPS.criarPagina = 0; GPS:AtualizarCriar() end)

    -- Cabeçalho da tabela
    j.cab = UI.EstiloCabecalho(UI.Caixa(j, COR.cartao, COR.bordaCartao))
    j.cab:SetPoint("TOPLEFT", M, -86)
    j.cab:SetSize(LARGURA_C - 2 * M, 20)
    local x = 8
    for i, c in ipairs(COLUNAS) do
        local t = UI.Texto(j.cab, "GameFontNormalSmall")
        t:SetPoint("LEFT", x, 0)
        t:SetText(c[1])
        x = x + c[2]
        if i == 5 then j.cab.quinta = t end
        if i == #COLUNAS then j.cab.ultima = t end
    end

    j.linhas = {}
    for i = 1, LINHAS_C do
        local l = CreateFrame("Button", nil, j)
        l:SetSize(LARGURA_C - 2 * M, ALTURA_L)
        l:SetPoint("TOPLEFT", M, -108 - (i - 1) * ALTURA_L)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetAllPoints()
        l.fundo:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.04 or 0)
        l:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(18, 18)
        l.icone:SetPoint("LEFT", 4, 0)
        l.cols = {}
        local cx = 8
        for c, col in ipairs(COLUNAS) do
            local t = UI.Texto(l, c == 1 and "GameFontHighlight" or "GameFontHighlightSmall")
            if t.SetWordWrap then t:SetWordWrap(false) end
            if c == 1 then
                t:SetPoint("LEFT", l.icone, "RIGHT", 4, 0)
                t:SetWidth(col[2] - 26)
            else
                t:SetPoint("LEFT", cx, 0)
                t:SetWidth(col[2] - 6)
            end
            t:SetJustifyH("LEFT")
            l.cols[c] = t
            cx = cx + col[2]
        end
        l:SetScript("OnEnter", function(s) if s.a then GPS:TooltipReceita(s, s.a) end end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        l:SetScript("OnClick", function(s)
            if s.a and IsModifiedClick("CHATLINK") then
                local _, link = GetItemInfo(s.a.id)
                if link then ChatEdit_InsertLink(link) end
            end
        end)
        j.linhas[i] = l
    end
    j:EnableMouseWheel(true)
    j:SetScript("OnMouseWheel", function(_, d)
        GPS.criarPagina = math.max(0, (GPS.criarPagina or 0) - d)
        GPS:AtualizarCriar()
    end)

    j.pagina = UI.Texto(j, "GameFontDisableSmall")
    j.pagina:SetPoint("TOPRIGHT", j.linhas[LINHAS_C], "BOTTOMRIGHT", 0, -6)
    j.rodape = UI.Texto(j, "GameFontDisableSmall", LARGURA_C - 2 * M - 80)
    j.rodape:SetPoint("TOPLEFT", j.linhas[LINHAS_C], "BOTTOMLEFT", 0, -6)
    j.rodape:SetText("Custo = comprar os materiais agora (o mais barato entre vendedor e leilão). Vende por = leilão "
        .. "sem a taxa de 5% e o depósito, ou vendedor. |cffffd100~|r = preço estimado (faça um scan). "
        .. "Passe o mouse para ver os materiais. Shift + clique põe o item no chat.")
    j:SetHeight(108 + LINHAS_C * ALTURA_L + 6 + math.ceil(j.rodape:GetStringHeight()) + 14)
    j:Hide()
    return j
end

local function BotaoFiltro(j, i, nome)
    local UI = GPS.UI
    local b = j.filtros[i]
    if not b then
        b = UI.Botao(j, "", 71, 22)
        if b.SetNormalFontObject then
            b:SetNormalFontObject("GameFontNormalSmall")
            b:SetHighlightFontObject("GameFontHighlightSmall")
        end
        j.filtros[i] = b
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", 12 + (i - 1) * 74, -58) -- cabem "Todas" + as 8 profissões antes do "Só as que eu sei"
    b.prof = nome
    b:SetText(nome == "Primeiros Socorros" and "Socorros" or nome)
    b:SetScript("OnClick", function() GPS.criarProf = (nome ~= "Todas") and nome or nil; GPS.criarPagina = 0; GPS:AtualizarCriar() end)
    b:Show()
    return b
end

-- Quanto do custo de uma receita é erva/minério que VOCÊ coleta (tem Herborismo/Mineração).
-- Devolve o valor (por criação) e os nomes desses materiais.
local skillsCache, skillsEm = nil, 0
function GPS:CustoColhivel(a)
    if not skillsCache or GetTime() - skillsEm > 30 then
        local ok, sk = pcall(self.LerSkills, self)
        skillsCache, skillsEm = ok and sk or {}, GetTime()
    end
    local herb = skillsCache.herborismo and (skillsCache.herborismo.skill or 0) > 0
    local mina = skillsCache.mineracao and (skillsCache.mineracao.skill or 0) > 0
    if not (herb or mina) then return 0, {} end
    local total, nomes = 0, {}
    for _, m in ipairs(a.materiais or {}) do
        if m.unit and GPS.OBJETOS and GPS.OBJETOS[m.id] then
            local sub = select(7, (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(m.id))
            local ehErva = sub == 9
            if (ehErva and herb) or (not ehErva and mina) then
                total = total + m.unit * m.qtd
                nomes[#nomes + 1] = GetItemInfo(m.id) or ("item " .. m.id)
            end
        end
    end
    return total, nomes
end

function GPS:TooltipReceita(dono, a)
    GameTooltip:SetOwner(dono, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(a.id)
    if a.receitaBolsa then -- item de receita na bolsa: as linhas do Guia já vêm na dica do item
        GameTooltip:Show()
        return
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(string.format("|cffffd100%s|r  •  faz %s por vez", a.prof, a.n % 1 == 0 and a.n or string.format("%.1f", a.n)))
    GameTooltip:AddLine("Materiais:", 1, 0.82, 0)
    for _, m in ipairs(a.materiais) do
        local nome = GetItemInfo(m.id) or ("Item " .. m.id)
        local preco = m.unit and ((m.estimado and "~" or "") .. self:Ouro(m.unit * m.qtd) .. Cinza(" (" .. m.fonte .. ")")) or "|cffff6655sem preço|r"
        GameTooltip:AddDoubleLine(string.format("  %dx %s  |cff999999(você tem %d)|r", m.qtd, nome, self:Quantidade(m.id)), preco, 1, 1, 1, 1, 1, 1)
    end
    GameTooltip:AddDoubleLine("Custo total", self:Ouro(a.custo), 1, 0.82, 0, 1, 1, 1)
    GameTooltip:AddDoubleLine("Vende por (" .. a.onde .. ")", self:Ouro(a.receita), 1, 0.82, 0, 1, 1, 1)
    GameTooltip:AddDoubleLine("Lucro por criação", (a.lucro >= 0 and "|cff4dff66+" or "|cffff6655") .. self:Ouro(math.abs(a.lucro)) .. "|r", 1, 0.82, 0, 1, 1, 1)
    -- Colhendo você mesmo: erva/minério que você coleta (Herborismo/Mineração) não sai do bolso
    local colhe, nomesColhe = self:CustoColhivel(a)
    if colhe > 0 then
        local lucroColhendo = a.lucro + colhe
        GameTooltip:AddDoubleLine("Colhendo você mesmo (" .. table.concat(nomesColhe, ", ") .. ")",
            (lucroColhendo >= 0 and "|cff4dff66+" or "|cffff6655") .. self:Ouro(math.abs(lucroColhendo)) .. "|r", 0.4, 0.73, 1, 1, 1, 1)
    end
    if a.aVenda then GameTooltip:AddLine(string.format("No leilão agora: %d à venda", a.aVenda), 0.8, 0.8, 0.8, true) end
    local giro = self.TextoGiro and self:TextoGiro(a.id)
    if giro then GameTooltip:AddLine(giro, 1, 1, 1, true) end
    if a.sugestao then
        GameTooltip:AddLine(string.format("|cff4dff66Faça até %d|r%s  •  lucro do lote: |cff4dff66+%s|r", a.sugestao,
            a.sugestaoPorVendas and " (o que dá para vender em ~1 dia)" or " (ainda sem dados de vendas: no máximo 2)",
            self:Ouro(a.lucro * a.sugestao)), 1, 1, 1, true)
    end
    if a.recarga then
        local quando = (a.recargaFalta or 0) > 0 and string.format(" Pronta em %d h.", math.ceil(a.recargaFalta / 3600)) or " Pronta agora."
        GameTooltip:AddLine(string.format("|cff66bbffReceita com recarga de ~%d h: só dá para fazer 1 por vez.|r%s", a.recarga, quando), 1, 1, 1, true)
    end
    if a.porHora and a.giroAmostras >= 2 and a.porHora < 0.05 then
        GameTooltip:AddLine("|cffff6655Quase não vende: mesmo com lucro no papel, pode ficar encalhado.|r", 1, 1, 1, true)
    end
    if not a.temHistorico then GameTooltip:AddLine(Cinza("Ainda sem histórico de preço do produto (poucos dias de scan)."), 1, 1, 1, true) end
    if a.alta then GameTooltip:AddLine(self:TextoAlta(a.alta), 1, 1, 1, true) end
    if a.baixa then GameTooltip:AddLine("|cffff9933Preço do produto 25% abaixo do normal: talvez esperar subir.|r", 1, 1, 1, true) end
    if a.sabe == "optimal" or a.sabe == "medium" then
        GameTooltip:AddLine("|cffff8040Ainda dá ponto de skill para você!|r", 1, 1, 1)
    end
    if a.aprender then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("|cff66bbffVocê ainda não sabe esta receita. Vale aprender:|r", 1, 1, 1, true)
        if a.fonteReceita then GameTooltip:AddLine("Onde: " .. a.fonteReceita.texto, 1, 1, 1, true) end
        if a.fonteReceita and a.fonteReceita.preco and a.lucro > 0 then
            GameTooltip:AddLine(string.format("Se paga depois de %d criações.", math.ceil(a.fonteReceita.preco / a.lucro)), 0.8, 0.8, 0.8, true)
        end
        GameTooltip:AddLine(Cinza("O nível de skill exigido aparece no treinador ou no plano."), 1, 1, 1, true)
    elseif not a.sabe then GameTooltip:AddLine(Cinza("Receita vista na rede: você não sabe esta receita."), 1, 1, 1, true) end
    if not a.certo then GameTooltip:AddLine(Cinza("Conta com preço estimado ou faltando. Faça um scan para ter certeza."), 1, 1, 1, true) end
    GameTooltip:Show()
end

local function CorDaDificuldade(d)
    if d == "optimal" then return "|cffff8040" elseif d == "medium" then return "|cffffff00"
    elseif d == "easy" then return "|cff40bf40" end
    return ""
end

function GPS:AtualizarCriar()
    local j = self.janelaCriar
    if not j or not j:IsShown() then return end
    -- filtros
    local profs = self:ProfissoesComReceitas()
    for _, b in ipairs(j.filtros) do b:Hide() end
    BotaoFiltro(j, 1, "Todas")
    for i, p in ipairs(profs) do BotaoFiltro(j, i + 1, p) end
    for i, b in ipairs(j.filtros) do
        if b:IsShown() then
            local ativo = (b.prof == "Todas" and not self.criarProf) or b.prof == self.criarProf
            b:SetAlpha(ativo and 1 or 0.6)
        end
    end
    j.so:SetChecked(self.criarSoMinhas and true or false)

    local hoje = self.criarModo == "hoje"
    local lista = hoje and self:ListaHoje() or self:MercadoDasProfissoes(self.criarProf, self.criarSoMinhas)
    j.bHoje:SetAlpha(hoje and 1 or 0.6)
    j.bTodas:SetAlpha(hoje and 0.6 or 1)
    for _, b in ipairs(j.filtros) do b:SetShown(not hoje and b:IsShown()) end
    j.so:SetShown(not hoje); j.so.texto:SetShown(not hoje)
    j.cab.ultima:SetText(hoje and "Faça até" or "Dá p/ fazer")
    j.cab.quinta:SetText(hoje and "À venda" or "Margem")
    -- resumo do mercado
    local comLucro, melhor = 0, nil
    for _, a in ipairs(lista) do
        if a.lucro > 0 and not a.faltaPreco and not a.semVenda then
            comLucro = comLucro + 1
            if not melhor then melhor = a end
        end
    end
    if hoje then
        local certas = 0
        for _, a in ipairs(lista) do if a.ok then certas = certas + 1 end end
        if #lista == 0 then
            j.sub:SetText(next(Minhas()) == nil
                and "Abra a janela de cada profissão sua uma vez: o addon só mostra o que você sabe fazer."
                or "Ainda sem preços para as receitas das suas profissões. Faça um scan na Casa de Leilões.")
        end
        -- profissões suas cuja janela ainda não foi aberta (o addon não sabe as receitas delas)
        local faltam = {}
        local temReceita = {}
        for produto in pairs(Minhas()) do local r = Receitas()[produto]; if r then temReceita[r.prof] = true end end
        local existe = {}
        for _, r in pairs(Receitas()) do existe[r.prof] = true end
        for prof in pairs(self:MinhasProfissoes()) do
            if existe[prof] and not temReceita[prof] then table.insert(faltam, prof) end
        end
        local aviso = #faltam > 0 and ("  |cffffd100Abra a janela de " .. table.concat(faltam, " e ") .. " uma vez.|r") or ""
        if #lista == 0 then
            j.sub:SetText(j.sub:GetText() .. aviso)
        elseif certas > 0 then
            j.sub:SetText(string.format("|cff4dff66%d com lucro hoje|r, da que mais rende por dia para a que menos rende. Abaixo, as que vendem pouco.", certas) .. aviso)
        else
            j.sub:SetText("Nenhuma com lucro certo hoje. Abaixo, as que dão algum lucro." .. aviso)
        end
    elseif #lista == 0 and (self.AnalisesPendentes and self:AnalisesPendentes() or 0) > 0 then
        j.sub:SetText("|cffffd100Calculando " .. self:AnalisesPendentes() .. " receitas aos poucos (para não travar o jogo)...|r")
    elseif #lista == 0 then
        j.sub:SetText("Nenhuma receita ainda. Abra a janela da sua profissão (Alquimia, Ferraria...) uma vez: "
            .. "o addon lê as receitas e passa para a guilda. Quem tem a profissão ensina o addon de todo mundo.")
    else
        local pend = self.AnalisesPendentes and self:AnalisesPendentes() or 0
        j.sub:SetText(string.format("%s: |cff4dff66%d com lucro|r de %d receitas%s%s",
            self.criarProf or "Todas as profissões", comLucro, #lista,
            melhor and ("  •  melhor agora: " .. (GetItemInfo(melhor.id) or "?") .. " |cff4dff66+" .. self:Ouro(melhor.lucro) .. "|r") or "",
            pend > 0 and ("  |cffffd100calculando " .. pend .. "...|r") or ""))
    end

    local pag = self.criarPagina or 0
    local maxPag = math.max(0, #lista - LINHAS_C)
    if pag > maxPag then pag = maxPag; self.criarPagina = pag end
    for i, l in ipairs(j.linhas) do
        local a = lista[i + pag]
        l.a = a
        if a then
            local nome, _, q, _, _, _, _, _, _, icone = GetItemInfo(a.id)
            l.icone:SetTexture(icone or GPS:IconeItem(a.id))
            local r, g, b = 1, 1, 1
            if GetItemQualityColor and q then r, g, b = GetItemQualityColor(q) end
            local n = a.n ~= 1 and (" x" .. (a.n % 1 == 0 and a.n or string.format("%.1f", a.n))) or ""
            local rec = a.recarga and (" |cff66bbff(" .. (a.recarga <= 24 and "1x/dia" or ("1x/" .. math.floor(a.recarga / 24 + 0.5) .. " dias")) .. ")|r") or ""
            l.cols[1]:SetText(CorDaDificuldade(a.sabe) .. (nome or GPS:NomeDoItem(a.id)) .. "|r" .. n .. rec
                .. ((not hoje and not a.sabe) and Cinza(" (não sei)") or ""))
            if a.sabe == nil or a.sabe == "trivial" or a.sabe == "easy" then l.cols[1]:SetTextColor(r, g, b) else l.cols[1]:SetTextColor(1, 1, 1) end
            local est = a.estimado and "|cffffd100~|r" or ""
            l.cols[2]:SetText(a.faltaPreco and "|cffff6655sem preço|r" or (est .. self:Ouro(a.custo)))
            l.cols[3]:SetText(a.semVenda and "|cffff6655sem preço|r" or (est .. self:Ouro(a.receita) .. Cinza(a.onde == "vendedor" and " v" or "")))
            if a.faltaPreco or a.semVenda then
                l.cols[4]:SetText(Cinza("-"))
                l.cols[5]:SetText(Cinza("-"))
            else
                local seta = a.alta and "|TInterface\\Buttons\\Arrow-Up-Up:10:10|t" or ""
                l.cols[4]:SetText((a.lucro >= 0 and "|cff4dff66+" or "|cffff6655-") .. self:Ouro(math.abs(a.lucro)) .. "|r" .. seta)
                l.cols[5]:SetText(a.margem and string.format("%s%d%%|r", a.margem >= 0 and "|cff4dff66" or "|cffff6655", math.floor(a.margem * 100 + 0.5)) or Cinza("-"))
            end
            -- Vende: quantos vendem por hora/dia (estimado comparando scans)
            local vende = a.porHora and (a.porHora < 0.05 and "|cffff6655parado|r"
                or (a.porHora >= 1 and string.format("~%d/h", math.floor(a.porHora + 0.5))
                or string.format("~%d/dia", math.max(1, math.floor(a.porHora * 24 + 0.5))))) or Cinza("?")
            l.cols[6]:SetText(vende)
            l.cols[7]:SetText(a.pode > 0 and ("|cffffffff" .. a.pode .. "|r") or Cinza("0"))
            if hoje and a.receitaBolsa then
                local r = a.receitaBolsa
                l.cols[1]:SetText((nome or GPS:NomeDoItem(a.id)) .. Cinza(" (receita na bolsa)"))
                l.cols[2]:SetText(Cinza("-"))
                l.cols[3]:SetText(r.venda and self:Ouro(r.venda) or Cinza("sem preço"))
                l.cols[4]:SetText(r.vale == "aprender" and r.criacao and ("|cff4dff66+" .. self:Ouro(r.criacao.lucro) .. "|r" .. Cinza("/un")) or Cinza("-"))
                l.cols[5]:SetText(a.aVenda and tostring(a.aVenda) or Cinza("-"))
                l.cols[7]:SetText(r.vale == "aprender" and "|cff66bbffaprender|r" or (r.vale == "vender" and "|cff4dff66vender|r" or Cinza("guardar")))
                l.fundo:SetColorTexture(0.9, 0.75, 0.3, 0.07)
            elseif hoje then
                l.cols[5]:SetText(a.aVenda and tostring(a.aVenda) or Cinza("-"))
                if a.aprender then
                    l.cols[1]:SetText("|cff66bbff" .. (nome or GPS:NomeDoItem(a.id)) .. "|r" .. Cinza(" (aprender)"))
                    l.cols[7]:SetText(a.fonteReceita and a.fonteReceita.tipo == "item"
                        and (a.fonteReceita.preco and ("|cff66bbffplano " .. self:Ouro(a.fonteReceita.preco) .. "|r") or "|cff66bbffplano|r")
                        or "|cff66bbfftreinador|r")
                elseif a.recarga and (a.recargaFalta or 0) > 0 then
                    l.cols[7]:SetText(string.format("|cff66bbffem %dh|r", math.ceil(a.recargaFalta / 3600)))
                elseif a.ok then
                    l.cols[7]:SetText("|cff4dff66" .. (a.sugestao or 1) .. "|r")
                elseif self.Encalhou and self:Encalhou(a.id, 72) then
                    l.cols[7]:SetText("|cffff9933encalhou|r")
                else
                    l.cols[7]:SetText(Cinza("-"))
                end
                if a.aprender then
                    l.fundo:SetColorTexture(0.3, 0.6, 1, 0.08)
                else
                    l.fundo:SetColorTexture(a.ok and 0.3 or 1, a.ok and 1 or 1, a.ok and 0.4 or 1, a.ok and 0.08 or ((i % 2 == 0) and 0.04 or 0))
                end
            else
                l.fundo:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.04 or 0)
            end
            l:Show()
        else
            l:Hide()
        end
    end
    j.pagina:SetText(#lista > LINHAS_C and string.format("%d-%d de %d", pag + 1, math.min(pag + LINHAS_C, #lista), #lista) or "")
end

function GPS:AlternarCriar(prof, modo)
    if not self.UI then return end
    self.janelaCriar = self.janelaCriar or CriarJanela()
    if modo then
        self.criarModo = modo
        if self.janelaCriar:IsShown() then self.criarPagina = 0; self:AtualizarCriar() return end
    elseif prof then
        self.criarModo = "todas"
    end
    if prof then
        self.criarProf = prof
        self.criarSoMinhas = true
    elseif self.criarSoMinhas == nil then
        self.criarSoMinhas = next(Minhas()) ~= nil
    end
    if self.janelaCriar:IsShown() and not prof then self.janelaCriar:Hide() return end
    self.criarPagina = 0
    self.janelaCriar:Show()
    self:AtualizarCriar()
end

-- Botão "Lucro" na janela da profissão
function GPS:BotaoNaProfissao()
    local janela = _G.TradeSkillFrame or _G.ProfessionsFrame
    if not janela or janela.gpsLucro or not self.UI then return end
    local b = self.UI.Botao(janela, "Fazer hoje", 92, 22)
    local barra = janela.CraftingPage and janela.CraftingPage.RankBar
    if barra then
        -- na linha da barra de perícia, à direita, alinhado com a borda da receita
        b:SetSize(76, 20)
        b:SetPoint("TOPRIGHT", janela, "TOPRIGHT", -8, -49)
    else
        b:SetPoint("TOPRIGHT", janela, "TOPRIGHT", -60, -14)
    end
    b:SetFrameStrata("HIGH")
    b:SetScript("OnClick", function()
        GPS:LerReceitas()               -- lê de novo o que você sabe antes de abrir
        GPS:InvalidarFazerHoje()
        GPS:AlternarCriar(nil, "hoje")
    end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Fazer hoje")
        GameTooltip:AddLine("O que você sabe fazer e dá lucro certo hoje, quantos fazer, e receitas que vale a pena aprender.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    janela.gpsLucro = b
end

----------------------------------------------------------------------
-- Ler as receitas sozinho ao entrar no jogo: 3 s depois de entrar, abre a 1ª profissão, lê,
-- abre a 2ª, lê e fecha. A janela fica invisível nesse meio segundo e não abre se você estiver
-- em combate ou com outra janela do jogo aberta (leilão, correio, banco, vendedor...).
-- Opcional e DESLIGADO por padrão: liga nas configurações do addon ou com /gps autoprofissao.
----------------------------------------------------------------------
local LINHAS_DE_CRIACAO = { [171] = true, [164] = true, [185] = true, [129] = true, [202] = true,
    [165] = true, [197] = true, [333] = true, [186] = true }   -- 186 = Mineração (fundir)
local abrindoSozinho, jaLeuNestaSessao
GPS.abrindoProfissaoSozinho = function() return abrindoSozinho end

local function Janela() return ProfessionsFrame or TradeSkillFrame end
local function Invisivel(sim)
    local f = Janela()
    if f and f.SetAlpha then f:SetAlpha(sim and 0 or 1) end
end
local function Terminar()
    if abrindoSozinho then pcall(C_TradeSkillUI.CloseTradeSkill) end
    abrindoSozinho = nil
    C_Timer.After(0.2, function() Invisivel(false) end)
end

local function OutraJanelaAberta()
    for _, nome in ipairs({ "AuctionHouseFrame", "MailFrame", "BankFrame", "MerchantFrame", "TradeFrame",
        "GossipFrame", "QuestFrame", "ClassTrainerFrame", "GuildBankFrame" }) do
        local f = _G[nome]
        if f and f.IsShown and f:IsShown() then return true end
    end
    local f = Janela()
    return f and f:IsShown() -- o jogador já abriu uma profissão
end

local function AbrirProximas(fila)
    if #fila == 0 or InCombatLockdown() then return Terminar() end
    local linha = table.remove(fila, 1)
    abrindoSozinho = true
    Invisivel(true)
    if not pcall(C_TradeSkillUI.OpenTradeSkill, linha) then return AbrirProximas(fila) end
    local espera = 0
    local function Conferir()
        if not abrindoSozinho then return end
        if InCombatLockdown() then return Terminar() end
        Invisivel(true)
        local pronta = C_TradeSkillUI.IsTradeSkillReady and C_TradeSkillUI.IsTradeSkillReady()
        if pronta or espera >= 25 then
            pcall(GPS.LerReceitas, GPS)
            C_Timer.After(0.3, function() AbrirProximas(fila) end) -- próxima profissão, ou fecha
        else
            espera = espera + 1
            C_Timer.After(0.2, Conferir)
        end
    end
    C_Timer.After(0.2, Conferir)
end

function GPS:AbrirProfissoesSozinho(tentativa)
    -- DESATIVADO: no Forever abrir a janela de profissão por addon é bloqueado pelo jogo
    -- ("Interface action failed because of an AddOn", testado em 8/dez/2026). Fica só a leitura
    -- quando o jogador abre a profissão.
    do return end
    -- opcional, vem DESLIGADO: liga nas configurações (ou /gps autoprofissao)
    if GPSProfissaoDB.autoProfissoes ~= true or abrindoSozinho or jaLeuNestaSessao then return end
    if not (C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill and GetProfessions and GetProfessionInfo) then return end
    -- em combate ou com outra janela aberta: espera e tenta de novo (até ~2 min), sem atrapalhar
    if InCombatLockdown() or OutraJanelaAberta() then
        if (tentativa or 0) < 12 then C_Timer.After(10, function() GPS:AbrirProfissoesSozinho((tentativa or 0) + 1) end) end
        return
    end
    local fila = {}
    for _, idx in ipairs({ GetProfessions() }) do
        if idx then
            local _, _, _, _, _, _, linha = GetProfessionInfo(idx)
            if linha and LINHAS_DE_CRIACAO[linha] then table.insert(fila, linha) end
        end
    end
    if #fila == 0 then return end
    jaLeuNestaSessao = true
    AbrirProximas(fila)
end

local antigoEntrou = GPS.PLAYER_ENTERING_WORLD
function GPS:PLAYER_ENTERING_WORLD(entrou, recarregou, ...)
    if antigoEntrou then antigoEntrou(self, entrou, recarregou, ...) end
    -- só ao entrar no jogo ou /reload (não a cada tela de carregamento)
    if entrou or recarregou then
        C_Timer.After(3, function() pcall(GPS.AbrirProfissoesSozinho, GPS) end)
    end
end
pcall(GPS.eventos.RegisterEvent, GPS.eventos, "PLAYER_ENTERING_WORLD")

local antigoLoginProf = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLoginProf then antigoLoginProf(self, ...) end
    -- versões de teste desligavam o som durante a abertura: devolve, se ficou guardado
    if GPSProfissaoDB.somParaVoltar ~= nil and SetCVar then pcall(SetCVar, "Sound_EnableSFX", GPSProfissaoDB.somParaVoltar) end
    GPSProfissaoDB.somParaVoltar = nil
end

----------------------------------------------------------------------
-- Itens de receita (Recipe, Plans, Pattern, Formula, Schematic, Manual):
-- vale mais aprender (e fazer) ou vender? Para que profissão serve? Vende bem?
----------------------------------------------------------------------
-- subclasse do item de receita (classe 9) -> profissão do addon
local SUBCLASSE_RECEITA = { [1] = "Couraria", [2] = "Alfaiataria", [3] = "Engenharia", [4] = "Ferraria",
    [5] = "Culinária", [6] = "Alquimia", [7] = "Primeiros Socorros", [8] = "Encantamento", [9] = "Pesca" }
local cacheProdutoDaReceita = {}

-- Produto que o item de receita ensina (pelo nome: "Plans: Mithril Spurs" -> "Mithril Spurs")
local function ProdutoDaReceita(itemReceita)
    local c = cacheProdutoDaReceita[itemReceita]
    if c and (c[1] or GetTime() - c[2] < 60) then return c[1] or nil end -- não achou: tenta de novo em 1 min
    local nome = GetItemInfo(itemReceita)
    if not nome then return nil end
    local alvo = nome:match("^[^:]+:%s*(.+)$")
    local achou = false
    if alvo then
        for produto in pairs(Receitas()) do
            if GetItemInfo(produto) == alvo then achou = produto break end
        end
    end
    cacheProdutoDaReceita[itemReceita] = { achou, GetTime() }
    return achou or nil
end

-- { prof, produto, temProf, sabe, criacao = análise, venda = líquido no leilão, vale = "aprender"/"vender"/"guardar", motivo }
function GPS:AnalisarItemDeReceita(id)
    local _, _, _, _, _, _, _, _, _, _, venda, classe, sub = GetItemInfo(id)
    if classe ~= 9 then return nil end
    local prof = SUBCLASSE_RECEITA[sub]
    local r = { prof = prof, temProf = prof and self:MinhasProfissoes()[prof] or false }
    r.produto = ProdutoDaReceita(id)
    r.sabe = r.produto and Minhas()[r.produto] ~= nil
    local preco = self:PrecoDeVendaSeguro(id)
    r.venda = preco and math.floor(preco * 0.95) or nil
    r.giro = self.GiroDoItem and self:GiroDoItem(id)
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    r.aVenda = p and p.q
    if r.produto and r.temProf and not r.sabe then r.criacao = self:AnaliseRapida(r.produto) end
    local c = r.criacao
    if not r.temProf then
        r.vale, r.motivo = r.venda and "vender" or "guardar",
            "Só serve para " .. (prof or "outra profissão") .. ", que você não tem."
    elseif r.sabe then
        r.vale, r.motivo = r.venda and "vender" or "guardar", "Você já sabe esta receita."
    elseif c and not c.faltaPreco and not c.semVenda and (c.lucro or 0) > 0 then
        -- aprender vale se o lucro de alguns dias de venda passa o que o leilão paga pela receita
        local porDia = c.porHora and c.porHora * 24 * 0.5 or 1
        local lucroSemana = c.lucro * math.max(1, math.min(porDia, 20)) * 7
        if not r.venda or lucroSemana > r.venda then
            r.vale, r.motivo = "aprender", string.format("Fazendo, lucro de %s por criação (~%s em uma semana).",
                self:Ouro(c.lucro), self:Ouro(lucroSemana))
        else
            r.vale, r.motivo = "vender", string.format("Vender a receita (%s) rende mais que fazer (%s por criação, vende pouco).",
                self:Ouro(r.venda), self:Ouro(c.lucro))
        end
    elseif c and (c.lucro or 0) <= 0 and not c.faltaPreco then
        r.vale, r.motivo = r.venda and "vender" or "guardar", "Fazer dá prejuízo hoje: melhor vender a receita."
    else
        r.vale, r.motivo = r.venda and "vender" or "guardar", "Ainda sem preço para saber se fazer compensa (faça um scan)."
    end
    return r
end

-- Linhas para as dicas (tooltip) de um item de receita
function GPS:LinhasItemDeReceita(id)
    local r = self:AnalisarItemDeReceita(id)
    if not r then return nil end
    local l = {}
    table.insert(l, (r.temProf and "|cff4dff66" or "|cffff9933") .. "Receita de " .. (r.prof or "?") .. (r.temProf and " (você tem)" or " (você não tem)") .. "|r")
    local cor = r.vale == "aprender" and "|cff66bbff" or (r.vale == "vender" and "|cff4dff66" or "|cffaaaaaa")
    table.insert(l, cor .. "Melhor: " .. (r.vale == "aprender" and "aprender e fazer" or (r.vale == "vender" and "vender no leilão" or "guardar")) .. "|r  " .. Cinza(r.motivo))
    if r.giro then
        table.insert(l, self:TextoGiro(id))
    end
    if r.aVenda then
        table.insert(l, Cinza(string.format("No leilão agora: %d à venda%s", r.aVenda,
            r.aVenda >= 10 and " (comum: aparece bastante)" or (r.aVenda <= 1 and " (rara)" or ""))))
    end
    return l
end

-- Itens de receita que estão na bolsa, para o "Fazer hoje"
function GPS:ReceitasNaBolsa()
    local res = {}
    if not (C_Container and C_Container.GetContainerNumSlots) then return res end
    local vistos = {}
    for bolsa = 0, 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bolsa) do
            local id = C_Container.GetContainerItemID(bolsa, slot)
            if id and not vistos[id] and select(12, GetItemInfo(id)) == 9 then
                vistos[id] = true
                local r = self:AnalisarItemDeReceita(id)
                if r then
                    r.id, r.qtd = id, self:Quantidade(id)
                    table.insert(res, r)
                end
            end
        end
    end
    return res
end
