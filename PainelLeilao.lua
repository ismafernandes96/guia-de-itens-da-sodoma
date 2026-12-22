-- Guia de Itens da Sodoma: painel de scan que aparece ao lado da Casa de Leilões
local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo -- no Forever a função global não existe

local LARGURA_P = 260
local FRESCO_MIN = 8 * 60

local function Cor(r, g, b, t) return string.format("|cff%02x%02x%02x%s|r", r * 255, g * 255, b * 255, t) end
local function Tempo(min)
    if min < 1 then return "agora mesmo" end
    if min < 60 then return "há " .. min .. " min" end
    if min < 48 * 60 then return "há " .. math.floor(min / 60) .. " h" end
    return "há " .. math.floor(min / 1440) .. " dias"
end

local function ContarPrecos()
    local n, frescos, agora = 0, 0, GPS:Agora()
    for _, p in pairs(GPSProfissaoDB.precos or {}) do
        n = n + 1
        if p.t and agora - p.t < FRESCO_MIN * 60 then frescos = frescos + 1 end
    end
    return n, frescos
end

-- Janela da Casa de Leilões (moderna ou clássica)
local function JanelaDoLeilao()
    for _, nome in ipairs({ "AuctionHouseFrame", "AuctionFrame" }) do
        local f = _G[nome]
        if f and f:IsShown() then return f end
    end
end

----------------------------------------------------------------------
-- Painel compacto ao lado da Casa de Leilões
--   [ícone Sodoma]  status curto        <- o ícone é o botão de scan
--   ▬▬▬▬▬▬ barrinha (só durante o scan ou a espera de 15 min)
--   Gaveta "Para anunciar agora": o que está NA BOLSA e dá lucro no leilão,
--   com um botão que anuncia item por item, 1 cobre abaixo do mais barato.
----------------------------------------------------------------------

local LARGURA_C = 350
local LINHAS_G = 10
local ALT_L = 26   -- altura de cada linha da lista (era 21)
local Y_LISTA = -126
local ICONE = "Interface\\AddOns\\GPSProfissao\\Icone\\GPSProfissao"
local DURACAO = 3 -- a mais longa (o lucro já conta o depósito dela)

local function Ouro(v) return GPS:Ouro(v) end

local function CriarPainel()
    local UI = GPS.UI
    local COR = UI.Cores()
    local M = 10
    local p = CreateFrame("Frame", "GPSProfissaoPainelScan", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    p:SetWidth(LARGURA_C)
    -- Mesma camada das janelas do jogo (leilão, profissões): quem estiver na frente fica na
    -- frente. Clicar no painel traz ele para frente, como as janelas da Blizzard.
    p:SetFrameStrata("MEDIUM")
    if p.SetToplevel then p:SetToplevel(true) end
    p:SetScript("OnShow", function(self)
        local ah = AuctionHouseFrame
        if ah and ah.GetFrameStrata then self:SetFrameStrata(ah:GetFrameStrata()) end
    end)
    -- A mesma moldura da Casa de Leilões (borda de metal, fundo de pedra, barra de título)
    local moldura
    for _, modelo in ipairs({ "DefaultPanelTemplate", "DefaultPanelFlatTemplate", "ButtonFrameTemplate" }) do
        local existe = C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo(modelo)
        if existe then
            local ok, m = pcall(CreateFrame, "Frame", nil, p, modelo)
            if ok and m then
                m:SetAllPoints(p)
                m:SetFrameLevel(p:GetFrameLevel())
                if m.EnableMouse then m:EnableMouse(false) end
                if ButtonFrameTemplate_HidePortrait and m.PortraitContainer then pcall(ButtonFrameTemplate_HidePortrait, m) end
                if m.Inset then m.Inset:Hide() end
                if m.CloseButton then m.CloseButton:Hide() end
                local tt = m.TitleText or (m.TitleContainer and m.TitleContainer.TitleText)
                if tt then tt:SetText("") end
                moldura = m
                break
            end
        end
    end
    p.moldura = moldura
    if not moldura and p.SetBackdrop then
        p:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        p:SetBackdropColor(0.10, 0.10, 0.10, 0.97)
        p:SetBackdropBorderColor(0.36, 0.34, 0.31, 1)
    end
    -- tudo o que é do painel fica acima das peças da moldura
    local function NivelMax(fr)
        local n = fr:GetFrameLevel()
        for _, c in ipairs({ fr:GetChildren() }) do n = math.max(n, NivelMax(c)) end
        return n
    end
    p.topo = moldura and (NivelMax(moldura) + 2) or (p:GetFrameLevel() + 1)

    -- Barra de título: "Sodoma" centralizado (como "Browse Auctions"), ícone pequeno à esquerda
    local cab = CreateFrame("Frame", nil, p)
    cab:SetAllPoints(p)
    cab:SetFrameLevel(p.topo)
    p.cab = cab
    p.icone = cab:CreateTexture(nil, "OVERLAY")
    p.icone:SetSize(18, 18)
    p.icone:SetPoint("TOPLEFT", 8, -3)
    p.icone:SetTexture(ICONE)
    p.nome = cab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    p.nome:SetPoint("TOP", 0, -5)
    p.nome:SetText("Sodoma")
    -- Status (luz + texto) logo abaixo do título
    p.luz = cab:CreateTexture(nil, "OVERLAY")
    p.luz:SetSize(12, 12)
    p.luz:SetPoint("TOPLEFT", M, -32)
    p.status = cab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    p.status:SetPoint("LEFT", p.luz, "RIGHT", 4, 0)
    p.status:SetPoint("RIGHT", p, "RIGHT", -M, 0)
    p.status:SetJustifyH("LEFT")
    p.status2 = cab:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    p.status2:SetPoint("TOPLEFT", p.luz, "BOTTOMLEFT", 0, -4)
    p.status2:SetPoint("RIGHT", p, "RIGHT", -M, 0)
    p.status2:SetJustifyH("LEFT")

    -- Botão vermelho de scan (igual ao "Search" do leilão)
    p.botao = UI.Botao(p, "Escanear leilão", LARGURA_C - 2 * M, 30)
    p.botao:SetPoint("TOPLEFT", M, -64)
    p.botao:SetFrameLevel(p.topo)
    p.botao.brilho = p.botao:CreateTexture(nil, "OVERLAY")
    p.botao.brilho:SetPoint("TOPLEFT", -3, 3)
    p.botao.brilho:SetPoint("BOTTOMRIGHT", 3, -3)
    p.botao.brilho:SetColorTexture(1, 0.82, 0, 0.25)
    p.botao.brilho:SetBlendMode("ADD")
    p.botao.brilho:SetAlpha(0)
    p.botao:SetScript("OnClick", function() GPS:EscanearLeilao() end)
    p.botao:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Escanear a Casa de Leilões")
        GameTooltip:AddLine(s.dica or "Lê todos os anúncios de uma vez (10 a 60 s).", 1, 1, 1, true)
        GameTooltip:AddLine("O jogo libera um scan completo a cada 15 minutos.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("Os preços vão para a guilda e os amigos que usam o addon.", 0.4, 0.73, 1, true)
        GameTooltip:Show()
    end)
    p.botao:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Barrinha fina (aparece só quando tem algo acontecendo)
    p.barra = CreateFrame("StatusBar", nil, p)
    p.barra:SetPoint("TOPLEFT", M, -98)
    p.barra:SetPoint("TOPRIGHT", -M, -98)
    p.barra:SetFrameLevel(p.topo)
    p.barra:SetHeight(5)
    p.barra:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    p.barra:SetStatusBarColor(1, 0.82, 0)
    p.barra:SetMinMaxValues(0, 1)
    p.barra.fundo = p.barra:CreateTexture(nil, "BACKGROUND")
    p.barra.fundo:SetAllPoints()
    p.barra.fundo:SetColorTexture(1, 1, 1, 0.08)

    -- Gaveta
    p.titulo = cab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    p.titulo:SetPoint("TOPLEFT", M, -108)
    p.titulo:SetText("Para anunciar agora")
    p.total = cab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    p.total:SetPoint("TOPRIGHT", -M, -108)
    p.linhas = {}
    for i = 1, LINHAS_G do
        local l = CreateFrame("Button", nil, p)
        l:SetHeight(ALT_L - 1)
        l:SetFrameLevel(p.topo)
        l:SetPoint("TOPLEFT", M, Y_LISTA - (i - 1) * ALT_L)
        l:SetPoint("TOPRIGHT", -M, Y_LISTA - (i - 1) * ALT_L)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetAllPoints()
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(23, 23)
        l.icone:SetPoint("LEFT", 1, 0)
        l.nome = l:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        l.nome:SetPoint("LEFT", l.icone, "RIGHT", 4, 0)
        l.nome:SetPoint("RIGHT", -112, 0)
        l.nome:SetJustifyH("LEFT")
        l.nome:SetWordWrap(false)
        l.valor = l:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        l.valor:SetPoint("RIGHT", -2, 0)
        l.valor:SetJustifyH("RIGHT")
        -- ícone do estado do preço: "?" amarelo = não tenho certeza; X vermelho = não está no leilão
        l.estado = l:CreateTexture(nil, "OVERLAY")
        l.estado:SetSize(16, 16)
        l.estado:SetPoint("RIGHT", l.valor, "LEFT", -3, 0)
        l.estado:Hide()
        l:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        l:SetScript("OnEnter", function(s)
            if not s.id then return end
            GameTooltip:SetOwner(s, "ANCHOR_LEFT")
            GameTooltip:SetItemByID(s.id)
            local f = s.indice and GPS:ItemDaFila(s.indice)
            if f then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("|cff33ccffGuia de Itens da Sodoma|r")
                local preco = select(1, GPS:PrecoDeAnuncioDe(f))
                local c = GPS:CotacaoDe(f.id)
                if c and c.preco then
                    GameTooltip:AddDoubleLine("Mais barato agora:", Ouro(c.preco) .. (c.meu and " (seu)" or ""), 1, 0.82, 0, 1, 1, 1)
                elseif c and c.ninguem then
                    GameTooltip:AddDoubleLine("Mais barato agora:", "ninguém vende", 1, 0.82, 0, 0.8, 0.8, 0.8)
                end
                if f.unit then GameTooltip:AddDoubleLine("No scan:", Ouro(f.unit + 1), 1, 0.82, 0, 0.7, 0.7, 0.7) end
                if f.fora and f.ultimoReal then
                    GameTooltip:AddDoubleLine("Último preço real visto:", Ouro(f.ultimoReal), 1, 0.82, 0, 0.7, 0.7, 0.7)
                end
                GameTooltip:AddDoubleLine("Anunciar a:", preco and (Ouro(preco) .. " cada") or "-", 1, 0.82, 0, 1, 1, 1)
                local est, txt = GPS:EstadoDaLinhaDe(f)
                if est == "fora" then GameTooltip:AddLine(txt, 1, 0.38, 0.38, true)
                elseif est == "incerto" then GameTooltip:AddLine(txt, 1, 0.82, 0, true) end
                local aviso = GPS.TextoForaDoNormal and GPS:TextoForaDoNormal(f.id, preco or f.unit)
                if aviso then GameTooltip:AddLine(aviso, 1, 1, 1, true) end
                if f.recebe and f.recebe > 0 then
                    GameTooltip:AddDoubleLine("Você recebe:", Ouro(math.floor(f.recebe)) .. " cada", 1, 0.82, 0, 0.3, 1, 0.4)
                end
                if f.vendedor and f.vendedor > 0 then
                    GameTooltip:AddDoubleLine("No vendedor daria:", Ouro(math.floor(f.vendedor)) .. " cada", 1, 0.82, 0, 0.8, 0.8, 0.8)
                end
                if f.porDia then GameTooltip:AddDoubleLine("Vende por dia:", "~" .. math.floor(f.porDia), 1, 0.82, 0, 1, 1, 1) end
                if f.origem then GameTooltip:AddLine("Seus: " .. f.origem, 0.8, 0.8, 0.8, true) end
                if f.melhoria then GameTooltip:AddLine("Pode ser melhoria para você: " .. f.melhoria .. ".", 0.4, 0.73, 1, true) end
                GameTooltip:AddLine("Clique para escolher; depois \"Anunciar\".", 0.6, 0.6, 0.6, true)
            end
            GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        l:SetScript("OnClick", function(s) if s.indice then GPS:EscolherParaAnunciar(s.indice) end end)
        p.linhas[i] = l
    end
    p.vazio = cab:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    p.vazio:SetPoint("TOPLEFT", M, Y_LISTA - 2)
    p.vazio:SetPoint("RIGHT", -M, 0)
    p.vazio:SetJustifyH("LEFT")

    -- Botão de anunciar (um clique = um anúncio) e "pular"
    p.anunciar = UI.Botao(p, "Anunciar", LARGURA_C - 2 * M - 66, 32)
    p.anunciar:SetFrameLevel(p.topo)
    p.anunciar:SetScript("OnClick", function() GPS:AnunciarAtual() end)
    p.anunciar:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Anunciar no leilão")
        GameTooltip:AddLine("Cada clique anuncia o item destacado, 1 cobre abaixo do anúncio mais barato de outra pessoa (preço conferido agora no leilão).", 1, 1, 1, true)
        GameTooltip:AddLine("Só anuncia se ainda der lucro com o preço de agora. O jogo exige um clique por anúncio.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    p.anunciar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- Campo de preço: aparece quando o item escolhido NÃO está no leilão (você decide o preço)
    p.campo = CreateFrame("EditBox", nil, p, "InputBoxTemplate")
    p.campo:SetSize(110, 24)
    p.campo:SetAutoFocus(false)
    p.campo:SetFrameLevel(p.topo)
    p.campo:SetFontObject("GameFontHighlight")
    p.campo.rotulo = cab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    p.campo.rotulo:SetPoint("RIGHT", p.campo, "LEFT", -10, 0)
    p.campo.rotulo:SetText("Seu preço (cada):")
    p.campo.ajuda = cab:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    p.campo.ajuda:SetPoint("LEFT", p.campo, "RIGHT", 6, 0)
    p.campo.ajuda:SetText("ex.: 12g 50s")
    p.campo:SetScript("OnTextChanged", function(s, doUsuario)
        if doUsuario and s.id then GPS:DigitarPreco(s.id, s:GetText()) end
    end)
    p.campo:SetScript("OnEnterPressed", function(s) s:ClearFocus(); GPS:AtualizarPainelScan() end)
    p.campo:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
    p.campo:Hide(); p.campo.rotulo:Hide(); p.campo.ajuda:Hide()

    p.pular = UI.Botao(p, "Pular", 62, 32)
    p.pular:SetFrameLevel(p.topo)
    p.pular:SetScript("OnClick", function() GPS:PularAnuncio() end)
    p.aviso = cab:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    p.aviso:SetJustifyH("LEFT")

    local tempo = 0
    p:SetScript("OnUpdate", function(s, dt)
        tempo = tempo + dt
        s.botao.brilho:SetAlpha(s.pulsar and (0.3 + 0.3 * math.sin(GetTime() * 4)) or 0)
        if tempo > 1 then tempo = 0; GPS:AtualizarPainelScan() end
    end)
    p:Hide()
    return p
end

----------------------------------------------------------------------
-- Fila de anúncios
----------------------------------------------------------------------

local fila, atual = {}, 1
local cotacao = {} -- [id] = { preco = menor de outra pessoa, meu = menor seu, t = GetTime() }
local tentativas = {} -- [id] = quantas vezes já perguntou ao leilão

-- O que ficou na lista continua lá (por até 1 hora) enquanto estiver na bolsa: a lista não
-- "pisca" quando os preços mudam um pouco. Na hora de anunciar o botão confere de novo, com o
-- preço de agora, se ainda dá lucro (e explica quando não dá).
local lembrados = {} -- [id] = { entrada, t }
local function NaBolsa(id)
    local n = 0
    local nSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local info = C_Container and C_Container.GetContainerItemInfo
    for bolsa = 0, 4 do
        for slot = 1, (nSlots(bolsa) or 0) do
            local i = info and info(bolsa, slot)
            if i and i.itemID == id and not i.isBound then n = n + (i.stackCount or 1) end
        end
    end
    return n
end

-- Itens que a conferência com o preço de AGORA mostrou que não dão lucro: saem da lista por 30 min
local descartados = {} -- [id] = { motivo, t }

-- Ainda dá lucro no leilão, com o preço mais recente que o addon tem?
-- (anúncio 1c abaixo do mais barato, menos a taxa de 5% e o depósito, maior que o vendedor e que o custo)
local PrecoDeAnuncio -- definida mais abaixo

-- Ainda dá lucro no leilão? Usa a MESMA conta do botão Anunciar (preço conferido agora, ou o do scan
-- enquanto a conferência não chega): 1c abaixo do mais barato, menos taxa de 5% e depósito,
-- maior que o vendedor, maior que o custo e não 25% abaixo do normal.
local function AindaDaLucro(e)
    -- a lista é a mesma do "Vender agora": quem decide se dá lucro é ele
    return true
end

-- (NaBolsa, mais acima, só conta as unidades SEM vínculo: a peça presa a você não vai ao leilão)

-- Sufixo ("of the Eagle") da peça na bolsa, como o leilão vê (itemKey.itemSuffix); 0 = sem sufixo
local function SufixoNaBolsa(id)
    local AH = C_AuctionHouse
    if not (AH and AH.GetItemKeyFromItem and GPS.LinkNaBolsa and GPS:LinkNaBolsa(id)) then return 0 end
    for bolsa = 0, 4 do
        for slot = 1, (C_Container.GetContainerNumSlots(bolsa) or 0) do
            local i = C_Container.GetContainerItemInfo(bolsa, slot)
            if i and i.itemID == id and not i.isBound then
                local ok, chave = pcall(AH.GetItemKeyFromItem, ItemLocation:CreateFromBagAndSlot(bolsa, slot))
                return ok and chave and chave.itemSuffix or 0
            end
        end
    end
    return 0
end

local precoDigitado = {} -- [id] = preço que você digitou (item que não está no leilão)

local function MontarFila()
    -- Os itens de leilão do "Vender agora" que estão na bolsa.
    -- Um item que entrou na lista FICA nela até: você anunciar tudo (sai da bolsa),
    -- o preço de AGORA mostrar prejuízo, ou fazer um scan novo. Assim nada aparece e some sozinho
    -- quando o "Vender agora" é recalculado (preços da rede, bolsa mexendo); o preço do anúncio é
    -- sempre conferido ao vivo antes de anunciar.
    local selecionado = fila[atual] and fila[atual].id
    local nova, vistos = {}, {}
    for _, it in ipairs(GPS.VendasDoInventario and GPS:VendasDoInventario() or {}) do
        if it.onde == "leilao" and (it.bolsa or 0) > 0 and (it.unit or it.fora) and not descartados[it.id] then
            local porDia = GPS.VendaPorDia and GPS:VendaPorDia(it.id)
            local qtd = it.bolsa
            if porDia and porDia >= 1 then qtd = math.min(qtd, math.max(1, porDia)) end
            local e = { id = it.id, qtd = qtd, unit = it.unit, custo = it.custo or 0,
                valor = (it.leilao or 0) * qtd / math.max(1, it.qtd), recebe = (it.leilao or 0) / math.max(1, it.qtd),
                vendedor = it.vendedor and it.vendedor / math.max(1, it.qtd) or 0, porDia = porDia,
                origem = it.origemTexto, melhoria = it.melhoria, incerto = it.incerto,
                fora = it.fora, ultimoReal = it.ultimoReal, sufixo = SufixoNaBolsa(it.id) }
            table.insert(nova, e)
            vistos[it.id] = true
            lembrados[it.id] = e
        end
    end
    for id, e in pairs(lembrados) do
        if not vistos[id] and not descartados[id] then
            local tem = NaBolsa(id)
            if tem > 0 then
                e.qtd = math.min(e.qtd, tem)
                table.insert(nova, e)
            else
                lembrados[id] = nil
            end
        end
    end
    table.sort(nova, function(a, b)
        if (a.valor or 0) ~= (b.valor or 0) then return (a.valor or 0) > (b.valor or 0) end
        return a.id < b.id
    end)
    fila = nova
    -- continua no mesmo item que estava selecionado (a lista pode ter mudado de ordem)
    atual = 1
    for i, e in ipairs(fila) do if e.id == selecionado then atual = i break end end
end

-- Lugar na bolsa de uma unidade que PODE ir ao leilão. Antes pegava a primeira que achasse:
-- com duas peças iguais (uma presa a você, outra BoE livre) mandava a presa, e o leilão
-- respondia "Internal auction error". Com sufixo, prefere a peça do sufixo conferido.
local function LocalNaBolsa(id, sufixo)
    local nSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local info = C_Container and C_Container.GetContainerItemInfo
    local AH = C_AuctionHouse
    local reserva
    for bolsa = 0, 4 do
        for slot = 1, (nSlots(bolsa) or 0) do
            local i = info and info(bolsa, slot)
            if i and i.itemID == id and not i.isBound then
                local loc = ItemLocation:CreateFromBagAndSlot(bolsa, slot)
                local preso = C_Item and C_Item.IsBound and select(2, pcall(C_Item.IsBound, loc))
                if preso ~= true then
                    if not sufixo or sufixo == 0 or not (AH and AH.GetItemKeyFromItem) then return loc end
                    local ok, chave = pcall(AH.GetItemKeyFromItem, loc)
                    if ok and chave and (chave.itemSuffix or 0) == sufixo then return loc end
                    reserva = reserva or loc
                end
            end
        end
    end
    return reserva
end

-- ======================================================================================
-- Preço de AGORA, lido igual à aba "Browse" do leilão (a coluna Price que você vê):
-- busca pelo nome, pega o resultado com o mesmo itemID e usa o minPrice (preço POR UNIDADE).
-- O scan serve para montar a lista; o preço do anúncio vem SEMPRE desta conferência.
-- ======================================================================================
local VALIDADE = 30      -- segundos que um preço conferido vale para anunciar
local ESPERA = 4         -- segundos esperando a resposta do leilão
local consultando        -- { id, nome, t }

local ultimoPedido = {}  -- [id] = GetTime() da última busca pedida (evita repetir sem parar)

local function MandarBusca(id, tentativa)
    local AH = C_AuctionHouse
    if not (AH and AH.SendBrowseQuery) then return false end
    local nome = GetItemInfo(id)
    if not nome then return false end
    if AH.IsThrottledMessageSystemReady and not AH.IsThrottledMessageSystemReady() then
        -- leilão ocupado: tenta de novo em 1 s, no máximo 5 vezes (sem chamar mais nada)
        if (tentativa or 1) < 5 then
            C_Timer.After(1, function() MandarBusca(id, (tentativa or 1) + 1) end)
            return true
        end
        return false
    end
    local consulta = {
        searchString = nome,
        sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } },
        filters = {}, itemClassFilters = {},
    }
    local ok = pcall(AH.SendBrowseQuery, consulta)
    if ok then consultando = { id = id, nome = nome, t = GetTime() } end
    return ok
end

-- Uma busca por item. Sozinho: no máximo 1 a cada 30 s. Clique: no máximo 1 a cada 3 s.
-- Nunca redesenha o painel na hora (isso fazia um laço que travava o jogo).
function GPS:CotarItem(id, clique)
    if not id then return end
    local agora = GetTime()
    local ultimo = ultimoPedido[id]
    if ultimo and agora - ultimo < (clique and 3 or VALIDADE) then return end
    ultimoPedido[id] = agora
    if not MandarBusca(id) then
        cotacao[id] = { t = agora, falhou = true }
        return
    end
    C_Timer.After(ESPERA + 1, function()
        local c = cotacao[id]
        if not c or c.t < agora then
            cotacao[id] = { t = GetTime(), falhou = true } -- o leilão não respondeu: NÃO anuncia
            if consultando and consultando.id == id then consultando = nil end
        end
    end)
end

-- Lê os resultados da aba Browse (também quando VOCÊ busca algo na mão: aproveita o preço)
local function LerBrowse()
    local AH = C_AuctionHouse
    local lista = AH.GetBrowseResults and AH.GetBrowseResults() or {}
    local agora = GetTime()
    local achou = {}
    for _, r in ipairs(lista) do
        local id = r.itemKey and r.itemKey.itemID
        if id and r.minPrice and r.minPrice > 0 then
            local c = achou[id]
            if not c then c = { porSufixo = {}, t = agora, qtd = 0 }; achou[id] = c end
            if not c.preco or r.minPrice < c.preco then c.preco, c.meu = r.minPrice, r.containsOwnerItem end
            c.qtd = c.qtd + (r.totalQuantity or 0)
            -- cada sufixo ("of the Eagle") é uma linha própria no leilão, com preço próprio
            local suf = r.itemKey.itemSuffix or 0
            local ps = c.porSufixo[suf]
            if not ps or r.minPrice < ps.preco then
                c.porSufixo[suf] = { preco = r.minPrice, meu = r.containsOwnerItem, qtd = r.totalQuantity }
            end
        end
    end
    for id, c in pairs(achou) do cotacao[id] = c end
    -- a busca que o painel fez voltou sem esse item: ninguém anuncia ele agora
    if consultando and not achou[consultando.id] then
        local fullOk = not AH.HasFullBrowseResults or AH.HasFullBrowseResults()
        if fullOk then cotacao[consultando.id] = { t = agora, ninguem = true } end
    end
    if consultando and cotacao[consultando.id] and cotacao[consultando.id].t == agora then consultando = nil end
    GPS:AtualizarPainelScan()
end
function GPS:AUCTION_HOUSE_BROWSE_RESULTS_UPDATED() pcall(LerBrowse) end
function GPS:AUCTION_HOUSE_BROWSE_RESULTS_ADDED() pcall(LerBrowse) end
for _, e in ipairs({ "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "AUCTION_HOUSE_AUCTION_CREATED" }) do
    pcall(GPS.eventos.RegisterEvent, GPS.eventos, e)
end

-- Quanto sobra por unidade anunciando a "preco": 5% de taxa e o depósito (que se perde se não vender)
-- Líquido e duração do anúncio (a que compensa: ver GPS:EscolherDuracao)
local function Liquido(id, preco)
    local venda = select(11, GetItemInfo(id)) or 0
    local d, liq, dep, arriscado = GPS:EscolherDuracao(preco, venda)
    return liq or (math.floor(preco * 0.95) - math.max(1, math.floor(venda * 0.15))), venda, d, dep, arriscado
end

-- Devolve: preço, motivo, estado
--   estado nil        = preço certo (anúncio da mesma peça no leilão agora)
--   "incerto"         = tem preço, mas o motivo diz por que não dá para ter certeza (anuncia mesmo assim)
--   "fora"            = este item não está no leilão: só anuncia com o preço que você digitar
--   "conferindo" | "falhou" | "vencido" | "prejuizo"
PrecoDeAnuncio = function(f)
    local c = cotacao[f.id]
    if not c or GetTime() - c.t > VALIDADE then return nil, "conferindo o preço de agora no leilão...", "conferindo" end
    if c.falhou then return nil, "o leilão não respondeu. Clique para conferir de novo.", "falhou" end
    local preco, incerto, digitado
    local alvo = c
    if not c.ninguem and (f.sufixo or 0) ~= 0 and c.porSufixo then
        -- peça com sufixo: vale o anúncio do MESMO sufixo
        alvo = c.porSufixo[f.sufixo]
        if not alvo then alvo, incerto = c, "no leilão só tem esta peça com outro sufixo" end
    end
    if c.ninguem then
        preco, digitado = precoDigitado[f.id], true
        if not preco then
            return nil, "Este item não está no leilão. Digite o preço abaixo e anuncie.", "fora"
        end
    elseif alvo.meu then
        preco = alvo.preco          -- o mais barato é o seu: empata, não se rebaixa
        incerto = incerto or "o anúncio mais barato é o seu"
    else
        preco = alvo.preco - 1      -- 1 cobre abaixo do mais barato de agora
    end
    if preco <= 0 then return nil, "sem preço", "prejuizo" end
    local liquido, venda, duracao, deposito, arriscado = Liquido(f.id, preco)
    f.duracao = duracao
    if not duracao then
        return nil, string.format("a %s não vale: o vendedor paga %s e o leilão deixaria %s", Ouro(preco), Ouro(venda), Ouro(math.max(0, liquido))), "prejuizo"
    end
    if digitado then return preco, "preço digitado por você (ninguém vende esta peça agora)", "incerto" end
    if f.custo and f.custo > 0 and liquido <= f.custo then
        return nil, string.format("a %s você recebe %s, menos do que pagou (%s)", Ouro(preco), Ouro(liquido), Ouro(f.custo)), "prejuizo"
    end
    local normal = GPS.PrecoNormal and GPS:PrecoNormal(f.id)
    if normal and preco < normal * 0.75 and not incerto then
        return nil, string.format("a %s está mais de 25%% abaixo do normal (%s): espere subir", Ouro(preco), Ouro(normal)), "prejuizo"
    end
    if arriscado then
        incerto = incerto or string.format("só compensa se vender: anúncio de 12 h com depósito de %s, que volta se vender (o vendedor paga %s)",
            Ouro(deposito), Ouro(venda))
    end
    if GPS.ForaDoNormal and GPS:ForaDoNormal(f.id, preco) then
        incerto = incerto or string.format("muito acima do normal (%s): pode não vender", Ouro(normal or 0))
    elseif (alvo.qtd or 0) <= 1 and not normal then
        incerto = incerto or "só 1 anúncio no leilão e sem histórico para comparar"
    end
    if incerto then return preco, incerto, "incerto" end
    return preco
end

-- Estado para o ícone da linha: o da conferência de agora, ou o do scan enquanto não confere
local function EstadoDaLinha(f)
    local preco, motivo, estado = PrecoDeAnuncio(f)
    if estado == "conferindo" or estado == "falhou" then
        if f.fora then return "fora", "Este item não está no leilão (último scan)." end
        if f.incerto then return "incerto", "Não tenho certeza do preço: " .. f.incerto .. "." end
        return nil
    end
    if estado == "fora" then return "fora", "Este item não está no leilão." end
    if estado == "incerto" then return "incerto", "Não tenho certeza do preço: " .. motivo .. "." end
    return estado, motivo
end
function GPS:EstadoDaLinhaDe(f) return EstadoDaLinha(f) end
-- Preço conferido ao vivo nos últimos 5 min (para a dica do item): preço, hora (do servidor), ninguém vende
function GPS:CotacaoRecente(id)
    local c = cotacao[id]
    if not c or c.falhou or GetTime() - c.t > 300 then return nil end
    local quando = self:Agora() - math.floor(GetTime() - c.t)
    if c.ninguem then return nil, quando, true end
    return c.preco, quando, false
end
function GPS:ItemDaFila(i) return fila[i] end
local ICONE_ESTADO = {
    incerto = "Interface\\RAIDFRAME\\ReadyCheck-Waiting",
    fora = "Interface\\RAIDFRAME\\ReadyCheck-NotReady",
}

-- Scan novo: esquece tudo que veio de scans anteriores (itens lembrados, descartados e preços
-- conferidos) e a lista é montada do zero com o scan de agora.
function GPS:ZerarPainelDoScan()
    wipe(lembrados); wipe(descartados); wipe(cotacao); wipe(tentativas); wipe(ultimoPedido)
    fila, atual = {}, 1
    if self.painelScan then self.painelScan.filaMontada = nil; self.painelScan.campo.id = nil end
end

function GPS:PrecoDeAnuncioDe(f) return PrecoDeAnuncio(f) end
function GPS:CotacaoDe(id) local c = cotacao[id]; return c and GetTime() - c.t <= 30 and c or nil end

-- "12g 50s", "12.5" (= 12g 50s), "80s", "1g 2s 3c" -> cobre (nil se não entendeu)
local function LerPreco(texto)
    texto = (texto or ""):lower():gsub(",", ".")
    if texto:find("[gsc]") then
        local total, achou = 0, false
        for n, u in texto:gmatch("([%d%.]+)%s*([gsc])") do
            local v = tonumber(n)
            if v then
                achou = true
                total = total + v * (u == "g" and 10000 or u == "s" and 100 or 1)
            end
        end
        return achou and total > 0 and math.floor(total + 0.5) or nil
    end
    local v = tonumber(texto)
    return v and v > 0 and math.floor(v * 10000 + 0.5) or nil
end
local function TextoDoPreco(cobre)
    local g, sv, c = math.floor(cobre / 10000), math.floor(cobre % 10000 / 100), cobre % 100
    local t = {}
    if g > 0 then t[#t + 1] = g .. "g" end
    if sv > 0 then t[#t + 1] = sv .. "s" end
    if c > 0 or #t == 0 then t[#t + 1] = c .. "c" end
    return table.concat(t, " ")
end
function GPS:DigitarPreco(id, texto) precoDigitado[id] = LerPreco(texto) end

function GPS:EscolherParaAnunciar(i)
    atual = i
    local f = fila[atual]
    if f then self:CotarItem(f.id) end
    self:AtualizarPainelScan()
end

function GPS:PularAnuncio()
    if #fila == 0 then return end
    atual = atual % #fila + 1
    self:EscolherParaAnunciar(atual)
end

-- Um clique = um anúncio (o jogo exige o clique)
function GPS:AnunciarAtual()
    local f = fila[atual]
    if not f then return end
    local preco, motivo, estado = PrecoDeAnuncio(f)
    if not preco then
        if estado == "fora" then
            local campo = self.painelScan and self.painelScan.campo
            if campo and campo:IsShown() then campo:SetFocus() end
            self:Print((select(2, GetItemInfo(f.id)) or "item") .. ": não está no leilão. Digite o preço no campo e clique em Anunciar.")
            return
        end
        if estado == "prejuizo" then
            -- com o preço de AGORA não compensa: sai da lista até o próximo scan
            self:Print((select(2, GetItemInfo(f.id)) or "item") .. ": " .. motivo .. ". Tirei da lista.")
            descartados[f.id] = { motivo = motivo, t = GetTime() }
            table.remove(fila, atual)
            if atual > #fila then atual = 1 end
            if fila[atual] then self:CotarItem(fila[atual].id) end
            self:AtualizarPainelScan()
        else
            self:CotarItem(f.id, true) -- clique: pergunta de novo (no máximo 1 a cada 3 s)
        end
        return
    end
    local loc = LocalNaBolsa(f.id, f.sufixo)
    if not loc then
        self:Print("não achei " .. (GetItemInfo(f.id) or "o item") .. " sem vínculo na bolsa (a peça presa a você não vai ao leilão).")
        MontarFila(); return
    end
    local ok, erro = pcall(function()
        local tipo = C_AuctionHouse.GetItemCommodityStatus and C_AuctionHouse.GetItemCommodityStatus(loc)
        if tipo == Enum.ItemCommodityStatus.Commodity then
            C_AuctionHouse.PostCommodity(loc, f.duracao or DURACAO, f.qtd, preco)
        else
            -- itens que não empilham: um anúncio por clique
            C_AuctionHouse.PostItem(loc, f.duracao or DURACAO, 1, nil, preco)
            f.qtd = math.max(0, f.qtd - 1) -- a lista é refeita quando o anúncio é criado
        end
    end)
    if not ok then self:Print("o leilão recusou o anúncio: " .. tostring(erro)); return end
    self:Print(string.format("anunciado: %s a %s cada (%d h).", select(2, GetItemInfo(f.id)) or "item", Ouro(preco),
        GPS:HorasDaDuracao(f.duracao or DURACAO)))
    cotacao[f.id] = nil; ultimoPedido[f.id] = nil -- o próximo anúncio do mesmo item confere de novo
end

function GPS:AUCTION_HOUSE_AUCTION_CREATED()
    -- terminou um anúncio: refaz a lista (as quantidades mudam) e confere o próximo
    if self.InvalidarVendas then self:InvalidarVendas() end
    C_Timer.After(0.5, function()
        MontarFila()
        local f = fila[atual]
        if f then GPS:CotarItem(f.id) end
        GPS:AtualizarPainelScan()
    end)
end

----------------------------------------------------------------------
-- Desenho
----------------------------------------------------------------------

function GPS:AtualizarPainelScan()
    local p = self.painelScan
    if not p or not p:IsShown() then return end
    local idade = self:IdadeDoScan()
    local espera = self:EsperaDoScan()
    local fase = self.escaneando and self.scanFase

    -- Status e botão
    local luz, status, status2
    p.pulsar = false
    if fase then
        local etapa = self.scanEtapa
        luz, status = "Interface\\COMMON\\Indicator-Yellow", Cor(1, 0.82, 0.2, etapa and string.format("Etapa %d de 4", etapa) or "Escaneando...")
        if fase == "lendo" and (self.scanTotal or 0) > 0 then
            status2 = string.format("lendo anúncios: %d de %d", self.scanLidos, self.scanTotal)
        elseif fase == "calculando" then
            status2 = string.format("calculando preços: %d de %d itens", self.scanLidos or 0, self.scanTotal or 0)
        elseif fase == "giro" then
            status2 = "vendas por hora"
        elseif fase == "listas" then
            status2 = "atualizando as listas"
        else
            local esperando = GPSProfissaoDB.ultimoPedidoScan and (time() - GPSProfissaoDB.ultimoPedidoScan) or 0
            status2 = string.format("esperando o servidor mandar a lista (%d s)", esperando)
        end
        p.botao.dica = (fase == "aguardando" or fase == "lendo")
            and "Espere a etapa 1 terminar com a Casa de Leilões aberta: assim o scan vem completo, para você e para quem recebe os seus preços."
            or "A lista já foi lida: pode fechar a Casa de Leilões, o addon termina sozinho."
    elseif not idade then
        luz, status, status2 = "Interface\\COMMON\\Indicator-Red", Cor(1, 0.4, 0.35, "Sem scan"), "clique em Escanear leilão"
        p.pulsar = espera <= 0
    elseif idade < FRESCO_MIN then
        luz, status = "Interface\\COMMON\\Indicator-Green", Cor(0.3, 0.95, 0.4, "Preços em dia")
        status2 = Tempo(idade) .. (espera > 0 and string.format(" • novo scan em %d:%02d", math.floor(espera / 60), espera % 60) or "")
    else
        luz, status, status2 = "Interface\\COMMON\\Indicator-Yellow", Cor(1, 0.82, 0.2, "Preços antigos"), Tempo(idade) .. " • escaneie de novo"
        p.pulsar = espera <= 0
    end
    -- Alguém da guilda/amigos escaneou há pouco (e depois de você): os preços já chegaram,
    -- não precisa escanear (ninguém é obrigado a nada; é só para não gastar a espera à toa)
    if not fase and self.UltimoScanDaRede then
        local quem, t = self:UltimoScanDaRede()
        local agora = self:Agora()
        if quem and agora - t < 30 * 60 and (not idade or agora - t < idade) then
            luz, status = "Interface\\COMMON\\Indicator-Green", Cor(0.3, 0.95, 0.4, "Preços em dia")
            status2 = string.format("scan de %s há %d min • não precisa escanear", quem, math.max(1, math.floor((agora - t) / 60)))
            p.pulsar = false
        end
    end
    p.luz:SetTexture(luz)
    p.status:SetText(status)
    p.status2:SetText(status2 or "")
    if fase then
        -- aviso no próprio botão: até a etapa 1 terminar, o leilão precisa ficar aberto;
        -- depois o addon termina sozinho (e manda os preços para a guilda e os amigos)
        p.botao:Disable()
        if fase == "aguardando" or fase == "lendo" then
            p.botao:SetText("Escaneando... |cffffd100não feche o leilão ainda|r")
        else
            p.botao:SetText("Calculando... |cff4dff66já pode fechar o leilão|r")
        end
    elseif espera > 0 then
        p.botao:Disable(); p.botao:SetText(string.format("Aguarde %d:%02d", math.floor(espera / 60), espera % 60))
    else
        p.botao:Enable(); p.botao:SetText("Escanear leilão")
    end

    -- Barrinha: progresso do scan, ou a espera de 15 min
    if (fase == "lendo" or fase == "calculando") and (self.scanTotal or 0) > 0 then
        -- barra única para as etapas: ler = 0-60%, calcular = 60-95%, resto = 95-100%
        local f = self.scanLidos / self.scanTotal
        local v = fase == "lendo" and f * 0.6 or (0.6 + f * 0.35)
        p.barra:Show(); p.barra:SetStatusBarColor(1, 0.82, 0); p.barra:SetValue(v)
    elseif fase == "giro" or fase == "listas" then
        p.barra:Show(); p.barra:SetStatusBarColor(1, 0.82, 0); p.barra:SetValue(fase == "giro" and 0.96 or 0.99)
    elseif fase then
        p.barra:Show(); p.barra:SetStatusBarColor(1, 0.82, 0); p.barra:SetValue(0.05)
    elseif espera > 0 then
        p.barra:Show(); p.barra:SetStatusBarColor(0.4, 0.73, 1); p.barra:SetValue(1 - espera / 900)
    else
        p.barra:Hide()
    end

    -- Gaveta (durante o scan não recalcula nem consulta o leilão: deixa o scan com o jogo todo)
    if self.escaneando or (fase and fase ~= "pronto" and fase ~= "falhou") then
        p:SetHeight(p:GetHeight())
        return
    end
    -- só remonta a lista quando o "Vender agora" foi recalculado (bolsa, scan, anúncio)
    local versao = GPS.VendasDoInventario and GPS:VendasDoInventario()
    if not p.filaMontada or p.versaoVendas ~= versao then
        MontarFila()
        p.filaMontada, p.versaoVendas = GetTime(), versao
        if fila[atual] and not cotacao[fila[atual].id] then self:CotarItem(fila[atual].id) end -- 1x a cada 30 s no máximo
    end
    local total = 0
    for _, f in ipairs(fila) do total = total + (f.valor or 0) end
    p.total:SetText(#fila > 0 and ("|cff4dff66~" .. Ouro(total) .. "|r") or "")
    local n = math.min(#fila, LINHAS_G)
    for i, l in ipairs(p.linhas) do
        local f = fila[i]
        if f then
            local nome, _, _, _, _, _, _, _, _, icone = GetItemInfo(f.id)
            l.id, l.indice = f.id, i
            l.icone:SetTexture(icone or GPS:IconeItem(f.id))
            l.nome:SetText((nome or GPS:NomeDoItem(f.id)) .. " |cffaaaaaax" .. f.qtd .. "|r")
            -- preço conferido agora (branco) ou, enquanto não confere, o do scan (cinza, só referência)
            local preco = PrecoDeAnuncio(f)
            local est = EstadoDaLinha(f)
            if preco then l.valor:SetText(Ouro(preco))
            elseif est == "fora" then l.valor:SetText("|cffff6060não está no leilão|r")
            else l.valor:SetText("|cff888888" .. Ouro(f.unit or 0) .. "|r") end
            if ICONE_ESTADO[est] then l.estado:SetTexture(ICONE_ESTADO[est]); l.estado:Show() else l.estado:Hide() end
            if i == atual then l.fundo:SetColorTexture(1, 0.82, 0, 0.16) else l.fundo:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.03 or 0) end
            l:Show()
        else
            l.id, l.indice = nil, nil
            l:Hide()
        end
    end
    p.vazio:SetShown(#fila == 0)
    p.vazio:SetText(idade and "Nada na bolsa dá lucro no leilão agora.\n|cff999999Itens no banco não entram (pegue-os antes). O que vale mais no vendedor fica para a venda automática.|r"
        or "Escaneie para ver o que vale anunciar.")

    -- Botão de anunciar
    local y = Y_LISTA - (n > 0 and n * ALT_L or (p.vazio:GetStringHeight() + 6)) - 8
    -- campo de preço só para item que não está no leilão
    local sel = fila[atual]
    local estSel
    if sel then estSel = select(3, PrecoDeAnuncio(sel)) end
    local ninguem = sel and cotacao[sel.id] and cotacao[sel.id].ninguem
    local mostrarCampo = sel and (estSel == "fora" or (sel.fora and estSel == "conferindo")
        or (ninguem and estSel == "incerto"))
    local campo = p.campo
    if mostrarCampo then
        if campo.id ~= sel.id then
            campo.id = sel.id
            -- já vem com o último preço real desta peça (se ela já apareceu à venda); você confere e muda
            local inicial = precoDigitado[sel.id] or sel.ultimoReal
            if inicial and not precoDigitado[sel.id] then precoDigitado[sel.id] = inicial end
            campo:SetText(inicial and TextoDoPreco(inicial) or "")
        end
        campo:ClearAllPoints()
        campo:SetPoint("TOPLEFT", p, "TOPLEFT", 10 + 130, y - 2)
        campo:Show(); campo.rotulo:Show(); campo.ajuda:Show()
        y = y - 32
    else
        campo:Hide(); campo.rotulo:Hide(); campo.ajuda:Hide()
        if campo:HasFocus() then campo:ClearFocus() end
        campo.id = nil
    end
    p.anunciar:ClearAllPoints()
    p.anunciar:SetPoint("TOPLEFT", 10, y)
    p.pular:ClearAllPoints()
    p.pular:SetPoint("LEFT", p.anunciar, "RIGHT", 4, 0)
    p.aviso:ClearAllPoints()
    p.aviso:SetPoint("TOPLEFT", p.anunciar, "BOTTOMLEFT", 0, -4)
    p.aviso:SetPoint("RIGHT", p, "RIGHT", -10, 0)
    local f = fila[atual]
    if f then
        local preco, motivo, estado = PrecoDeAnuncio(f)
        -- Preço vencido NÃO é buscado de novo sozinho (para não mexer na sua aba Browse a cada
        -- 30 s): o botão vira "Conferir preço" e um clique busca de novo.
        local buscando = consultando and consultando.id == f.id and GetTime() - consultando.t < ESPERA + 1
        if estado == "conferindo" and not buscando and cotacao[f.id] then
            estado, motivo = "vencido", "o preço conferido tem mais de 30 s. Clique para conferir de novo."
        end
        p.anunciar:SetText(preco and string.format("Anunciar %d a %s", f.qtd, Ouro(preco))
            or (estado == "prejuizo" and "Tirar da lista") or (estado == "falhou" and "Conferir de novo")
            or (estado == "vencido" and "Conferir preço") or (estado == "fora" and "Digite o preço")
            or "Conferindo preço...")
        p.anunciar:Enable()
        p.pular:Enable()
        if estado == "incerto" then
            p.aviso:SetText("|TInterface\\RAIDFRAME\\ReadyCheck-Waiting:14:14|t |cffffd100Não tenho certeza do preço:|r " .. (motivo or ""))
        elseif estado == "fora" then
            p.aviso:SetText("|TInterface\\RAIDFRAME\\ReadyCheck-NotReady:14:14|t |cffff6060Este item não está no leilão.|r Digite o preço acima"
                .. (f.ultimoReal and " (veio com o último preço real visto)." or " (ele nunca apareceu à venda nos seus scans)."))
        else
            p.aviso:SetText(preco and "1 clique = 1 anúncio, 1c abaixo do mais barato de AGORA." or (motivo or ""))
        end
    else
        p.anunciar:SetText("Anunciar")
        p.anunciar:Disable()
        p.pular:Disable()
        p.aviso:SetText("")
    end
    local ah = JanelaDoLeilao()
    local minimo = ah and math.floor(ah:GetHeight() / 2) or 0
    p:SetHeight(math.max(-y + 32 + 6 + p.aviso:GetStringHeight() + 18, minimo))
end

function GPS:MostrarPainelScan()
    if GPSProfissaoDB and GPSProfissaoDB.semPainelScan then return end
    if not self.UI then return end
    self.painelScan = self.painelScan or CriarPainel()
    local p = self.painelScan
    self.scanPainelFechado = nil
    -- A janela do leilão pode aparecer um instante depois do evento
    C_Timer.After(0.1, function()
        if not GPS.leilaoAberto then return end
        p:ClearAllPoints()
        local ah = JanelaDoLeilao()
        if ah then
            -- grudado na Casa de Leilões (as molduras se encostam, sem espaço)
            p:SetPoint("TOPLEFT", ah, "TOPRIGHT", -2, 0)
        else
            p:SetPoint("RIGHT", UIParent, "RIGHT", -40, 60)
        end
        p:Show()
        GPS:AtualizarPainelScan()
    end)
end

function GPS:EsconderPainelScan()
    if self.painelScan then self.painelScan:Hide() end
end

-- Se a janela do leilão for carregada depois (addon da Blizzard sob demanda), garante o painel
function GPS:OutroAddonCarregado(nome)
    if nome ~= "Blizzard_AuctionHouseUI" and nome ~= "Blizzard_AuctionUI" then return end
    for _, n in ipairs({ "AuctionHouseFrame", "AuctionFrame" }) do
        local f = _G[n]
        if f and not f.gpsGancho then
            f.gpsGancho = true
            f:HookScript("OnShow", function()
                GPS.leilaoAberto = true
                GPS:MostrarPainelScan()
            end)
            f:HookScript("OnHide", function() GPS:EsconderPainelScan() end)
        end
    end
end
-- Caso a janela já exista (outro addon carregou antes)
GPS:OutroAddonCarregado("Blizzard_AuctionHouseUI")
GPS:OutroAddonCarregado("Blizzard_AuctionUI")
