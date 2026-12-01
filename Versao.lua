-- Guia de Itens da Sodoma: aviso de versão nova
--
-- Quem usa o addon avisa a versão ao entrar (mensagem de presença da rede). Se alguém da guilda
-- ou um amigo estiver com uma versão mais nova que a sua, o addon guarda isso e, na primeira vez
-- que você abre o Guia em cada sessão, mostra uma faixa discreta em cima da janela:
--   "Versão nova 1.34.0 disponível (você tem 1.33.0) - atualize pelo app do CurseForge".
-- Também aparece na dica do botão do addon e numa linha no chat (uma vez por sessão).
-- Da rede aberta (desconhecidos) só vale se 2 pessoas diferentes mostrarem a mesma versão.

local ADDON, GPS = ...
local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
local MINHA = (GetMetadata and GetMetadata(ADDON, "Version")) or "0"

local function Partes(v)
    local t = {}
    for n in tostring(v or ""):gmatch("%d+") do t[#t + 1] = tonumber(n) end
    return t
end

-- a é mais nova que b?
local function MaisNova(a, b)
    local x, y = Partes(a), Partes(b)
    for i = 1, math.max(#x, #y) do
        local p, q = x[i] or 0, y[i] or 0
        if p ~= q then return p > q end
    end
    return false
end

local function Valida(v)
    return type(v) == "string" and v:match("^%d+%.%d+%.%d+$") ~= nil
end

function GPS:MinhaVersao() return MINHA end

function GPS:AnotarVersao(remetente, versao, origem)
    if not Valida(versao) or not MaisNova(versao, MINHA) then return end
    local d = GPSProfissaoDB.versaoNova
    if d and MaisNova(d.v, versao) then return end -- já sabemos de uma ainda mais nova
    if not d or d.v ~= versao then
        d = { v = versao, quem = {}, confiavel = false }
        GPSProfissaoDB.versaoNova = d
    end
    local quem = Ambiguate(remetente, "short")
    local n = 0
    for _ in pairs(d.quem) do n = n + 1 end
    if n < 10 then d.quem[quem] = true end
    d.t = time()
    if origem ~= "Rede" then d.confiavel = true end
    if self:VersaoNova() then
        self:AvisarVersaoNoChat()
        self:MostrarFaixaVersao()
    end
end

-- Versão nova confirmada? Devolve os dados e quantas pessoas estão com ela
function GPS:VersaoNova()
    local d = GPSProfissaoDB and GPSProfissaoDB.versaoNova
    if not d then return nil end
    if not MaisNova(d.v, MINHA) then
        GPSProfissaoDB.versaoNova = nil -- você já atualizou
        return nil
    end
    local n, nomes = 0, {}
    for nome in pairs(d.quem or {}) do n = n + 1; nomes[#nomes + 1] = nome end
    table.sort(nomes)
    if d.confiavel or n >= 2 then return d, n, nomes end
end

-- A presença da rede traz a versão de quem está online
local antigoPresenca = GPS.RegistrarPresenca
function GPS:RegistrarPresenca(remetente, versao, origem)
    if antigoPresenca then antigoPresenca(self, remetente, versao, origem) end
    pcall(self.AnotarVersao, self, remetente, versao, origem)
end

-- Uma linha no chat por sessão
local avisouChat
function GPS:AvisarVersaoNoChat()
    if avisouChat then return end
    local d = self:VersaoNova()
    if not d then return end
    avisouChat = true
    self:Print(string.format("versão nova |cff4dff66%s|r disponível (você tem %s). Atualize pelo app do CurseForge e dê /reload.", d.v, MINHA))
end

----------------------------------------------------------------------
-- Faixa em cima do Guia
----------------------------------------------------------------------

local faixa
local fechadaNestaSessao

local function CriarFaixa(g)
    local f = CreateFrame("Button", nil, g, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetHeight(26)
    f:SetFrameLevel(g:GetFrameLevel() + 8)
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        f:SetBackdropColor(0.06, 0.13, 0.08, 0.96)
        f:SetBackdropBorderColor(0.35, 0.85, 0.45, 0.9)
    end
    -- ícone de seta para cima (atualização)
    f.icone = f:CreateTexture(nil, "ARTWORK")
    f.icone:SetSize(14, 14)
    f.icone:SetPoint("LEFT", 9, 0)
    f.icone:SetTexture("Interface\\Buttons\\UI-MicroStream-Green")
    f.icone:SetTexCoord(0, 1, 1, 0) -- seta virada para cima
    f.texto = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.texto:SetPoint("LEFT", f.icone, "RIGHT", 6, 0)
    f.texto:SetPoint("RIGHT", -28, 0)
    f.texto:SetJustifyH("LEFT")
    f.texto:SetWordWrap(false)
    -- fechar (só nesta sessão)
    f.fechar = CreateFrame("Button", nil, f)
    f.fechar:SetSize(16, 16)
    f.fechar:SetPoint("RIGHT", -6, 0)
    f.fechar:SetNormalTexture("Interface\\Buttons\\UI-StopButton")
    f.fechar:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    f.fechar:SetScript("OnClick", function()
        fechadaNestaSessao = true
        f:Hide()
    end)
    f.fechar:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText("Lembrar depois")
        GameTooltip:AddLine("Some até a próxima vez que você entrar no jogo.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    f.fechar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- dica com os detalhes
    f:SetScript("OnEnter", function(s)
        local d, n, nomes = GPS:VersaoNova()
        if not d then return end
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText("Atualização do Guia de Itens da Sodoma")
        GameTooltip:AddDoubleLine("Sua versão:", MINHA, 1, 0.82, 0, 1, 0.4, 0.4)
        GameTooltip:AddDoubleLine("Versão nova:", d.v, 1, 0.82, 0, 0.3, 1, 0.4)
        if n and n > 0 then
            GameTooltip:AddLine("Vista com: " .. table.concat(nomes, ", ", 1, math.min(#nomes, 5)) .. (#nomes > 5 and "..." or ""), 0.8, 0.8, 0.8, true)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Como atualizar:", 1, 0.82, 0)
        GameTooltip:AddLine("1. Abra o app do CurseForge (World of Warcraft > Forever).", 1, 1, 1, true)
        GameTooltip:AddLine("2. Em My Add-ons, clique em Update no Guia de Itens da Sodoma.", 1, 1, 1, true)
        GameTooltip:AddLine("3. No jogo, digite /reload.", 1, 1, 1, true)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Versões antigas podem calcular preços e lucros de um jeito diferente do resto da guilda.", 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:SetScript("OnClick", function()
        local d = GPS:VersaoNova()
        if d then GPS:Print(string.format("para atualizar para a %s: app do CurseForge > World of Warcraft > Forever > My Add-ons > Update. Depois /reload.", d.v)) end
    end)
    return f
end

function GPS:MostrarFaixaVersao()
    local g = self.guia
    if fechadaNestaSessao or not g or not g:IsShown() then return end
    local d = self:VersaoNova()
    if not d then
        if faixa then faixa:Hide() end
        return
    end
    faixa = faixa or CriarFaixa(g)
    faixa:ClearAllPoints()
    -- em cima da janela (se as abas estiverem em cima, acima delas)
    local y = GPSProfissaoDB.abasEmCima and 32 or 2
    faixa:SetPoint("BOTTOMLEFT", g, "TOPLEFT", 6, y)
    faixa:SetPoint("BOTTOMRIGHT", g, "TOPRIGHT", -6, y)
    faixa.texto:SetText(string.format("|cff4dff66Versão nova %s disponível|r |cffaaaaaa(você tem %s)|r  -  atualize pelo app do CurseForge e dê |cffffd100/reload|r",
        d.v, MINHA))
    faixa:Show()
end

-- Primeira vez que o Guia abre na sessão (pelo botão do addon ou /gps)
local antigoAlternar = GPS.AlternarGuia
function GPS:AlternarGuia(...)
    local r = antigoAlternar and antigoAlternar(self, ...)
    if self.guia and self.guia:IsShown() and self:VersaoNova() then
        self:MostrarFaixaVersao()
        self:AvisarVersaoNoChat()
    end
    return r
end

-- Dica do botão do addon
local antigoTooltipAlertas = GPS.TooltipAlertas
function GPS:TooltipAlertas(tt)
    if antigoTooltipAlertas then antigoTooltipAlertas(self, tt) end
    local d = self:VersaoNova()
    if d then
        tt:AddLine(" ")
        tt:AddLine(string.format("|cff4dff66Versão nova %s disponível|r (você tem %s)", d.v, MINHA), 1, 1, 1)
        tt:AddLine("Atualize pelo app do CurseForge e dê /reload.", 0.7, 0.7, 0.7, true)
    end
end
