-- Guia de Itens da Sodoma: Onde farmar
-- Quais monstros comuns do mundo aberto rendem mais ouro hoje com os materiais que derrubam
-- (pano, carne, elementais, pós, peles de missão...). Junta três fontes:
--  1) dados do jogo (CMaNGOS): quem derruba o quê e com que chance;
--  2) o que você e a guilda REALMENTE saqueiam (o addon conta abates e drops) — tem prioridade;
--  3) os preços do leilão de agora (scan seu, da guilda e da rede).
-- Valor = soma de (quantos caem a cada 100 abates × quanto você recebe por unidade).

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local CORTE_LEILAO = 0.95
-- abates por hora conforme a diferença de nível (monstro bem abaixo do seu nível morre rápido)
local function AbatesPorHora(nivelMonstro)
    local dif = (UnitLevel and UnitLevel("player") or 60) - (nivelMonstro or 60)
    if dif >= 10 then return 150 elseif dif >= 5 then return 120 end
    return 90
end
-- Peso dos dados do jogo contra o que você saqueia de verdade: com 10 abates vistos, metade/metade;
-- com 50, quase só o real. (Antes trocava de uma vez aos 15 abates e até lá confiava 100% nos dados.)
local PESO_DADOS = 10
local MIN_RARO = 30   -- drop que leva mais de 30 min (em média) para cair é "raro"
local PESO_RARO = 0.5 -- e conta pela metade (sorte não paga a conta)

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

-- visto[npc] = { nome, abates, itens = {[id] = qtd}, mapa, x, y, t }
local function Visto()
    GPSProfissaoDB.farmVisto = GPSProfissaoDB.farmVisto or {}
    return GPSProfissaoDB.farmVisto
end

----------------------------------------------------------------------
-- Aprende com o saque (você)
----------------------------------------------------------------------

local contados = {}          -- corpos já contados (para não contar duas vezes ao reabrir)
local filaRede = {}          -- [npc] = { abates = n, itens = {[id] = q} } a enviar
local function NpcDoGuid(guid)
    if not guid or not tostring(guid):find("^Creature") then return nil end
    local _, _, _, _, _, id = strsplit("-", guid)
    return tonumber(id)
end

local function Somar(npc, abates, itens, nome, mapa, x, y)
    local v = Visto()[npc] or { abates = 0, itens = {} }
    v.abates = v.abates + abates
    for id, q in pairs(itens) do v.itens[id] = (v.itens[id] or 0) + q end
    if nome and nome ~= "" then v.nome = nome end
    if mapa then v.mapa, v.x, v.y = mapa, x, y end
    v.t = GPS:Agora()
    Visto()[npc] = v
end

local antigoLoot = GPS.LOOT_READY
function GPS:LOOT_READY(...)
    if antigoLoot then antigoLoot(self, ...) end
    if not GetNumLootItems or not GetLootSourceInfo then return end
    local porNpc = {}
    for slot = 1, GetNumLootItems() do
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        local id = link and tonumber(link:match("item:(%d+)"))
        local fontes = { GetLootSourceInfo(slot) }
        for i = 1, #fontes, 2 do
            local guid, q = fontes[i], fontes[i + 1] or 1
            local npc = NpcDoGuid(guid)
            if npc then
                porNpc[guid] = porNpc[guid] or { npc = npc, itens = {} }
                if id then porNpc[guid].itens[id] = (porNpc[guid].itens[id] or 0) + q end
            end
        end
    end
    local mapa, x, y = self:PosicaoJogador()
    for guid, d in pairs(porNpc) do
        if not contados[guid] then
            contados[guid] = true
            local nome = UnitGUID("target") == guid and UnitName("target") or nil
            Somar(d.npc, 1, d.itens, nome, mapa, x, y)
            local f = filaRede[d.npc] or { abates = 0, itens = {}, nome = nome, mapa = mapa }
            f.abates = f.abates + 1
            for id, q in pairs(d.itens) do f.itens[id] = (f.itens[id] or 0) + q end
            filaRede[d.npc] = f
        end
    end
end

----------------------------------------------------------------------
-- Rede: o que a guilda saqueia soma com o seu
----------------------------------------------------------------------

local function MandarFarm()
    if GPSProfissaoDB.semPrecosRede or not GPS.EnviarParaRede then wipe(filaRede); return end
    for npc, f in pairs(filaRede) do
        local partes = { B36(npc), B36(f.mapa or 0), B36(f.abates) }
        for id, q in pairs(f.itens) do table.insert(partes, B36(id) .. "-" .. B36(q)) end
        if f.nome and not (GPS.FARM and GPS.FARM[npc]) then
            table.insert(partes, "n" .. f.nome:gsub("[^%w ]", ""):gsub(" ", "_"))
        end
        local msg = "F:" .. table.concat(partes, ".")
        if #msg <= 240 then GPS:EnviarParaRede(msg, true) end
    end
    wipe(filaRede)
end
if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(120, function() pcall(MandarFarm) end) end

function GPS:ReceberFarm(msg)
    local corpo = msg:match("^F:(.+)$")
    if not corpo then return end
    local campos = {}
    for c in corpo:gmatch("[^%.]+") do table.insert(campos, c) end
    local npc, mapa, abates = tonumber(campos[1] or "", 36), tonumber(campos[2] or "", 36), tonumber(campos[3] or "", 36)
    if not npc or not abates or abates <= 0 or abates > 500 then return end
    local itens, nome = {}, nil
    for i = 4, #campos do
        local id, q = campos[i]:match("^(%w+)%-(%w+)$")
        id, q = tonumber(id or "", 36), tonumber(q or "", 36)
        if id and q then itens[id] = q end
        local n = campos[i]:match("^n(.+)$")
        if n then nome = n:gsub("_", " ") end
    end
    Somar(npc, abates, itens, nome, (mapa and mapa > 0) and mapa or nil)
end

local antigoMensagem = GPS.MensagemPrecos
function GPS:MensagemPrecos(msg, canal, remetente)
    if msg and msg:sub(1, 2) == "F:" then
        if not remetente or GPS:SouEu(remetente) then return end
        if canal == "CHANNEL" or not self:Confiavel(remetente, canal) then return end -- só guilda e amigos
        if self.PodeOuvir and not self:PodeOuvir(remetente, canal) then return end
        return self:ReceberFarm(msg)
    end
    return antigoMensagem(self, msg, canal, remetente)
end

----------------------------------------------------------------------
-- Conta
----------------------------------------------------------------------

-- Os dados do jogo (CMaNGOS) têm chances absurdas em alguns monstros: os redemoinhos de Desolace
-- diziam 80% de Elemental Air, quando o real é uns 7%. Para cada item, a chance de um monstro não
-- pode passar de 3x a mediana do mesmo item nos outros monstros (com pelo menos 3 monstros).
local medianaItem
local function MedianaDoItem(id)
    if not medianaItem then
        medianaItem = {}
        local listas = {}
        for _, d in pairs(GPS.FARM or {}) do
            for i = 8, #d do
                local it = d[i]
                listas[it[1]] = listas[it[1]] or {}
                table.insert(listas[it[1]], it[2] * it[3])
            end
        end
        for item, l in pairs(listas) do
            if #l >= 3 then
                table.sort(l)
                medianaItem[item] = l[math.ceil(#l / 2)]
            end
        end
    end
    return medianaItem[id]
end
-- Hotfix de 17/dez/2026: monstros que derrubam comida e poções passaram a derrubar poção de MANA
-- duas vezes mais (os dados do jogo são de antes disso)
local MANA_X2 = { [2455] = true, [3385] = true, [3827] = true, [6149] = true, [13443] = true, [13444] = true }

local function ChanceDosDados(id, por100)
    if MANA_X2[id] then por100 = por100 * 2 end
    local med = MedianaDoItem(id)
    if med and MANA_X2[id] then med = med * 2 end
    if med and por100 > 25 and por100 > med * 3 then return med, true end
    -- item que só 1 ou 2 monstros derrubam nos dados, com chance alta: sem como comparar, não confia
    -- (ex.: Essence of Undeath a 85% no Scourge Warder; jogadores contam uns 3%)
    if not med and por100 > 25 then return 10, true end
    return por100, false
end

-- Equipamento (arma/armadura) e receita/padrão: drop raro e único, preço do leilão por ID não é
-- confiável e demora a vender. Conta o vendedor; o leilão aparece à parte como "sorte".
local function EhEquipamento(id)
    local classe = select(6, (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(id))
    return classe == 2 or classe == 4 or classe == 9
end

-- Quanto você recebe por unidade (leilão sem a taxa, ou vendedor, o que pagar mais).
-- Equipamento conta só o vendedor (dinheiro certo); o leilão aparece à parte como "sorte".
local function ValorUnit(id)
    local venda = select(11, GetItemInfo(id)) or 0
    local p, _, tipo = GPS:Preco(id)
    local leilao = p and math.floor(p * CORTE_LEILAO) or 0
    if EhEquipamento(id) then
        return venda, "vendedor", false, leilao > venda and leilao or nil
    end
    if leilao > venda then return leilao, "leilão", tipo ~= "scan" end
    if venda > 0 then return venda, "vendedor", false end
    return 0
end

function GPS:AnalisarFarm(npc)
    local db, v = self.FARM and self.FARM[npc], Visto()[npc]
    if not db and not v then return nil end
    local a = { npc = npc, drops = {}, valor = 0 }
    if db then a.nome, a.lo, a.hi, a.mapaMundo, a.wx, a.wy, a.spawns = db[1], db[2], db[3], db[4], db[5], db[6], db[7] end
    if v and v.nome then a.nome = a.nome or v.nome end
    a.nome = a.nome or ("NPC " .. npc)
    a.visto = v and v.abates or 0
    -- unidades a cada 100 abates: mistura os dados do jogo (corrigidos) com o que caiu de verdade
    local dados, corrigido = {}, {}
    if db then
        for i = 8, #db do
            local d = db[i]
            local c, fix = ChanceDosDados(d[1], d[2] * d[3])  -- chance% × quantidade média
            dados[d[1]] = c
            if fix then corrigido[d[1]] = true end
        end
    end
    -- Monstro sem dados do jogo (ex.: os novos do Forever): o que caiu em poucos abates vale menos
    -- (1 padrão em 1 abate não é "100% de chance"). Sem dados, a referência é "não cai".
    local fonte, ab = {}, a.visto
    local peso = PESO_DADOS
    for id, c in pairs(dados) do fonte[id] = c end
    if ab > 0 then
        for id in pairs(v.itens) do fonte[id] = fonte[id] or 0 end
        for id, c in pairs(fonte) do
            local real = (v.itens[id] or 0) / ab * 100
            fonte[id] = (real * ab + (dados[id] or 0) * peso) / (ab + peso)
        end
    end
    for id, por100 in pairs(fonte) do
        local unit, onde, est, sorte = ValorUnit(id)
        if (unit > 0 or sorte) and por100 > 0 then
            local valor = por100 * unit
            table.insert(a.drops, { id = id, por100 = por100, unit = unit, onde = onde, valor = valor,
                estimado = est, corrigido = corrigido[id], sorte = sorte })
            a.valor = a.valor + valor
            if sorte then a.sorte = (a.sorte or 0) + por100 * (sorte - unit) end
            if est then a.estimado = true end
        end
    end
    table.sort(a.drops, function(x, y) return x.valor > y.valor end)
    a.fonte = (ab >= PESO_DADOS or not db) and "visto" or "jogo"
    -- Drop raro: a média engana. Um item que cai 1 vez a cada 200 abates pode levar 2 horas
    -- (ou o dobro, com azar) para aparecer. O que demora mais de 30 min em média conta pela METADE
    -- no total e no "por hora", e a dica mostra quanto tempo leva.
    local aph = AbatesPorHora(a.hi)
    a.abatesHora, a.valorCheio, a.valor, a.raros = aph, a.valor, 0, 0
    for _, d in ipairs(a.drops) do
        d.minutos = (100 / d.por100) / aph * 60
        d.raro = d.minutos > MIN_RARO
        local conta = d.raro and d.valor * PESO_RARO or d.valor
        a.valor = a.valor + conta
        if d.raro then a.raros = a.raros + d.valor end
    end
    a.porHora = a.valor * aph / 100
    -- onde fica
    if v and v.mapa and v.x then
        a.ponto = { mapa = v.mapa, x = v.x, y = v.y }
        a.zona = self:NomeZona(v.mapa)
    elseif db then
        a.zona = self:ZonaDoMundo(db[4], db[5], db[6])
    end
    return a
end

local cacheFarm = {}
function GPS:OndeFarmar(soMeuNivel)
    local chave = soMeuNivel and "n" or "t"
    local c = cacheFarm[chave]
    if c and GetTime() - c.t < 5 then return c.lista end
    local lista = self:CalcularOndeFarmar(soMeuNivel)
    cacheFarm[chave] = { t = GetTime(), lista = lista }
    return lista
end

function GPS:CalcularOndeFarmar(soMeuNivel)
    local nivel = UnitLevel("player") or 60
    local npcs = {}
    for npc in pairs(self.FARM or {}) do npcs[npc] = true end
    for npc in pairs(Visto()) do npcs[npc] = true end
    local lista = {}
    for npc in pairs(npcs) do
        local db = self.FARM and self.FARM[npc]
        local ok = true
        if soMeuNivel and db then ok = db[3] >= nivel - 10 and db[2] <= nivel + 2 end
        if ok then
            local a = self:AnalisarFarm(npc)
            if a and a.valor > 0 then table.insert(lista, a) end
        end
    end
    table.sort(lista, function(x, y) return x.valor > y.valor end)
    while #lista > 60 do table.remove(lista) end
    return lista
end

----------------------------------------------------------------------
-- Janela "Onde farmar"
----------------------------------------------------------------------

local LARGURA_F, LINHAS_F, ALT_F = 836, 19, 28 -- largura do Guia; 19 linhas usam a altura toda
local COLS = { { "Monstro", 220 }, { "Zona", 146 }, { "A cada 100", 106 }, { "Por hora*", 106 }, { "Melhores drops", 174 } }
local function Cinza(t) return "|cff999999" .. t .. "|r" end

local function CriarJanela()
    local UI = GPS.UI
    local COR, M = UI.Cores(), 12
    local j = UI.CriarJanela("GPSProfissaoFarm", LARGURA_F, "Onde farmar")
    j:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    j.fechar:SetScript("OnClick", function() j:Hide() end)

    j.sub = UI.Texto(j, "GameFontHighlightSmall", LARGURA_F - 2 * M - 170)
    j.sub:SetPoint("TOPLEFT", M, -42)
    if j.sub.SetWordWrap then j.sub:SetWordWrap(false) end
    j.nivel = CreateFrame("CheckButton", nil, j, "UICheckButtonTemplate")
    j.nivel:SetSize(22, 22)
    j.nivel:SetPoint("TOPRIGHT", -M - 130, -38)
    j.nivel.texto = UI.Texto(j, "GameFontHighlightSmall")
    j.nivel.texto:SetPoint("LEFT", j.nivel, "RIGHT", 2, 0)
    j.nivel.texto:SetText("Só no meu nível")
    j.nivel:SetScript("OnClick", function(b) GPS.farmSoNivel = b:GetChecked() and true or false; GPS.farmPagina = 0; GPS:AtualizarFarm() end)

    j.cab = UI.EstiloCabecalho(UI.Caixa(j, COR.cartao, COR.bordaCartao))
    j.cab:SetPoint("TOPLEFT", M, -64)
    j.cab:SetSize(LARGURA_F - 2 * M, 20)
    local x = 8
    for _, c in ipairs(COLS) do
        local t = UI.Texto(j.cab, "GameFontNormalSmall")
        t:SetPoint("LEFT", x, 0)
        t:SetText(c[1])
        x = x + c[2]
    end

    j.linhas = {}
    for i = 1, LINHAS_F do
        local l = CreateFrame("Button", nil, j)
        l:SetSize(LARGURA_F - 2 * M, ALT_F)
        l:SetPoint("TOPLEFT", M, -86 - (i - 1) * ALT_F)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetAllPoints()
        l.fundo:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.04 or 0)
        l:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        l.cols = {}
        local cx = 8
        for c, col in ipairs(COLS) do
            local t = UI.Texto(l, c == 1 and "GameFontHighlight" or "GameFontHighlightSmall")
            t:SetPoint("LEFT", cx, 0)
            t:SetWidth(col[2] - 6)
            t:SetJustifyH("LEFT")
            if t.SetWordWrap then t:SetWordWrap(false) end
            l.cols[c] = t
            cx = cx + col[2]
        end
        l.icones = {}
        for k = 1, 3 do
            local ic = l:CreateTexture(nil, "ARTWORK")
            ic:SetSize(18, 18)
            ic:SetPoint("LEFT", l.cols[5], "LEFT", (k - 1) * 58, 0) -- o 3º drop acaba antes do botão "Ir"
            ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            local tx = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            tx:SetPoint("LEFT", ic, "RIGHT", 2, 0)
            l.icones[k] = { ic, tx }
        end
        l.ir = UI.Botao(l, "Ir", 44, 20)
        l.ir:SetPoint("RIGHT", -4, 0)
        l:SetScript("OnEnter", function(s) if s.a then GPS:TooltipFarm(s, s.a) end end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        j.linhas[i] = l
    end
    j:EnableMouseWheel(true)
    j:SetScript("OnMouseWheel", function(_, d)
        GPS.farmPagina = math.max(0, (GPS.farmPagina or 0) - d)
        GPS:AtualizarFarm()
    end)
    j.rodape = UI.Texto(j, "GameFontDisableSmall", LARGURA_F - 2 * M - 80)
    j.rodape:SetPoint("TOPLEFT", j.linhas[LINHAS_F], "BOTTOMLEFT", 0, -6)
    j.rodape:SetText("*Por hora = 90 a 150 monstros por hora (mais rápido se o monstro for bem abaixo do seu nível). "
        .. "Valor = o que você recebe: leilão sem a taxa de 5% (equipamento conta pelo vendedor). "
        .. "Os drops que você e a guilda saqueiam de verdade vão substituindo os dados do jogo. "
        .. "|cffffd100~|r = preço sem scan recente (faça um scan). Clique em \"Ir\" para marcar no mapa.")
    j.pagina = UI.Texto(j, "GameFontDisableSmall")
    j.pagina:SetPoint("TOPRIGHT", j.linhas[LINHAS_F], "BOTTOMRIGHT", 0, -6)
    j:SetHeight(86 + LINHAS_F * ALT_F + 6 + math.ceil(j.rodape:GetStringHeight()) + 14)
    j:Hide()
    return j
end

function GPS:TooltipFarm(dono, a)
    GameTooltip:SetOwner(dono, "ANCHOR_RIGHT")
    GameTooltip:AddLine(a.nome, 1, 0.82, 0)
    if a.lo then GameTooltip:AddLine(string.format("Nível %s  •  %s", a.lo == a.hi and a.lo or (a.lo .. "-" .. a.hi), a.zona or "?"), 1, 1, 1) end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("A cada 100 abates:", 1, 0.82, 0)
    for _, d in ipairs(a.drops) do
        local nome = GetItemInfo(d.id) or ("Item " .. d.id)
        -- "1 a cada N abates" é mais fácil de entender do que "Nx a cada 100"
        local freq
        if d.por100 >= 100 then
            freq = string.format("%.1f por abate", d.por100 / 100)
        else
            local m = d.minutos or 0
            freq = string.format("1 a cada %d abates, ~%s", math.max(1, math.floor(100 / d.por100 + 0.5)),
                m < 60 and (math.max(1, math.floor(m + 0.5)) .. " min") or string.format("%.1f h", m / 60))
        end
        GameTooltip:AddDoubleLine(string.format("  %s%s  |cff999999%s, %s %s cada%s|r", d.raro and "|cffff9933[raro]|r " or "",
            nome, freq, d.onde, GPS:Ouro(d.unit), d.corrigido and ", chance corrigida" or ""),
            (d.estimado and "~" or "") .. GPS:Ouro(math.floor(d.valor)), 1, 1, 1, 1, 1, 1)
    end
    GameTooltip:AddDoubleLine("Total a cada 100", GPS:Ouro(math.floor(a.valor)), 1, 0.82, 0, 1, 1, 1)
    if (a.raros or 0) > 0 then
        GameTooltip:AddLine(string.format("|cffff9933[raro]|r = leva mais de 30 min para cair: conta pela metade no total (sorte não paga a conta). Sem desconto seria %s.",
            GPS:Ouro(math.floor(a.valorCheio or a.valor))), 0.85, 0.85, 0.85, true)
    end
    GameTooltip:AddDoubleLine(string.format("Por hora (~%d abates)", a.abatesHora or 90), GPS:Ouro(math.floor(a.porHora)), 1, 0.82, 0, 1, 1, 1)
    if a.sorte and a.sorte > 0 then
        GameTooltip:AddLine(string.format("Equipamentos contam pelo vendedor. Se vender no leilão: +%s a cada 100 (sorte, não garantido).",
            GPS:Ouro(math.floor(a.sorte))), 0.6, 0.8, 1, true)
    end
    GameTooltip:AddLine(" ")
    if a.visto > 0 then
        GameTooltip:AddLine(string.format("|cff4dff66Inclui o que caiu de verdade em %d abates (você e a guilda)%s.|r", a.visto,
            a.visto < PESO_DADOS and ": ainda poucos, o número vai ficando mais certo" or ""), 1, 1, 1, true)
    else
        GameTooltip:AddLine(Cinza("Chances dos dados do jogo. Conforme você mata, o addon passa a usar o que cair de verdade."), 1, 1, 1, true)
    end
    GameTooltip:Show()
end

function GPS:AtualizarFarm()
    local j = self.janelaFarm
    if not j or not j:IsShown() then return end
    if self.farmSoNivel == nil then self.farmSoNivel = true end
    j.nivel:SetChecked(self.farmSoNivel)
    local lista = self:OndeFarmar(self.farmSoNivel)
    if #lista == 0 then
        j.sub:SetText("Ainda sem preços para os materiais. Faça um scan na Casa de Leilões (ou espere os preços da guilda).")
    else
        j.sub:SetText(string.format("Melhor agora: |cffffd100%s|r (%s) — |cff4dff66%s a cada 100 abates|r",
            lista[1].nome, lista[1].zona or "?", self:Ouro(math.floor(lista[1].valor))))
    end
    local pag = self.farmPagina or 0
    local maxPag = math.max(0, #lista - LINHAS_F)
    if pag > maxPag then pag = maxPag; self.farmPagina = pag end
    for i, l in ipairs(j.linhas) do
        local a = lista[i + pag]
        l.a = a
        if a then
            local nivel = a.lo and (a.lo == a.hi and (" |cff999999" .. a.lo .. "|r") or (" |cff999999" .. a.lo .. "-" .. a.hi .. "|r")) or ""
            l.cols[1]:SetText(a.nome .. nivel .. (a.fonte == "visto" and " |cff4dff66*|r" or ""))
            l.cols[2]:SetText(a.zona or Cinza("?"))
            local est = a.estimado and "|cffffd100~|r" or ""
            l.cols[3]:SetText(est .. "|cff4dff66" .. self:Ouro(math.floor(a.valor)) .. "|r")
            l.cols[4]:SetText(est .. self:Ouro(math.floor(a.porHora)))
            l.cols[5]:SetText("")
            for k = 1, 3 do
                local d = a.drops[k]
                local ic, tx = l.icones[k][1], l.icones[k][2]
                if d then
                    local icone = select(10, GetItemInfo(d.id)) or (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(d.id))
                    ic:SetTexture(icone or GPS:IconeItem(d.id)); ic:Show()
                    tx:SetText(d.por100 >= 100 and string.format("%.0f", d.por100 / 100) .. "x" or string.format("%d%%", math.floor(d.por100 + 0.5)))
                    tx:Show()
                else
                    ic:Hide(); tx:Hide()
                end
            end
            local ponto = a.ponto or (a.mapaMundo and self:PontoDoMundo(a.mapaMundo, a.wx, a.wy))
            if ponto then
                l.ir:Enable()
                l.ir:SetScript("OnClick", function()
                    ponto.nome = a.nome
                    GPS:MarcarNoMapa(ponto)
                end)
            else
                l.ir:Disable()
            end
            l:Show()
        else
            l:Hide()
        end
    end
    j.pagina:SetText(#lista > LINHAS_F and string.format("%d-%d de %d", pag + 1, math.min(pag + LINHAS_F, #lista), #lista) or "")
end

function GPS:AbrirFarm()
    if not self.UI then return end
    self.janelaFarm = self.janelaFarm or CriarJanela()
    self.farmPagina = 0
    self.janelaFarm:Show()
    self:AtualizarFarm()
end
