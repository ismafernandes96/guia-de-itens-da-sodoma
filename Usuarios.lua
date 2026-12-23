-- Guia de Itens da Sodoma: quem usa o addon
--
-- O addon de cada pessoa avisa na rede quando ela entra no jogo (com a versão). Aqui isso fica
-- guardado: nome, versão, de onde (guilda, amigo ou canal do addon), quando foi visto pela
-- primeira e pela última vez. Um botãozinho discreto no topo do Guia (ao lado da engrenagem)
-- mostra quantos estão online agora e abre a lista completa.
-- Só aparece quem já entrou no jogo com o addon perto de você (guilda, amigos ou canal do addon).

local ADDON, GPS = ...

local function Usuarios()
    GPSProfissaoDB.usuarios = GPSProfissaoDB.usuarios or {}
    return GPSProfissaoDB.usuarios
end

local antigoPresenca = GPS.RegistrarPresenca
function GPS:RegistrarPresenca(remetente, versao, origem)
    if antigoPresenca then antigoPresenca(self, remetente, versao, origem) end
    pcall(function()
        local curto = Ambiguate(remetente, "short")
        if self:SouEu(curto) then return end
        local u = Usuarios()[curto] or { primeiro = time() }
        u.v = (type(versao) == "string" and versao:match("^%d+%.%d+%.%d+$")) and versao or u.v
        u.visto = time()
        u.origem = (self.online[curto] and self.online[curto].origem) or origem or u.origem
        Usuarios()[curto] = u
        if self.janelaUsuarios and self.janelaUsuarios:IsShown() then self:AtualizarUsuarios() end
        self:AtualizarBotaoUsuarios()
    end)
end

local function Partes(v)
    local t = {}
    for n in tostring(v or ""):gmatch("%d+") do t[#t + 1] = tonumber(n) end
    return t
end
local function MaisNova(a, b)
    local x, y = Partes(a), Partes(b)
    for i = 1, math.max(#x, #y) do
        if (x[i] or 0) ~= (y[i] or 0) then return (x[i] or 0) > (y[i] or 0) end
    end
    return false
end

local function Quando(t)
    local d = time() - (t or 0)
    if d < 3600 then return string.format("há %d min", math.max(1, math.floor(d / 60))) end
    if d < 86400 then return string.format("há %d h", math.floor(d / 3600)) end
    return string.format("há %d dia%s", math.floor(d / 86400), d >= 172800 and "s" or "")
end

-- Lista: você primeiro, depois quem está online, depois pela última vez visto
function GPS:ListaUsuarios()
    local lista, maisNova = {}, self.MinhaVersao and self:MinhaVersao() or "0"
    for nome, u in pairs(Usuarios()) do
        local on = self.online and self.online[nome] ~= nil
        table.insert(lista, { nome = nome, v = u.v, visto = u.visto, primeiro = u.primeiro, origem = u.origem, online = on })
        if u.v and MaisNova(u.v, maisNova) then maisNova = u.v end
    end
    table.sort(lista, function(a, b)
        if a.online ~= b.online then return a.online end
        return (a.visto or 0) > (b.visto or 0)
    end)
    return lista, maisNova
end

----------------------------------------------------------------------
-- Janela
----------------------------------------------------------------------

local LINHAS_U = 16

local function CriarJanela()
    local UI = GPS.UI
    local j = UI.CriarJanela("GPSProfissaoUsuarios", 330, "Quem usa o addon")
    j:SetPoint("TOPLEFT", GPS.guia or UIParent, "TOPRIGHT", 6, 0)
    j:SetFrameStrata("HIGH")
    j.fechar:SetScript("OnClick", function() j:Hide() end)
    j.sub = UI.Texto(j, "GameFontHighlightSmall", 330 - 24)
    j.sub:SetPoint("TOPLEFT", 12, -34)
    j.linhas = {}
    for i = 1, LINHAS_U do
        local l = CreateFrame("Frame", nil, j)
        l:SetHeight(18)
        l:SetPoint("TOPLEFT", 12, -66 - (i - 1) * 19)
        l:SetPoint("TOPRIGHT", -12, -66 - (i - 1) * 19)
        l.fundo = l:CreateTexture(nil, "BACKGROUND")
        l.fundo:SetAllPoints()
        l.fundo:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.04 or 0)
        l.luz = l:CreateTexture(nil, "ARTWORK")
        l.luz:SetSize(9, 9)
        l.luz:SetPoint("LEFT", 2, 0)
        l.nome = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        l.nome:SetPoint("LEFT", l.luz, "RIGHT", 6, 0)
        l.nome:SetWidth(120)
        l.nome:SetJustifyH("LEFT")
        l.nome:SetWordWrap(false)
        l.versao = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        l.versao:SetPoint("LEFT", 140, 0)
        l.versao:SetWidth(60)
        l.versao:SetJustifyH("LEFT")
        l.quando = l:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        l.quando:SetPoint("RIGHT", -2, 0)
        l.quando:SetJustifyH("RIGHT")
        j.linhas[i] = l
    end
    j.rodape = UI.Texto(j, "GameFontDisableSmall", 330 - 24)
    j:Hide()
    return j
end

function GPS:AtualizarUsuarios()
    local j = self.janelaUsuarios
    if not j or not j:IsShown() then return end
    local lista, maisNova = self:ListaUsuarios()
    local online = 0
    for _, u in ipairs(lista) do if u.online then online = online + 1 end end
    j.sub:SetText(string.format("|cff4dff66%d online agora|r  •  %d pessoa%s já usaram o addon perto de você",
        online, #lista, #lista == 1 and "" or "s"))
    local n = math.min(#lista, LINHAS_U)
    for i, l in ipairs(j.linhas) do
        local u = lista[i]
        if u then
            l.luz:SetTexture(u.online and "Interface\\COMMON\\Indicator-Green" or "Interface\\COMMON\\Indicator-Gray")
            local onde = u.origem == "Guilda" and " |cff40ff40(guilda)|r" or (u.origem == "Amigo" and " |cff66bbff(amigo)|r") or ""
            l.nome:SetText(u.nome .. onde)
            if not u.v then
                l.versao:SetText("|cff999999?|r")
            elseif MaisNova(maisNova, u.v) then
                l.versao:SetText("|cffff9933" .. u.v .. "|r")
            else
                l.versao:SetText("|cff4dff66" .. u.v .. "|r")
            end
            l.quando:SetText(u.online and "|cff4dff66online|r" or Quando(u.visto))
            l:Show()
        else
            l:Hide()
        end
    end
    j.rodape:ClearAllPoints()
    j.rodape:SetPoint("TOPLEFT", 12, -66 - math.max(1, n) * 19 - 8)
    j.rodape:SetText(#lista == 0 and "Ninguém apareceu ainda. A lista se enche quando seus amigos entram no jogo com o addon."
        or ("Versão em laranja = desatualizada (a mais nova vista é " .. maisNova .. ").\nSó aparece quem entrou no jogo com o addon perto de você (guilda, amigos ou canal do addon). Quem baixou e nunca abriu não aparece."))
    j:SetHeight(66 + math.max(1, n) * 19 + 8 + j.rodape:GetStringHeight() + 14)
end

function GPS:AlternarUsuarios()
    self.janelaUsuarios = self.janelaUsuarios or CriarJanela()
    local j = self.janelaUsuarios
    if j:IsShown() then j:Hide() else j:Show(); self:AtualizarUsuarios() end
end

----------------------------------------------------------------------
-- Botãozinho no topo do Guia (ao lado da engrenagem)
----------------------------------------------------------------------

function GPS:AtualizarBotaoUsuarios()
    local b = self.guia and self.guia.bUsuarios
    if not b then return end
    local online = 0
    for _, u in ipairs(self:ListaUsuarios()) do if u.online then online = online + 1 end end
    b.numero:SetText(online > 0 and online or "")
end

local antigoBotaoConfig = GPS.CriarBotaoConfig
function GPS:CriarBotaoConfig(g)
    if antigoBotaoConfig then antigoBotaoConfig(self, g) end
    if not g or g.bUsuarios or not g.bConfig then return end
    local b = CreateFrame("Button", nil, g)
    b:SetSize(22, 22)
    b:SetPoint("RIGHT", g.bConfig, "LEFT", -2, 0)
    b:SetFrameLevel(g.bConfig:GetFrameLevel())
    b.icone = b:CreateTexture(nil, "ARTWORK")
    b.icone:SetSize(18, 18)
    b.icone:SetPoint("CENTER")
    b.icone:SetTexture("Interface\\FriendsFrame\\UI-Toast-FriendOnlineIcon")
    b.icone:SetAlpha(0.85)
    b.numero = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    b.numero:SetPoint("BOTTOMRIGHT", 2, -1)
    b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    b:SetScript("OnClick", function() GPS:AlternarUsuarios() end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Quem usa o addon")
        local lista = GPS:ListaUsuarios()
        local nomes = {}
        for _, u in ipairs(lista) do if u.online then table.insert(nomes, u.nome) end end
        GameTooltip:AddLine(#nomes > 0 and ("Online agora: " .. table.concat(nomes, ", ")) or "Ninguém online agora.", 1, 1, 1, true)
        GameTooltip:AddLine("Clique para ver todos, com a versão de cada um.", 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    g.bUsuarios = b
    if self.UI.ElevarTopo then self.UI.ElevarTopo(g) end
    self:AtualizarBotaoUsuarios()
end

local antigoRemover = GPS.RemoverPresenca
function GPS:RemoverPresenca(...)
    if antigoRemover then antigoRemover(self, ...) end
    pcall(GPS.AtualizarBotaoUsuarios, GPS)
    if self.janelaUsuarios and self.janelaUsuarios:IsShown() then pcall(GPS.AtualizarUsuarios, GPS) end
end

-- Desconhecidos (rede aberta) não ficam guardados para sempre: saem 30 dias depois da última vez vistos
local antigoLoginUsuarios = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLoginUsuarios then antigoLoginUsuarios(self, ...) end
    pcall(function()
        for nome, u in pairs(Usuarios()) do
            if u.origem == "Rede" and time() - (u.visto or 0) > 30 * 86400 then Usuarios()[nome] = nil end
        end
    end)
end
