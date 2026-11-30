-- Guia de Itens da Sodoma: painel de scan que aparece ao lado da Casa de Leilões
local ADDON, GPS = ...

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

local function CriarPainel()
    local UI = GPS.UI
    local COR = UI.Cores()
    local M = 12
    local p = UI.CriarJanela("GPSProfissaoPainelScan", LARGURA_P, "Guia de Itens da Sodoma")
    p:SetFrameStrata("HIGH")
    p.fechar:SetScript("OnClick", function() p:Hide(); GPS.scanPainelFechado = true end)

    -- Cabeçalho
    p.subtitulo = UI.Texto(p, "GameFontNormalSmall", LARGURA_P - 2 * M)
    p.subtitulo:SetPoint("TOPLEFT", M, -40)
    p.subtitulo:SetText("Scan da Casa de Leilões")
    p.subtitulo:SetTextColor(COR.azul[1], COR.azul[2], COR.azul[3])

    -- Cartão de status
    p.cartao = UI.Caixa(p, COR.cartao, COR.bordaCartao)
    p.cartao:SetPoint("TOPLEFT", M, -58)
    p.cartao:SetPoint("TOPRIGHT", -M, -58)
    p.cartao:SetHeight(92)

    p.luz = p.cartao:CreateTexture(nil, "ARTWORK")
    p.luz:SetSize(14, 14)
    p.luz:SetPoint("TOPLEFT", 10, -11)

    p.status = UI.Texto(p.cartao, "GameFontHighlightLarge", LARGURA_P - 2 * M - 40)
    p.status:SetPoint("LEFT", p.luz, "RIGHT", 6, 0)

    p.linha1 = UI.Texto(p.cartao, "GameFontHighlightSmall", LARGURA_P - 2 * M - 20)
    p.linha1:SetPoint("TOPLEFT", 10, -34)
    p.linha2 = UI.Texto(p.cartao, "GameFontHighlightSmall", LARGURA_P - 2 * M - 20)
    p.linha2:SetPoint("TOPLEFT", p.linha1, "BOTTOMLEFT", 0, -4)
    p.linha3 = UI.Texto(p.cartao, "GameFontHighlightSmall", LARGURA_P - 2 * M - 20)
    p.linha3:SetPoint("TOPLEFT", p.linha2, "BOTTOMLEFT", 0, -4)

    -- Botão grande
    p.botao = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
    p.botao:SetSize(LARGURA_P - 2 * M, 38)
    p.botao:SetPoint("TOPLEFT", p.cartao, "BOTTOMLEFT", 0, -10)
    p.botao:SetNormalFontObject("GameFontNormalLarge")
    p.botao:SetHighlightFontObject("GameFontHighlightLarge")
    p.botao:SetScript("OnClick", function() GPS:EscanearLeilao() end)
    p.botao:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Escanear a Casa de Leilões")
        GameTooltip:AddLine("Lê todos os anúncios de uma vez e salva o preço justo de cada item.", 1, 1, 1, true)
        GameTooltip:AddLine("Leva de 10 a 60 segundos. Não feche o leilão até terminar.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("O jogo só deixa fazer um scan completo a cada 15 minutos.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("Depois os preços vão para a guilda e os amigos que usam o addon.", 0.4, 0.73, 1, true)
        GameTooltip:Show()
    end)
    p.botao:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Brilho pulsando quando os preços estão velhos
    p.brilho = p.botao:CreateTexture(nil, "OVERLAY")
    p.brilho:SetTexture("Interface\\Buttons\\UI-Panel-Button-Glow")
    p.brilho:SetBlendMode("ADD")
    p.brilho:SetTexCoord(0, 0.75, 0, 0.609375)
    p.brilho:SetPoint("TOPLEFT", -12, 10)
    p.brilho:SetPoint("BOTTOMRIGHT", 12, -10)
    p.brilho:SetAlpha(0)

    -- Barra de progresso
    p.barra = CreateFrame("StatusBar", nil, p)
    p.barra:SetPoint("TOPLEFT", p.botao, "BOTTOMLEFT", 2, -10)
    p.barra:SetPoint("TOPRIGHT", p.botao, "BOTTOMRIGHT", -2, -10)
    p.barra:SetHeight(16)
    p.barra:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    p.barra:SetStatusBarColor(COR.azul[1], COR.azul[2], COR.azul[3])
    p.barra:SetMinMaxValues(0, 1)
    p.barra.fundo = p.barra:CreateTexture(nil, "BACKGROUND")
    p.barra.fundo:SetAllPoints()
    p.barra.fundo:SetColorTexture(0, 0, 0, 0.5)
    p.barra.texto = p.barra:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    p.barra.texto:SetPoint("CENTER")

    p.dica = UI.Texto(p, "GameFontDisableSmall", LARGURA_P - 2 * M)
    p.dica:SetPoint("TOPLEFT", p.barra, "BOTTOMLEFT", -2, -8)

    -- Atalhos
    p.bVender = UI.Botao(p, "Vender hoje", (LARGURA_P - 2 * M - 4) / 2, 24)
    p.bVender:SetPoint("TOPLEFT", p.dica, "BOTTOMLEFT", 0, -10)
    p.bVender:SetScript("OnClick", function() GPS:AlternarVendas() end)
    p.bGuia = UI.Botao(p, "Abrir o Guia", (LARGURA_P - 2 * M - 4) / 2, 24)
    p.bGuia:SetPoint("LEFT", p.bVender, "RIGHT", 4, 0)
    p.bGuia:SetScript("OnClick", function() if GPS.AlternarGuia then GPS:AlternarGuia() end end)

    p:SetHeight(58 + 92 + 10 + 38 + 10 + 16 + 8 + 26 + 10 + 24 + M)

    local tempo = 0
    p:SetScript("OnUpdate", function(s, dt)
        tempo = tempo + dt
        if s.pulsar then
            s.brilho:SetAlpha(0.35 + 0.35 * math.sin(GetTime() * 4))
        else
            s.brilho:SetAlpha(0)
        end
        if tempo > 1 then  -- contagem regressiva e "há X min"
            tempo = 0
            GPS:AtualizarPainelScan()
        end
    end)
    p:Hide()
    return p
end

function GPS:AtualizarPainelScan()
    local p = self.painelScan
    if not p or not p:IsShown() then return end
    local idade = self:IdadeDoScan()
    local total, frescos = ContarPrecos()
    local espera = self:EsperaDoScan()
    local fase = self.escaneando and self.scanFase

    -- Status principal
    local luz, status
    if fase then
        luz, status = "Interface\\COMMON\\Indicator-Yellow", Cor(1, 0.82, 0.2, "Escaneando...")
    elseif not idade then
        luz, status = "Interface\\COMMON\\Indicator-Red", Cor(1, 0.4, 0.35, "Sem scan ainda")
    elseif idade < FRESCO_MIN then
        luz, status = "Interface\\COMMON\\Indicator-Green", Cor(0.3, 0.95, 0.4, "Preços em dia")
    else
        luz, status = "Interface\\COMMON\\Indicator-Yellow", Cor(1, 0.82, 0.2, "Preços antigos")
    end
    p.luz:SetTexture(luz)
    p.status:SetText(status)

    p.linha1:SetText("Seu último scan: " .. (idade and Tempo(idade) or Cor(0.6, 0.6, 0.6, "nunca")))
    p.linha2:SetText(string.format("Itens com preço: |cffffd100%d|r  |cff999999(%d das últimas 8 h)|r", total, frescos))
    local online = 0
    for _ in pairs(self.online or {}) do online = online + 1 end
    p.linha3:SetText(online > 0 and string.format("Compartilha com |cff66bbff%d|r pessoa(s) online", online)
        or "Compartilha com guilda e amigos que usam o addon")

    -- Botão
    p.pulsar = false
    if fase then
        p.botao:SetText("Escaneando...")
        p.botao:Disable()
    elseif espera > 0 then
        p.botao:SetText(string.format("Aguarde %d:%02d", math.floor(espera / 60), espera % 60))
        p.botao:Disable()
    else
        p.botao:SetText("ESCANEAR AGORA")
        p.botao:Enable()
        p.pulsar = not idade or idade >= FRESCO_MIN
    end

    -- Progresso
    if fase == "aguardando" then
        p.barra:SetValue(0.05)
        p.barra.texto:SetText("Pedindo a lista ao servidor...")
        p.dica:SetText("O jogo pode travar por alguns segundos. É normal.")
    elseif fase == "lendo" and (self.scanTotal or 0) > 0 then
        p.barra:SetValue(self.scanLidos / self.scanTotal)
        p.barra.texto:SetText(string.format("Lendo %d de %d anúncios", self.scanLidos, self.scanTotal))
        p.dica:SetText("Não feche a Casa de Leilões até terminar.")
    elseif self.scanFase == "pronto" and self.scanResultado then
        p.barra:SetValue(1)
        p.barra.texto:SetText(string.format("Pronto! %d itens atualizados", self.scanResultado))
        p.dica:SetText("Os preços já estão no Guia, nos avisos e no \"Vender hoje\".")
    elseif self.scanFase == "falhou" then
        p.barra:SetValue(0)
        p.barra.texto:SetText("O servidor não respondeu")
        p.dica:SetText("Feche e abra o leilão e tente de novo.")
    else
        p.barra:SetValue(0)
        p.barra.texto:SetText(espera > 0 and "Esperando liberar o próximo scan" or "Pronto para escanear")
        p.dica:SetText(espera > 0 and "O jogo libera um scan completo a cada 15 minutos. Escaneie de novo depois: comparando os dois, o addon estima quantos itens vendem por hora."
            or "Um clique lê o leilão inteiro. Leva de 10 a 60 segundos.")
    end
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
