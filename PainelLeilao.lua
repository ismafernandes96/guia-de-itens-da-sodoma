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

local LARGURA_C = 240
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
    if p.SetBackdrop then
        p:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        p:SetBackdropColor(0.055, 0.055, 0.06, 0.95)
        p:SetBackdropBorderColor(0.62, 0.60, 0.56, 1)
    end

    -- Cabeçalho: ícone + "Sodoma" e o status ao lado
    p.icone = p:CreateTexture(nil, "ARTWORK")
    p.icone:SetSize(22, 22)
    p.icone:SetPoint("TOPLEFT", M - 2, -M + 2)
    p.icone:SetTexture(ICONE)
    p.nome = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    p.nome:SetPoint("LEFT", p.icone, "RIGHT", 5, 0)
    p.nome:SetText("Sodoma")
    p.luz = p:CreateTexture(nil, "ARTWORK")
    p.luz:SetSize(10, 10)
    p.luz:SetPoint("LEFT", p.nome, "RIGHT", 10, 6)
    p.status = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    p.status:SetPoint("LEFT", p.luz, "RIGHT", 4, 0)
    p.status:SetPoint("RIGHT", p, "RIGHT", -M, 0)
    p.status:SetJustifyH("LEFT")
    p.status2 = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    p.status2:SetPoint("TOPLEFT", p.luz, "BOTTOMLEFT", 0, -3)
    p.status2:SetPoint("RIGHT", p, "RIGHT", -M, 0)
    p.status2:SetJustifyH("LEFT")

    -- Botão vermelho de scan (igual ao "Search" do leilão)
    p.botao = UI.Botao(p, "Escanear leilão", LARGURA_C - 2 * M, 24)
    p.botao:SetPoint("TOPLEFT", M, -M - 28)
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
    p.barra:SetPoint("TOPLEFT", M, -M - 56)
    p.barra:SetPoint("TOPRIGHT", -M, -M - 56)
    p.barra:SetHeight(4)
    p.barra:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    p.barra:SetStatusBarColor(1, 0.82, 0)
    p.barra:SetMinMaxValues(0, 1)
    p.barra.fundo = p.barra:CreateTexture(nil, "BACKGROUND")
    p.barra.fundo:SetAllPoints()
    p.barra.fundo:SetColorTexture(1, 1, 1, 0.08)

    -- Gaveta
    p.titulo = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    p.titulo:SetPoint("TOPLEFT", M, -M - 66)
    p.titulo:SetText("Para anunciar agora")
    p.total = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    p.total:SetPoint("TOPRIGHT", -M, -M - 66)
    p.linhas = {}
    for i = 1, LINHAS_G do
        local l = CreateFrame("Button", nil, p)
        l:SetHeight(20)
        l:SetPoint("TOPLEFT", M, -M - 80 - (i - 1) * 21)
        l:SetPoint("TOPRIGHT", -M, -M - 80 - (i - 1) * 21)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetAllPoints()
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(18, 18)
        l.icone:SetPoint("LEFT", 1, 0)
        l.nome = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        l.nome:SetPoint("LEFT", l.icone, "RIGHT", 4, 0)
        l.nome:SetPoint("RIGHT", -70, 0)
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
            GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        l:SetScript("OnClick", function(s) if s.indice then GPS:EscolherParaAnunciar(s.indice) end end)
        p.linhas[i] = l
    end
    p.vazio = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    p.vazio:SetPoint("TOPLEFT", M, -M - 82)
    p.vazio:SetPoint("RIGHT", -M, 0)
    p.vazio:SetJustifyH("LEFT")

    -- Botão de anunciar (um clique = um anúncio) e "pular"
    p.anunciar = UI.Botao(p, "Anunciar", LARGURA_C - 2 * M - 54, 26)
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
    p.pular:SetScript("OnClick", function() GPS:PularAnuncio() end)
    p.aviso = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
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
local cotacao = {} -- [id] = { preco = menor de outra pessoa, meu = true/false, t = GetTime() }

local function MontarFila()
    fila = {}
    for _, it in ipairs(GPS.VendasDoInventario and GPS:VendasDoInventario() or {}) do
        if it.onde == "leilao" and (it.bolsa or 0) > 0 then
            local porDia = GPS.VendaPorDia and GPS:VendaPorDia(it.id)
            -- vende aos poucos: no máximo o que vende num dia (se o addon souber)
            local qtd = it.bolsa
            if porDia and porDia >= 1 then qtd = math.min(qtd, math.max(1, porDia)) end
            local custoUnit = it.custo or 0
            table.insert(fila, { id = it.id, qtd = qtd, unit = it.unit, custo = custoUnit, valor = it.leilao * qtd / math.max(1, it.qtd) })
        end
    end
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
function GPS:CotarItem(id)
    if not (C_AuctionHouse and C_AuctionHouse.SendSearchQuery and C_AuctionHouse.MakeItemKey) then return end
    local chave = C_AuctionHouse.MakeItemKey(id)
    local ordem = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }
    pcall(C_AuctionHouse.SendSearchQuery, chave, ordem, true)
end

local function LerCotacao(id)
    local AH = C_AuctionHouse
    local menor, meu
    local nC = AH.GetNumCommoditySearchResults and AH.GetNumCommoditySearchResults(id) or 0
    if nC > 0 then
        if AH.HasFullCommoditySearchResults and not AH.HasFullCommoditySearchResults(id) and AH.RequestMoreCommoditySearchResults then
            AH.RequestMoreCommoditySearchResults(id) -- chega outro aviso com o resto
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
        local chave = AH.MakeItemKey(id)
        local n = AH.GetNumItemSearchResults and AH.GetNumItemSearchResults(chave) or 0
        if n > 0 and AH.HasFullItemSearchResults and not AH.HasFullItemSearchResults(chave) and AH.RequestMoreItemSearchResults then
            AH.RequestMoreItemSearchResults(chave)
        end
        for i = 1, n do
            local r = AH.GetItemSearchResultInfo(chave, i)
            -- preço por unidade do anúncio (anúncios de várias unidades dividem o arremate)
            local preco = r and r.buyoutAmount and math.floor(r.buyoutAmount / math.max(1, r.quantity or 1))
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
    GPS:AtualizarPainelScan()
end

function GPS:COMMODITY_SEARCH_RESULTS_UPDATED(id) pcall(LerCotacao, id) end
function GPS:ITEM_SEARCH_RESULTS_UPDATED(chave) if type(chave) == "table" and chave.itemID then pcall(LerCotacao, chave.itemID) end end
for _, e in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_AUCTION_CREATED" }) do
    pcall(GPS.eventos.RegisterEvent, GPS.eventos, e)
end

-- Preço que o botão vai usar agora: 1c abaixo do mais barato de outra pessoa; se só existe anúncio seu, o mesmo preço
local function PrecoDeAnuncio(f)
    local c = cotacao[f.id]
    if not c or GetTime() - c.t > 60 then return nil, "conferindo o preço..." end
    -- 1 cobre abaixo do mais barato de outra pessoa; se só existe anúncio seu, o mesmo preço;
    -- se ninguém anuncia agora, o preço do scan
    local preco = c.preco and (c.preco - 1) or c.meu or f.unit
    if not preco or preco <= 0 then return nil, "sem preço" end
    -- trava de segurança: nunca anuncia muito acima do que o scan mostrou como mais barato
    if f.unit and preco > f.unit * 1.5 and preco > f.unit + 100 then
        preco = f.unit
    end
    local venda = select(11, GetItemInfo(f.id)) or 0
    local liquido = math.floor(preco * 0.95) - math.max(1, math.floor(venda * 0.60))
    if liquido <= venda then return nil, "o preço caiu: vale mais no vendedor" end
    if liquido <= f.custo then return nil, "o preço caiu: daria prejuízo" end
    local normal = GPS.PrecoNormal and GPS:PrecoNormal(f.id)
    if normal and preco < normal * 0.75 then return nil, "preço 25% abaixo do normal: espere" end
    return preco
end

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
    local preco, motivo = PrecoDeAnuncio(f)
    if not preco then
        self:CotarItem(f.id)
        if motivo then self:Print(GetItemInfo(f.id) .. ": " .. motivo) end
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
        luz, status = "Interface\\COMMON\\Indicator-Yellow", Cor(1, 0.82, 0.2, "Escaneando...")
        status2 = (fase == "lendo" and (self.scanTotal or 0) > 0) and string.format("%d de %d anúncios", self.scanLidos, self.scanTotal)
            or "pedindo a lista ao servidor"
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
    if fase == "lendo" and (self.scanTotal or 0) > 0 then
        p.barra:Show(); p.barra:SetStatusBarColor(1, 0.82, 0); p.barra:SetValue(self.scanLidos / self.scanTotal)
    elseif fase then
        p.barra:Show(); p.barra:SetStatusBarColor(1, 0.82, 0); p.barra:SetValue(0.05)
    elseif espera > 0 then
        p.barra:Show(); p.barra:SetStatusBarColor(0.4, 0.73, 1); p.barra:SetValue(1 - espera / 900)
    else
        p.barra:Hide()
    end

    -- Gaveta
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
            l.valor:SetText(Ouro(preco or f.unit or 0))
            if i == atual then l.fundo:SetColorTexture(1, 0.82, 0, 0.16) else l.fundo:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.03 or 0) end
            l:Show()
        else
            l.id, l.indice = nil, nil
            l:Hide()
        end
    end
    p.vazio:SetShown(#fila == 0)
    p.vazio:SetText(idade and "Nada na bolsa dá lucro no leilão agora." or "Escaneie para ver o que vale anunciar.")

    -- Botão de anunciar
    local y = -10 - 80 - math.max(1, n) * 21 - 6
    p.anunciar:ClearAllPoints()
    p.anunciar:SetPoint("TOPLEFT", 10, y)
    p.pular:ClearAllPoints()
    p.pular:SetPoint("LEFT", p.anunciar, "RIGHT", 4, 0)
    p.aviso:ClearAllPoints()
    p.aviso:SetPoint("TOPLEFT", p.anunciar, "BOTTOMLEFT", 0, -4)
    p.aviso:SetPoint("RIGHT", p, "RIGHT", -10, 0)
    local f = fila[atual]
    if f then
        local preco, motivo = PrecoDeAnuncio(f)
        p.anunciar:SetText(preco and string.format("Anunciar %d a %s", f.qtd, Ouro(preco)) or "Conferir preço")
        p.anunciar:Enable()
        p.pular:Enable()
        p.aviso:SetText(preco and "1 clique = 1 anúncio, 1c abaixo do mais barato." or (motivo or ""))
    else
        p.anunciar:SetText("Anunciar")
        p.anunciar:Disable()
        p.pular:Disable()
        p.aviso:SetText("")
    end
    p:SetHeight(-y + 26 + 4 + 14 + 10)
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
            p:SetPoint("TOPLEFT", ah, "TOPRIGHT", 6, 0)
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
