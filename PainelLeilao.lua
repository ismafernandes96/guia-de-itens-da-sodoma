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

local LARGURA_C = 300
local LINHAS_G = 10
local ICONE = "Interface\\AddOns\\GPSProfissao\\Icone\\GPSProfissao"
local DURACAO = 3 -- a mais longa (o lucro já conta o depósito dela)

local function Ouro(v) return GPS:Ouro(v) end

local function CriarPainel()
    local UI = GPS.UI
    local COR = UI.Cores()
    local M = 10
    local p = CreateFrame("Frame", "GPSProfissaoPainelScan", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    p:SetWidth(LARGURA_C)
    p:SetFrameStrata("HIGH")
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
    p.icone:SetSize(16, 16)
    p.icone:SetPoint("TOPLEFT", 8, -3)
    p.icone:SetTexture(ICONE)
    p.nome = cab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    p.nome:SetPoint("TOP", 0, -5)
    p.nome:SetText("Sodoma")
    -- Status (luz + texto) logo abaixo do título
    p.luz = cab:CreateTexture(nil, "OVERLAY")
    p.luz:SetSize(10, 10)
    p.luz:SetPoint("TOPLEFT", M, -32)
    p.status = cab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    p.status:SetPoint("LEFT", p.luz, "RIGHT", 4, 0)
    p.status:SetPoint("RIGHT", p, "RIGHT", -M, 0)
    p.status:SetJustifyH("LEFT")
    p.status2 = cab:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    p.status2:SetPoint("TOPLEFT", p.luz, "BOTTOMLEFT", 0, -3)
    p.status2:SetPoint("RIGHT", p, "RIGHT", -M, 0)
    p.status2:SetJustifyH("LEFT")

    -- Botão vermelho de scan (igual ao "Search" do leilão)
    p.botao = UI.Botao(p, "Escanear leilão", LARGURA_C - 2 * M, 24)
    p.botao:SetPoint("TOPLEFT", M, -62)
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
    p.barra:SetPoint("TOPLEFT", M, -90)
    p.barra:SetPoint("TOPRIGHT", -M, -90)
    p.barra:SetFrameLevel(p.topo)
    p.barra:SetHeight(4)
    p.barra:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    p.barra:SetStatusBarColor(1, 0.82, 0)
    p.barra:SetMinMaxValues(0, 1)
    p.barra.fundo = p.barra:CreateTexture(nil, "BACKGROUND")
    p.barra.fundo:SetAllPoints()
    p.barra.fundo:SetColorTexture(1, 1, 1, 0.08)

    -- Gaveta
    p.titulo = cab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    p.titulo:SetPoint("TOPLEFT", M, -100)
    p.titulo:SetText("Para anunciar agora")
    p.total = cab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    p.total:SetPoint("TOPRIGHT", -M, -100)
    p.linhas = {}
    for i = 1, LINHAS_G do
        local l = CreateFrame("Button", nil, p)
        l:SetHeight(20)
        l:SetFrameLevel(p.topo)
        l:SetPoint("TOPLEFT", M, -114 - (i - 1) * 21)
        l:SetPoint("TOPRIGHT", -M, -114 - (i - 1) * 21)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetAllPoints()
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(18, 18)
        l.icone:SetPoint("LEFT", 1, 0)
        l.nome = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        l.nome:SetPoint("LEFT", l.icone, "RIGHT", 4, 0)
        l.nome:SetPoint("RIGHT", -96, 0)
        l.nome:SetJustifyH("LEFT")
        l.nome:SetWordWrap(false)
        l.valor = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        l.valor:SetPoint("RIGHT", -2, 0)
        l.valor:SetJustifyH("RIGHT")
        l:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        l:SetScript("OnEnter", function(s)
            if not s.id then return end
            GameTooltip:SetOwner(s, "ANCHOR_LEFT")
            GameTooltip:SetItemByID(s.id)
            local f = s.indice and fila[s.indice]
            if f then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("|cff33ccffGuia de Itens da Sodoma|r")
                local preco = select(1, GPS:PrecoDeAnuncioDe(f))
                local c = GPS:CotacaoDe(f.id)
                if c and c.preco then
                    GameTooltip:AddDoubleLine("Mais barato agora:", Ouro(c.preco), 1, 0.82, 0, 1, 1, 1)
                elseif c and c.semResposta then
                    GameTooltip:AddDoubleLine("Mais barato agora:", "ninguém anuncia", 1, 0.82, 0, 0.8, 0.8, 0.8)
                end
                GameTooltip:AddDoubleLine("Anunciar a:", preco and (Ouro(preco) .. " cada") or "conferindo...", 1, 0.82, 0, 1, 1, 1)
                if f.recebe and f.recebe > 0 then
                    GameTooltip:AddDoubleLine("Você recebe:", Ouro(math.floor(f.recebe)) .. " cada", 1, 0.82, 0, 0.3, 1, 0.4)
                end
                if f.vendedor and f.vendedor > 0 then
                    GameTooltip:AddDoubleLine("No vendedor daria:", Ouro(math.floor(f.vendedor)) .. " cada", 1, 0.82, 0, 0.8, 0.8, 0.8)
                end
                if f.porDia then GameTooltip:AddDoubleLine("Vende por dia:", "~" .. math.floor(f.porDia), 1, 0.82, 0, 1, 1, 1) end
                if f.origem then GameTooltip:AddLine("Seus: " .. f.origem, 0.8, 0.8, 0.8, true) end
                GameTooltip:AddLine("Clique para escolher; depois \"Anunciar\".", 0.6, 0.6, 0.6, true)
            end
            GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        l:SetScript("OnClick", function(s) if s.indice then GPS:EscolherParaAnunciar(s.indice) end end)
        p.linhas[i] = l
    end
    p.vazio = cab:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    p.vazio:SetPoint("TOPLEFT", M, -116)
    p.vazio:SetPoint("RIGHT", -M, 0)
    p.vazio:SetJustifyH("LEFT")

    -- Botão de anunciar (um clique = um anúncio) e "pular"
    p.anunciar = UI.Botao(p, "Anunciar", LARGURA_C - 2 * M - 54, 26)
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
    p.pular = UI.Botao(p, "Pular", 50, 26)
    p.pular:SetFrameLevel(p.topo)
    p.pular:SetScript("OnClick", function() GPS:PularAnuncio() end)
    p.aviso = cab:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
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
    local preco, motivo, suspeito = PrecoDeAnuncio(e)
    if preco or suspeito then return true end -- suspeito: fica na lista e confere de novo
    local c = cotacao[e.id]
    if not c or GetTime() - c.t > 60 then
        -- ainda não conferido: decide pelo preço do scan
        local unit = GPS.PrecoDeVendaSeguro and GPS:PrecoDeVendaSeguro(e.id)
        if not unit then return true end
        local venda = select(11, GetItemInfo(e.id)) or 0
        local liquido = math.floor(unit * 0.95) - math.max(1, math.floor(venda * 0.60))
        if liquido <= venda then return false, "o vendedor paga mais" end
        if liquido <= (e.custo or 0) then return false, "daria prejuízo" end
        return true
    end
    return false, motivo
end

local function MontarFila()
    local nova, vistos = {}, {}
    for _, it in ipairs(GPS.VendasDoInventario and GPS:VendasDoInventario() or {}) do
        if it.onde == "leilao" and (it.bolsa or 0) > 0 then
            local porDia = GPS.VendaPorDia and GPS:VendaPorDia(it.id)
            -- vende aos poucos: no máximo o que vende num dia (se o addon souber)
            local qtd = it.bolsa
            if porDia and porDia >= 1 then qtd = math.min(qtd, math.max(1, porDia)) end
            local e = { id = it.id, qtd = qtd, unit = it.unit, custo = it.custo or 0,
                valor = it.leilao * qtd / math.max(1, it.qtd), recebe = it.leilao / math.max(1, it.qtd),
                vendedor = it.vendedor and it.vendedor / math.max(1, it.qtd) or 0, porDia = porDia,
                origem = it.origemTexto }
            local d = descartados[it.id]
            if d and GetTime() - d.t < 1800 then
                vistos[it.id] = true -- conferido há pouco e não dava lucro: fica de fora
            else
                table.insert(nova, e)
                vistos[it.id] = true
                lembrados[it.id] = { e = e, t = GetTime() }
            end
        end
    end
    for id, l in pairs(lembrados) do
        if not vistos[id] then
            local n = NaBolsa(id)
            -- só continua se ainda der lucro com o preço mais recente (scan ou conferência)
            if n > 0 and GetTime() - l.t < 3600 and AindaDaLucro(l.e) then
                l.e.qtd = math.min(l.e.qtd, n)
                table.insert(nova, l.e)
            else
                lembrados[id] = nil
            end
        end
    end
    for i = #nova, 1, -1 do
        local ok, motivo = AindaDaLucro(nova[i])
        if not ok then
            descartados[nova[i].id] = { motivo = motivo, t = GetTime() }
            lembrados[nova[i].id] = nil
            table.remove(nova, i)
        end
    end
    table.sort(nova, function(a, b) return (a.valor or 0) > (b.valor or 0) end)
    fila = nova
    if atual > #fila then atual = 1 end
end

local function LocalNaBolsa(id)
    local nSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local idDo = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
    for bolsa = 0, 4 do
        for slot = 1, (nSlots(bolsa) or 0) do
            if idDo(bolsa, slot) == id then return ItemLocation:CreateFromBagAndSlot(bolsa, slot) end
        end
    end
end

-- Pergunta ao leilão o preço de agora (não precisa de clique)
function GPS:CotarItem(id, repeticao)
    if not (C_AuctionHouse and C_AuctionHouse.SendSearchQuery and C_AuctionHouse.MakeItemKey) then return end
    local chave = C_AuctionHouse.MakeItemKey(id)
    local ordem = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }
    pcall(C_AuctionHouse.SendSearchQuery, chave, ordem, true)
    -- Sem resposta em 3 s: pergunta de novo (até 3 vezes). Só depois disso conclui que ninguém
    -- mais anuncia esse item (o leilão não manda aviso quando a busca vem vazia).
    if not repeticao and tentativas[id] then return end -- já tem uma conferência em andamento
    local pedido = GetTime()
    tentativas[id] = (tentativas[id] or 0) + 1
    C_Timer.After(3, function()
        local c = cotacao[id]
        if c and c.t >= pedido then tentativas[id] = nil return end
        if (tentativas[id] or 0) < 3 then
            GPS:CotarItem(id, true)
        else
            tentativas[id] = nil
            cotacao[id] = { t = GetTime(), semResposta = true }
            if GPS.painelScan then GPS.painelScan.filaMontada = nil end
            GPS:AtualizarPainelScan()
        end
    end)
end

local function LerCotacao(id, chaveEvento)
    local AH = C_AuctionHouse
    local menor, meu
    local nC = AH.GetNumCommoditySearchResults and AH.GetNumCommoditySearchResults(id) or 0
    if nC > 0 then
        if AH.HasFullCommoditySearchResults and not AH.HasFullCommoditySearchResults(id) and AH.RequestMoreCommoditySearchResults then
            AH.RequestMoreCommoditySearchResults(id) -- chega outro aviso com o resto e o preço é relido
        end
        -- percorre TODOS os anúncios e fica com o menor preço (não confia na ordem que o servidor manda)
        for i = 1, nC do
            local r = AH.GetCommoditySearchResultInfo(id, i)
            if r and r.unitPrice and r.unitPrice > 0 then
                local soMeus = r.numOwnerItems and r.quantity and r.numOwnerItems >= r.quantity
                if soMeus then
                    if not meu or r.unitPrice < meu then meu = r.unitPrice end
                elseif not menor or r.unitPrice < menor then
                    menor = r.unitPrice
                end
            end
        end
    else
        -- usa a chave exata que o leilão mandou (ela pode ter nível/sufixo diferente da que pedimos)
        local chave = chaveEvento or AH.MakeItemKey(id)
        local n = AH.GetNumItemSearchResults and AH.GetNumItemSearchResults(chave) or 0
        if n > 0 and AH.HasFullItemSearchResults and not AH.HasFullItemSearchResults(chave) and AH.RequestMoreItemSearchResults then
            AH.RequestMoreItemSearchResults(chave) -- idem: relê quando o resto chegar
        end
        -- Referência: o mais barato por unidade no scan de agora
        local ps = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
        local ref = ps and ps.min and math.min(ps.min, ps.b or ps.min)
        for i = 1, n do
            local r = AH.GetItemSearchResultInfo(chave, i)
            -- Neste servidor o "buyoutAmount" de um anúncio com várias unidades já vem POR UNIDADE
            -- (dividir pela quantidade dava metade do preço). Se vier o total, a divisão é a
            -- que bate com o scan; na dúvida, fica o preço por unidade como veio.
            local preco = r and r.buyoutAmount
            local q = r and r.quantity or 1
            if preco and q > 1 and ref and ref > 0 then
                local dividido = math.floor(preco / q)
                if math.abs(math.log(dividido / ref)) < math.abs(math.log(preco / ref)) then preco = dividido end
            end
            if preco and preco > 0 then
                if r.containsOwnerItem then
                    if not meu or preco < meu then meu = preco end
                elseif not menor or preco < menor then
                    menor = preco
                end
            end
        end
    end
    cotacao[id] = { preco = menor, meu = meu, t = GetTime() }
    if GPS.painelScan then GPS.painelScan.filaMontada = nil end -- refaz a lista com o preço de agora
    GPS:AtualizarPainelScan()
end

function GPS:COMMODITY_SEARCH_RESULTS_UPDATED(id) pcall(LerCotacao, id) end
function GPS:ITEM_SEARCH_RESULTS_UPDATED(chave) if type(chave) == "table" and chave.itemID then pcall(LerCotacao, chave.itemID, chave) end end
for _, e in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_AUCTION_CREATED" }) do
    pcall(GPS.eventos.RegisterEvent, GPS.eventos, e)
end

-- Preço que o botão vai usar agora: 1c abaixo do mais barato de outra pessoa; se só existe anúncio seu, o mesmo preço
PrecoDeAnuncio = function(f)
    local c = cotacao[f.id]
    if not c or GetTime() - c.t > 60 then return nil, "conferindo o preço..." end
    -- Preço do anúncio = 1 cobre abaixo do anúncio MAIS BARATO de outra pessoa AGORA.
    -- Se só existe anúncio seu: o mesmo preço do seu. Se ninguém anuncia: o preço justo do scan
    -- (nunca o mais barato antigo, que já foi vendido).
    local preco
    if c.preco then
        preco = c.preco - 1
    elseif c.meu then
        preco = c.meu
    else
        local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[f.id]
        preco = math.max(f.unit or 0, p and p.min or 0)
    end
    if not preco or preco <= 0 then return nil, "sem preço" end
    -- Conferência final com o scan de agora: se o "mais barato agora" ficou muito abaixo do
    -- mais barato do scan, algo está errado (ou alguém derrubou o preço): não anuncia sozinho.
    local ps = GPSProfissaoDB.precos and GPSProfissaoDB.precos[f.id]
    local ref = ps and ps.min and math.min(ps.min, ps.b or ps.min)
    if ref and ref > 0 and ps.t and GPS:Agora() - ps.t < 1800 and preco < ref * 0.6 then
        return nil, string.format("o leilão mostra %s, bem abaixo do scan (%s): confira antes", Ouro(preco + 1), Ouro(ref)), true
    end
    local venda = select(11, GetItemInfo(f.id)) or 0
    local liquido = math.floor(preco * 0.95) - math.max(1, math.floor(venda * 0.60))
    if liquido <= venda then return nil, "o preço caiu: vale mais no vendedor" end
    if liquido <= f.custo then return nil, "o preço caiu: daria prejuízo" end
    local normal = GPS.PrecoNormal and GPS:PrecoNormal(f.id)
    if normal and preco < normal * 0.75 then return nil, "preço 25% abaixo do normal: espere" end
    return preco
end

-- Scan novo: esquece tudo que veio de scans anteriores (itens lembrados, descartados e preços
-- conferidos) e a lista é montada do zero com o scan de agora.
function GPS:ZerarPainelDoScan()
    wipe(lembrados); wipe(descartados); wipe(cotacao); wipe(tentativas)
    fila, atual = {}, 1
    if self.painelScan then self.painelScan.filaMontada = nil end
end

function GPS:PrecoDeAnuncioDe(f) return PrecoDeAnuncio(f) end
function GPS:CotacaoDe(id) local c = cotacao[id]; return c and GetTime() - c.t <= 60 and c or nil end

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
    local preco, motivo, suspeito = PrecoDeAnuncio(f)
    if not preco then
        local c = cotacao[f.id]
        if suspeito then
            cotacao[f.id] = nil
            self:Print((GetItemInfo(f.id) or "item") .. ": " .. motivo .. ". Conferindo de novo.")
            self:CotarItem(f.id)
        elseif c and GetTime() - c.t <= 60 then
            -- já conferido e não vale a pena no leilão: sai da lista
            descartados[f.id] = { motivo = motivo, t = GetTime() }
            self:Print((GetItemInfo(f.id) or "item") .. " saiu da lista: " .. (motivo or "não dá lucro no leilão agora"))
            if self.painelScan then self.painelScan.filaMontada = nil end
            self:AtualizarPainelScan()
        else
            self:CotarItem(f.id) -- conferindo: o botão vira "Anunciar" (ou o item sai) quando o leilão responder
        end
        return
    end
    local loc = LocalNaBolsa(f.id)
    if not loc then self:Print("não achei " .. (GetItemInfo(f.id) or "o item") .. " na bolsa."); MontarFila(); return end
    local ok, erro = pcall(function()
        local tipo = C_AuctionHouse.GetItemCommodityStatus and C_AuctionHouse.GetItemCommodityStatus(loc)
        if tipo == Enum.ItemCommodityStatus.Commodity then
            C_AuctionHouse.PostCommodity(loc, DURACAO, f.qtd, preco)
        else
            -- itens que não empilham: um anúncio por clique
            C_AuctionHouse.PostItem(loc, DURACAO, 1, nil, preco)
            f.qtd = f.qtd - 1
        end
    end)
    if not ok then self:Print("o leilão recusou o anúncio: " .. tostring(erro)); return end
    self:Print(string.format("anunciado: %s a %s cada.", select(2, GetItemInfo(f.id)) or "item", Ouro(preco)))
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
            status2 = "pedindo a lista ao servidor (etapa 1)"
        end
        p.botao.dica = "Não feche a Casa de Leilões até terminar."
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
    p.luz:SetTexture(luz)
    p.status:SetText(status)
    p.status2:SetText(status2 or "")
    if fase then
        p.botao:Disable(); p.botao:SetText("Escaneando...")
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
    if not p.filaMontada or (GetTime() - (p.filaMontada or 0)) > 3 then
        MontarFila()
        p.filaMontada = GetTime()
        if fila[atual] and not cotacao[fila[atual].id] then self:CotarItem(fila[atual].id) end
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
            local preco = PrecoDeAnuncio(f)
            l.valor:SetText(preco and Ouro(preco) or "|cff999999conferindo...|r")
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
    local y = -114 - (n > 0 and n * 21 or (p.vazio:GetStringHeight() + 6)) - 6
    p.anunciar:ClearAllPoints()
    p.anunciar:SetPoint("TOPLEFT", 10, y)
    p.pular:ClearAllPoints()
    p.pular:SetPoint("LEFT", p.anunciar, "RIGHT", 4, 0)
    p.aviso:ClearAllPoints()
    p.aviso:SetPoint("TOPLEFT", p.anunciar, "BOTTOMLEFT", 0, -4)
    p.aviso:SetPoint("RIGHT", p, "RIGHT", -10, 0)
    local f = fila[atual]
    if f then
        local preco, motivo, suspeito = PrecoDeAnuncio(f)
        -- preço vencido (mais de 60 s): confere de novo sozinho, sem precisar de clique
        local c = cotacao[f.id]
        if not preco and not suspeito and (not c or GetTime() - c.t > 60) and not tentativas[f.id] then
            C_Timer.After(0, function() GPS:CotarItem(f.id) end)
        end
        p.anunciar:SetText(preco and string.format("Anunciar %d a %s", f.qtd, Ouro(preco))
            or (suspeito and "Conferir de novo") or "Conferindo preço...")
        p.anunciar:Enable()
        p.pular:Enable()
        p.aviso:SetText(preco and "1 clique = 1 anúncio, 1c abaixo do mais barato." or (motivo or ""))
    else
        p.anunciar:SetText("Anunciar")
        p.anunciar:Disable()
        p.pular:Disable()
        p.aviso:SetText("")
    end
    local ah = JanelaDoLeilao()
    local minimo = ah and math.floor(ah:GetHeight() / 2) or 0
    p:SetHeight(math.max(-y + 26 + 4 + p.aviso:GetStringHeight() + 18, minimo))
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
