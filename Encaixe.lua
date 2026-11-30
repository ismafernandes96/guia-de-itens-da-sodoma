-- Guia de Itens da Sodoma: encaixar o botão na barra do OneForAll (ou no minimapa)
--
-- Encaixar:    Shift + clique no botão do addon, ou arraste e solte em cima do OneForAll/minimapa,
--              ou /gps encaixar.
-- Desencaixar: Shift + clique no ícone encaixado, ou /gps desencaixar.
--
-- Encaixado, o addon vira um botão de minimapa padrão (LibDBIcon, que vem junto com o addon).
-- É o tipo de botão que o OneForAll e outras barras reconhecem com o ícone e o nome certos.

local ADDON, GPS = ...
local NOME_LDB = "Guia de Itens da Sodoma"
local ICONE = "Interface\\AddOns\\GPSProfissao\\Icone\\GPSProfissao"

local function Config()
    GPSProfissaoDB.encaixe = GPSProfissaoDB.encaixe or {}
    local c = GPSProfissaoDB.encaixe
    c.mapa = c.mapa or { hide = true }   -- tabela que o LibDBIcon usa (posição e visível)
    return c
end

local function Libs()
    if not LibStub then return end
    return LibStub("LibDataBroker-1.1", true), LibStub("LibDBIcon-1.0", true)
end

local function TooltipDoBotao(tt, encaixado)
    tt:AddLine(GPS.COR .. "Guia de Itens da Sodoma|r")
    if GPS.resumoMissao then tt:AddLine(GPS.resumoMissao, 1, 0.82, 0, true) end
    tt:AddLine("Clique: Guia de Itens da Sodoma", 1, 1, 1)
    tt:AddLine("Botão direito: GPS de Profissão", 1, 1, 1)
    if encaixado then
        tt:AddLine("Shift + clique: desencaixar", 0.4, 0.73, 1)
    else
        tt:AddLine("Shift + clique: encaixar no OneForAll", 0.4, 0.73, 1)
    end
    if GPS.TooltipOnline then tt:AddLine(" "); GPS:TooltipOnline(tt) end
    if GPS.TooltipAlertas then GPS:TooltipAlertas(tt) end
end

-- Objeto LDB + botão LibDBIcon
local objeto
local function PrepararLDB()
    local LDB, DBIcon = Libs()
    if not LDB or not DBIcon then return nil end
    if not objeto then
        objeto = LDB:GetDataObjectByName(NOME_LDB) or LDB:NewDataObject(NOME_LDB, {
            type = "launcher",
            label = "Guia de Itens da Sodoma",
            text = "Guia de Itens da Sodoma",
            icon = ICONE,
            OnClick = function(_, botao)
                if IsShiftKeyDown() then
                    GPS:Desencaixar()
                elseif botao == "RightButton" then
                    GPS:AlternarRastreador()
                else
                    GPS:AlternarGuia()
                end
            end,
            OnTooltipShow = function(tt) TooltipDoBotao(tt, true) end,
        })
    end
    if not DBIcon:IsRegistered(NOME_LDB) then DBIcon:Register(NOME_LDB, objeto, Config().mapa) end
    return DBIcon
end

function GPS:BotaoEncaixado()
    local _, DBIcon = Libs()
    return DBIcon and DBIcon.GetMinimapButton and DBIcon:GetMinimapButton(NOME_LDB)
end

function GPS:Encaixar()
    local DBIcon = PrepararLDB()
    if not DBIcon then
        return self:Print("não consegui encaixar: a biblioteca de botões de minimapa não carregou.")
    end
    local c = Config()
    c.encaixado = true
    c.mapa.hide = false
    DBIcon:Show(NOME_LDB)
    if self.iconeFlutuante then self.iconeFlutuante:Hide() end
    if self.botaoMapa then self.botaoMapa:Hide() end -- botão antigo (versão 1.12)
    GameTooltip:Hide()
    if _G.OneForAllMinimapCollector then
        self:Print("encaixado no OneForAll. Clique no \"1\" para ver. Shift + clique no ícone solta.")
    else
        self:Print("encaixado no minimapa. Shift + clique no ícone solta.")
    end
    if self.AtualizarSeloAlerta then self:AtualizarSeloAlerta() end
end

function GPS:Desencaixar()
    local c = Config()
    c.encaixado = nil
    c.mapa.hide = true
    local _, DBIcon = Libs()
    if DBIcon and DBIcon:IsRegistered(NOME_LDB) then DBIcon:Hide(NOME_LDB) end
    if self.botaoMapa then self.botaoMapa:Hide() end
    GameTooltip:Hide()
    local b = self.iconeFlutuante
    if b then
        -- volta perto do mouse, para você já arrastar para onde quiser
        local escala = UIParent:GetEffectiveScale()
        local x, y = GetCursorPosition()
        b:ClearAllPoints()
        b:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / escala - 60, y / escala)
        local p, _, rp, px, py = b:GetPoint()
        GPSProfissaoChar.posIcone = { p, rp, px, py }
        b:Show()
    end
    self:Print("botão solto. Arraste para onde quiser. Shift + clique nele encaixa de novo.")
end

function GPS:Encaixado()
    return Config().encaixado == true
end

-- Soltou em cima do OneForAll ou do minimapa?
local function SoltouNoOneForAll()
    for _, nome in ipairs({ "OneForAllMinimapCollector", "OneForAllMinimapCollectorBar" }) do
        local f = _G[nome]
        if f and f:IsVisible() and f:IsMouseOver() then return true end
    end
    return Minimap and Minimap:IsVisible() and Minimap:IsMouseOver()
end

-- Botão solto: Shift + clique encaixa; arrastar e soltar no OneForAll também
local function LigarBotaoSolto()
    local b = GPS.iconeFlutuante
    if not b or b.gpsEncaixe then return end
    b.gpsEncaixe = true
    -- Shift + clique tem prioridade sobre os cliques normais do botão
    local cliqueAntigo = b:GetScript("OnClick")
    b:SetScript("OnClick", function(s, botao, ...)
        if IsShiftKeyDown() and not (s.soltouEm and GetTime() - s.soltouEm < 0.3) then return GPS:Encaixar() end
        if cliqueAntigo then return cliqueAntigo(s, botao, ...) end
    end)
    b:HookScript("OnDragStop", function()
        if SoltouNoOneForAll() then GPS:Encaixar() end
    end)
    b:HookScript("OnEnter", function()
        if GameTooltip:IsOwned(b) then
            GameTooltip:AddLine("Shift + clique (ou solte no OneForAll): encaixar", 0.4, 0.73, 1)
            GameTooltip:Show()
        end
    end)
end

-- Garante que o botão do addon SEMPRE aparece em algum lugar: encaixado (OneForAll/minimapa) ou solto na tela.
-- Se nenhum dos dois estiver visível, o botão solto volta para o meio da tela.
function GPS:GarantirBotaoVisivel(avisar)
    local c = Config()
    local DBIcon = c.encaixado and PrepararLDB()
    if c.encaixado and DBIcon then
        c.mapa.hide = false
        DBIcon:Show(NOME_LDB)
        if self.iconeFlutuante then self.iconeFlutuante:Hide() end
        local botao = self:BotaoEncaixado()
        -- encaixado e o botão existe (na barra do OneForAll ele pode estar dentro da barra fechada)
        if botao and botao:IsShown() then return end
    end
    -- Solto: mostra o botão e confere se está dentro da tela
    c.encaixado = nil
    local b = self.iconeFlutuante
    if not b then return end
    b:SetClampedToScreen(true)
    b:Show()
    local x, y = b:GetCenter()
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    if not x or not y or x < 0 or y < 0 or x > w or y > h or b:GetAlpha() < 0.1 then
        b:SetAlpha(1)
        b:ClearAllPoints()
        b:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
        GPSProfissaoChar.posIcone = { "CENTER", "CENTER", 0, 120 }
        if avisar then self:Print("o botão do addon estava fora da tela; coloquei no meio. Arraste para onde quiser.") end
    end
end

-- Ao entrar: refaz o encaixe salvo logo no login, antes de o OneForAll procurar os botões
local antigoLogin = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLogin then antigoLogin(self, ...) end
    LigarBotaoSolto()
    -- registra o botão de minimapa já no login (escondido se estiver solto), para o OneForAll achar
    local DBIcon = PrepararLDB()
    if DBIcon and not Config().encaixado then DBIcon:Hide(NOME_LDB) end
    pcall(self.GarantirBotaoVisivel, self, false)
    -- confere de novo depois que todos os addons terminaram de carregar
    C_Timer.After(3, function() pcall(GPS.GarantirBotaoVisivel, GPS, true) end)
end
