-- GPS de Profissão - interface
-- Botão na tela, painel com abas das 2 profissões escolhidas,
-- tela de escolha de profissões e janela "Vender hoje".

local ADDON, GPS = ...

-- Compatibilidade: no cliente moderno estas funções ficam em C_Item
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local function IconeDoItem(id)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
    if GetItemIcon then return GetItemIcon(id) end
end

local LARGURA = 420 -- coluna da esquerda do GPS (a janela toda tem 836, a largura do Guia)
local COL2 = 416 -- segunda coluna do GPS: mapa grande (coleta) ou materiais (criação)
local M = 14 -- margem interna
local BRANCO = "Interface\\Buttons\\WHITE8X8"
local ICONE_ADDON = "Interface\\AddOns\\GPSProfissao\\Icone\\GPSProfissao"
local PONTO_COLETA = "Interface\\AddOns\\GPSProfissao\\Icone\\PontoColeta"
local PONTO_TREINADOR = "Interface\\AddOns\\GPSProfissao\\Icone\\PontoTreinador"
local TAMANHO_BOTAO = 26 -- mais ou menos o tamanho da bolinha das missões

local COR = {
    fundo = { 0.04, 0.06, 0.10, 0.94 },
    titulo = { 0.10, 0.13, 0.21, 1 },
    borda = { 0.78, 0.62, 0.26, 0.9 },
    cartao = { 1, 1, 1, 0.045 },
    bordaCartao = { 1, 1, 1, 0.12 },
    abaAtiva = { 0.25, 0.65, 1, 0.20 },
    abaInativa = { 1, 1, 1, 0.04 },
    azul = { 0.25, 0.65, 1 },
}

-- Temas (o jogador escolhe em Configurações)
local TEMAS = {
    -- Casa de Leilões: o mesmo visual da janela de leilão do WoW Forever (fundo grafite, moldura de metal, títulos dourados)
    { id = "leilao", nome = "Casa de Leilões", fundo = { 0.10, 0.10, 0.10 }, titulo = { 0.06, 0.06, 0.06 }, borda = { 0.36, 0.34, 0.31 }, destaque = { 1.00, 0.82, 0.00 } },
    { id = "alianca", nome = "Aliança", fundo = { 0.04, 0.07, 0.17 }, titulo = { 0.08, 0.15, 0.36 }, borda = { 1.00, 0.82, 0.25 }, destaque = { 0.40, 0.66, 1.00 } },
    { id = "noite", nome = "Noite Azul", fundo = { 0.04, 0.06, 0.10 }, titulo = { 0.10, 0.13, 0.21 }, borda = { 0.78, 0.62, 0.26 }, destaque = { 0.25, 0.65, 1.00 } },
    { id = "forja", nome = "Forja", fundo = { 0.10, 0.05, 0.03 }, titulo = { 0.24, 0.11, 0.05 }, borda = { 0.95, 0.45, 0.15 }, destaque = { 1.00, 0.55, 0.15 } },
    { id = "floresta", nome = "Floresta", fundo = { 0.03, 0.08, 0.04 }, titulo = { 0.08, 0.18, 0.10 }, borda = { 0.55, 0.78, 0.35 }, destaque = { 0.35, 0.85, 0.40 } },
    { id = "arcano", nome = "Arcano", fundo = { 0.07, 0.03, 0.11 }, titulo = { 0.17, 0.09, 0.26 }, borda = { 0.72, 0.52, 0.98 }, destaque = { 0.75, 0.45, 1.00 } },
    { id = "pergaminho", nome = "Pergaminho", fundo = { 0.17, 0.12, 0.06 }, titulo = { 0.30, 0.21, 0.10 }, borda = { 0.88, 0.72, 0.42 }, destaque = { 1.00, 0.82, 0.30 } },
    { id = "gelo", nome = "Gelo", fundo = { 0.05, 0.09, 0.12 }, titulo = { 0.12, 0.20, 0.27 }, borda = { 0.72, 0.90, 1.00 }, destaque = { 0.55, 0.85, 1.00 } },
}
GPS.TEMAS = TEMAS

local REGISTRO = {} -- caixas que mudam de cor com o tema: { frame, papel }

local function Aparencia()
    GPSProfissaoDB.aparencia = GPSProfissaoDB.aparencia or {}
    local a = GPSProfissaoDB.aparencia
    -- Padrão: Casa de Leilões (quem nunca escolheu um tema também passa para ela)
    if not a.tema or not a.temaEscolhido then a.tema = "leilao" end
    a.escala = a.escala or 1
    a.opacidade = 1 -- 1.37.1: fundo sempre sólido (nada de transparência)
    return a
end

local function TemaAtual()
    local a = Aparencia()
    for _, t in ipairs(TEMAS) do
        if t.id == a.tema then return t end
    end
    return TEMAS[1]
end

-- Recalcula as cores a partir do tema, da cor personalizada e da transparência
local function CalcularCores()
    local a, t = Aparencia(), TemaAtual()
    local f = a.corFundo or t.fundo
    COR.fundo = { f[1], f[2], f[3], 1 }
    COR.titulo = { t.titulo[1], t.titulo[2], t.titulo[3], 1 }
    COR.borda = { t.borda[1], t.borda[2], t.borda[3], 0.9 }
    COR.azul = { t.destaque[1], t.destaque[2], t.destaque[3] }
    COR.abaAtiva = { t.destaque[1], t.destaque[2], t.destaque[3], 0.20 }
end

local NOME_RANK = { [75] = "Aprendiz", [150] = "Artífice", [225] = "Especialista", [300] = "Artesão" }

local function Icone(caminho, tamanho) return "|T" .. caminho .. ":" .. (tamanho or 14) .. "|t" end
local MARCA_OK = Icone("Interface\\COMMON\\Indicator-Green", 14)
local MARCA_PENDENTE = Icone("Interface\\COMMON\\Indicator-Gray", 14)
local MARCA_INFO = Icone("Interface\\COMMON\\Indicator-Yellow", 14)
local MARCA_DICA = Icone("Interface\\COMMON\\help-i", 16)

local function Cinza(t) return "|cff9a9a9a" .. t .. "|r" end
local function Verde(t) return "|cff40ff40" .. t .. "|r" end
local function Vermelho(t) return "|cffff5050" .. t .. "|r" end
local function Ouro(t) return "|cffffd100" .. t .. "|r" end
local function Azul(t) return "|cff66bbff" .. t .. "|r" end

----------------------------------------------------------------------
-- Peças visuais
----------------------------------------------------------------------

-- Caixas com cantos arredondados (a mesma borda das tooltips do WoW, tingida pelo tema)
local BORDA_REDONDA = "Interface\\Tooltips\\UI-Tooltip-Border"
local FUNDO_LISO = "Interface\\Tooltips\\UI-Tooltip-Background"
local function Caixa(pai, fundo, borda, tipo, papel, tamanhoBorda)
    local f = CreateFrame(tipo or "Frame", nil, pai, BackdropTemplateMixin and "BackdropTemplate" or nil)
    if f.SetBackdrop then
        local e = tamanhoBorda or 12
        local m = math.floor(e / 4)
        f:SetBackdrop({
            bgFile = FUNDO_LISO, edgeFile = BORDA_REDONDA, tile = true, tileSize = 16, edgeSize = e,
            insets = { left = m, right = m, top = m, bottom = m },
        })
        f:SetBackdropColor(unpack(fundo))
        f:SetBackdropBorderColor(unpack(borda))
    end
    if papel then table.insert(REGISTRO, { f, papel }) end
    return f
end

-- Cabeçalho de tabela no estilo da Casa de Leilões: faixa grafite em degradê,
-- brilho fino em cima e uma linha dourada apagada embaixo
local function EstiloCabecalho(f)
    if f.gpsCabecalhoAH then return f end
    f.gpsCabecalhoAH = true
    if f.SetBackdropColor then f:SetBackdropColor(0, 0, 0, 0); f:SetBackdropBorderColor(0, 0, 0, 0) end
    local t = f:CreateTexture(nil, "BACKGROUND")
    t:SetPoint("TOPLEFT", 1, -1)
    t:SetPoint("BOTTOMRIGHT", -1, 1)
    t:SetTexture("Interface\\Buttons\\WHITE8X8")
    local ok = false
    if CreateColor and t.SetGradient then
        ok = pcall(t.SetGradient, t, "VERTICAL", CreateColor(0.09, 0.09, 0.09, 0.95), CreateColor(0.25, 0.24, 0.22, 0.95))
    end
    if not ok and t.SetGradientAlpha then
        ok = pcall(t.SetGradientAlpha, t, "VERTICAL", 0.09, 0.09, 0.09, 0.95, 0.25, 0.24, 0.22, 0.95)
    end
    if not ok then t:SetVertexColor(0.16, 0.16, 0.15, 0.95) end
    local brilho = f:CreateTexture(nil, "BORDER")
    brilho:SetColorTexture(1, 1, 1, 0.10)
    brilho:SetHeight(1)
    brilho:SetPoint("TOPLEFT", 1, -1)
    brilho:SetPoint("TOPRIGHT", -1, -1)
    local linha = f:CreateTexture(nil, "BORDER")
    linha:SetColorTexture(0.80, 0.66, 0.30, 0.55)
    linha:SetHeight(1)
    linha:SetPoint("BOTTOMLEFT", 1, 1)
    linha:SetPoint("BOTTOMRIGHT", -1, 1)
    return f
end

local function Texto(pai, fonte, largura)
    local fs = pai:CreateFontString(nil, "OVERLAY", fonte or "GameFontHighlight")
    fs:SetJustifyH("LEFT")
    if largura then fs:SetWidth(largura) end
    return fs
end

local function Botao(pai, texto, largura, altura)
    local b = CreateFrame("Button", nil, pai, "UIPanelButtonTemplate")
    b:SetSize(largura or 96, altura or 26)
    b:SetText(texto)
    return b
end

-- Janela com fundo escuro, borda dourada e barra de título
-- Moldura da própria Blizzard (a mesma das janelas modernas, como a Casa de Leilões do Forever):
-- borda de metal escuro, fundo de pedra grafite e título centralizado. Só no tema "Casa de Leilões".
local function ModeloExiste(nome)
    if C_XMLUtil and C_XMLUtil.GetTemplateInfo then return C_XMLUtil.GetTemplateInfo(nome) ~= nil end
    return false
end
-- 1.37.1: todos os temas usam a moldura da Casa de Leilões; o tema muda só a cor do fundo (sólida)
local function TemaLeilao() return true end
local function CriarMoldura(f)
    if f.moldura ~= nil then return f.moldura end
    f.moldura = false
    for _, modelo in ipairs({ "DefaultPanelTemplate", "DefaultPanelFlatTemplate", "ButtonFrameTemplate" }) do
        if ModeloExiste(modelo) then
            local ok, m = pcall(CreateFrame, "Frame", nil, f, modelo)
            if ok and m then
                m:SetAllPoints(f)
                m:SetFrameLevel(math.max(0, f:GetFrameLevel()))
                if m.EnableMouse then m:EnableMouse(false) end
                if ButtonFrameTemplate_HidePortrait and m.PortraitContainer then pcall(ButtonFrameTemplate_HidePortrait, m) end
                if m.Inset then m.Inset:Hide() end
                if m.CloseButton then m.CloseButton:Hide() end
                -- fundo sólido na cor do tema, por cima da pedra da moldura e por baixo da borda de metal
                local t = m:CreateTexture(nil, "BORDER", nil, 7)
                t:SetPoint("TOPLEFT", 6, -6); t:SetPoint("BOTTOMRIGHT", -6, 6)
                t:SetColorTexture(COR.fundo[1], COR.fundo[2], COR.fundo[3], 1)
                m.solido = t
                local tt = m.TitleText or (m.TitleContainer and m.TitleContainer.TitleText)
                if tt then tt:SetText("") end
                f.moldura = m
                break
            end
        end
    end
    return f.moldura
end
-- Maior nível de desenho dentro de um frame (a moldura da Blizzard tem peças em níveis altos)
local function NivelMaximo(fr)
    local m = fr:GetFrameLevel()
    for _, c in ipairs({ fr:GetChildren() }) do m = math.max(m, NivelMaximo(c)) end
    return m
end

-- Título, X, engrenagem e afins sempre ACIMA da moldura (senão a barra do título da moldura cobre eles)
local function ElevarTopo(f)
    if not f.moldura then return end
    local topo = NivelMaximo(f.moldura) + 2
    f.nivelTopo = topo
    if f.barraTitulo then f.barraTitulo:SetFrameLevel(topo) end
    if f.fechar then f.fechar:SetFrameLevel(topo + 1) end
    if f.bConfig then f.bConfig:SetFrameLevel(topo + 1) end
    if f.bUsuarios then f.bUsuarios:SetFrameLevel(topo + 1) end
end

-- Liga/desliga a moldura conforme o tema (e esconde quando a janela está dentro do Guia)
local function AjustarMoldura(f)
    local usar = TemaLeilao() and not f.gpsSemFundo and CriarMoldura(f)
    if f.moldura then f.moldura:SetShown(usar and true or false) end
    if usar then ElevarTopo(f) end
    if f.barraTitulo then
        if usar then
            f.barraTitulo:SetBackdropColor(0, 0, 0, 0)
            if f.titulo then f.titulo:ClearAllPoints(); f.titulo:SetPoint("TOP", f, "TOP", 0, -6) end
            if f.iconeTitulo then f.iconeTitulo:ClearAllPoints(); f.iconeTitulo:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -3) end
        else
            if f.titulo and f.iconeTitulo then
                f.iconeTitulo:ClearAllPoints(); f.iconeTitulo:SetPoint("LEFT", f.barraTitulo, "LEFT", 8, 0)
                f.titulo:ClearAllPoints(); f.titulo:SetPoint("LEFT", f.iconeTitulo, "RIGHT", 6, 0)
            end
        end
    end
    if usar and f.SetBackdropColor then
        f:SetBackdropColor(0, 0, 0, 0)
        f:SetBackdropBorderColor(0, 0, 0, 0)
    end
    return usar
end

local function CriarJanela(nome, largura, titulo)
    CalcularCores()
    local f = Caixa(UIParent, COR.fundo, COR.borda, nil, "fundo", 16)
    if nome then _G[nome] = f end
    f:SetScale(Aparencia().escala)
    f:SetSize(largura, 100)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)

    local barra = Caixa(f, COR.titulo, { 0, 0, 0, 0 }, nil, "titulo")
    barra:SetPoint("TOPLEFT", 4, -4)
    barra:SetPoint("TOPRIGHT", -4, -4)
    barra:SetHeight(28)
    barra:EnableMouse(false)
    f.barraTitulo = barra

    local icone = barra:CreateTexture(nil, "ARTWORK")
    icone:SetSize(20, 20)
    icone:SetPoint("LEFT", 8, 0)
    icone:SetTexture(ICONE_ADDON)

    f.titulo = Texto(barra, "GameFontNormal")
    f.titulo:SetPoint("LEFT", icone, "RIGHT", 6, 0)
    f.titulo:SetText(titulo or "GPS de Profissão")

    f.iconeTitulo = icone
    f.fechar = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    f.fechar:SetSize(26, 26)
    f.fechar:SetPoint("TOPRIGHT", -2, -3)
    f.fechar:SetFrameLevel(f:GetFrameLevel() + 20)
    pcall(AjustarMoldura, f)
    return f
end

----------------------------------------------------------------------
-- Profissões escolhidas
----------------------------------------------------------------------

-- Primárias (até 2) e secundárias (até 2) que o jogador escolheu
function GPS:Primarias()
    local lista = {}
    for _, c in ipairs(GPSProfissaoChar.escolhidas or {}) do
        if self.profissoes[c] and not self.profissoes[c].secundaria then table.insert(lista, c) end
    end
    return lista
end

function GPS:Secundarias()
    local lista = {}
    for _, c in ipairs(GPSProfissaoChar.secundarias or {}) do
        if self.profissoes[c] and self.profissoes[c].secundaria then table.insert(lista, c) end
    end
    return lista
end

-- Todas as profissões acompanhadas (primárias e secundárias)
function GPS:Escolhidas()
    local lista = self:Primarias()
    for _, c in ipairs(self:Secundarias()) do table.insert(lista, c) end
    return lista
end

function GPS:ChaveRastreada()
    local escolhidas = self:Escolhidas()
    local c = GPSProfissaoChar.rastreando
    for _, e in ipairs(escolhidas) do
        if e == c then return c end
    end
    return escolhidas[1]
end

----------------------------------------------------------------------
-- Painel principal
----------------------------------------------------------------------

function GPS:PosicionarRastreador()
    local f = self.rastreador
    if f.gpsDentroDoGuia then return end -- dentro da aba "GPS de Profissão"
    f:ClearAllPoints()
    local p = GPSProfissaoChar.pos
    if p then
        f:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        f:SetPoint("RIGHT", UIParent, "RIGHT", -80, 60)
    end
end

local LARGURA_ABA = (LARGURA - 2 * M - 3 * 6 - 8) / 4

local function CriarAba(f, indice)
    local a = Caixa(f, COR.abaInativa, { 1, 1, 1, 0.10 }, "Button")
    a:SetSize(LARGURA_ABA, 40)
    if indice == 1 then
        a:SetPoint("TOPLEFT", M, -38)
    else
        -- um espaço maior separa as primárias das secundárias
        a:SetPoint("LEFT", f.abas[indice - 1], "RIGHT", indice == 3 and 14 or 6, 0)
    end
    a.icone = a:CreateTexture(nil, "ARTWORK")
    a.icone:SetSize(24, 24)
    a.icone:SetPoint("LEFT", 6, 0)
    a.icone:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    a.nome = Texto(a, "GameFontHighlightSmall")
    a.nome:SetPoint("TOPLEFT", a.icone, "TOPRIGHT", 5, 0)
    a.nome:SetWidth(LARGURA_ABA - 40)
    a.nome:SetWordWrap(false)
    a.skill = Texto(a, "GameFontHighlightSmall")
    a.skill:SetPoint("BOTTOMLEFT", a.icone, "BOTTOMRIGHT", 5, 0)
    a.linha = a:CreateTexture(nil, "OVERLAY")
    a.linha:SetColorTexture(COR.azul[1], COR.azul[2], COR.azul[3], 1)
    a.linha:SetHeight(2)
    a.linha:SetPoint("BOTTOMLEFT", 5, 4)
    a.linha:SetPoint("BOTTOMRIGHT", -5, 4)
    a.vazio = Texto(a, "GameFontDisableSmall")
    a.vazio:SetPoint("CENTER")
    a.vazio:SetText("+ escolher")
    a:SetScript("OnClick", function(s)
        if s.chave then
            if GPSProfissaoChar.rastreando == s.chave then return end
            GPSProfissaoChar.rastreando = s.chave
            -- troca leve: só redesenha o GPS agora (antes refazia vendas, Guia e mapa juntos,
            -- 0,3 s depois: dava uma travadinha). Os pontos no mapa vêm no quadro seguinte.
            local ok = pcall(function() GPS:AtualizarInterface(GPS:LerSkills()) end)
            if not ok then GPS:Atualizar() return end
            C_Timer.After(0.05, function() if GPS.AtualizarPinos then pcall(GPS.AtualizarPinos, GPS) end end)
        else
            GPS:AbrirEscolha()
        end
    end)
    a:SetScript("OnEnter", function(s)
        if s.SetBackdropBorderColor then s:SetBackdropBorderColor(COR.azul[1], COR.azul[2], COR.azul[3], 0.6) end
        GameTooltip:SetOwner(s, "ANCHOR_BOTTOM")
        GameTooltip:SetText(s.chave and GPS.profissoes[s.chave].nome or "Escolher profissão")
        GameTooltip:AddLine(indice <= 2 and "Profissão primária" or "Profissão secundária", 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    a:SetScript("OnLeave", function(s)
        if s.SetBackdropBorderColor then s:SetBackdropBorderColor(1, 1, 1, 0.10) end
        GameTooltip:Hide()
    end)
    return a
end

function GPS:CriarInterface()
    if self.rastreador then return end
    local f = CriarJanela("GPSProfissaoRastreador", LARGURA + COL2, "GPS de Profissão")
    self.rastreador = f
    f:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        local p, _, rp, x, y = s:GetPoint()
        GPSProfissaoChar.pos = { p, rp, x, y }
    end)
    f.fechar:SetScript("OnClick", function() GPS:AlternarRastreador() end)

    -- Botão de engrenagem: trocar as profissões
    f.trocar = CreateFrame("Button", nil, f)
    f.trocar:SetSize(18, 18)
    f.trocar:SetPoint("RIGHT", f.fechar, "LEFT", -2, 0)
    f.trocar:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
    f.trocar:SetHighlightTexture("Interface\\Buttons\\UI-OptionsButton", "ADD")
    f.trocar:SetScript("OnClick", function() GPS:AlternarConfig() end)
    f.trocar:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:SetText("Configurações")
        GameTooltip:AddLine("Tamanho, cores, temas e profissões", 1, 1, 1)
        GameTooltip:Show()
    end)
    f.trocar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- as configurações agora ficam no Guia de Itens (addon principal)
    f.trocar:Hide()

    -- Lupa: guia de itens
    f.buscar = CreateFrame("Button", nil, f)
    f.buscar:SetSize(18, 18)
    f.buscar:SetPoint("RIGHT", f.fechar, "LEFT", -4, 0)
    f.buscar:SetNormalTexture("Interface\\Common\\UI-Searchbox-Icon")
    f.buscar:SetHighlightTexture("Interface\\Common\\UI-Searchbox-Icon", "ADD")
    f.buscar:SetScript("OnClick", function() GPS:AlternarGuia() end)
    f.buscar:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:SetText("Guia de Itens da Sodoma")
        GameTooltip:AddLine("Pesquise um item: guardar ou vender, quantos e onde", 1, 1, 1)
        GameTooltip:Show()
    end)
    f.buscar:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Indicador de quem está online com o GPS
    f.online = CreateFrame("Button", nil, f)
    f.online:SetSize(100, 18)
    f.online:SetPoint("RIGHT", f.buscar, "LEFT", -8, 0)
    f.online.texto = Texto(f.online, "GameFontHighlightSmall")
    f.online.texto:SetPoint("RIGHT", 0, 0)
    f.online.texto:SetJustifyH("RIGHT")
    f.online:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Rede do GPS")
        GPS:TooltipOnline(GameTooltip)
        GameTooltip:Show()
        GPS.tooltipOnline = b
    end)
    f.online:SetScript("OnLeave", function()
        GameTooltip:Hide()
        GPS.tooltipOnline = nil
    end)

    -- Abas das duas profissões
    f.abas = {}
    for n = 1, 4 do f.abas[n] = CriarAba(f, n) end

    -- Progresso
    f.rank = Texto(f, "GameFontHighlightSmall")
    f.rank:SetPoint("TOPLEFT", M, -88)
    f.rota = Texto(f, "GameFontHighlightSmall")
    f.rota:SetJustifyH("RIGHT")
    f.rota:SetPoint("TOPRIGHT", -M - COL2, -88)

    local moldura = Caixa(f, { 0, 0, 0, 0.5 }, { 1, 1, 1, 0.15 })
    moldura:SetPoint("TOPLEFT", M, -104)
    moldura:SetPoint("TOPRIGHT", -M - COL2, -104)
    moldura:SetHeight(22)
    f.barra = CreateFrame("StatusBar", nil, moldura)
    f.barra:SetPoint("TOPLEFT", 4, -4)
    f.barra:SetPoint("BOTTOMRIGHT", -4, 4)
    f.barra:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    f.barra:SetStatusBarColor(COR.azul[1], COR.azul[2], COR.azul[3])
    f.barra:SetMinMaxValues(0, 1)
    f.barra.texto = Texto(f.barra, "GameFontHighlightSmall")
    f.barra.texto:SetPoint("CENTER")

    -- Cartão da missão
    f.cartao = Caixa(f, COR.cartao, COR.bordaCartao)
    f.cartao:SetPoint("LEFT", M, 0)
    f.cartao:SetPoint("RIGHT", -M - COL2, 0)

    local larguraCartao = LARGURA - 2 * M - 20
    f.passo = Texto(f, "GameFontDisableSmall", larguraCartao)
    f.missao = Texto(f, "GameFontNormalLarge", larguraCartao)
    f.linhas = {}
    f.separador = f:CreateTexture(nil, "OVERLAY")
    f.separador:SetColorTexture(1, 1, 1, 0.10)
    f.separador:SetHeight(1)
    f.locais = Texto(f, "GameFontHighlight", larguraCartao)
    f.dica = Texto(f, "GameFontHighlight", larguraCartao)
    f.dica:SetTextColor(0.80, 0.80, 0.80)
    f.seguinte = Texto(f, "GameFontDisable", LARGURA - 2 * M)
    f.financas = Texto(f, "GameFontHighlightSmall", larguraCartao)
    f.bOQueVender = Botao(f, "O que vender", 120, 22)
    f.bOQueVender:SetScript("OnClick", function()
        if not GPS.vendas:IsShown() then GPS:AlternarVendas() else GPS:AtualizarVendas() end
    end)

    f.bGuia = Botao(f, "Guia da missão", 180, 22)
    f.bGuia:SetScript("OnClick", function()
        GPS:AbrirGuiaMissao(GPS.etapaAtual, GPS.profissoes[GPS.chaveAtual])
    end)

    -- Botões
    f.bMapa = Botao(f, "Me leve lá", (LARGURA - 2 * M - 24) / 2, 26)
    f.bMapa:SetScript("OnClick", function() GPS:IrParaProximoPonto() end)
    f.bVender = Botao(f, "Vender hoje", (LARGURA - 2 * M - 24) / 2, 26)
    f.bVender:SetScript("OnClick", function() GPS:AlternarVendas() end)
    f.bScan = Botao(f, "Escanear", 96, 26)
    f.bScan:SetScript("OnClick", function() GPS:EscanearLeilao() end)
    f.bScan:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:SetText("Escanear a Casa de Leilões")
        GameTooltip:AddLine("Abra a Casa de Leilões para usar.", 1, 1, 1)
        GameTooltip:Show()
    end)
    f.bScan:SetScript("OnLeave", function() GameTooltip:Hide() end)

    self:PosicionarRastreador()
    self:CriarIconeFlutuante()
    self:CriarJanelaVendas()
    self:CriarEscolha()
    self:CriarConfig()
    self:AtualizarPresenca()

    -- O botão aparece sempre (login e /reload). O painel lembra se estava aberto.
    self.iconeFlutuante:Show()
    f:Hide() -- o GPS de Profissão abre como aba do Guia (clique direito no botão ou aba "GPS de Profissão")

    -- Primeira vez com este personagem: escolher as 2 profissões
    -- Detecta sozinho as profissões que o personagem já tem
    C_Timer.After(3, function() GPS:DetectarProfissoes() end)
end

function GPS:Linha(i)
    local f = self.rastreador
    if not f.linhas[i] then
        f.linhas[i] = Texto(f, "GameFontHighlight", LARGURA - 2 * M - 30)
    end
    return f.linhas[i]
end

function GPS:AlternarRastreador()
    -- abre/fecha a aba "GPS de Profissão" do Guia
    local g = self.guia
    if g and g:IsShown() and g.aba == "gps" then
        g:Hide()
        GPSProfissaoChar.minimizado = true
    else
        self:Restaurar()
    end
end

function GPS:Minimizar()
    self.rastreador:Hide()
    GPSProfissaoChar.minimizado = true
end

function GPS:Restaurar()
    if self.MostrarAba then return self:MostrarAba("gps") end
    if #self:Escolhidas() == 0 then
        self:DetectarProfissoes()
        if #self:Escolhidas() == 0 then return self:AbrirEscolha() end
    end
    self.rastreador:Show()
    GPSProfissaoChar.minimizado = false
    self:Atualizar()
end

function GPS:IrParaProximoPonto()
    local pontos = self.pontosAtuais or {}
    -- missão de treinar: recalcula a ordem (o mais perto de onde você está AGORA)
    local etapa = self.etapaAtual
    if etapa and etapa.tipo == "treinar" and self.chaveAtual then
        pontos = self:PontosDaEtapa(self.chaveAtual, etapa)
        self.pontosAtuais = pontos
        if (self.indicePonto or 0) == 0 or GetTime() - (self.ultimoMeLeve or 0) > 30 then self.indicePonto = 0 end
        self.ultimoMeLeve = GetTime()
    end
    -- coletando e já na zona: segue a rota do mapinha, ponto por ponto
    if etapa and etapa.tipo == "coletar" and self.chaveAtual then
        local aqui = self:PosicaoJogador()
        local nos = aqui and self:NosNoMapa(self.chaveAtual, etapa, aqui) or {}
        if nos[1] and nos[1].fixo then return self:ProximoDaRota(aqui) end
    end
    if #pontos == 0 then
        return self:Print("esta missão não tem local no mapa.")
    end
    self.indicePonto = ((self.indicePonto or 0) % #pontos) + 1
    self:MarcarNoMapa(pontos[self.indicePonto])
end

----------------------------------------------------------------------
-- Conteúdo da missão
----------------------------------------------------------------------

-- "(3 no banco)" quando parte do que você tem está guardada no banco
local function NoBanco(id)
    local n = GPS.QuantidadeNoBanco and GPS:QuantidadeNoBanco(id) or 0
    return n > 0 and ("  |cff66bbff+" .. n .. " no banco|r") or ""
end

function GPS:Objetivos(etapa, info)
    local obj, custoFalta = {}, 0
    local skill = info and info.skill or 0

    local function precoTxt(id)
        local p = self:Preco(id)
        local rotulo = p and self:RotuloPreco(id, true)
        return rotulo and Cinza("  " .. rotulo .. " cada") or "", p
    end
    local function nomeComIcone(item)
        local ic = item.id and IconeDoItem(item.id)
        return (ic and Icone(ic, 14) .. " " or "") .. self:NomeItem(item)
    end

    if etapa.tipo == "treinar" then
        local max = info and info.max or 0
        local acao = (etapa.guia and etapa.guia.tipo == "missao" and "Completar a missão " .. etapa.guia.nome .. " (rank ")
            or (etapa.guia and etapa.guia.tipo == "livro" and "Ler o livro (rank ") or "Treinar o rank "
        table.insert(obj, { texto = acao .. (NOME_RANK[etapa.max] or "") .. (etapa.guia and ")" or ""), ok = max >= etapa.max })
        for _, it in ipairs(etapa.guia and etapa.guia.itens or {}) do
            local tem = GPS:Quantidade(it.id)
            table.insert(obj, {
                texto = string.format("%s: %d/%d%s", nomeComIcone(it), math.min(tem, it.qtd), it.qtd, NoBanco(it.id)),
                ok = tem >= it.qtd,
            })
        end
        if etapa.nivel and etapa.nivel > 1 then
            local nivel = UnitLevel("player")
            table.insert(obj, {
                texto = string.format("Nível %d %s", etapa.nivel, nivel >= etapa.nivel and "" or Vermelho("(você é " .. nivel .. ")")),
                ok = nivel >= etapa.nivel,
            })
        end
        for _, item in ipairs(etapa.itens or {}) do
            local tem = GPS:Quantidade(item.id)
            table.insert(obj, {
                texto = string.format("%s: %d/%d", nomeComIcone(item), math.min(tem, item.qtd), item.qtd),
                ok = tem >= item.qtd,
            })
        end

    elseif etapa.tipo == "coletar" then
        table.insert(obj, { texto = string.format("Chegar na skill %d  " .. Cinza("(%d/%d)"), etapa.ate, skill, etapa.ate), ok = skill >= etapa.ate })
        for _, item in ipairs(etapa.itens or {}) do
            local tem = GPS:Quantidade(item.id)
            table.insert(obj, { texto = string.format("%s: tem %d%s%s", nomeComIcone(item), tem, NoBanco(item.id), (precoTxt(item.id))), info = true })
        end

    elseif etapa.tipo == "craftar" then
        local restantes = self:CraftsRestantes(etapa, info)
        table.insert(obj, {
            texto = string.format("Craftar %s %s", nomeComIcone(etapa.receita), Ouro("x" .. restantes)),
            ok = restantes == 0,
        })
        for _, r in ipairs(etapa.reagentes or {}) do
            local precisa = r.qtd * restantes
            local tem = GPS:Quantidade(r.id)
            local txtPreco, p = precoTxt(r.id)
            if p and tem < precisa then custoFalta = custoFalta + p * (precisa - tem) end
            table.insert(obj, {
                texto = string.format("%s: %d/%d%s%s", nomeComIcone(r), math.min(tem, precisa), precisa, NoBanco(r.id), txtPreco),
                ok = tem >= precisa,
            })
        end
        if custoFalta > 0 then
            table.insert(obj, { texto = "Comprar o que falta: " .. self:Ouro(custoFalta), info = true })
        end
    end
    return obj
end

local ALTURA_GPS = 664 -- altura fixa da janela do GPS (dentro do Guia ela é ampliada para ocupar o espaço)

function GPS:AtualizarAbas(skills)
    local f = self.rastreador
    local primarias, secundarias = self:Primarias(), self:Secundarias()
    local slots = { primarias[1], primarias[2], secundarias[1], secundarias[2] }
    local atual = self:ChaveRastreada()
    for i, a in ipairs(f.abas) do
        local chave = slots[i]
        a:Show()
        if chave then
            local def = self.profissoes[chave]
            local info = skills[chave]
            a.chave = chave
            a.icone:SetTexture(def.icone)
            a.icone:Show()
            a.nome:SetText(def.curto or def.nome)
            a.skill:SetText(info and string.format("%d/%d", info.skill, info.max) or Cinza("não aprendida"))
            a.vazio:Hide()
            local ativa = chave == atual
            if a.SetBackdropColor then a:SetBackdropColor(unpack(ativa and COR.abaAtiva or COR.abaInativa)) end
            a.linha:SetShown(ativa)
            a.linha:SetColorTexture(COR.azul[1], COR.azul[2], COR.azul[3], 1)
            a.icone:SetDesaturated(not ativa)
            a.nome:SetTextColor(ativa and 1 or 0.6, ativa and 0.82 or 0.6, ativa and 0 or 0.6)
        else
            a.chave = nil
            a.icone:Hide()
            a.nome:SetText("")
            a.skill:SetText("")
            a.linha:Hide()
            a.vazio:Show()
            if a.SetBackdropColor then a:SetBackdropColor(unpack(COR.abaInativa)) end
        end
    end
end

function GPS:AtualizarInterface(skills)
    local f = self.rastreador
    if not f then return end

    local chave = self:ChaveRastreada()
    if not chave then
        self.chaveAtual, self.etapaAtual = nil, nil
        f:Hide()
        return
    end
    local def = self.profissoes[chave]
    local idx, etapa, info = self:EtapaAtual(chave, skills)
    self.chaveAtual, self.etapaAtual = chave, etapa
    self.resumoMissao = etapa and (def.nome .. ": " .. etapa.titulo) or (def.nome .. ": rota completa")

    if not f:IsVisible() then return end -- dentro da aba: só desenha com o Guia aberto

    self:AtualizarAbas(skills)

    -- Progresso
    local skill = info and info.skill or 0
    local max = info and info.max or 0
    f.rank:SetText(info and string.format("%s  " .. Cinza("•") .. "  skill %d / %d", Ouro(NOME_RANK[max] or "Sem rank"), skill, max)
        or Cinza("Você ainda não aprendeu esta profissão"))
    f.rota:SetText(Cinza(string.format("Rota %d%%", math.floor(skill / 3))))
    if etapa and etapa.tipo ~= "treinar" then
        local total = math.max(1, etapa.ate - etapa.de)
        local feito = math.max(0, math.min(total, skill - etapa.de))
        f.barra:SetValue(feito / total)
        f.barra:SetStatusBarColor(COR.azul[1], COR.azul[2], COR.azul[3])
        f.barra.texto:SetText(string.format("Etapa %d a %d   (%d de %d)", etapa.de, etapa.ate, feito, total))
    elseif etapa then
        f.barra:SetValue(1)
        f.barra.texto:SetText("Hora de ir ao treinador")
    else
        f.barra:SetValue(1)
        f.barra.texto:SetText("Rota concluída!")
    end

    -- Cartão da missão
    local y = 134
    local topoCartao = y
    y = y + 10
    local function colocar(fs, recuo, espaco)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", M + 10 + (recuo or 0), -y)
        fs:Show()
        y = y + fs:GetStringHeight() + (espaco or 4)
    end
    for _, fs in ipairs(f.linhas) do fs:Hide() end

    if not etapa then
        f.passo:SetText("ROTA COMPLETA")
        colocar(f.passo, 0, 4)
        f.missao:SetText(Verde("Parabéns! ") .. "Você chegou ao fim da rota de " .. def.nome .. ".")
        colocar(f.missao, 0, 8)
        f.bGuia:Hide()
        f.separador:Hide()
        f.locais:Hide()
        f.dica:Hide()
        f.financas:Hide()
        f.bOQueVender:Hide()
        f.seguinte:Hide()
        self.pontosAtuais = {}
    else
        f.passo:SetText(string.format("MISSÃO %d DE %d", idx, #def.etapas))
        colocar(f.passo, 0, 3)
        local faixa = etapa.tipo == "treinar" and "" or Cinza(string.format("[%d-%d] ", etapa.de, etapa.ate))
        f.missao:SetText(faixa .. etapa.titulo)
        colocar(f.missao, 0, 8)

        for i, o in ipairs(self:Objetivos(etapa, info)) do
            local fs = self:Linha(i)
            local marca = (o.ok == true and MARCA_OK) or (o.info and MARCA_INFO) or MARCA_PENDENTE
            fs:SetText(marca .. "  " .. (o.ok == true and Cinza(o.texto) or o.texto))
            colocar(fs, 0, 4)
        end

        -- Locais
        self.pontosAtuais = self:PontosDaEtapa(chave, etapa)
        local idEtapa = chave .. ":" .. idx
        if self.ultimaEtapa ~= idEtapa then
            self.ultimaEtapa = idEtapa
            self.indicePonto = 0
        end
        local locaisTxt
        if etapa.tipo == "treinar" and etapa.guia then
            locaisTxt = Icone(PONTO_TREINADOR, 14) .. "  " .. Azul(#self.pontosAtuais > 0 and self.pontosAtuais[1].nome or "?")
                .. (etapa.guia.tipo == "missao" and " dá a missão" or " vende o livro")
        elseif etapa.tipo == "treinar" then
            local n = 0
            for _, p in ipairs(self.pontosAtuais) do
                if p.nome and p.nome:find("^Treinador") then n = n + 1 end
            end
            locaisTxt = Icone(PONTO_TREINADOR, 14) .. "  " .. Azul(n .. " treinadores") .. " da sua facção ensinam este rank"
        elseif etapa.tipo == "coletar" then
            local mapaAtual = self:PosicaoJogador()
            local aqui = mapaAtual and #self:NosNoMapa(chave, etapa, mapaAtual) or 0
            locaisTxt = Icone(PONTO_COLETA, 14) .. "  " .. (aqui > 0 and (Azul(aqui .. " pontos de coleta") .. " nesta zona")
                or "Nada nesta zona. Clique em " .. Ouro("Me leve lá") .. ".")
        end
        if locaisTxt then
            y = y + 2
            f.separador:ClearAllPoints()
            f.separador:SetPoint("TOPLEFT", M + 10, -y)
            f.separador:SetPoint("TOPRIGHT", -M - 10 - COL2, -y)
            f.separador:Show()
            y = y + 7
            f.locais:SetText(locaisTxt)
            colocar(f.locais, 0, 6)
        else
            f.separador:Hide()
            f.locais:Hide()
        end

        if etapa.dica then
            f.dica:SetText(MARCA_DICA .. " " .. etapa.dica)
            colocar(f.dica, 0, 6)
        else
            f.dica:Hide()
        end

        -- Dinheiro: custo para terminar a rota x seu ouro, e o que vender se faltar
        local txtFin, faltaOuro = self:TextoFinancas(chave)
        if txtFin then
            f.financas:SetText(Icone("Interface\\MoneyFrame\\UI-GoldIcon", 12) .. "  " .. txtFin)
            colocar(f.financas, 0, 6)
        else
            f.financas:Hide()
        end
        if faltaOuro then
            f.bOQueVender:ClearAllPoints()
            f.bOQueVender:SetPoint("TOPLEFT", M + 10, -y)
            f.bOQueVender:Show()
            y = y + 22 + 6
        else
            f.bOQueVender:Hide()
        end

        -- Missão ou livro que libera o rank: botão para o guia detalhado
        if etapa.guia then
            f.bGuia:SetText(etapa.guia.tipo == "missao" and "Guia da missão" or "Guia do livro")
            f.bGuia:ClearAllPoints()
            f.bGuia:SetPoint("TOPLEFT", M + 10, -y)
            f.bGuia:Show()
            y = y + 22 + 6
        else
            f.bGuia:Hide()
        end
    end

    -- botões dentro do cartão da missão
    y = y + 4
    f.bMapa:ClearAllPoints()
    f.bMapa:SetPoint("TOPLEFT", M + 10, -y)
    f.bVender:ClearAllPoints()
    f.bVender:SetPoint("LEFT", f.bMapa, "RIGHT", 4, 0)
    y = y + 26 + 10
    f.cartao:ClearAllPoints()
    f.cartao:SetPoint("TOPLEFT", M, -topoCartao)
    f.cartao:SetPoint("TOPRIGHT", -M - COL2, -topoCartao)
    f.cartao:SetHeight(y - topoCartao)
    y = y + 8

    y = self:DesenharColuna2(f, def, idx, info, y)
    local prox = nil -- a segunda coluna já mostra as próximas etapas
    if prox then
        f.seguinte:SetText("Depois:  " .. prox.titulo)
        f.seguinte:ClearAllPoints()
        f.seguinte:SetPoint("TOPLEFT", M + 2, -y)
        f.seguinte:Show()
        y = y + f.seguinte:GetStringHeight() + 10
    else
        f.seguinte:Hide()
    end

    f.bScan:Hide() -- o scan fica no painel da Casa de Leilões
    if #(self.pontosAtuais or {}) > 0 then f.bMapa:Enable() else f.bMapa:Disable() end

    -- Altura FIXA: não cresce e encolhe a cada troca de profissão/etapa (a janela "pulava").
    -- Só cresce se uma etapa precisar de mais espaço, e aí fica nesse tamanho.
    local precisa = y + M
    f.alturaFixa = math.max(f.alturaFixa or ALTURA_GPS, precisa)
    if math.abs(f:GetHeight() - f.alturaFixa) > 0.5 then f:SetHeight(f.alturaFixa) end
end

----------------------------------------------------------------------
-- Escolha das 2 profissões
----------------------------------------------------------------------

local CARTAO_L, CARTAO_A = 124, 112

function GPS:CriarEscolha()
    local primarias, secundarias = {}, {}
    for _, chave in ipairs(self.ordem) do
        table.insert(self.profissoes[chave].secundaria and secundarias or primarias, chave)
    end
    local colunas = math.max(3, #primarias, #secundarias)
    colunas = math.min(colunas, 4)
    local largura = math.max(M * 2 + colunas * CARTAO_L + (colunas - 1) * 10, 380)
    local e = CriarJanela("GPSProfissaoEscolha", largura, "Escolha suas profissões")
    self.escolha = e
    e:SetFrameStrata("DIALOG")
    e:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    e:Hide()
    e.fechar:SetScript("OnClick", function() e:Hide() end)

    e.texto = Texto(e, "GameFontHighlight", largura - 2 * M)
    e.texto:SetPoint("TOPLEFT", M, -40)
    e.texto:SetText("O GPS vai guiar só as profissões que você escolher. Dá para trocar depois nas Configurações.")

    e.cartoes = {}
    local y = 40 + 30
    local function Secao(titulo, lista, grupo)
        local t = Texto(e, "GameFontNormal")
        t:SetPoint("TOPLEFT", M, -y)
        t:SetText(titulo)
        y = y + 20
        local x0 = (largura - (#lista * CARTAO_L + (#lista - 1) * 10)) / 2
        for n, chave in ipairs(lista) do
            local def = self.profissoes[chave]
            local c = Caixa(e, COR.abaInativa, { 1, 1, 1, 0.12 }, "Button")
            c:SetSize(CARTAO_L, CARTAO_A)
            c:SetPoint("TOPLEFT", x0 + (n - 1) * (CARTAO_L + 10), -y)
            c.chave, c.grupo = chave, grupo
            c.icone = c:CreateTexture(nil, "ARTWORK")
            c.icone:SetSize(44, 44)
            c.icone:SetPoint("TOP", 0, -12)
            c.icone:SetTexture(def.icone)
            c.icone:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            c.nome = c:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            c.nome:SetPoint("TOP", c.icone, "BOTTOM", 0, -7)
            c.nome:SetWidth(CARTAO_L - 8)
            c.nome:SetText(def.nome)
            c.status = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            c.status:SetPoint("TOP", c.nome, "BOTTOM", 0, -4)
            c.marca = c:CreateTexture(nil, "OVERLAY")
            c.marca:SetSize(22, 22)
            c.marca:SetPoint("TOPRIGHT", -5, -5)
            c.marca:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
            c:SetScript("OnClick", function(s) GPS:AlternarSelecao(s.chave, s.grupo) end)
            table.insert(e.cartoes, c)
        end
        y = y + CARTAO_A + 14
    end
    Secao("Primárias  |cff9a9a9a(escolha 2)|r", primarias, "pri")
    if #secundarias > 0 then Secao("Secundárias  |cff9a9a9a(escolha até 2)|r", secundarias, "sec") end
    e.limitePri = math.min(2, #primarias)

    e.confirmar = Botao(e, "Confirmar", 150, 28)
    e.confirmar:SetPoint("TOP", e, "TOP", 0, -y)
    e.confirmar:SetScript("OnClick", function() GPS:ConfirmarEscolha() end)
    e:SetHeight(y + 28 + M + 4)
end

function GPS:AbrirEscolha()
    local e = self.escolha
    local skills = self:LerSkills()
    self.selecao, self.selecaoSec = self:Primarias(), self:Secundarias()
    -- Primeira vez: marca as que o personagem já aprendeu
    if #self.selecao == 0 and #self.selecaoSec == 0 then
        for _, chave in ipairs(self.ordem) do
            if skills[chave] then
                local lista = self.profissoes[chave].secundaria and self.selecaoSec or self.selecao
                if #lista < 2 then table.insert(lista, chave) end
            end
        end
    end
    self:AtualizarEscolha()
    e:Show()
end

function GPS:AlternarSelecao(chave, grupo)
    local lista = grupo == "sec" and self.selecaoSec or self.selecao
    for n, c in ipairs(lista) do
        if c == chave then
            table.remove(lista, n)
            return self:AtualizarEscolha()
        end
    end
    if #lista >= 2 then table.remove(lista, 1) end
    table.insert(lista, chave)
    self:AtualizarEscolha()
end

function GPS:AtualizarEscolha()
    local e = self.escolha
    local skills = self:LerSkills()
    for _, c in ipairs(e.cartoes) do
        local lista = c.grupo == "sec" and self.selecaoSec or self.selecao
        local marcado = false
        for _, s in ipairs(lista) do
            if s == c.chave then marcado = true end
        end
        local info = skills[c.chave]
        c.status:SetText(info and ("Sua skill: " .. info.skill) or Cinza("Ainda não aprendida"))
        c.marca:SetShown(marcado)
        c.icone:SetDesaturated(not marcado)
        if c.SetBackdropColor then
            c:SetBackdropColor(unpack(marcado and COR.abaAtiva or COR.abaInativa))
            if marcado then
                c:SetBackdropBorderColor(COR.borda[1], COR.borda[2], COR.borda[3], 1)
            else
                c:SetBackdropBorderColor(1, 1, 1, 0.12)
            end
        end
    end
    if #self.selecao == e.limitePri then
        e.confirmar:Enable()
        e.confirmar:SetText("Confirmar")
    else
        e.confirmar:Disable()
        e.confirmar:SetText(string.format("Escolha %d primária%s", e.limitePri - #self.selecao, e.limitePri - #self.selecao > 1 and "s" or ""))
    end
end

-- Coloca nas abas, sozinho, as profissões que o personagem aprendeu
-- (até 2 primárias e 2 secundárias; respeita as que o jogador tirou de propósito)
function GPS:DetectarProfissoes(skills)
    skills = skills or self:LerSkills()
    GPSProfissaoChar.escolhidas = GPSProfissaoChar.escolhidas or {}
    GPSProfissaoChar.secundarias = GPSProfissaoChar.secundarias or {}
    local removidas = GPSProfissaoChar.removidas or {}
    local novas = {}
    for _, chave in ipairs(self.ordem) do
        if skills[chave] and not removidas[chave] then
            local lista = self.profissoes[chave].secundaria and GPSProfissaoChar.secundarias or GPSProfissaoChar.escolhidas
            local tem = false
            for _, c in ipairs(lista) do
                if c == chave then tem = true end
            end
            if not tem and #lista < 2 then
                table.insert(lista, chave)
                table.insert(novas, self.profissoes[chave].nome)
            end
        end
    end
    if #novas > 0 then
        self:Print("profissão detectada: " .. table.concat(novas, ", ") .. ". O GPS já começa do seu nível.")
        if not GPSProfissaoChar.rastreando then GPSProfissaoChar.rastreando = self:Escolhidas()[1] end
        self:Atualizar()
    end
end

function GPS:ConfirmarEscolha()
    -- As que o personagem tem mas o jogador desmarcou não voltam sozinhas
    GPSProfissaoChar.removidas = {}
    local marcadas = {}
    for _, c in ipairs(self.selecao) do marcadas[c] = true end
    for _, c in ipairs(self.selecaoSec) do marcadas[c] = true end
    for chave in pairs(self:LerSkills()) do
        if not marcadas[chave] then GPSProfissaoChar.removidas[chave] = true end
    end
    GPSProfissaoChar.escolhidas = { unpack(self.selecao) }
    GPSProfissaoChar.secundarias = { unpack(self.selecaoSec) }
    GPSProfissaoChar.rastreando = self.selecao[1]
    self.escolha:Hide()
    local nomes = {}
    for _, c in ipairs(self:Escolhidas()) do table.insert(nomes, self.profissoes[c].nome) end
    self:Print("profissões escolhidas: " .. table.concat(nomes, ", ") .. ".")
    self:Restaurar()
end

----------------------------------------------------------------------
-- Botão do addon na tela
----------------------------------------------------------------------

function GPS:PosicionarIcone()
    local b = self.iconeFlutuante
    b:ClearAllPoints()
    local p = GPSProfissaoChar.posIcone
    if p then
        b:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        b:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -230, -40)
    end
end

function GPS:CriarIconeFlutuante()
    local b = CreateFrame("Button", "GPSProfissaoIcone", UIParent)
    self.iconeFlutuante = b
    b:SetSize(TAMANHO_BOTAO, TAMANHO_BOTAO)
    b:SetScale(GPSProfissaoChar.escalaIcone or 1)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(20)
    b:SetClampedToScreen(true)
    b:SetMovable(true)
    b:EnableMouse(true)
    b:RegisterForDrag("LeftButton")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    -- visual igual ao da Rota Certa: sombra suave embaixo, ícone liso (filtro TRILINEAR) e um
    -- brilho dourado discreto só com o mouse em cima
    local BRILHO = "Interface\\AddOns\\GPSProfissao\\Icone\\brilho"
    local sombra = b:CreateTexture(nil, "BACKGROUND")
    sombra:SetPoint("TOPLEFT", -4, 4)
    sombra:SetPoint("BOTTOMRIGHT", 4, -4)
    sombra:SetTexture(BRILHO, nil, nil, "TRILINEAR")
    sombra:SetVertexColor(0, 0, 0, 0.55)

    b.icone = b:CreateTexture(nil, "ARTWORK")
    b.icone:SetAllPoints()
    b.icone:SetTexture(ICONE_ADDON, nil, nil, "TRILINEAR")

    local brilho = b:CreateTexture(nil, "HIGHLIGHT")
    brilho:SetPoint("TOPLEFT", -5, 5)
    brilho:SetPoint("BOTTOMRIGHT", 5, -5)
    brilho:SetTexture(BRILHO, nil, nil, "TRILINEAR")
    brilho:SetVertexColor(1, 0.85, 0.4, 0.5)
    brilho:SetBlendMode("ADD")

    b:SetScript("OnMouseDown", function(s)
        s.icone:ClearAllPoints()
        s.icone:SetPoint("TOPLEFT", 1, -1)
        s.icone:SetPoint("BOTTOMRIGHT", -1, 1)
    end)
    b:SetScript("OnMouseUp", function(s)
        s.icone:ClearAllPoints()
        s.icone:SetAllPoints()
    end)
    b:SetScript("OnDragStart", function(s)
        GameTooltip:Hide()
        s:StartMoving()
    end)
    b:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        s.icone:ClearAllPoints()
        s.icone:SetAllPoints()
        s.soltouEm = GetTime()
        local p, _, rp, x, y = s:GetPoint()
        GPSProfissaoChar.posIcone = { p, rp, x, y }
    end)
    b:SetScript("OnClick", function(s, botao)
        if s.soltouEm and GetTime() - s.soltouEm < 0.3 then return end -- foi só um arrasto
        if botao == "RightButton" then
            GPS:AlternarRastreador() -- botão direito: GPS de Profissão
        else
            GPS:AlternarGuia() -- clique: Guia de Itens da Sodoma
        end
    end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_LEFT")
        GameTooltip:SetText(GPS.COR .. "Guia de Itens da Sodoma|r")
        if GPS.resumoMissao then GameTooltip:AddLine(GPS.resumoMissao, 1, 0.82, 0, true) end
        GameTooltip:AddLine("Clique: Guia de Itens da Sodoma", 1, 1, 1)
        GameTooltip:AddLine("Botão direito: GPS de Profissão", 1, 1, 1)
        GameTooltip:AddLine("Arrastar: mover o botão", 0.7, 0.7, 0.7)
        GameTooltip:AddLine(" ")
        GPS:TooltipOnline(GameTooltip)
        GameTooltip:Show()
        GPS.tooltipOnline = s
    end)
    b:SetScript("OnLeave", function()
        GameTooltip:Hide()
        GPS.tooltipOnline = nil
    end)

    -- Bolinha verde com o número de pessoas online com o GPS
    b.selo = CreateFrame("Frame", nil, b)
    b.selo:SetSize(14, 14)
    b.selo:SetPoint("BOTTOMRIGHT", 5, -5)
    b.selo:SetFrameLevel(b:GetFrameLevel() + 3)
    local bolinha = b.selo:CreateTexture(nil, "ARTWORK")
    bolinha:SetAllPoints()
    bolinha:SetTexture("Interface\\COMMON\\Indicator-Green")
    b.selo.numero = b.selo:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    b.selo.numero:SetPoint("CENTER", 0, 0)
    b.selo:Hide()

    self:PosicionarIcone()
end

function GPS:AtualizarPresenca()
    local n = #self:ListaOnline(true)
    local extra = #self:ListaOnline() - n
    local b = self.iconeFlutuante
    if b and b.selo then
        b.selo.numero:SetText(n)
        b.selo:SetShown(n > 0)
    end
    local f = self.rastreador
    if f and f.online then
        local texto = n > 0 and ("|cff40ff40•|r " .. n .. " online") or "|cff808080• 0 online|r"
        if extra > 0 then texto = texto .. " |cff66bbff+" .. extra .. "|r" end
        f.online.texto:SetText(texto)
    end
    -- Atualiza o tooltip se ele estiver aberto
    local dono = self.tooltipOnline
    if dono and GameTooltip:IsOwned(dono) and dono:IsMouseOver() then
        dono:GetScript("OnEnter")(dono)
    end
end

function GPS:TamanhoIcone(escala)
    escala = math.max(0.6, math.min(2.5, escala))
    GPSProfissaoChar.escalaIcone = escala
    self.iconeFlutuante:SetScale(escala)
    self:PosicionarIcone()
end

----------------------------------------------------------------------
-- Janela "Vender hoje"
----------------------------------------------------------------------

local LINHAS_VENDA = 20 -- duas colunas de 10 (largura do Guia)

local LARGURA_VENDA = 836

-- Texto de uma linha só: o que não cabe vira "..." (nunca sai da caixa)
local function UmaLinha(fs)
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    if fs.SetMaxLines then fs:SetMaxLines(1) end
    if fs.SetNonSpaceWrap then fs:SetNonSpaceWrap(false) end
    return fs
end

function GPS:CriarJanelaVendas()
    local L = LARGURA_VENDA
    local v = CriarJanela("GPSProfissaoVendas", L, "Vender hoje")
    self.vendas = v
    v:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
    v:SetClampedToScreen(true)
    v:Hide()
    v.fechar:SetScript("OnClick", function() v:Hide() end)

    v.sub = Texto(v, "GameFontHighlightSmall", L - 2 * M)
    v.sub:SetPoint("TOPLEFT", M, -38)
    v.sub:SetTextColor(0.75, 0.75, 0.75)

    -- Corpo logo abaixo do subtítulo (acompanha a altura dele)
    v.corpo = CreateFrame("Frame", nil, v)
    v.corpo:SetPoint("TOPLEFT", v.sub, "BOTTOMLEFT", 0, -8)
    v.corpo:SetSize(L - 2 * M, 10)

    v.linhas = {}
    for i = 1, LINHAS_VENDA do
        local l = Caixa(v.corpo, COR.cartao, COR.bordaCartao)
        local metade = math.ceil(LINHAS_VENDA / 2)
        local larg = (L - 2 * M - 10) / 2
        l:SetSize(larg, 40)
        l:SetPoint("TOPLEFT", i > metade and (larg + 10) or 0, -((i - 1) % metade) * 44)
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(30, 30)
        l.icone:SetPoint("LEFT", 5, 0)
        l.nome = UmaLinha(Texto(l, "GameFontHighlight"))
        l.nome:SetPoint("TOPLEFT", l.icone, "TOPRIGHT", 8, -1)
        l.nome:SetPoint("RIGHT", l, "RIGHT", -8, 0)
        l.valor = UmaLinha(Texto(l, "GameFontHighlightSmall"))
        l.valor:SetPoint("BOTTOMLEFT", l.icone, "BOTTOMRIGHT", 8, 1)
        l.valor:SetPoint("RIGHT", l, "RIGHT", -8, 0)
        l:EnableMouse(true)
        l:SetScript("OnEnter", function(s)
            if not s.id then return end
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
            GameTooltip:SetItemByID(s.id)
            if s.detalhe then
                GameTooltip:AddLine(" ")
                for _, linha in ipairs(s.detalhe) do GameTooltip:AddLine(linha, 1, 1, 1, true) end
            end
            GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        v.linhas[i] = l
    end

    v.vazio = Texto(v.corpo, "GameFontHighlight", L - 2 * M)
    v.vazio:SetPoint("TOPLEFT", 0, -4)

    v.oport = Texto(v, "GameFontHighlightSmall", L - 2 * M)
    v.oport:SetSpacing(2)
end

-- Ajusta a altura da janela ao que foi escrito (nada fica fora da caixa)
function GPS:AjustarJanelaVendas(linhasUsadas)
    local v = self.vendas
    local porColuna = math.min(linhasUsadas, math.ceil(LINHAS_VENDA / 2))
    local alturaCorpo = linhasUsadas > 0 and (porColuna * 44 - 4) or (v.vazio:GetStringHeight() + 8)
    v.corpo:SetHeight(alturaCorpo)
    v.oport:ClearAllPoints()
    v.oport:SetPoint("TOPLEFT", v.corpo, "BOTTOMLEFT", 0, -10)
    local altura = 38 + v.sub:GetStringHeight() + 8 + alturaCorpo + 10 + v.oport:GetStringHeight() + M + 4
    v:SetHeight(math.ceil(altura))
end

function GPS:AlternarVendas()
    if self.vendas:IsShown() then
        self.vendas:Hide()
    else
        self.vendas:Show()
        self:AtualizarVendas()
    end
end

function GPS:AtualizarVendas()
    local v = self.vendas
    if not v or not v:IsShown() then return end

    local idade = self:IdadeDoScan()
    if not idade then
        v.sub:SetText("Nenhum scan ainda. Abra a Casa de Leilões e clique em Escanear.")
    elseif idade < 60 then
        v.sub:SetText(string.format("Bolsa e banco • último scan há %d min", idade))
    else
        v.sub:SetText(string.format("Bolsa e banco • scan de %d h atrás: |cffff6655escaneie de novo|r (só uso preço de até 8 h)", math.floor(idade / 60)))
    end
    if self.ValorVendavel then
        local total, doBanco = self:ValorVendavel()
        if total > 0 then
            v.sub:SetText(v.sub:GetText() .. "\nTotal: " .. self:Ouro(total)
                .. (doBanco > 0 and (" |cff66bbff(" .. self:Ouro(doBanco) .. " no banco)|r") or "")
                .. Cinza("  • o que a rota usa fica guardado"))
        end
    end

    local lista = self:MelhoresVendas(LINHAS_VENDA)
    -- Sem preço recente (seu scan ou da guilda) a seção não tem como decidir: pede um scan
    local temPreco = idade and idade < 480
    if not temPreco and self.PrecoRecenteDaRede then temPreco = self:PrecoRecenteDaRede() end
    if #lista == 0 and not temPreco then
        v.sub:SetText("|cffffd100Faça um scan na Casa de Leilões para começar a usar esta seção.|r\n"
            .. Cinza("Abra a Casa de Leilões e clique em \"Escanear leilão\" (botão vermelho ao lado). Leva menos de 1 minuto."))
    end
    for i, l in ipairs(v.linhas) do
        local item = lista[i]
        if item then
            local nome, _, _, _, _, _, _, _, _, icone = GetItemInfo(item.id)
            l.id = item.id
            l.icone:SetTexture(icone or GPS:IconeItem(item.id))
            local onde = ""
            if item.banco and item.banco > 0 then
                onde = (item.bolsa and item.bolsa > 0) and string.format("  |cff66bbff(%d no banco)|r", item.banco)
                    or "  |cff66bbff(no banco)|r"
            end
            l.nome:SetText(string.format("%s x%d%s%s", nome or GPS:NomeDoItem(item.id), item.qtd, onde,
                item.alta and ("  " .. self:TextoAlta(item.alta, true)) or ""))
            l.detalhe = nil
            if item.onde == "criar" then
                -- Criar e vender: o reagente vale mais transformado
                local pl = item.criar
                local nomeR = GetItemInfo(pl.reagente) or ("item " .. pl.reagente)
                l.nome:SetText(string.format("|cff4dff66Criar|r %s x%d%s", nome or GPS:NomeDoItem(item.id), pl.gera,
                    item.alta and ("  " .. self:TextoAlta(item.alta, true)) or "")
                    .. "  " .. Cinza(string.format("com %d %s", pl.usa, nomeR)))
                l.valor:SetText(string.format("Leilão: %s  |cff4dff66+%s a mais que vender cru|r%s",
                    self:Ouro(pl.recebe), self:Ouro(pl.ganhoExtra),
                    pl.custoComprar > 0 and Cinza("  comprar " .. self:Ouro(pl.custoComprar)) or ""))
                l.detalhe = {
                    string.format("|cffffd100Crie %d vez%s e venda %d %s|r no %s a %s cada.", pl.vezes, pl.vezes > 1 and "es" or "",
                        pl.gera, nome or "itens", pl.onde == "vendedor" and "vendedor" or "leilão", self:Ouro(pl.recebeUnit)),
                    string.format("Usa %d %s seus. Vendido cru, isso daria menos %s.", pl.usa, nomeR, self:Ouro(pl.ganhoExtra)),
                }
                if #pl.comprar > 0 then
                    table.insert(l.detalhe, "|cffffd100Falta comprar:|r")
                    for _, c in ipairs(pl.comprar) do
                        table.insert(l.detalhe, string.format("  %dx %s - %s (%s)", c.qtd, GetItemInfo(c.id) or ("item " .. c.id),
                            self:Ouro((c.unit or 0) * c.qtd), c.fonte == "vendedor" and "vendedor" or "leilão"))
                    end
                else
                    table.insert(l.detalhe, "Você já tem todos os outros materiais (eles entram na conta pelo preço de compra).")
                end
                if pl.semDadosVenda then
                    table.insert(l.detalhe, "|cffff9933Ainda sem dados de quantos vendem por hora: a quantidade foi limitada a 5.|r")
                elseif pl.porHora then
                    table.insert(l.detalhe, string.format("Vende uns %d por hora: quantidade limitada a meio dia de vendas.", math.max(1, math.floor(pl.porHora))))
                end
            elseif item.fora then
                -- ninguém vende esta peça agora: sem preço inventado
                l.valor:SetText("|TInterface\\RAIDFRAME\\ReadyCheck-NotReady:14:14|t |cffff6060Este item não está no leilão|r")
                l.detalhe = {
                    "|cffff6060Ninguém está vendendo esta peça no leilão agora (último scan).|r",
                    item.ultimoReal and ("Último preço real visto nos seus scans: " .. self:Ouro(item.ultimoReal) .. ".")
                        or "Ela nunca apareceu à venda nos seus scans.",
                    "No painel do leilão você digita o preço e anuncia.",
                }
            elseif item.onde == "vendedor" then
                l.valor:SetText("Vendedor: " .. self:Ouro(item.vendedor) .. "  " .. Cinza("(item cinza)"))
            else
                -- Origem: dropado/criado não custou nada; comprado mostra o que você pagou
                local origem = {}
                if (item.gratis or 0) > 0 then table.insert(origem, item.gratis .. " dropado" .. (item.gratis > 1 and "s" or "")) end
                if (item.comprados or 0) > 0 then table.insert(origem, item.comprados .. " comprado" .. (item.comprados > 1 and "s" or "")) end
                if (item.criados or 0) > 0 then table.insert(origem, item.criados .. " criado" .. (item.criados > 1 and "s" or "")) end
                if (item.desconhecidos or 0) > 0 then table.insert(origem, item.desconhecidos .. " sem origem") end
                l.nome:SetText(l.nome:GetText() .. "  " .. Cinza(table.concat(origem, ", ")))
                local ganho
                if not item.custo then
                    ganho = "|cff4dff66você ganha " .. self:Ouro(item.ganho) .. " (não custou nada)|r"
                else
                    ganho = "|cff4dff66lucro " .. self:Ouro(item.ganho) .. "|r" .. (item.custo and Cinza("  custo " .. self:Ouro(item.custo)) or "")
                end
                l.valor:SetText("Leilão: " .. self:Ouro(item.leilao) .. "  " .. ganho)
                l.detalhe = {
                    "|cffffd100Vender " .. item.qtd .. " no leilão|r a " .. self:Ouro(item.unit) .. " cada (1 cobre abaixo do mais barato).",
                    "Você recebe " .. self:Ouro(item.leilao) .. " (já sem os 5% do leilão).",
                    "No vendedor daria só " .. self:Ouro(item.vendedor) .. ".",
                    self.TextoGiro and self:TextoGiro(item.id) or "Vendas por hora: faça dois scans com 15 min ou mais de diferença.",
                    item.origemTexto and ("Seus: " .. item.origemTexto) or nil,
                }
                if item.incerto then
                    l.valor:SetText("|TInterface\\RAIDFRAME\\ReadyCheck-Waiting:14:14|t " .. l.valor:GetText())
                    table.insert(l.detalhe, 2, "|cffffd100Não tenho certeza do preço: " .. item.incerto .. ".|r")
                end
                if item.melhoria then
                    table.insert(l.detalhe, 2, "|cff66bbffPode ser melhoria para você: " .. item.melhoria .. ".|r")
                end
                if item.encalhou then
                    table.insert(l.detalhe, 2, string.format("|cffff9933%d voltou do leilão sem vender: o anúncio novo sai 1c abaixo do mais barato de agora.|r", item.encalhou.n))
                end
                if item.reservadoCriar then
                    table.insert(l.detalhe, 2, string.format("|cff4dff66Outros %d estão na linha \"Criar\": valem mais transformados.|r", item.reservadoCriar))
                end
                local porDia = self.VendaPorDia and self:VendaPorDia(item.id)
                if porDia and item.qtd > math.max(1, porDia) then
                    table.insert(l.detalhe, 2, string.format("|cffff9933Vende uns %d por dia: venda aos poucos (ou vai encalhar).|r", math.max(1, porDia)))
                end
            end
            l:Show()
        else
            l.id = nil
            l:Hide()
        end
    end

    -- Rodapé: a regra da lista. "Comprar e revender" saiu daqui (depende de alguém comprar): /gps revender
    v.oport:SetText(Cinza("Só aparece o que dá lucro: preço de scan recente, já tirando a taxa e o depósito do leilão, "
        .. "e acima do que você pagou."))

    -- Itens que ficaram de fora para não dar prejuízo (um por linha, o texto quebra dentro da caixa)
    local fora = self.vendasDeFora or {}
    if #fora > 0 then
        local linhas = { Cinza("Fora da lista para não dar prejuízo:") }
        for i = 1, math.min(3, #fora) do
            table.insert(linhas, Cinza("• " .. (GetItemInfo(fora[i].id) or "item") .. ": " .. fora[i].motivo))
        end
        if #fora > 3 then table.insert(linhas, Cinza("  e mais " .. (#fora - 3))) end
        v.oport:SetText(v.oport:GetText() .. "\n" .. table.concat(linhas, "\n"))
    end

    if #lista == 0 then
        v.vazio:SetText(idade and "Nada na bolsa ou no banco dá lucro certo no leilão agora."
            or "Faça um scan para ver o que vale vender.")
        v.vazio:Show()
    else
        v.vazio:Hide()
    end
    self:AjustarJanelaVendas(math.min(#lista, LINHAS_VENDA))
end

----------------------------------------------------------------------
-- Aparência e configurações
----------------------------------------------------------------------

function GPS:CoresDoTema()
    CalcularCores()
    return COR
end

function GPS:EscalaInterface()
    return Aparencia().escala
end

function GPS:AplicarAparencia()
    CalcularCores()
    for _, item in ipairs(REGISTRO) do
        local f, papel = item[1], item[2]
        local comMoldura = (papel == "fundo" and f.barraTitulo and pcall(AjustarMoldura, f) and f.moldura and f.moldura:IsShown())
            or (papel == "titulo" and f:GetParent() and f:GetParent().moldura and f:GetParent().moldura:IsShown())
        if comMoldura and papel == "fundo" and f.moldura and f.moldura.solido then
            f.moldura.solido:SetColorTexture(COR.fundo[1], COR.fundo[2], COR.fundo[3], 1)
        end
        if f.SetBackdropColor and not comMoldura then
            if papel == "fundo" then
                f:SetBackdropColor(unpack(COR.fundo))
                f:SetBackdropBorderColor(unpack(COR.borda))
            elseif papel == "titulo" then
                f:SetBackdropColor(unpack(COR.titulo))
            end
        end
    end
    local escala = Aparencia().escala
    -- a janela de configurações não muda de tamanho (a barrinha não foge do mouse enquanto você arrasta)
    for _, janela in ipairs({ self.rastreador, self.vendas, self.escolha, self.guia }) do
        if janela then janela:SetScale(escala) end
    end
    if self.config and self.config:IsShown() then self:AtualizarConfig() end
    self:Atualizar()
end

local function AbrirSeletorCor(r, g, b, aoMudar)
    local function lerCor()
        local nr, ng, nb = ColorPickerFrame:GetColorRGB()
        aoMudar(nr, ng, nb)
    end
    local function cancelar(anterior)
        anterior = anterior or ColorPickerFrame.previousValues or {}
        aoMudar(anterior.r or anterior[1] or r, anterior.g or anterior[2] or g, anterior.b or anterior[3] or b)
    end
    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b, hasOpacity = false,
            swatchFunc = lerCor, cancelFunc = cancelar,
        })
    else
        ColorPickerFrame.hasOpacity = false
        ColorPickerFrame.previousValues = { r = r, g = g, b = b }
        ColorPickerFrame.func = lerCor
        ColorPickerFrame.cancelFunc = cancelar
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame:Hide()
        ColorPickerFrame:Show()
    end
end

----------------------------------------------------------------------
-- Configurações
----------------------------------------------------------------------
local LARGURA_CFG = 380
local METAL = { 0.36, 0.34, 0.31 } -- a cor da borda da Casa de Leilões

-- Dica ao passar o mouse (título + explicação)
local function Dica(f, titulo, texto)
    f:HookScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText(titulo)
        GameTooltip:AddLine(texto, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    f:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Barrinha deslizante (como um controle de volume): trilho escuro, parte cheia na cor do tema,
-- botão dourado e o valor em %. Roda do mouse ajusta de passo em passo.
-- Aplica com uma pausinha enquanto arrasta (sem travar) e na hora em que você solta.
local function Barrinha(pai, rotulo, dica, y, ler, gravar, passo, minimo, maximo)
    local t = Texto(pai, "GameFontHighlight")
    t:SetPoint("TOPLEFT", M, -y)
    t:SetText(rotulo)
    local valor = Texto(pai, "GameFontNormal", 60)
    valor:SetJustifyH("RIGHT")
    valor:SetPoint("TOPRIGHT", -M, -y)

    local trilho = Caixa(pai, { 0, 0, 0, 0.75 }, { METAL[1], METAL[2], METAL[3], 1 }, nil, nil, 8)
    trilho:SetPoint("TOPLEFT", M, -y - 20)
    trilho:SetPoint("TOPRIGHT", -M, -y - 20)
    trilho:SetHeight(12)
    local cheio = trilho:CreateTexture(nil, "ARTWORK")
    cheio:SetPoint("TOPLEFT", 3, -3)
    cheio:SetPoint("BOTTOMLEFT", 3, 3)
    cheio:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")

    local sl = CreateFrame("Slider", nil, pai)
    sl:SetOrientation("HORIZONTAL")
    sl:SetPoint("TOPLEFT", trilho, "TOPLEFT", -2, 6)
    sl:SetPoint("BOTTOMRIGHT", trilho, "BOTTOMRIGHT", 2, -6)
    sl:SetMinMaxValues(minimo, maximo)
    sl:SetValueStep(passo)
    if sl.SetObeyStepOnDrag then sl:SetObeyStepOnDrag(true) end
    sl:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    local polegar = sl:GetThumbTexture()
    if polegar then polegar:SetSize(26, 26) end
    sl:EnableMouseWheel(true)
    Dica(sl, rotulo, dica)
    Dica(trilho, rotulo, dica)

    local arrastando, timer = false, nil
    local function Desenhar(v)
        valor:SetText(math.floor(v * 100 + 0.5) .. "%")
        local larg = math.max(1, trilho:GetWidth() - 6)
        cheio:SetWidth(math.max(1, larg * (v - minimo) / (maximo - minimo)))
        cheio:SetVertexColor(COR.azul[1], COR.azul[2], COR.azul[3], 0.9)
    end
    local function Aplicar(v)
        if timer then timer:Cancel(); timer = nil end
        v = math.floor(v / passo + 0.5) * passo
        if math.abs((ler() or 0) - v) > 0.001 then gravar(v) end
    end
    sl:SetScript("OnValueChanged", function(_, v, doUsuario)
        Desenhar(v)
        if doUsuario == false then return end
        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(arrastando and 0.15 or 0, function() timer = nil; Aplicar(v) end)
    end)
    sl:SetScript("OnMouseDown", function() arrastando = true end)
    sl:SetScript("OnMouseUp", function(s) arrastando = false; Aplicar(s:GetValue()) end)
    sl:SetScript("OnMouseWheel", function(s, d)
        s:SetValue(math.max(minimo, math.min(maximo, s:GetValue() + d * passo)))
    end)
    -- marcas embaixo: mínimo, 100% e máximo
    local function Marca(txt, v, just)
        local m = Texto(pai, "GameFontDisableSmall", 60)
        m:SetJustifyH(just)
        local x = (v - minimo) / (maximo - minimo)
        m:SetPoint("TOP", trilho, "BOTTOMLEFT", 3 + x * (LARGURA_CFG - 2 * M - 6), -2)
        m:SetText(txt)
    end
    Marca(math.floor(minimo * 100 + 0.5) .. "%", minimo, "CENTER")
    if minimo < 1 and maximo > 1 then Marca("100%", 1, "CENTER") end
    Marca(math.floor(maximo * 100 + 0.5) .. "%", maximo, "CENTER")

    return function()
        local v = ler() or 1
        sl:SetValue(v)
        Desenhar(v)
    end
end

-- Caixinha de marcar com explicação ao passar o mouse; o texto nunca sai da janela
local function Caixinha(pai, rotulo, dica, y, ler, gravar)
    local c = CreateFrame("CheckButton", nil, pai, "UICheckButtonTemplate")
    c:SetSize(24, 24)
    c:SetPoint("TOPLEFT", M - 4, -y)
    local t = Texto(pai, "GameFontHighlight", LARGURA_CFG - 2 * M - 26)
    if t.SetWordWrap then t:SetWordWrap(false) end
    t:SetPoint("LEFT", c, "RIGHT", 4, 0)
    t:SetText(rotulo)
    c:SetScript("OnClick", function(s) gravar(s:GetChecked() and true or false) end)
    Dica(c, rotulo, dica)
    return function() c:SetChecked(ler()) end
end

local function Secao(pai, texto, y)
    local t = Texto(pai, "GameFontNormal")
    t:SetPoint("TOPLEFT", M, -y)
    t:SetText(texto)
    local linha = pai:CreateTexture(nil, "OVERLAY")
    linha:SetColorTexture(1, 0.82, 0, 0.22)
    linha:SetHeight(1)
    linha:SetPoint("LEFT", t, "RIGHT", 8, 0)
    linha:SetPoint("RIGHT", pai, "RIGHT", -M, 0)
end

function GPS:CriarConfig()
    local c = CriarJanela("GPSProfissaoConfig", LARGURA_CFG, "Configurações do GPS")
    self.config = c
    c:SetFrameStrata("DIALOG")
    c:SetPoint("CENTER", UIParent, "CENTER", -200, 60)
    c:Hide()
    c.fechar:SetScript("OnClick", function() c:Hide() end)
    c.atualizadores = {}
    local function add(f) table.insert(c.atualizadores, f) end
    local y = 40

    -- Tamanho
    Secao(c, "Tamanho", y); y = y + 22
    add(Barrinha(c, "Janelas do addon", "Tamanho do Guia e das outras janelas. Arraste ou use a roda do mouse.", y,
        function() return Aparencia().escala end,
        function(v) Aparencia().escala = v; GPS:AplicarAparencia() end, 0.05, 0.7, 1.5))
    y = y + 56
    add(Barrinha(c, "Botão do minimapa", "Tamanho do botão redondo do addon perto do minimapa.", y,
        function() return GPSProfissaoChar.escalaIcone or 1 end,
        function(v) GPS:TamanhoIcone(v) end, 0.1, 0.6, 2.5))
    y = y + 62

    -- Tema: todos com a moldura da Casa de Leilões; muda só a cor (sólida) do fundo
    Secao(c, "Tema", y); y = y + 22
    c.temas = {}
    local larguraT = (LARGURA_CFG - 2 * M - 16) / 3
    for i, tema in ipairs(TEMAS) do
        local coluna, linha = (i - 1) % 3, math.floor((i - 1) / 3)
        local b = Caixa(c, { tema.fundo[1], tema.fundo[2], tema.fundo[3], 1 }, { METAL[1], METAL[2], METAL[3], 1 }, "Button", nil, 12)
        b:SetSize(larguraT, 38)
        b:SetPoint("TOPLEFT", M + coluna * (larguraT + 8), -y - linha * 44)
        -- fundo sólido de verdade (a textura do backdrop é levemente transparente)
        local solido = b:CreateTexture(nil, "BACKGROUND", nil, 1)
        solido:SetPoint("TOPLEFT", 3, -3); solido:SetPoint("BOTTOMRIGHT", -3, 3)
        solido:SetColorTexture(tema.fundo[1], tema.fundo[2], tema.fundo[3], 1)
        local faixa = b:CreateTexture(nil, "ARTWORK")
        faixa:SetColorTexture(tema.destaque[1], tema.destaque[2], tema.destaque[3], 0.9)
        faixa:SetPoint("BOTTOMLEFT", 4, 4)
        faixa:SetPoint("BOTTOMRIGHT", -4, 4)
        faixa:SetHeight(2)
        local nome = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        nome:SetPoint("LEFT", 9, 1)
        nome:SetPoint("RIGHT", -20, 1)
        nome:SetJustifyH("LEFT")
        if nome.SetWordWrap then nome:SetWordWrap(false) end
        nome:SetText(tema.nome)
        b.marca = b:CreateTexture(nil, "OVERLAY")
        b.marca:SetSize(14, 14)
        b.marca:SetPoint("RIGHT", -5, 1)
        b.marca:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        b.tema = tema
        b:SetScript("OnClick", function(s)
            Aparencia().tema = s.tema.id
            Aparencia().temaEscolhido = true
            Aparencia().corFundo = nil
            GPS:AplicarAparencia()
        end)
        c.temas[i] = b
    end
    y = y + math.ceil(#TEMAS / 3) * 44 + 4

    -- Cor do fundo personalizada (sempre sólida)
    local escolherCor = Botao(c, "Outra cor de fundo...", 170, 24)
    escolherCor:SetPoint("TOPLEFT", M, -y)
    escolherCor:SetScript("OnClick", function()
        local atual = COR.fundo
        AbrirSeletorCor(atual[1], atual[2], atual[3], function(r, g, b)
            Aparencia().corFundo = { r, g, b }
            GPS:AplicarAparencia()
        end)
    end)
    c.amostra = Caixa(c, COR.fundo, { METAL[1], METAL[2], METAL[3], 1 }, nil, nil, 10)
    c.amostra:SetSize(26, 24)
    c.amostra:SetPoint("LEFT", escolherCor, "RIGHT", 8, 0)
    c.amostraSolida = c.amostra:CreateTexture(nil, "BACKGROUND", nil, 1)
    c.amostraSolida:SetPoint("TOPLEFT", 3, -3); c.amostraSolida:SetPoint("BOTTOMRIGHT", -3, 3)
    c.corTema = Botao(c, "Voltar ao tema", 120, 24)
    c.corTema:SetPoint("LEFT", c.amostra, "RIGHT", 8, 0)
    c.corTema:SetScript("OnClick", function()
        Aparencia().corFundo = nil
        GPS:AplicarAparencia()
    end)
    y = y + 38

    -- Itens
    Secao(c, "Itens", y); y = y + 20
    add(Caixinha(c, "Aviso ao saquear (guardar ou vender?)",
        "Quando você saqueia um item, uma linha no chat diz se vale guardar, vender no leilão ou no vendedor.", y,
        function() return not GPSProfissaoDB.semAvisos end,
        function(v) GPSProfissaoDB.semAvisos = not v end)); y = y + 26
    add(Caixinha(c, "Preço do leilão na dica dos itens",
        "Ao passar o mouse em qualquer item: preço no leilão, quando foi visto e o conselho do Guia.", y,
        function() return not GPSProfissaoDB.semDicaTooltip end,
        function(v) GPSProfissaoDB.semDicaTooltip = not v end)); y = y + 26
    add(Caixinha(c, "Preços na janela de profissão",
        "Ao abrir uma receita: quanto custa cada material, o preço do produto no leilão e o lucro.", y,
        function() return not GPSProfissaoDB.semPrecoProfissao end,
        function(v) GPSProfissaoDB.semPrecoProfissao = not v; GPS:AtualizarPrecosProfissao() end)); y = y + 26
    add(Caixinha(c, "Vender sozinho no vendedor",
        "Ao abrir um vendedor, vende os materiais que rendem mais com ele do que no leilão. Nunca vende comida, equipamento ou o que as suas receitas usam.", y,
        function() return GPSProfissaoDB.autoVenda == true end,
        function(v)
            GPSProfissaoDB.autoVenda = v
            GPS:Print("venda automática no vendedor: " .. (v and "|cff4dff66ligada|r" or "|cffff6655desligada|r"))
        end)); y = y + 30

    -- Mapa
    Secao(c, "Mapa", y); y = y + 20
    add(Caixinha(c, "Treinadores no mapa-múndi",
        "Mostra no mapa-múndi os treinadores quando a etapa é treinar. Os pontos de coleta ficam só no mapinha do guia.", y,
        function() return not GPSProfissaoDB.semPinos end,
        function(v) GPSProfissaoDB.semPinos = not v; GPS:AtualizarPinos() end)); y = y + 30

    -- Guilda e amigos
    Secao(c, "Guilda e amigos", y); y = y + 20
    add(Caixinha(c, "Trocar preços do leilão",
        "Quem escaneia o leilão manda os preços para você, e você para eles. Ninguém precisa escanear sempre.", y,
        function() return not GPSProfissaoDB.semPrecosRede end,
        function(v) GPSProfissaoDB.semPrecosRede = not v end)); y = y + 26
    add(Caixinha(c, "Trocar pontos de coleta",
        "Os pontos que você coleta ficam \"certos\" (verdes) também no mapa da guilda, do grupo e dos amigos.", y,
        function() return not GPSProfissaoDB.semCompartilhar end,
        function(v) GPSProfissaoDB.semCompartilhar = not v end)); y = y + 26
    add(Caixinha(c, "Rede aberta do servidor",
        "Troca preços também com quem usa o addon fora da sua guilda (todo o servidor).", y,
        function() return GPSProfissaoDB.redeAberta == true end,
        function(v)
            GPSProfissaoDB.redeAberta = v
            GPSProfissaoDB.avisoRedeVisto = true
            if v then GPS:EntrarNaRede() else GPS:SairDaRede() end
        end)); y = y + 36

    local trocar = Botao(c, "Trocar profissões", 168, 26)
    trocar:SetPoint("TOPLEFT", M, -y)
    trocar:SetScript("OnClick", function() c:Hide(); GPS:AbrirEscolha() end)
    local padrao = Botao(c, "Restaurar padrão", 168, 26)
    padrao:SetPoint("TOPRIGHT", -M, -y)
    padrao:SetScript("OnClick", function()
        GPSProfissaoDB.aparencia = nil
        GPS:TamanhoIcone(1)
        GPS:AplicarAparencia()
        GPS:AtualizarConfig()
    end)
    Dica(padrao, "Restaurar padrão", "Volta o tamanho, o tema e a cor de fundo ao padrão. Não mexe nas outras opções.")
    c:SetHeight(y + 26 + M + 2)
end

function GPS:AtualizarConfig()
    local c = self.config
    if not c then return end
    for _, f in ipairs(c.atualizadores) do f() end
    local atual = Aparencia().tema
    local personalizada = Aparencia().corFundo
    for _, b in ipairs(c.temas) do
        local sel = b.tema.id == atual and not personalizada
        b.marca:SetShown(sel)
        if b.SetBackdropBorderColor then
            if sel then b:SetBackdropBorderColor(1, 0.82, 0, 1) else b:SetBackdropBorderColor(METAL[1], METAL[2], METAL[3], 1) end
        end
    end
    c.amostraSolida:SetColorTexture(COR.fundo[1], COR.fundo[2], COR.fundo[3], 1)
    c.corTema:SetEnabled(personalizada and true or false)
end

-- As configurações abrem ao LADO do Guia (direita; se não couber, esquerda), nunca por cima dele
local function EncostarConfig(c, g)
    if not (g and g:IsVisible()) then return end
    local ui = UIParent:GetEffectiveScale()
    local direitaTela = UIParent:GetRight() * ui
    local larguraC = c:GetWidth() * c:GetEffectiveScale()
    local direitaG = (g:GetRight() or 0) * g:GetEffectiveScale()
    c:ClearAllPoints()
    if direitaG + larguraC + 6 <= direitaTela then
        c:SetPoint("TOPLEFT", g, "TOPRIGHT", 4, 0)
    else
        c:SetPoint("TOPRIGHT", g, "TOPLEFT", -4, 0)
    end
end

function GPS:AlternarConfig()
    if self.config:IsShown() then
        self.config:Hide()
    else
        self:AtualizarConfig()
        EncostarConfig(self.config, self.guia)
        self.config:Show()
    end
end

-- Peças visuais para outros arquivos (Guia.lua)
GPS.UI = {
    CriarJanela = CriarJanela, AjustarMoldura = AjustarMoldura, ElevarTopo = ElevarTopo, EstiloCabecalho = EstiloCabecalho, Texto = Texto, Botao = Botao, Caixa = Caixa, Icone = Icone,
    Cores = function() return COR end, M = M,
}

----------------------------------------------------------------------
-- GPS em duas colunas
--   esquerda: missão (com os botões dentro) + próximos passos
--   direita: mapa grande da zona com mais pontos (coleta) ou materiais (criação)
----------------------------------------------------------------------
local ETAPAS_C2, MATS_C2, ZONAS_C2 = 8, 16, 11
local LP = LARGURA - 2 * M         -- largura do cartão de passos (coluna da esquerda)
local LC2 = COL2 - M + 4           -- largura da coluna da direita
local MAPA_L = LC2 - 20
local MAPA_A = math.floor(MAPA_L / 1.5 + 0.5) -- zonas têm proporção 3:2
local ICONE_TIPO = {
    coletar = "Interface\\Icons\\INV_Pick_02",
    craftar = "Interface\\Icons\\Trade_BlackSmithing",
    treinar = "Interface\\Icons\\INV_Misc_Book_11",
}
local COR_PONTO = { 0.45, 0.80, 1 }
local COR_MINERIO = { [2770] = { 1, 0.58, 0.26 }, [2771] = { 0.86, 0.92, 1 }, [2772] = { 0.45, 0.80, 1 },
    [3858] = { 0.40, 1, 0.85 }, [10620] = { 0.65, 1, 0.35 }, [11370] = { 1, 0.35, 0.30 } }
local COR_DESTINO = { 1, 0.86, 0.15 }
local ZOOM_MAX = 4

local function PrecoUnit(id)
    local v = GPS.PrecoDeCompra and GPS:PrecoDeCompra(id)
    local l = GPS.Preco and GPS:Preco(id)
    if v and l then return math.min(v, l), v <= l and "vendedor" or "leilão" end
    if v then return v, "vendedor" end
    if l then return l, "leilão" end
end

local function SemQuebra(fs) if fs.SetWordWrap then fs:SetWordWrap(false) end return fs end

-- Cartão com título dourado, um texto à direita do título e uma linha fina embaixo
local function Cartao(pai, titulo, largura)
    local k = Caixa(pai, COR.cartao, COR.bordaCartao)
    k:SetWidth(largura)
    k.titulo = SemQuebra(Texto(k, "GameFontNormal", largura - 170))
    k.titulo:SetPoint("TOPLEFT", 10, -9)
    k.titulo:SetText(titulo)
    k.direita = SemQuebra(Texto(k, "GameFontDisableSmall", 150))
    k.direita:SetPoint("TOPRIGHT", -10, -10)
    k.direita:SetJustifyH("RIGHT")
    local l = k:CreateTexture(nil, "ARTWORK")
    l:SetColorTexture(1, 0.82, 0, 0.18)
    l:SetPoint("TOPLEFT", 8, -27)
    l:SetPoint("TOPRIGHT", -8, -27)
    l:SetHeight(1)
    return k
end

----------------------------------------------------------------------
-- Mapa: a arte da zona (os mesmos pedaços do mapa-múndi) + pontos + você
----------------------------------------------------------------------
-- Um pedaço de imagem do mapa, no tamanho do mapinha
local function Pedaco(m, x, y, larg, alt, arquivo, camada)
    m.usados = m.usados + 1
    local t = m.tiles[m.usados]
    if not t then
        t = m.arte:CreateTexture(nil, "BACKGROUND")
        m.tiles[m.usados] = t
    end
    t:SetDrawLayer("BACKGROUND", camada)
    t:ClearAllPoints()
    t:SetSize(larg, alt)
    t:SetPoint("TOPLEFT", m.arte, "TOPLEFT", x, -y)
    t:SetTexture(arquivo, nil, nil, "TRILINEAR") -- reduzido sem serrilhar
    t:Show()
    return t
end

local function TamanhoArquivo(px) local s = 16; while s < px do s = s * 2 end return s end

-- Os pedaços detalhados da zona (florestas, cidades, lagos), mesmo os que você ainda não explorou.
-- Técnica do "Remove Fog" do One for All (GPL-3.0), aqui no tamanho do mapinha.
local function DesenharDetalhes(m, mapa, c, ex, ey)
    local arte = C_Map.GetMapArtID and C_Map.GetMapArtID(mapa)
    local texto = arte and GPS.MAPA_DETALHE and GPS.MAPA_DETALHE[arte]
    if not texto then return end
    local TW, TH = c.tileWidth, c.tileHeight
    for parte in texto:gmatch("[^;]+") do
        local w, h, x, y, ids = parte:match("^(%d+),(%d+),(%d+),(%d+),(.+)$")
        w, h, x, y = tonumber(w), tonumber(h), tonumber(x), tonumber(y)
        if w and w > 0 and h > 0 then
            local colunas, linhas = math.ceil(w / TW), math.ceil(h / TH)
            local n = 0
            for id in ids:gmatch("%d+") do
                local col, lin = n % colunas, math.floor(n / colunas)
                n = n + 1
                if lin < linhas then
                    local pw = col == colunas - 1 and (w - col * TW) or TW
                    local ph = lin == linhas - 1 and (h - lin * TH) or TH
                    local t = Pedaco(m, (x + col * TW) * ex, (y + lin * TH) * ey, pw * ex, ph * ey, tonumber(id), 1)
                    t:SetTexCoord(0, pw / (pw == TW and TW or TamanhoArquivo(pw)), 0, ph / (ph == TH and TH or TamanhoArquivo(ph)))
                end
            end
        end
    end
end

local function DesenharArte(m, mapa)
    if m.mapaArte == mapa then return true end
    for _, t in ipairs(m.tiles) do t:Hide() end
    m.usados = 0
    if not (C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then return false end
    local ok, camadas = pcall(C_Map.GetMapArtLayers, mapa)
    local c = ok and camadas and camadas[1]
    if not c or not c.layerWidth or c.layerWidth <= 0 then return false end
    local ok2, texturas = pcall(C_Map.GetMapArtLayerTextures, mapa, 1)
    if not ok2 or not texturas or #texturas == 0 then return false end
    local ex, ey = MAPA_L / c.layerWidth, MAPA_A / c.layerHeight
    local colunas = math.ceil(c.layerWidth / c.tileWidth)
    for i, arquivo in ipairs(texturas) do
        local col, lin = (i - 1) % colunas, math.floor((i - 1) / colunas)
        Pedaco(m, col * c.tileWidth * ex, lin * c.tileHeight * ey, c.tileWidth * ex, c.tileHeight * ey, arquivo, 0):SetTexCoord(0, 1, 0, 1)
    end
    pcall(DesenharDetalhes, m, mapa, c, ex, ey)
    m.mapaArte = mapa
    return true
end

-- Zoom e posição: tudo fica dentro de m.mundo; ele cresce e anda, a moldura não
local function Encaixar(m)
    local z = m.zoom
    m.ox = math.min(0, math.max(MAPA_L - MAPA_L * z, m.ox))
    m.oy = math.min(0, math.max(MAPA_A - MAPA_A * z, m.oy))
    m.mundo:SetScale(z)
    m.mundo:ClearAllPoints()
    m.mundo:SetPoint("TOPLEFT", m, "TOPLEFT", m.ox / z, -m.oy / z)
end

-- Cursor dentro do mapinha (em pixels dele, a partir do canto de cima à esquerda)
local function Cursor(m)
    local x, y = GetCursorPosition()
    local e = m:GetEffectiveScale()
    return x / e - m:GetLeft(), m:GetTop() - y / e
end

-- Pontos e rota. Só redesenha quando muda a etapa, a zona, o zoom ou o destino.
local LONGE = 0.17 -- saltos maiores que isto (fração da altura) não ganham linha: atravessariam o mapa
local function DesenharPontos(m)
    local nos, z = m.nos or {}, m.zoom
    local r = GPS.rotaAtual
    local destino = r and r.nos == nos and r.i or 0
    if m.desNos == nos and m.desZoom == z and m.desDestino == destino then return end
    m.desNos, m.desZoom, m.desDestino = nos, z, destino
    local nl, rota = 0, #nos > 2 and nos[1].fixo and m.camada.CreateLine
    local tam = (#nos > 150 and 4.5 or 7) + (z > 1.4 and 1 or 0) -- zona cheia: pontos menores
    for i, no in ipairs(nos) do
        local p = m.pontos[i]
        if not p then
            p = { sombra = m.camada:CreateTexture(nil, "ARTWORK"), cor = m.camada:CreateTexture(nil, "OVERLAY") }
            p.sombra:SetTexture(PONTO_COLETA)
            p.sombra:SetVertexColor(0, 0, 0, 0.9)
            p.cor:SetTexture(PONTO_COLETA)
            m.pontos[i] = p
        end
        local eh = i == destino
        local cor = eh and COR_DESTINO or COR_MINERIO[no.item] or COR_PONTO
        local t = eh and 12 or tam
        for _, k in ipairs({ "sombra", "cor" }) do
            local tx = p[k]
            tx:ClearAllPoints()
            tx:SetPoint("CENTER", m.camada, "TOPLEFT", no.x * MAPA_L, -no.y * MAPA_A)
            local l = (k == "sombra" and t + 2 or t) / z
            tx:SetDrawLayer((eh or k == "cor") and "OVERLAY" or "ARTWORK", eh and (k == "cor" and 6 or 5) or 0) -- o destino fica por cima
            tx:SetSize(l, l)
            tx:Show()
        end
        p.cor:SetVertexColor(cor[1], cor[2], cor[3])
        local prox = nos[i % #nos + 1]
        if rota and no.fixo and prox.fixo and math.sqrt(((prox.x - no.x) * 1.5) ^ 2 + (prox.y - no.y) ^ 2) <= LONGE then
            nl = nl + 1
            local l = m.linhas[nl]
            if not l then
                l = m.camada:CreateLine(nil, "BORDER")
                l:SetColorTexture(1, 0.90, 0.55, 0.55)
                m.linhas[nl] = l
            end
            l:SetThickness(1.6 / z)
            l:SetStartPoint("TOPLEFT", m.camada, no.x * MAPA_L, -no.y * MAPA_A)
            l:SetEndPoint("TOPLEFT", m.camada, prox.x * MAPA_L, -prox.y * MAPA_A)
            l:Show()
        end
    end
    for k = #nos + 1, #m.pontos do m.pontos[k].sombra:Hide(); m.pontos[k].cor:Hide() end
    for k = nl + 1, #m.linhas do m.linhas[k]:Hide() end
    m.voce:SetSize(22 / z, 22 / z)
end

local function PontoNoCursor(m)
    local cx, cy = Cursor(m)
    local melhor, menor = nil, 12 * 12
    for i, no in ipairs(m.nos or {}) do
        local d = (no.x * MAPA_L * m.zoom + m.ox - cx) ^ 2 + (no.y * MAPA_A * m.zoom + m.oy - cy) ^ 2
        if d < menor then melhor, menor = i, d end
    end
    return melhor
end

local function CriarMapa(pai)
    local m = CreateFrame("Button", nil, pai)
    m:SetSize(MAPA_L, MAPA_A)
    if m.SetClipsChildren then m:SetClipsChildren(true) end
    m.zoom, m.ox, m.oy, m.usados = 1, 0, 0, 0
    m.tiles, m.pontos, m.linhas = {}, {}, {}
    m.mundo = CreateFrame("Frame", nil, m)
    m.mundo:SetSize(MAPA_L, MAPA_A)
    m.arte = CreateFrame("Frame", nil, m.mundo)
    m.arte:SetAllPoints()
    m.camada = CreateFrame("Frame", nil, m.mundo)
    m.camada:SetAllPoints()
    m.camada:SetFrameLevel(m:GetFrameLevel() + 3)
    -- véu leve: os pontos aparecem melhor sem esconder o desenho
    m.veu = m.arte:CreateTexture(nil, "ARTWORK")
    m.veu:SetAllPoints()
    m.veu:SetColorTexture(0, 0, 0, 0.10)
    m.voce = m.camada:CreateTexture(nil, "OVERLAY", nil, 7)
    m.voce:SetTexture("Interface\\Minimap\\MinimapArrow")
    m.voce:SetSize(22, 22)
    m.voce:Hide()
    -- moldura por fora do recorte
    local borda = Caixa(pai, { 0, 0, 0, 0 }, { 0.80, 0.66, 0.30, 0.95 }, nil, nil, 12)
    borda:SetPoint("TOPLEFT", m, "TOPLEFT", -3, 3)
    borda:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 3, -3)
    borda:SetFrameLevel(m:GetFrameLevel() + 6)
    if borda.EnableMouse then borda:EnableMouse(false) end
    m.semMapa = Texto(m, "GameFontDisable", MAPA_L - 40)
    m.semMapa:SetPoint("CENTER")
    m.semMapa:SetJustifyH("CENTER")
    Encaixar(m)

    m:EnableMouseWheel(true)
    m:SetScript("OnMouseWheel", function(s, d)
        local antes = s.zoom
        local z = math.max(1, math.min(ZOOM_MAX, antes * (d > 0 and 1.25 or 0.8)))
        if z < 1.05 then z = 1 end
        if z == antes then return end
        -- o lugar embaixo do mouse fica parado
        local cx, cy = Cursor(s)
        s.ox, s.oy = cx - (cx - s.ox) * z / antes, cy - (cy - s.oy) * z / antes
        s.zoom = z
        Encaixar(s)
        DesenharPontos(s)
    end)
    m:SetScript("OnMouseDown", function(s, b)
        if b ~= "LeftButton" then return end
        local x, y = Cursor(s)
        s.puxa = { x = x, y = y, ox = s.ox, oy = s.oy }
    end)
    m:SetScript("OnMouseUp", function(s, b)
        local p = s.puxa
        s.puxa = nil
        if b ~= "LeftButton" or not p or p.andou or not s.mapa then return end
        local i = PontoNoCursor(s)
        if i then GPS:MarcarPontoDaRota(s.mapa, s.nos, i) end
    end)
    m:SetScript("OnHide", function(s) s.puxa = nil end)
    m:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText(s.nomeZona or "Mapa")
        GameTooltip:AddLine(string.format("%d pontos de coleta desta etapa", s.n or 0), 1, 1, 1)
        GameTooltip:AddLine("Clique num ponto: marca o destino nele", 0.4, 0.73, 1)
        GameTooltip:AddLine("Roda do mouse: zoom. Arraste: mover.", 0.4, 0.73, 1)
        GameTooltip:Show()
    end)
    m:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- só a setinha anda (2x por segundo) e só com o mapa na tela; arrastando, acompanha o mouse
    local acc = 0
    m:SetScript("OnUpdate", function(s, dt)
        acc = acc + dt
        if not s.puxa and acc < 0.5 then return end
        pcall(function()
            local p = s.puxa
            if p then
                local x, y = Cursor(s)
                if p.andou or math.abs(x - p.x) + math.abs(y - p.y) > 4 then
                    p.andou = true
                    s.ox, s.oy = p.ox + x - p.x, p.oy + y - p.y
                    Encaixar(s)
                end
            end
            if acc < 0.5 then return end
            acc = 0
            local x, y = GPS:JogadorNoMapa(s.mapa)
            if x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
                s.voce:ClearAllPoints()
                s.voce:SetPoint("CENTER", s.camada, "TOPLEFT", x * MAPA_L, -y * MAPA_A)
                local face = GetPlayerFacing and GetPlayerFacing()
                if face and not (issecretvalue and issecretvalue(face)) then s.voce:SetRotation(face) end
                s.voce:Show()
            else
                s.voce:Hide()
            end
        end)
        if acc >= 0.5 then acc = 0 end
    end)
    return m
end

----------------------------------------------------------------------
-- Montagem
----------------------------------------------------------------------
local function CriarColuna2(f)
    local c = CreateFrame("Frame", nil, f)
    c:SetPoint("TOPLEFT", f, "TOPLEFT", LARGURA - 4, -40)
    c:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -M, M)

    -- Próximos passos (fica na coluna da esquerda, embaixo da missão)
    c.passos = Cartao(f, "Próximos passos", LP)
    c.etapas = {}
    for i = 1, ETAPAS_C2 do
        local l = CreateFrame("Frame", nil, c.passos)
        l:SetSize(LP - 16, 19)
        l:SetPoint("TOPLEFT", 8, -33 - (i - 1) * 20)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetColorTexture(1, 0.82, 0, 0.08)
        l.fundo:SetAllPoints()
        l.barra = l:CreateTexture(nil, "ARTWORK")
        l.barra:SetColorTexture(1, 0.82, 0, 0.9)
        l.barra:SetSize(2, 17)
        l.barra:SetPoint("LEFT")
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(16, 16)
        l.icone:SetPoint("LEFT", 6, 0)
        l.icone:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        l.faixa = Texto(l, "GameFontHighlightSmall", 56)
        l.faixa:SetPoint("LEFT", 27, 0)
        l.texto = SemQuebra(Texto(l, "GameFontHighlightSmall", LP - 16 - 90))
        l.texto:SetPoint("LEFT", 86, 0)
        c.etapas[i] = l
    end

    -- Mapa (coleta): ocupa a coluna da direita inteira
    c.mapaCartao = Cartao(c, "Mapa", LC2)
    c.mapaCartao:SetPoint("TOPLEFT", 0, 0)
    c.mapaCartao:SetPoint("BOTTOMLEFT", 0, 0)
    c.mapa = CriarMapa(c.mapaCartao)
    c.mapa:SetPoint("TOPLEFT", 10, -36)
    -- legenda embaixo do mapa
    c.legenda = SemQuebra(Texto(c.mapaCartao, "GameFontHighlightSmall", MAPA_L))
    c.legenda:SetPoint("TOPLEFT", c.mapa, "BOTTOMLEFT", 2, -10)
    c.legenda:SetWidth(MAPA_L - 126)
    c.legenda:SetText("|cffaaaaaaRoda: zoom  •  arraste: mover  •  clique num ponto|r")
    c.proximo = Botao(c.mapaCartao, "Próximo ponto", 120, 22)
    c.proximo:SetPoint("TOPRIGHT", c.mapa, "BOTTOMRIGHT", 0, -5)
    c.proximo:SetScript("OnClick", function() if c.mapa.mapa then GPS:ProximoDaRota(c.mapa.mapa) end end)
    -- Tabela de zonas: clique numa para ver o mapa dela
    c.tZonas = Caixa(c.mapaCartao, { 0, 0, 0, 0.35 }, { 1, 1, 1, 0.08 }, nil, nil, 8)
    c.tZonas:SetPoint("TOPLEFT", c.mapa, "BOTTOMLEFT", 0, -34)
    c.tZonas:SetSize(MAPA_L, 20)
    local function Cab(txt, x, w, just)
        local t = Texto(c.tZonas, "GameFontNormalSmall", w)
        t:SetPoint("LEFT", x, 0)
        t:SetJustifyH(just or "LEFT")
        t:SetText(txt)
        return t
    end
    Cab("Zona (clique para ver o mapa)", 8, MAPA_L - 150)
    Cab("Pontos", MAPA_L - 78, 70, "RIGHT")
    c.tZonas:EnableMouse(true)
    c.tZonas:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Zonas desta etapa")
        GameTooltip:AddLine("Pontos: lugares onde este material nasce no WoW Forever. São fixos.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    c.tZonas:SetScript("OnLeave", function() GameTooltip:Hide() end)
    c.zonas = {}
    for i = 1, ZONAS_C2 do
        local b = CreateFrame("Button", nil, c.mapaCartao)
        b:SetSize(MAPA_L, 21)
        b:SetPoint("TOPLEFT", c.tZonas, "BOTTOMLEFT", 0, -2 - (i - 1) * 22)
        b.fundo = b:CreateTexture(nil, "BACKGROUND")
        b.fundo:SetAllPoints()
        b.fundo:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.04 or 0.015)
        b.barra = b:CreateTexture(nil, "BORDER")
        b.barra:SetPoint("LEFT")
        b.barra:SetHeight(21)
        b.marca = b:CreateTexture(nil, "ARTWORK")
        b.marca:SetColorTexture(1, 0.82, 0, 0.9)
        b.marca:SetSize(2, 19)
        b.marca:SetPoint("LEFT")
        b.nome = SemQuebra(Texto(b, "GameFontHighlightSmall", MAPA_L - 96))
        b.nome:SetPoint("LEFT", 8, 0)
        b.n = Texto(b, "GameFontHighlightSmall", 70)
        b.n:SetPoint("LEFT", MAPA_L - 78, 0)
        b.n:SetJustifyH("RIGHT")
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b:SetScript("OnClick", function(s)
            c.zonaEscolhida = s.mapa
            GPS:AtualizarInterface()
        end)
        c.zonas[i] = b
    end
    c.semZonas = Texto(c.mapaCartao, "GameFontDisableSmall", MAPA_L)
    c.semZonas:SetPoint("TOPLEFT", c.tZonas, "BOTTOMLEFT", 6, -6)

    -- Materiais (criação)
    c.matsCartao = Cartao(c, "Materiais das próximas etapas", LC2)
    c.matsCartao:SetPoint("TOPLEFT", 0, 0)
    c.mats = {}
    for i = 1, MATS_C2 do
        local b = CreateFrame("Button", nil, c.matsCartao)
        b:SetSize(LC2 - 20, 22)
        b:SetPoint("TOPLEFT", 10, -34 - (i - 1) * 23)
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b.icone = b:CreateTexture(nil, "ARTWORK")
        b.icone:SetSize(18, 18)
        b.icone:SetPoint("LEFT")
        b.icone:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.qtd = Texto(b, "GameFontHighlightSmall", 70)
        b.qtd:SetPoint("LEFT", 24, 0)
        b.texto = SemQuebra(Texto(b, "GameFontHighlightSmall", LC2 - 20 - 200))
        b.texto:SetPoint("LEFT", 96, 0)
        b.valor = Texto(b, "GameFontHighlightSmall", 100)
        b.valor:SetPoint("RIGHT", -4, 0)
        b.valor:SetJustifyH("RIGHT")
        b:SetScript("OnEnter", function(s)
            if not s.id then return end
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
            GameTooltip:SetItemByID(s.id)
            if s.fonte then GameTooltip:AddLine("Preço usado: " .. s.fonte, 0.7, 0.7, 0.7) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        c.mats[i] = b
    end
    c.total = Texto(c.matsCartao, "GameFontHighlight", LC2 - 20)
    c.fim = Texto(c.matsCartao, "GameFontDisableSmall", LC2 - 20)
    f.col2 = c
    return c
end

-- Zonas da etapa, da que tem mais pontos para a que tem menos. Os pontos são fixos: calcula uma vez por etapa.
local cacheZonas = {}
local function ZonasDaEtapa(chave, etapa)
    if cacheZonas.k == etapa then return cacheZonas.lista end
    local lista = {}
    local faccao = UnitFactionGroup("player")
    local vistas = {}
    for _, grupo in ipairs({ "todos", faccao }) do
        for _, p in ipairs(etapa.onde and etapa.onde[grupo] or {}) do
            if not vistas[p.mapa] then
                vistas[p.mapa] = true
                local n = #GPS:NosNoMapa(chave, etapa, p.mapa)
                if n > 0 then lista[#lista + 1] = { mapa = p.mapa, n = n } end
            end
        end
    end
    table.sort(lista, function(a, b) return a.n > b.n end)
    cacheZonas.k, cacheZonas.lista = etapa, lista
    return lista
end

local function DesenharMapa(self, c, chave, etapa)
    c.matsCartao:Hide()
    c.mapaCartao:Show()
    if c.etapaDoMapa ~= etapa then c.zonaEscolhida, c.etapaDoMapa = nil, etapa end
    local zonas = ZonasDaEtapa(chave, etapa)
    local aqui = self:PosicaoJogador()
    local alvo = c.zonaEscolhida
    if not alvo then
        for _, z in ipairs(zonas) do if z.mapa == aqui and z.n >= 15 then alvo = z.mapa end end
        alvo = alvo or (zonas[1] and zonas[1].mapa)
    end
    local m = c.mapa
    if m.mapa ~= alvo then m.zoom, m.ox, m.oy = 1, 0, 0; Encaixar(m) end -- zona nova: mapa inteiro
    m.mapa = alvo
    m.nomeZona = alvo and self:NomeZona(alvo)
    c.mapaCartao.titulo:SetText("Mapa: |cffffffff" .. (m.nomeZona or "?") .. "|r")
    if alvo and DesenharArte(m, alvo) then
        m.semMapa:SetText("")
        m.nos = self:NosNoMapa(chave, etapa, alvo)
    else
        m.mapaArte, m.nos = nil, nil
        for _, t in ipairs(m.tiles) do t:Hide() end
        m.semMapa:SetText(alvo and "O jogo não deixou desenhar este mapa." or "Ainda não conheço pontos desta etapa.")
    end
    m.n = #(m.nos or {})
    DesenharPontos(m)
    c.mapaCartao.direita:SetText(m.n > 0 and (m.n .. " pontos") or "")
    c.proximo:SetShown(m.n > 0)

    local maior = zonas[1] and zonas[1].n or 1
    for k, b in ipairs(c.zonas) do
        local z = zonas[k]
        if z then
            b.mapa = z.mapa
            local sel = z.mapa == alvo
            b.nome:SetText((sel and "|cffffd100" or "|cffdddddd") .. self:NomeZona(z.mapa) .. "|r"
                .. (z.mapa == aqui and "  |cff66bbff(você)|r" or ""))
            b.n:SetText((sel and "|cffffffff" or "|cffaaaaaa") .. z.n .. "|r")
            b.barra:SetWidth(math.max(2, (MAPA_L - 96) * z.n / maior))
            if sel then b.barra:SetColorTexture(1, 0.82, 0, 0.20) else b.barra:SetColorTexture(0.45, 0.75, 1, 0.10) end
            b.marca:SetShown(sel)
            b:Show()
        else
            b:Hide()
        end
    end
    c.tZonas:SetShown(#zonas > 0)
    c.semZonas:SetText(#zonas == 0 and "Nenhuma zona conhecida para esta etapa ainda." or "")
end

local function DesenharMateriais(self, c, def, idx, info)
    c.mapaCartao:Hide()
    local precisa, ordem = {}, {}
    for k = 0, ETAPAS_C2 - 1 do
        local e = idx and def.etapas[idx + k]
        if e then
            local n = (e.tipo == "craftar") and self:CraftsRestantes(e, k == 0 and info or nil) or 0
            for _, r in ipairs(e.reagentes or {}) do
                if not precisa[r.id] then precisa[r.id] = 0; ordem[#ordem + 1] = r end
                precisa[r.id] = precisa[r.id] + r.qtd * n
            end
        end
    end
    local custo, semPreco, linhas = 0, 0, {}
    for _, r in ipairs(ordem) do
        local p = precisa[r.id]
        if p > 0 then
            local tem = self:Quantidade(r.id)
            local falta = math.max(0, p - tem)
            local unit, fonte = PrecoUnit(r.id)
            local valor = unit and falta * unit or nil
            if falta > 0 then if valor then custo = custo + valor else semPreco = semPreco + 1 end end
            linhas[#linhas + 1] = { r = r, tem = tem, p = p, falta = falta, valor = valor, fonte = fonte }
        end
    end
    if #linhas == 0 then c.matsCartao:Hide() return end
    c.matsCartao:Show()
    table.sort(linhas, function(a, b) return (a.valor or 0) > (b.valor or 0) end)
    local usadas = 0
    for k, b in ipairs(c.mats) do
        local l = linhas[k]
        if l then
            usadas = k
            b.id, b.fonte = l.r.id, l.fonte
            b.icone:SetTexture(IconeDoItem(l.r.id))
            b.qtd:SetText(string.format("%s%d/%d|r", l.falta == 0 and "|cff4dff66" or "|cffffffff", math.min(l.tem, l.p), l.p))
            b.texto:SetText(GetItemInfo(l.r.id) or l.r.nome or ("item " .. l.r.id))
            b.valor:SetText(l.falta == 0 and "|cff4dff66ok|r" or (l.valor and self:Ouro(l.valor) or Cinza("sem preço")))
            b:Show()
        else
            b.id = nil
            b:Hide()
        end
    end
    c.matsCartao.direita:SetText(string.format("%d materiais", #linhas))
    local yT = -34 - usadas * 23 - 8
    c.total:ClearAllPoints()
    c.total:SetPoint("TOPLEFT", 10, yT)
    c.total:SetText(custo > 0 and ("Comprar o que falta: " .. Ouro(self:Ouro(custo))
        .. (semPreco > 0 and Cinza(string.format("  (+%d sem preço)", semPreco)) or ""))
        or "|cff4dff66Você já tem tudo para essas etapas.|r")
    local tudo, fim = {}, 0
    for k = idx, #def.etapas do
        local e = def.etapas[k]
        local n = (e.tipo == "craftar") and self:CraftsRestantes(e, k == idx and info or nil) or 0
        for _, r in ipairs(e.reagentes or {}) do tudo[r.id] = (tudo[r.id] or 0) + r.qtd * n end
    end
    for id, p in pairs(tudo) do
        local unit = PrecoUnit(id)
        if unit then fim = fim + math.max(0, p - self:Quantidade(id)) * unit end
    end
    local ultima = def.etapas[#def.etapas]
    c.fim:ClearAllPoints()
    c.fim:SetPoint("TOPLEFT", c.total, "BOTTOMLEFT", 0, -4)
    c.fim:SetText(fim > 0 and string.format("Até a skill %s: ~%s", ultima and ultima.ate or "final", self:Ouro(fim)) or "")
    c.matsCartao:SetHeight(-yT + 40)
end

-- Desenha os passos (na esquerda, a partir de y) e a coluna da direita. Devolve o novo y.
function GPS:DesenharColuna2(f, def, idx, info, y)
    local c = f.col2 or CriarColuna2(f)
    local chave = self.chaveAtual

    c.passos:ClearAllPoints()
    c.passos:SetPoint("TOPLEFT", f, "TOPLEFT", M, -y)
    local usadas = 0
    for i, l in ipairs(c.etapas) do
        local e = idx and def.etapas[idx + i - 1]
        if e then
            usadas = i
            local atual = i == 1
            l.barra:SetShown(atual)
            l.fundo:SetShown(atual)
            l.icone:SetTexture(e.tipo == "craftar" and e.receita and e.receita.id and IconeDoItem(e.receita.id) or ICONE_TIPO[e.tipo] or ICONE_TIPO.coletar)
            l.icone:SetDesaturated(not atual)
            l.icone:SetAlpha(atual and 1 or 0.75)
            l.faixa:SetText((e.de and e.ate and e.tipo ~= "treinar") and string.format(atual and "|cffffd100%d-%d|r" or "|cff8a8a8a%d-%d|r", e.de, e.ate) or "")
            local titulo = (e.titulo or ""):gsub("^%[.-%]%s*", "")
            l.texto:SetText(atual and titulo or ("|cffbbbbbb" .. titulo .. "|r"))
            l:Show()
        else
            l:Hide()
        end
    end
    c.passos.direita:SetText(idx and string.format("%d de %d", idx, #def.etapas) or "")
    c.passos:SetShown(usadas > 0)
    if usadas > 0 then
        c.passos:SetHeight(33 + usadas * 20 + 6)
        y = y + 33 + usadas * 20 + 6 + 8
    end

    local etapa = idx and def.etapas[idx]
    if etapa and etapa.tipo == "coletar" then
        DesenharMapa(self, c, chave, etapa)
    elseif idx then
        DesenharMateriais(self, c, def, idx, info)
    else
        c.mapaCartao:Hide()
        c.matsCartao:Hide()
    end
    return y
end
