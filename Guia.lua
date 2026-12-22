-- GPS de Profissão - Guia de itens
-- Uma barra de pesquisa: você digita o nome de um item de profissão e o guia diz
-- se vale guardar ou vender, até quantos guardar, quantos vender, onde vender
-- (leilão ou vendedor), onde conseguir e em que parte das suas rotas ele é usado.

local ADDON, GPS = ...

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local function IconeDoItem(id)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
    if GetItemIcon then return GetItemIcon(id) end
end
local function PedirDados(id)
    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
end

local CORTE_LEILAO = 0.95

local function Cinza(t) return "|cff9a9a9a" .. t .. "|r" end
local function Verde(t) return "|cff4df266" .. t .. "|r" end
local function Ouro(t) return "|cffffd100" .. t .. "|r" end

----------------------------------------------------------------------
-- Catálogo: todos os itens que as rotas conhecem
----------------------------------------------------------------------

function GPS:CatalogoItens()
    if self.catalogo then return self.catalogo end
    local cat = {}
    local function add(id, nome, fonte)
        if not id then return end
        local e = cat[id] or { id = id, fontes = {} }
        e.nome = e.nome or nome
        if fonte then table.insert(e.fontes, fonte) end
        cat[id] = e
    end
    for _, chave in ipairs(self.ordem) do
        local def = self.profissoes[chave]
        for _, etapa in ipairs(def.etapas) do
            if etapa.tipo == "coletar" then
                for _, it in ipairs(etapa.itens or {}) do
                    add(it.id, it.nome, { tipo = "coleta", def = def, etapa = etapa })
                end
            elseif etapa.tipo == "craftar" then
                if etapa.receita and etapa.receita.id then
                    add(etapa.receita.id, etapa.receita.nome, { tipo = "craft", def = def, etapa = etapa })
                end
                for _, r in ipairs(etapa.reagentes or {}) do add(r.id, r.nome) end
            else
                for _, it in ipairs(etapa.itens or {}) do add(it.id, it.nome, { tipo = "loja" }) end
            end
        end
    end
    -- Materiais de todas as profissões, mesmo as que você não escolheu
    for id, m in pairs(self.MATERIAIS or {}) do add(id, m.nome) end
    -- Produtos e materiais das receitas conhecidas (suas e da rede): poções, comidas, armas...
    for produto, rec in pairs(GPSProfissaoDB.receitas or {}) do
        add(produto, nil, { tipo = "receita", prof = rec.prof })
        for _, g in ipairs(rec.r or {}) do add(g[1]) end
    end
    for minerio, barra in pairs(self.FUNDIR or {}) do
        add(barra, nil, { tipo = "fundir", minerio = minerio })
    end
    for _, e in pairs(cat) do PedirDados(e.id) end
    self.catalogo = cat
    self.catalogoCompleto = nil
    return cat
end

-- Catálogo do Guia de Itens: SÓ REAGENTES, de todas as profissões.
--   * o catálogo de cima (materiais, rotas, receitas), menos armas, armaduras e planos (itens BoE);
--   * todo material de profissão, reagente e gema que dá para negociar (lista embutida);
--   * todo material que apareceu no leilão.
-- O tipo do item vem do próprio cliente (não precisa carregar o item), então a montagem é rápida e feita uma vez.
-- (O histórico de preços, a rede e as vendas por hora continuam só com o catálogo de cima.)
local function ClasseDoItem(id)
    if C_Item and C_Item.GetItemInfoInstant then return select(6, C_Item.GetItemInfoInstant(id)) end
    if GetItemInfoInstant then return select(6, GetItemInfoInstant(id)) end
end
local REAGENTE = { [7] = true, [5] = true, [3] = true }   -- material de profissão, reagente, gema
local EQUIPAMENTO = { [2] = true, [4] = true, [9] = true, [1] = true } -- arma, armadura, receita, bolsa

function GPS:CatalogoCompleto()
    local base = self:CatalogoItens()
    if self.catalogoCompleto then return self.catalogoCompleto end
    local cat = {}
    for id, e in pairs(base) do
        local c = ClasseDoItem(id)
        if not (c and EQUIPAMENTO[c]) then cat[id] = e end
    end
    for id, _, nome in (GPS.ITENS_NOMES or ""):gmatch("(%d+);(%d);([^\n]+)") do
        id = tonumber(id)
        if not cat[id] and REAGENTE[ClasseDoItem(id) or 0] then cat[id] = { id = id, nome = nome, fontes = {} } end
    end
    for id in pairs(GPSProfissaoDB.precos or {}) do
        if not cat[id] and REAGENTE[ClasseDoItem(id) or 0] then cat[id] = { id = id, fontes = {} } end
    end
    -- lista em ordem fixa (percorrer array é mais rápido que pairs a cada busca)
    local lista = {}
    for _, e in pairs(cat) do lista[#lista + 1] = e end
    self.catalogoCompleto, self.listaGuia = cat, lista
    return cat
end

function GPS:EhReagente(id)
    if self:CatalogoCompleto()[id] then return true end
    return REAGENTE[ClasseDoItem(id) or 0] or false
end

local ACENTOS = {
    ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["é"] = "e", ["ê"] = "e", ["è"] = "e",
    ["í"] = "i", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ú"] = "u", ["ü"] = "u", ["ç"] = "c",
    ["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a", ["É"] = "e", ["Ê"] = "e", ["Í"] = "i",
    ["Ó"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ú"] = "u", ["Ç"] = "c",
}
local function Normalizar(t)
    return ((t or ""):gsub("\195[\128-\191]", ACENTOS):lower())
end

function GPS:NomeDoCatalogo(e)
    return GetItemInfo(e.id) or e.nome or GPS:NomeDoItem(e.id)
end

-- Categorias, como na Casa de Leilões
local CATEGORIAS = { "Todos", "Tecido", "Couro e pele", "Metal e Pedra", "Erva", "Elemental", "Encantamento", "Gema",
    "Alquimia", "Culinária", "Outros" }

-- Categoria pelo tipo do item no jogo (funciona mesmo sem o item estar carregado)
local POR_SUBCLASSE_MATERIAL = { [5] = "Tecido", [6] = "Couro e pele", [7] = "Metal e Pedra", [8] = "Culinária",
    [9] = "Erva", [10] = "Elemental", [12] = "Encantamento", [4] = "Gema" }
local catCache = {}
function GPS:CategoriaItem(id)
    if catCache[id] then return catCache[id] end
    local m = self.MATERIAIS and self.MATERIAIS[id]
    local c = m and m.cat
    if not c then
        -- produtos de receitas (poções, comidas...) vão para a categoria da profissão
        local rc = self.CategoriaDaReceita and self:CategoriaDaReceita(id)
        if rc and rc ~= "Criações" then c = rc end
    end
    if not c then
        local classe, sub
        if C_Item and C_Item.GetItemInfoInstant then
            classe, sub = select(6, C_Item.GetItemInfoInstant(id))
        elseif GetItemInfoInstant then
            classe, sub = select(6, GetItemInfoInstant(id))
        end
        local nome = GetItemInfo(id) or (self.catalogoCompleto and self.catalogoCompleto[id] and self.catalogoCompleto[id].nome) or ""
        if classe == 3 then c = "Gema"
        elseif classe == 7 then c = POR_SUBCLASSE_MATERIAL[sub]
        elseif classe == 0 then
            if sub == 1 or sub == 2 or sub == 3 or nome:find("Potion") or nome:find("Elixir") or nome:find("Flask")
                or nome:find("Philter") or nome:find("Draught") then
                c = "Alquimia"
            elseif sub == 5 then c = "Culinária"
            end
        end
        if not classe then return "Outros" end -- ainda não carregou: não guarda
    end
    c = c or "Outros"
    catCache[id] = c
    return c
end

local SEM_PRECO = { tipo = "desconhecido", titulo = "SEM PREÇO", cor = { 0.45, 0.75, 1 } }
local ORDEM_CONSELHO = { guardar = 1, leilao = 2, vendedor = 3, desconhecido = 4 }

-- Pesquisa. filtro = { texto, categoria, soTenho, soRotas }
-- Otimizada: nome em minúsculas e categoria ficam guardados em cada item; o que você tem vem de
-- uma tabela só (bolsa + banco); o conselho completo só é calculado para quem tem preço ou está com você.
function GPS:BuscarItens(filtro)
    filtro = filtro or {}
    self:CatalogoCompleto()
    local base = self.listaGuia
    local busca = Normalizar(filtro.texto):gsub("^%s+", ""):gsub("%s+$", "")
    local categoria = filtro.categoria ~= "Todos" and filtro.categoria or nil
    local meus = self.ItensDoPersonagem and self:ItensDoPersonagem() or {}
    local lista, vistos = {}, {}

    local function considerar(id, e)
        if vistos[id] then return end
        local nomeJogo, _, qualidade, _, _, _, _, _, _, icone, venda = GetItemInfo(id)
        local nome = nomeJogo or (e and e.nome)
        if not nome then return end
        if e and nomeJogo and e.nomeJogo ~= nomeJogo then e.nomeJogo, e.baixo = nomeJogo, nil end
        if categoria and self:CategoriaItem(id) ~= categoria then return end
        local q = meus[id]
        local tem = q and (q.bolsa + q.banco) or 0
        if filtro.soTenho and tem == 0 then return end
        if busca ~= "" then
            local baixo
            if e then
                e.baixo = e.baixo or (Normalizar(nome) .. "|" .. Normalizar(e.nome))
                baixo = e.baixo
            else
                baixo = Normalizar(nome)
            end
            if not baixo:find(busca, 1, true) then return end
        end
        if filtro.soRotas and #self:UsoNasRotas(id) == 0 then return end
        vistos[id] = true
        local preco, _, tipo = self:Preco(id)
        local c
        if nomeJogo and (preco or tem > 0) then c = self:Conselho(id) elseif not preco then c = SEM_PRECO end
        lista[#lista + 1] = {
            id = id, nome = nome, qualidade = qualidade, icone = icone,
            tem = tem, preco = preco, tipo = tipo, venda = venda or 0, conselho = c,
        }
    end

    local cat = self.catalogoCompleto
    for i = 1, #base do considerar(base[i].id, base[i]) end
    -- reagentes que estão com você e ainda não estavam no catálogo (itens novos do Forever)
    for id in pairs(meus) do
        if not vistos[id] and not cat[id] and REAGENTE[ClasseDoItem(id) or 0] then considerar(id, nil) end
    end
    return lista
end

function GPS:OrdenarResultados(lista, coluna, decrescente)
    local function valor(r)
        if coluna == "tem" then return r.tem end
        if coluna == "preco" then return r.preco end
        if coluna == "lucro" then return r.preco and math.floor(r.preco * 0.95) end
        if coluna == "venda" then return r.venda > 0 and r.venda or nil end
        if coluna == "conselho" then return r.conselho and ORDEM_CONSELHO[r.conselho.tipo] or 9 end
        return nil
    end
    table.sort(lista, function(a, b)
        if coluna == "nome" or not coluna then
            if decrescente then return a.nome > b.nome end
            return a.nome < b.nome
        end
        local va, vb = valor(a), valor(b)
        if va == vb then return a.nome < b.nome end
        if va == nil then return false end -- sem valor vai para o fim
        if vb == nil then return true end
        if decrescente then return va > vb end
        return va < vb
    end)
end

----------------------------------------------------------------------
-- Informações de um item
----------------------------------------------------------------------

function GPS:InfoItem(id)
    local info = {}
    local nome, _, qualidade, _, _, _, _, _, _, icone, venda, classe = GetItemInfo(id)
    info.nome = nome or (self:CatalogoCompleto()[id] or {}).nome or GPS:NomeDoItem(id)
    info.qualidade, info.icone, info.venda = qualidade, icone or IconeDoItem(id), venda or 0
    info.tem = GPS:Quantidade(id)
    info.conselho = nome and self:Conselho(id)

    -- Quanto as rotas usam
    info.usos = self:UsoNasRotas(id)
    info.precisa = 0
    if info.quem then add("Quem usa:", info.quem) end
    for _, u in ipairs(info.usos) do info.precisa = info.precisa + u.precisa end
    info.guardar = info.precisa
    info.vender = math.max(0, info.tem - info.precisa)

    -- Preços
    info.preco, info.precoEm, info.tipoPreco = self:Preco(id)
    info.media, info.diasMedia, info.tendencia = self:MediaHistorico(id)
    if info.preco and info.preco * CORTE_LEILAO > info.venda then
        info.ondeVender = "leilao"
        info.rende = math.floor(info.vender * info.preco * CORTE_LEILAO)
    else
        info.ondeVender = (info.preco or info.venda > 0) and "vendedor" or nil
        info.rende = info.vender * info.venda
    end

    -- Onde conseguir
    info.fontes = {}
    local e = self:CatalogoItens()[id]
    local faccao = UnitFactionGroup("player")
    for _, f in ipairs(e and e.fontes or {}) do
        if f.tipo == "coleta" then
            local zonas = {}
            for _, grupo in ipairs({ "todos", faccao }) do
                for _, z in ipairs((f.etapa.onde and f.etapa.onde[grupo]) or {}) do
                    table.insert(zonas, self:NomeZona(z.mapa))
                end
            end
            table.insert(info.fontes, string.format("%s, missão \"%s\" (skill %d-%d)%s",
                f.def.nome, f.etapa.titulo, f.etapa.de, f.etapa.ate,
                #zonas > 0 and (": " .. table.concat(zonas, ", ")) or ""))
        elseif f.tipo == "craft" then
            table.insert(info.fontes, string.format("Craft de %s (skill %d-%d)", f.def.nome, f.etapa.de, f.etapa.ate))
        elseif f.tipo == "fundir" then
            local minerio = GetItemInfo(f.minerio) or ("item " .. f.minerio)
            table.insert(info.fontes, "Fundição (Mineração) de " .. minerio)
        elseif f.tipo == "loja" then
            table.insert(info.fontes, "Vendedor de suprimentos de profissão")
        elseif f.tipo == "receita" and self.AnalisarReceita then
            local a = self:AnalisarReceita(id)
            if a and not a.faltaPreco and not a.semVenda then
                table.insert(info.fontes, string.format("Criado por %s: custa %s%s, vende %s (%s%s|r)", f.prof,
                    a.estimado and "~" or "", self:Ouro(a.custo), self:Ouro(a.receita),
                    a.lucro >= 0 and "|cff4dff66lucro " or "|cffff6655prejuízo ", self:Ouro(math.abs(a.lucro))))
            else
                table.insert(info.fontes, "Criado por " .. f.prof .. " (falta preço para calcular o lucro)")
            end
        end
    end
    if classe == 9 then table.insert(info.fontes, "Receita: aprenda se for da sua profissão") end
    for _, d in ipairs(self.FontesDeDrop and self:FontesDeDrop(id) or {}) do
        table.insert(info.fontes, "Drop: " .. d)
    end
    if #info.fontes == 0 and self.NOS_MUNDO and self.NOS_MUNDO[id] then
        table.insert(info.fontes, "Coleta: os pontos aparecem no mapa do GPS")
    end
    local m = self.MATERIAIS and self.MATERIAIS[id]
    info.quem = self:QuemUsa(id)
    info.nota = m and m.nota
    return info
end

----------------------------------------------------------------------
-- Janela no estilo da Casa de Leilões
----------------------------------------------------------------------

local LARGURA_G = 860 -- 2.0: mais largo (as abas de baixo cabem todas e cada aba usa 836 de largura)
local CAT_L = 150
local LINHA_A = 22
local LINHAS_G = 11
local TOPO_TABELA = 124 -- 42 a mais: faixa do resumo do dia e botão do GPS
local DESTAQUE = "Interface\\HelpFrame\\HelpFrameButton-Highlight"
local COLUNAS = {
    { chave = "nome", titulo = "Item", largura = 256, alinhar = "LEFT" },
    { chave = "tem", titulo = "Você tem", largura = 58, alinhar = "RIGHT" },
    { chave = "preco", titulo = "Leilão (cada)", largura = 108, alinhar = "RIGHT" },
    { chave = "lucro", titulo = "Lucro (-5%)", largura = 100, alinhar = "RIGHT" },
    { chave = "venda", titulo = "Vendedor", largura = 78, alinhar = "RIGHT" },
    { chave = "conselho", titulo = "Conselho", largura = 72, alinhar = "CENTER" },
}

function GPS:CriarGuia()
    local UI = self.UI
    local M = UI.M
    local g = UI.CriarJanela("GPSProfissaoGuia", LARGURA_G, "Guia de Itens da Sodoma")
    self.guia = g
    g:SetFrameStrata("DIALOG")
    g:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    g:Hide()
    g.fechar:SetScript("OnClick", function() g:Hide() end)
    g.filtro = { texto = "", categoria = "Todos" }
    g.ordem, g.decrescente, g.deslocamento = "nome", false, 0

    -- Faixa do topo: resumo do dia (bolsa) e o botão destacado do GPS de Profissão
    local faixa = UI.Caixa(g, { 1, 0.82, 0.25, 0.07 }, { 1, 0.82, 0.25, 0.35 })
    faixa:SetPoint("TOPLEFT", M, -34)
    faixa:SetPoint("TOPRIGHT", -M, -34)
    faixa:SetHeight(38)
    g.faixa = faixa
    g.resumo = UI.Texto(faixa, "GameFontHighlightSmall", LARGURA_G - 2 * M - 500)
    g.resumo:SetPoint("LEFT", 12, 0)

    local gps = UI.Caixa(faixa, { 0.25, 0.55, 1, 0.30 }, { 1, 0.82, 0.25, 1 }, "Button")
    gps:SetSize(190, 30)
    g.bGPS = gps
    gps:SetPoint("RIGHT", -5, 0)
    local brilho = gps:CreateTexture(nil, "BACKGROUND", nil, 2)
    brilho:SetPoint("TOPLEFT", 3, -3)
    brilho:SetPoint("BOTTOMRIGHT", -3, 3)
    brilho:SetColorTexture(1, 0.82, 0.25, 0.25)
    local pulso = brilho:CreateAnimationGroup()
    pulso:SetLooping("BOUNCE")
    local a = pulso:CreateAnimation("Alpha")
    a:SetFromAlpha(0.15)
    a:SetToAlpha(1)
    a:SetDuration(1.2)
    pulso:Play()
    local icone = gps:CreateTexture(nil, "ARTWORK")
    icone:SetSize(24, 24)
    icone:SetPoint("LEFT", 8, 0)
    icone:SetTexture("Interface\\AddOns\\GPSProfissao\\Icone\\GPSProfissao")
    local textoGps = gps:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    textoGps:SetPoint("LEFT", icone, "RIGHT", 8, 0)
    textoGps:SetText("GPS de Profissão")
    textoGps:SetFontObject("GameFontNormal")
    gps:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    gps:SetScript("OnClick", function() GPS:Restaurar() end)
    gps:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText("GPS de Profissão")
        GameTooltip:AddLine("Guia do 1 ao 300 das suas profissões, do nível em que você está.", 1, 1, 1, true)
        if GPS.resumoMissao then GameTooltip:AddLine(GPS.resumoMissao, 1, 0.82, 0, true) end
        GameTooltip:Show()
    end)
    gps:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Botão "Vender agora": abre a lista do que dá lucro certo vender (bolsa e banco)
    local vender = UI.Caixa(faixa, { 0.2, 0.6, 0.25, 0.30 }, { 0.35, 0.9, 0.4, 1 }, "Button")
    vender:SetSize(140, 30)
    vender:SetPoint("RIGHT", gps, "LEFT", -6, 0)
    local iconeV = vender:CreateTexture(nil, "ARTWORK")
    iconeV:SetSize(20, 20)
    iconeV:SetPoint("LEFT", 7, 0)
    iconeV:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    iconeV:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    vender.texto = vender:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    vender.texto:SetPoint("TOPLEFT", iconeV, "TOPRIGHT", 6, 2)
    vender.texto:SetText("Vender agora")
    vender.sub = vender:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    vender.sub:SetPoint("TOPLEFT", vender.texto, "BOTTOMLEFT", 0, -1)
    vender:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    vender:SetScript("OnClick", function()
        if not GPS.vendas:IsShown() then GPS:AlternarVendas() else GPS:AtualizarVendas() end
    end)
    vender:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Vender agora")
        GameTooltip:AddLine("Abre a lista do que dá lucro certo vender agora, da bolsa e do banco.", 1, 1, 1, true)
        GameTooltip:AddLine("Só entra preço de scan recente, já tirando a taxa e o depósito do leilão.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("O que as suas rotas de profissão usam fica guardado.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    vender:SetScript("OnLeave", function() GameTooltip:Hide() end)
    g.bVenderAgora = vender

    -- Botão "Fazer hoje": o que vale a pena criar e vender hoje com as suas profissões
    local hojeB = UI.Caixa(faixa, { 0.55, 0.35, 0.95, 0.30 }, { 0.75, 0.55, 1, 1 }, "Button")
    hojeB:SetSize(140, 30)
    hojeB:SetPoint("RIGHT", vender, "LEFT", -6, 0)
    local iconeH = hojeB:CreateTexture(nil, "ARTWORK")
    iconeH:SetSize(20, 20)
    iconeH:SetPoint("LEFT", 7, 0)
    iconeH:SetTexture("Interface\\Icons\\Trade_Alchemy")
    iconeH:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    hojeB.texto = hojeB:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    hojeB.texto:SetPoint("TOPLEFT", iconeH, "TOPRIGHT", 6, 2)
    hojeB.texto:SetText("Fazer hoje")
    hojeB.sub = hojeB:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hojeB.sub:SetPoint("TOPLEFT", hojeB.texto, "BOTTOMLEFT", 0, -1)
    hojeB:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    hojeB:SetScript("OnClick", function() GPS:AlternarCriar(nil, "hoje") end)
    hojeB:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Fazer e vender hoje")
        GameTooltip:AddLine("Receitas das suas profissões em que comprar os materiais e vender o produto no leilão dá lucro agora.", 1, 1, 1, true)
        GameTooltip:AddLine("Só com preço de scan recente, já tirando a taxa e o depósito. Mostra quantas fazer sem derrubar o preço.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    hojeB:SetScript("OnLeave", function() GameTooltip:Hide() end)
    g.bFazerHoje = hojeB

    -- Barra de busca (como a do leilão): Nome, filtros e Pesquisar
    local rotulo = UI.Texto(g, "GameFontNormalSmall")
    rotulo:SetPoint("TOPLEFT", M + 2, -78)
    rotulo:SetText("Nome")
    local caixa = UI.Caixa(g, { 0, 0, 0, 0.6 }, { 1, 1, 1, 0.3 })
    caixa:SetPoint("TOPLEFT", M, -92)
    caixa:SetSize(230, 24)
    local edit = CreateFrame("EditBox", nil, caixa)
    edit:SetFontObject(GameFontHighlight)
    edit:SetPoint("TOPLEFT", 8, 0)
    edit:SetPoint("BOTTOMRIGHT", -8, 0)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(40)
    g.edit = edit
    local dica = UI.Texto(caixa, "GameFontDisable")
    dica:SetPoint("LEFT", 8, 0)
    dica:SetText("Digite ou Shift+clique num item")
    edit:SetScript("OnTextChanged", function(s) dica:SetShown(s:GetText() == "") end)
    edit:SetScript("OnEnterPressed", function(s) s:ClearFocus(); GPS:ExecutarBusca() end)
    edit:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
    caixa:EnableMouse(true)
    caixa:SetScript("OnMouseDown", function() edit:SetFocus() end)

    local function Marcador(texto, campo, anterior, distancia)
        local c = CreateFrame("CheckButton", nil, g, "UICheckButtonTemplate")
        c:SetSize(24, 24)
        c:SetPoint("LEFT", anterior, "RIGHT", distancia, 0)
        local t = UI.Texto(g, "GameFontHighlightSmall")
        t:SetPoint("LEFT", c, "RIGHT", 2, 0)
        t:SetText(texto)
        c:SetScript("OnClick", function(s)
            g.filtro[campo] = s:GetChecked() and true or nil
            GPS:ExecutarBusca()
        end)
        return c, t
    end
    local _, t1 = Marcador("Só o que tenho", "soTenho", caixa, 12)
    Marcador("Só das minhas rotas", "soRotas", t1, 12)

    local pesquisar = UI.Botao(g, "Pesquisar", 110, 24)
    pesquisar:SetPoint("TOPRIGHT", -M, -92)
    pesquisar:SetScript("OnClick", function() edit:ClearFocus(); GPS:ExecutarBusca() end)
    local limpar = UI.Botao(g, "Limpar", 80, 24)
    limpar:SetPoint("RIGHT", pesquisar, "LEFT", -6, 0)
    limpar:SetScript("OnClick", function()
        edit:SetText("")
        g.filtro.texto = ""
        GPS:ExecutarBusca()
    end)

    -- Categorias à esquerda
    local fundoCat = UI.Caixa(g, { 0, 0, 0, 0.35 }, { 1, 1, 1, 0.12 })
    fundoCat:SetPoint("TOPLEFT", M, -TOPO_TABELA)
    fundoCat:SetSize(CAT_L, 20 + LINHAS_G * LINHA_A)
    g.categorias = {}
    for i, nome in ipairs(CATEGORIAS) do
        -- botões de categoria no estilo da Casa de Leilões (barra grafite com relevo, texto dourado)
        local b = UI.EstiloCabecalho(CreateFrame("Button", nil, fundoCat))
        b:SetSize(CAT_L - 8, 18)
        b:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 20)
        b.texto = UI.Texto(b, "GameFontNormalSmall")
        b.texto:SetPoint("LEFT", 8, 0)
        b.texto:SetText(nome)
        b.selecao = b:CreateTexture(nil, "BACKGROUND")
        b.selecao:SetAllPoints()
        b.selecao:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        b.selecao:SetBlendMode("ADD")
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b.nome = nome
        b:SetScript("OnClick", function(s)
            g.filtro.categoria = s.nome
            GPS:ExecutarBusca()
        end)
        g.categorias[i] = b
    end
    -- Botão do mercado das profissões (o que vale a pena criar para vender)
    local bCriar = UI.Botao(fundoCat, "Criar p/ vender", CAT_L - 8, 22)
    bCriar:SetPoint("BOTTOM", 0, 4)
    g.bCriar = bCriar
    bCriar:SetScript("OnClick", function() GPS:AlternarCriar() end)
    bCriar:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Criar para vender")
        GameTooltip:AddLine("Mercado das profissões: quanto custa fazer cada receita, quanto vende e o lucro.", 1, 1, 1, true)
        GameTooltip:AddLine("As receitas vêm de quem abre a janela da profissão (você ou a guilda).", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    bCriar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- Pedidos de material e conversa entre quem usa o addon
    local bPedidos = UI.Botao(fundoCat, "Pedidos", CAT_L - 8, 22)
    bPedidos:SetPoint("BOTTOM", bCriar, "TOP", 0, 2)
    g.bPedidos = bPedidos
    bPedidos:SetScript("OnClick", function() GPS:AlternarPedidos() end)
    bPedidos:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Pedidos da guilda")
        GameTooltip:AddLine("Peça materiais para quem usa o addon, atenda pedidos pelo correio e converse.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    bPedidos:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Tabela de resultados
    local x0 = M + CAT_L + 8
    g.x0 = x0
    local tabela = UI.Caixa(g, { 0, 0, 0, 0.35 }, { 1, 1, 1, 0.12 })
    tabela:SetPoint("TOPLEFT", x0, -TOPO_TABELA)
    tabela:SetPoint("TOPRIGHT", -M, -TOPO_TABELA)
    tabela:SetHeight(20 + LINHAS_G * LINHA_A)
    tabela:EnableMouseWheel(true)
    tabela:SetScript("OnMouseWheel", function(_, delta)
        local total = #(g.resultados or {})
        g.deslocamento = math.max(0, math.min(math.max(0, total - LINHAS_G), g.deslocamento - delta * 3))
        GPS:DesenharTabela()
    end)
    g.tabela = tabela

    -- Cabeçalho com colunas que ordenam ao clicar
    g.cabecalhos = {}
    local x = 0
    for i, col in ipairs(COLUNAS) do
        local h = UI.EstiloCabecalho(UI.Caixa(tabela, { 1, 1, 1, 0.08 }, { 1, 1, 1, 0.15 }, "Button"))
        h:SetSize(col.largura, 20)
        h:SetPoint("TOPLEFT", x, 0)
        h.texto = UI.Texto(h, "GameFontHighlightSmall")
        h.texto:SetPoint("LEFT", 6, 0)
        h.texto:SetText(col.titulo)
        h.seta = h:CreateTexture(nil, "OVERLAY")
        h.seta:SetSize(9, 8)
        h.seta:SetPoint("LEFT", h.texto, "RIGHT", 3, -1)
        h.seta:SetTexture("Interface\\Buttons\\UI-SortArrow")
        h:SetHighlightTexture(DESTAQUE, "ADD")
        h.chave = col.chave
        h:SetScript("OnClick", function(s)
            if g.ordem == s.chave then
                g.decrescente = not g.decrescente
            else
                g.ordem, g.decrescente = s.chave, s.chave == "tem" -- "você tem" começa do maior
            end
            GPS:OrdenarResultados(g.resultados or {}, g.ordem, g.decrescente)
            GPS:DesenharTabela()
        end)
        g.cabecalhos[i] = h
        x = x + col.largura
    end

    -- Linhas
    g.linhas = {}
    for i = 1, LINHAS_G do
        local l = CreateFrame("Button", nil, tabela)
        l:SetHeight(LINHA_A)
        l:SetPoint("TOPLEFT", 0, -20 - (i - 1) * LINHA_A)
        l:SetPoint("TOPRIGHT", 0, -20 - (i - 1) * LINHA_A)
        if i % 2 == 0 then
            local zebra = l:CreateTexture(nil, "BACKGROUND")
            zebra:SetAllPoints()
            zebra:SetColorTexture(1, 1, 1, 0.03)
        end
        l.selecao = l:CreateTexture(nil, "BACKGROUND", nil, 1)
        l.selecao:SetAllPoints()
        l.selecao:SetTexture(DESTAQUE)
        l.selecao:SetBlendMode("ADD")
        l.selecao:SetVertexColor(1, 0.82, 0.2)
        l:SetHighlightTexture(DESTAQUE, "ADD")
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(18, 18)
        l.icone:SetPoint("LEFT", 4, 0)
        l.icone:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        l.celulas = {}
        local cx = 0
        for c, col in ipairs(COLUNAS) do
            local fs = UI.Texto(l, c == 1 and "GameFontHighlight" or "GameFontHighlightSmall")
            fs:SetWordWrap(false)
            if c == 1 then
                fs:SetPoint("LEFT", l.icone, "RIGHT", 6, 0)
                fs:SetWidth(col.largura - 34)
            else
                fs:SetPoint("LEFT", cx + 4, 0)
                fs:SetWidth(col.largura - 10)
                fs:SetJustifyH(col.alinhar)
            end
            l.celulas[c] = fs
            cx = cx + col.largura
        end
        l:SetScript("OnClick", function(s)
            if s.id then
                GPS.itemGuia = s.id
                GPS:DesenharTabela()
                GPS:DesenharFicha()
            end
        end)
        l:SetScript("OnEnter", function(s)
            if s.id then
                GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(s.id)
                GameTooltip:Show()
            end
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        l:EnableMouseWheel(true)
        l:SetScript("OnMouseWheel", function(_, delta) tabela:GetScript("OnMouseWheel")(tabela, delta) end)
        g.linhas[i] = l
    end

    g.contagem = UI.Texto(g, "GameFontDisableSmall")
    g.contagem:SetPoint("TOPRIGHT", tabela, "BOTTOMRIGHT", 0, -4)
    g.contagem:SetJustifyH("RIGHT")
    g.legenda = UI.Texto(g, "GameFontDisableSmall")
    g.legenda:SetPoint("TOPLEFT", tabela, "BOTTOMLEFT", 0, -4)
    g.legenda:SetText("Clique no título de uma coluna para ordenar. Role com a roda do mouse.")

    -- Ficha do item escolhido (embaixo, como a barra inferior do leilão)
    g.topoFicha = TOPO_TABELA + 20 + LINHAS_G * LINHA_A + 22
    g.ficha = UI.Caixa(g, { 1, 1, 1, 0.045 }, { 1, 1, 1, 0.14 })
    g.ficha:SetPoint("TOPLEFT", M, -g.topoFicha)
    g.ficha:SetPoint("TOPRIGHT", -M, -g.topoFicha)
    g.fIcone = g.ficha:CreateTexture(nil, "ARTWORK")
    g.fIcone:SetSize(40, 40)
    g.fIcone:SetPoint("TOPLEFT", 10, -10)
    g.fIcone:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    g.fNome = UI.Texto(g.ficha, "GameFontNormalLarge")
    g.fNome:SetPoint("TOPLEFT", g.fIcone, "TOPRIGHT", 10, -1)
    g.fNome:SetWidth(360)
    g.fNome:SetWordWrap(false)
    g.fSelo = UI.Texto(g.ficha, "GameFontNormal")
    g.fSelo:SetPoint("TOPLEFT", g.fNome, "BOTTOMLEFT", 0, -5)
    g.fSelo:SetWidth(LARGURA_G - 2 * M - 80)
    g.fLinhas = {}
    -- Gráfico de preço do item da ficha
    g.bGrafico = UI.Botao(g.ficha, "Gráfico de preço", 120, 22)
    g.bGrafico:SetPoint("TOPRIGHT", -8, -8)
    g.bGrafico:SetScript("OnClick", function() GPS:AbrirGrafico(GPS.itemGuia) end)
    g.bGrafico:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_LEFT")
        GameTooltip:SetText("Gráfico de preço")
        GameTooltip:AddLine("Preço por hora do dia, nos últimos 7 dias e nos últimos 30 dias.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    g.bGrafico:SetScript("OnLeave", function() GameTooltip:Hide() end)
    g.vazio = UI.Texto(g.ficha, "GameFontDisable")
    g.vazio:SetPoint("CENTER")
    g.vazio:SetText("Escolha um item na lista para ver os detalhes.")
end

local function LinhaFicha(g, i)
    if not g.fLinhas[i] then
        local fs = GPS.UI.Texto(g.ficha, "GameFontHighlightSmall", (LARGURA_G - 2 * GPS.UI.M - 40) / 2)
        fs:SetSpacing(2)
        g.fLinhas[i] = fs
    end
    return g.fLinhas[i]
end

function GPS:AlternarGuia(texto)
    if not self.guia then self:CriarGuia() end
    if self.guia:IsShown() and not texto then
        self.guia:Hide()
        return
    end
    self.guia:SetScale(self.EscalaInterface and self:EscalaInterface() or 1)
    if texto then self.guia.edit:SetText(texto) end
    self.guia:Show()
    self:ExecutarBusca()
end

-- Faz a pesquisa com o texto e os filtros atuais (Enter, Pesquisar, categoria ou filtro)
function GPS:ExecutarBusca()
    local g = self.guia
    if not g then return end
    g.filtro.texto = g.edit:GetText() or ""
    g.resultados = self:BuscarItens(g.filtro)
    self:OrdenarResultados(g.resultados, g.ordem, g.decrescente)
    g.deslocamento = 0
    local achou = false
    for _, r in ipairs(g.resultados) do
        if r.id == self.itemGuia then achou = true end
    end
    if not achou then self.itemGuia = g.resultados[1] and g.resultados[1].id end
    self:DesenharTabela()
    self:DesenharFicha()
end

-- Mesmo que ExecutarBusca, mas mantém a rolagem (usado quando preços ou a bolsa mudam)
function GPS:AtualizarGuia()
    local g = self.guia
    if not g or not g:IsShown() then return end
    local deslocamento = g.deslocamento
    g.resultados = self:BuscarItens(g.filtro)
    self:OrdenarResultados(g.resultados, g.ordem, g.decrescente)
    g.deslocamento = math.min(deslocamento, math.max(0, #g.resultados - LINHAS_G))
    self:DesenharTabela()
    self:DesenharFicha()
end

-- Resumo do dia: o que fazer com os materiais que estão na bolsa
function GPS:ResumoDoDia()
    local guardar, leilao, vendedor, valor = 0, 0, 0, 0
    local itens = {}
    if self.ItensDoPersonagem then
        for id, q in pairs(self:ItensDoPersonagem()) do itens[id] = q.bolsa + q.banco end
    else
        itens = self.ItensNasBolsas and self.ItensNasBolsas() or {}
    end
    for id, qtd in pairs(itens) do
        if self:ItemDeProfissao(id) then
            local c = GetItemInfo(id) and self:Conselho(id)
            if c then
                if c.tipo == "guardar" then
                    guardar = guardar + 1
                elseif c.tipo == "leilao" then
                    leilao = leilao + 1
                    local preco = self:Preco(id)
                    if preco then valor = valor + preco * qtd * 0.95 end
                elseif c.tipo == "vendedor" then
                    vendedor = vendedor + 1
                end
            end
        end
    end
    if guardar + leilao + vendedor == 0 then
        return "|cffffd100Na bolsa e no banco:|r nenhum material de profissão por enquanto."
    end
    return string.format("|cffffd100Na bolsa e no banco:|r  |cff4df266%d guardar|r   |cffffcc33%d vender no leilão|r%s   |cffbfbfbf%d vendedor|r",
        guardar, leilao, valor > 0 and (" (~" .. self:Ouro(valor) .. ")") or "", vendedor)
end

function GPS:DesenharTabela()
    local g = self.guia
    g.resumo:SetText(self:ResumoDoDia())
    local cor = self.UI.Cores().azul
    for _, b in ipairs(g.categorias) do
        local ativa = b.nome == g.filtro.categoria
        b.selecao:SetShown(ativa)
        b.selecao:SetVertexColor(cor[1], cor[2], cor[3])
        if ativa then b.texto:SetTextColor(1, 1, 1) else b.texto:SetTextColor(1, 0.82, 0) end
    end
    for _, h in ipairs(g.cabecalhos) do
        local ativa = h.chave == g.ordem
        h.seta:SetShown(ativa)
        if ativa then
            if g.decrescente then h.seta:SetTexCoord(0, 0.5625, 1, 0) else h.seta:SetTexCoord(0, 0.5625, 0, 1) end
        end
    end

    local lista = g.resultados or {}
    for i, l in ipairs(g.linhas) do
        local r = lista[i + g.deslocamento]
        if r then
            l.id = r.id
            -- itens que ainda não carregaram: pede ao jogo só os que estão na tela
            local nomeJogo, _, qualJogo, _, _, _, _, _, _, iconeJogo, vendaJogo = GetItemInfo(r.id)
            if nomeJogo then
                r.nome, r.qualidade, r.icone = nomeJogo, qualJogo, iconeJogo or r.icone
                if vendaJogo and vendaJogo > 0 then r.venda = vendaJogo end
            else
                PedirDados(r.id)
            end
            l.icone:SetTexture(r.icone or IconeDoItem(r.id) or 134400)
            local qr, qg, qb = 1, 1, 1
            if GetItemQualityColor and r.qualidade then qr, qg, qb = GetItemQualityColor(r.qualidade) end
            l.celulas[1]:SetText(r.nome)
            l.celulas[1]:SetTextColor(qr, qg, qb)
            l.celulas[2]:SetText(r.tem > 0 and r.tem or Cinza("-"))
            if r.preco then
                l.celulas[3]:SetText(r.tipo == "scan" and self:Ouro(r.preco) or ("|cff66bbff~|r" .. self:Ouro(r.preco)))
            else
                l.celulas[3]:SetText(Cinza("sem scan"))
            end
            -- Lucro: o que você recebe no leilão por unidade, já sem a taxa de 5%.
            -- Verde quando passa do vendedor, cinza quando o vendedor paga igual ou mais.
            if r.preco then
                local liquido = math.floor(r.preco * 0.95)
                local txt = (r.tipo == "scan" and "" or "|cff66bbff~|r") .. self:Ouro(liquido)
                l.celulas[4]:SetText(liquido > r.venda and ("|cff4dff66" .. txt .. "|r") or Cinza(txt))
            else
                l.celulas[4]:SetText(Cinza("-"))
            end
            l.celulas[5]:SetText(r.venda > 0 and self:Ouro(r.venda) or Cinza("-"))
            local c = r.conselho
            l.celulas[6]:SetText(c and c.titulo or "")
            if c then l.celulas[6]:SetTextColor(c.cor[1], c.cor[2], c.cor[3]) end
            l.selecao:SetShown(r.id == self.itemGuia)
            l:Show()
        else
            l.id = nil
            l:Hide()
        end
    end
    if #lista == 0 then
        g.contagem:SetText("Nenhum item encontrado")
    else
        g.contagem:SetText(string.format("%d-%d de %d itens", g.deslocamento + 1,
            math.min(#lista, g.deslocamento + LINHAS_G), #lista))
    end
end

function GPS:DesenharFicha()
    local g = self.guia
    local id = self.itemGuia
    for _, fs in ipairs(g.fLinhas) do fs:Hide() end
    if g.bGrafico then g.bGrafico:SetShown(id ~= nil) end
    if not id then
        g.fIcone:Hide(); g.fNome:Hide(); g.fSelo:Hide()
        g.vazio:Show()
        g.ficha:SetHeight(70)
        self:AlturaDoGuia(g.topoFicha + 70 + self.UI.M)
        return
    end
    g.vazio:Hide()
    g.fIcone:Show(); g.fNome:Show(); g.fSelo:Show()
    local info = self:InfoItem(id)
    g.fIcone:SetTexture(info.icone or GPS:IconeItem(info.id))
    local qr, qg, qb = 1, 1, 1
    if GetItemQualityColor and info.qualidade then qr, qg, qb = GetItemQualityColor(info.qualidade) end
    g.fNome:SetText(info.nome)
    g.fNome:SetTextColor(qr, qg, qb)
    local c = info.conselho
    if c then
        g.fSelo:SetText(c.titulo .. Cinza("  -  " .. c.motivo))
        g.fSelo:SetTextColor(c.cor[1], c.cor[2], c.cor[3])
    else
        g.fSelo:SetText(Cinza("carregando informações do item..."))
    end

    -- Coluna da esquerda: quantidades e preços. Coluna da direita: usos e origem.
    local esquerda, direita = {}, {}
    local function add(lado, rotulo, valor) table.insert(lado, Ouro(rotulo) .. "  " .. valor) end

    local noBanco = GPS.QuantidadeNoBanco and GPS:QuantidadeNoBanco(id) or 0
    add(esquerda, "Você tem:", info.tem .. (noBanco > 0
        and string.format(" (%d bolsa, |cff66bbff%d banco|r)", info.tem - noBanco, noBanco)
        or (GPS.BancoConhecido and not GPS:BancoConhecido() and Cinza(" (abra o banco para contar)") or " (bolsa e banco)")))
    if info.precisa > 0 then
        add(esquerda, "Guarde até:", "~" .. info.guardar .. Cinza("  (o que suas rotas usam)"))
        add(esquerda, "Pode vender:", info.vender > 0 and Verde(info.vender .. " (o excedente)")
            or ("nada por enquanto, faltam ~" .. (info.precisa - info.tem)))
    else
        add(esquerda, "Guarde até:", "0" .. Cinza("  (suas rotas não usam)"))
        add(esquerda, "Pode vender:", info.tem > 0 and Verde("todos (" .. info.tem .. ")") or "o que conseguir")
    end
    if info.preco then
        local p = GPSProfissaoDB.precos[id] or {}
        local idade = info.precoEm and math.floor((GPS:Agora() - info.precoEm) / 60)
        local quando = idade and (idade < 60 and (idade .. " min") or (math.floor(idade / 60) .. " h")) or "?"
        if info.tipoPreco == "scan" then
            add(esquerda, "Leilão:", self:Ouro(info.preco) .. Cinza("  (scan há " .. quando .. (p.de and (", por " .. p.de) or "") .. ")"))
        else
            add(esquerda, "Leilão:", self:RotuloPreco(id) .. Cinza(info.tipoPreco == "auctionator" and "  (sem scan do GPS ainda)"
                or (info.precoEm and ("  último scan há " .. quando) or "")))
        end
    else
        add(esquerda, "Leilão:", Cinza("sem preço - faça um scan na Casa de Leilões"))
    end
    if info.media then
        local tendencia = info.tendencia and ("  " .. (info.tendencia == "subindo" and "|cff4df266subindo|r"
            or info.tendencia == "caindo" and "|cffff6060caindo|r" or Cinza("estável"))) or ""
        add(esquerda, "Média 14 dias:", self:Ouro(info.media) .. Cinza(string.format("  (%d %s)", info.diasMedia,
            info.diasMedia == 1 and "dia" or "dias")) .. tendencia)
    end
    local alta = self.EmAlta and self:EmAlta(id)
    if alta then add(esquerda, "Agora:", self:TextoAlta(alta)) end
    if info.preco then
        local liquido = math.floor(info.preco * 0.95)
        local dif = liquido - (info.venda or 0)
        add(esquerda, "Lucro no leilão:", self:Ouro(liquido) .. " cada" .. Cinza(" (sem os 5%)")
            .. (dif > 0 and ("  |cff4dff66+" .. self:Ouro(dif) .. " que no vendedor|r") or "  |cffff6655vendedor paga igual ou mais|r"))
    end
    local giro = self.TextoGiro and self:TextoGiro(id, true)
    if giro then add(esquerda, "Vende no leilão:", giro) end
    local uso = self.TextoMelhorUso and self:TextoMelhorUso(id)
    if uso then add(esquerda, "Vale mais:", uso) end
    add(esquerda, "Vendedor:", info.venda > 0 and self:Ouro(info.venda) or Cinza("não compra"))
    if info.ondeVender == "leilao" then
        add(esquerda, "Onde vender:", "Leilão" .. (info.vender > 0 and (" - " .. info.vender .. " rendem ~" .. self:Ouro(info.rende)) or ""))
    elseif info.ondeVender == "vendedor" then
        add(esquerda, "Onde vender:", "Vendedor" .. (info.vender > 0 and info.rende > 0 and (" - " .. info.vender .. " rendem " .. self:Ouro(info.rende)) or ""))
    end

    add(direita, "Categoria:", self:CategoriaItem(id))
    if info.quem then add(direita, "Quem usa:", info.quem) end
    for _, u in ipairs(info.usos) do
        add(direita, "Usado em:", string.format("%s - %s (%d-%d), ~%d", u.def.nome, u.etapa.titulo, u.etapa.de, u.etapa.ate, u.precisa))
    end
    for _, f in ipairs(info.fontes) do add(direita, "Onde conseguir:", f) end
    if info.nota then add(direita, "Dica:", Cinza(info.nota)) end

    local metade = (LARGURA_G - 2 * self.UI.M) / 2
    local function coluna(linhas, x, inicio)
        local y = 60
        for i, t in ipairs(linhas) do
            local fs = LinhaFicha(g, inicio + i)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", x, -y)
            fs:SetText(t)
            fs:Show()
            y = y + fs:GetStringHeight() + 4
        end
        return y
    end
    local y1 = coluna(esquerda, 12, 0)
    local y2 = coluna(direita, metade + 6, #esquerda)
    local altura = math.max(y1, y2) + 8
    g.ficha:SetHeight(altura)
    self:AlturaDoGuia(g.topoFicha + altura + self.UI.M)
end

-- Altura ÚNICA do Guia, igual em todas as abas: antes cada aba (e cada item na aba Itens) mudava
-- o tamanho da janela. Só cresce se alguma aba precisar de mais espaço, e fica guardada.
local ALTURA_GUIA_BASE, ALTURA_GUIA_MAX = 670, 900
function GPS:AlturaDoGuia(precisa)
    local g = self.guia
    if not g then return end
    -- layout novo (1.37.1): todas as abas foram desenhadas para 836 x 664; volta à altura base uma vez
    if GPSProfissaoDB.layoutAbas ~= 2 then GPSProfissaoDB.layoutAbas, GPSProfissaoDB.alturaGuia = 2, nil end
    local atual = GPSProfissaoDB.alturaGuia or ALTURA_GUIA_BASE
    if precisa and precisa > atual then atual = math.min(ALTURA_GUIA_MAX, math.ceil(precisa)) end
    GPSProfissaoDB.alturaGuia = atual
    if math.abs(g:GetHeight() - atual) > 0.5 then g:SetHeight(atual) end
end


-- Quando os dados de um item chegam do servidor, atualiza nomes e ícones
function GPS:GET_ITEM_INFO_RECEIVED()
    if not self.guia or not self.guia:IsShown() or self.guiaAgendado then return end
    self.guiaAgendado = true
    C_Timer.After(0.3, function()
        GPS.guiaAgendado = false
        if not (GPS.guia and GPS.guia:IsShown()) then return end
        -- só redesenha a parte aberta (nomes e ícones que acabaram de carregar)
        local aba = GPS.guia.aba
        if aba == "vender" and GPS.AtualizarVendas then GPS:AtualizarVendas()
        elseif aba == "criar" and GPS.AtualizarCriar then GPS:AtualizarCriar()
        elseif aba == "farm" and GPS.AtualizarFarm then pcall(GPS.AtualizarFarm, GPS)
        else GPS:DesenharTabela(); GPS:DesenharFicha() end
    end)
end
GPS.eventos:RegisterEvent("GET_ITEM_INFO_RECEIVED")

----------------------------------------------------------------------
-- Shift+clique num item (bolsa, banco, chat) -> pesquisa no guia
----------------------------------------------------------------------

function GPS:PesquisarLink(link)
    if not link or not IsShiftKeyDown() then return end
    local id = tonumber(link:match("item:(%d+)"))
    if not id then return end
    -- o jogo avisa duas vezes no mesmo clique (clique modificado + link no chat): só conta uma
    local agora = GetTime()
    if self.ultimoLink == id and agora - (self.ultimoLinkEm or 0) < 0.2 then return end
    self.ultimoLink, self.ultimoLinkEm = id, agora
    -- Shift + clique numa pilha abre a janela de dividir. Só fecha essa janela quando o clique
    -- foi usado pelo Guia (pesquisa ou pedido). Com o Guia fechado, dividir pilha funciona normal.
    -- (até a 1.36.0 fechava sempre: a janela de dividir abria e sumia)
    local function FecharDividir()
        C_Timer.After(0, function()
            if StackSplitFrame and StackSplitFrame:IsShown() then StackSplitFrame:Hide() end
        end)
    end
    -- Pedidos aberto: o item vai para o pedido
    if self.LinkNosPedidos and self:LinkNosPedidos(link) then FecharDividir() return end
    if not self.guia or not self.guia:IsVisible() then return end
    FecharDividir()
    local nome = GetItemInfo(id) or link:match("%[(.-)%]") or ""
    self.guia.edit:SetText(nome)
    self.guia.edit:ClearFocus()
    self.itemGuia = id
    self:ExecutarBusca()
end

if HandleModifiedItemClick then
    hooksecurefunc("HandleModifiedItemClick", function(link) GPS:PesquisarLink(link) end)
end
if ChatEdit_InsertLink then
    hooksecurefunc("ChatEdit_InsertLink", function(link) GPS:PesquisarLink(link) end)
end
