-- Guia de Itens da Sodoma: botãozinho "Me leve lá" ao lado dos materiais na janela da profissão
--
-- Ao lado de cada material que dá para coletar (minério, erva) ou que monstros derrubam, aparece
-- um botão pequeno com uma lupa. Clique: marca no mapa o lugar com mais desse material (a zona onde
-- você está, se tiver bastante; senão a melhor do seu continente) e mostra todos os pontos da zona
-- no mapa por 30 minutos. O alfinete some clicando nele.

local ADDON, GPS = ...

local function TemLugar(id)
    return id and ((GPS.NOS_MUNDO and GPS.NOS_MUNDO[id]) or (GPS.DROPS and GPS.DROPS[id])
        or (GPSProfissaoDB.nascem and GPSProfissaoDB.nascem[id])) and true or false
end

local function CriarBotao(pai)
    local b = CreateFrame("Button", nil, pai)
    b:SetSize(18, 18)
    b:SetFrameLevel(pai:GetFrameLevel() + 10)
    b.fundo = b:CreateTexture(nil, "BACKGROUND")
    b.fundo:SetAllPoints()
    b.fundo:SetColorTexture(0, 0, 0, 0.55)
    b.icone = b:CreateTexture(nil, "ARTWORK")
    b.icone:SetPoint("TOPLEFT", 2, -2)
    b.icone:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icone:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    b.borda = b:CreateTexture(nil, "OVERLAY")
    b.borda:SetPoint("TOPLEFT", -1, 1)
    b.borda:SetPoint("BOTTOMRIGHT", 1, -1)
    b.borda:SetColorTexture(0.8, 0.66, 0.3, 0.35)
    b.borda:SetDrawLayer("BACKGROUND", -1)
    b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    b:SetScript("OnClick", function(s) if s.id then GPS:LevarAoMaterial(s.id) end end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Me leve lá")
        local nome = s.id and GPS:NomeItem({ id = s.id }) or "material"
        local confirmados = 0
        for _, lista in pairs(GPS.Nascimentos and GPS:Nascimentos(s.id) or {}) do confirmados = confirmados + #lista end
        if confirmados > 0 then
            GameTooltip:AddLine(string.format("Leva ao lugar confirmado mais perto (%d lugares onde você ou a guilda viram %s nascer).", confirmados, nome), 0.3, 1, 0.4, true)
        end
        if GPS.NOS_MUNDO and GPS.NOS_MUNDO[s.id] then
            local zonas = GPS:ZonasDoItem(s.id)
            GameTooltip:AddLine("Marca no mapa onde tem mais " .. nome .. ".", 1, 1, 1, true)
            for i = 1, math.min(3, #zonas) do
                GameTooltip:AddDoubleLine(GPS:NomeZona(zonas[i].mapa), zonas[i].n .. " pontos", 1, 0.82, 0, 0.8, 0.8, 0.8)
            end
        else
            GameTooltip:AddLine("Marca no mapa o monstro que mais derruba " .. nome .. ".", 1, 1, 1, true)
        end
        GameTooltip:AddLine("Os pontos ficam no mapa (M) por 30 min. O alfinete some clicando nele.", 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    return b
end

local botoes = {}
local function Botao(i, pai)
    local b = botoes[i]
    if not b then b = CriarBotao(pai); botoes[i] = b end
    if b:GetParent() ~= pai then b:SetParent(pai); b:SetFrameLevel(pai:GetFrameLevel() + 10) end
    return b
end

-- Janela moderna (ProfessionsFrame): os espaços de material do formulário da receita
local function ColocarModerno()
    local pf = _G.ProfessionsFrame
    local form = pf and pf.CraftingPage and pf.CraftingPage.SchematicForm
    if not form or not form:IsShown() then return false end
    local n = 0
    for _, lista in pairs(form.reagentSlots or {}) do
        for _, slot in ipairs(lista) do
            local esq = slot.reagentSlotSchematic or (slot.GetReagentSlotSchematic and slot:GetReagentSlotSchematic())
            local id = esq and esq.reagents and esq.reagents[1] and esq.reagents[1].itemID
            if id and slot:IsShown() and TemLugar(id) then
                n = n + 1
                local b = Botao(n, slot)
                b.id = id
                b:ClearAllPoints()
                -- logo à esquerda do ícone do material
                local alvo = slot.Button or slot
                b:SetPoint("RIGHT", alvo, "LEFT", -3, 0)
                b:Show()
            end
        end
    end
    for i = n + 1, #botoes do botoes[i]:Hide() end
    return true
end

-- Janela antiga (TradeSkillFrame): TradeSkillReagent1..8
local function ColocarAntigo()
    local tf = _G.TradeSkillFrame
    if not tf or not tf:IsShown() or not GetTradeSkillSelectionIndex then return false end
    local sel = GetTradeSkillSelectionIndex()
    local n = 0
    for i = 1, 8 do
        local f = _G["TradeSkillReagent" .. i]
        local link = sel and GetTradeSkillReagentItemLink and GetTradeSkillReagentItemLink(sel, i)
        local id = link and tonumber(link:match("item:(%d+)"))
        if f and f:IsShown() and id and TemLugar(id) then
            n = n + 1
            local b = Botao(n, f)
            b.id = id
            b:ClearAllPoints()
            b:SetPoint("RIGHT", f, "RIGHT", -4, 0)
            b:Show()
        end
    end
    for i = n + 1, #botoes do botoes[i]:Hide() end
    return true
end

function GPS:BotoesOndeAchar()
    if not pcall(ColocarModerno) or not (_G.ProfessionsFrame and _G.ProfessionsFrame:IsShown()) then pcall(ColocarAntigo) end
end

-- Atualiza quando você escolhe outra receita
local ligado
local function Ligar()
    if ligado then return end
    local pf = _G.ProfessionsFrame
    local form = pf and pf.CraftingPage and pf.CraftingPage.SchematicForm
    if form and form.Init then
        hooksecurefunc(form, "Init", function() C_Timer.After(0, function() GPS:BotoesOndeAchar() end) end)
        ligado = true
    elseif TradeSkillFrame_SetSelection then
        hooksecurefunc("TradeSkillFrame_SetSelection", function() C_Timer.After(0, function() GPS:BotoesOndeAchar() end) end)
        ligado = true
    end
end

local antigoBotao = GPS.BotaoNaProfissao
function GPS:BotaoNaProfissao(...)
    if antigoBotao then antigoBotao(self, ...) end
    pcall(Ligar)
    C_Timer.After(0.2, function() GPS:BotoesOndeAchar() end)
end
