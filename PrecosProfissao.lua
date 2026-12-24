-- Guia de Itens da Sodoma: preços dentro da janela de profissão
--
-- Ao lado de cada material: quanto custa a quantidade que a receita pede (Total).
-- Embaixo, no espaço vazio da receita, só 3 linhas: preço no leilão, custo para fazer e lucro.
-- O resto (preço de 1, taxa, o que falta comprar, idade do preço) fica na dica do mouse.
-- Vale para todas as profissões: lê a receita direto da janela aberta (não depende do catálogo).
--
-- Desempenho: nada roda sozinho. Só recalcula quando você escolhe outra receita, quando a bolsa
-- muda ou quando chegam preços novos, e só com a janela de profissão aberta.
-- Nada é gravado nos quadros da Blizzard: os nossos ficam por cima, presos por âncora.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local MARGEM_DIR = 18       -- distância da borda direita da receita
local LARG_TOTAL = 100
local ALTURA_LINHA = 18
local BASE = 42             -- acima do "Track Recipe"
local BORDA = 7              -- folga do fundo do resumo em volta dos textos
local OURO = { 0.80, 0.66, 0.30 }

local function Ligado() return not GPSProfissaoDB.semPrecoProfissao end

local function Formulario()
    local pf = _G.ProfessionsFrame
    return pf and pf.CraftingPage and pf.CraftingPage.SchematicForm
end

-- Moedas curtas para caber na coluna: com ouro, some o cobre; de 100g para cima, some a prata
local function Moedas(cobre, altura)
    cobre = math.floor((cobre or 0) + 0.5)
    if cobre >= 1000000 then cobre = math.floor(cobre / 10000 + 0.5) * 10000
    elseif cobre >= 10000 then cobre = math.floor(cobre / 100 + 0.5) * 100 end
    local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
    if f then return f(cobre, altura or 10) end
    return GPS:Ouro(cobre)
end

-- Valor exato, com moedas do mesmo tamanho das colunas
local function Exato(cobre)
    local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
    cobre = math.floor(cobre or 0)
    return f and f(cobre, 10) or GPS:Ouro(cobre)
end

local function Idade(t)
    if not t then return nil end
    local s = math.max(0, GPS:Agora() - t)
    if s < 3600 then return string.format("há %d min", math.max(1, math.floor(s / 60))) end
    if s < 86400 then return string.format("há %d h", math.floor(s / 3600)) end
    return string.format("há %d d", math.floor(s / 86400))
end

local function Texto(pai, fonte, lado)
    local t = pai:CreateFontString(nil, "OVERLAY", fonte)
    t:SetJustifyH(lado or "LEFT")
    if t.SetWordWrap then t:SetWordWrap(false) end
    return t
end

----------------------------------------------------------------------
-- Preço ao lado de cada material
----------------------------------------------------------------------

local linhas = {}
local titulo

-- Abre o Guia já pesquisando o item (histórico, onde conseguir, onde vender)
local function VerNoGuia(id)
    local nome = id and GetItemInfo(id)
    if nome and GPS.AlternarGuia then GameTooltip:Hide(); GPS:AlternarGuia(nome) end
end

local function DicaMaterial(s)
    local m = s.m
    if not m then return end
    GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
    GameTooltip:SetText(GetItemInfo(m.id) or ("Item " .. m.id))
    if m.unit then
        local til = m.estimado and "~" or ""
        GameTooltip:AddDoubleLine("Cada um (" .. m.fonte .. ")", til .. GPS:Ouro(m.unit), 1, 0.82, 0, 1, 1, 1)
        if m.qtd > 1 then
            GameTooltip:AddDoubleLine(m.qtd .. " para a receita", til .. GPS:Ouro(m.unit * m.qtd), 1, 0.82, 0, 1, 1, 1)
        end
    else
        GameTooltip:AddLine("Sem preço: não apareceu no leilão nem em vendedor visitado.", 1, 0.4, 0.33, true)
    end
    local ah, quando = GPS:Preco(m.id)
    if ah then
        GameTooltip:AddDoubleLine("Mais barato no leilão" .. (quando and (" (" .. Idade(quando) .. ")") or ""), GPS:Ouro(ah), 0.7, 0.7, 0.7, 1, 1, 1)
    end
    local vend = GPS.PrecoDeCompra and GPS:PrecoDeCompra(m.id)
    if vend then GameTooltip:AddDoubleLine("Vendedor cobra", GPS:Ouro(vend), 0.7, 0.7, 0.7, 1, 1, 1) end
    local tem = GPS:Quantidade(m.id)
    GameTooltip:AddDoubleLine("Você tem", tem .. " de " .. m.qtd, 0.7, 0.7, 0.7, 1, 1, 1)
    if m.unit and tem > 0 and tem < m.qtd then
        GameTooltip:AddDoubleLine("Falta comprar " .. (m.qtd - tem), GPS:Ouro(m.unit * (m.qtd - tem)), 0.4, 0.73, 1, 1, 1, 1)
    end
    if m.fonte == "leilão" and not m.estimado then
        GameTooltip:AddLine("\"Cada um\" é a média das 20 unidades mais baratas: o que você paga de verdade comprando várias.", 0.6, 0.6, 0.6, true)
    elseif m.estimado then
        GameTooltip:AddLine("~ preço estimado ou antigo. Faça um scan para ter certeza.", 0.6, 0.6, 0.6, true)
    end
    GameTooltip:AddLine("Clique para ver este item no Guia", 0.4, 0.73, 1)
    GameTooltip:Show()
end

local function Linha(i, form)
    local l = linhas[i]
    if not l then
        l = CreateFrame("Frame", nil, form)
        l:SetFrameLevel(form:GetFrameLevel() + 20)
        l:EnableMouse(true)
        l.total = Texto(l, "GameFontHighlightSmall", "RIGHT")
        l.curto = Texto(l, "GameFontHighlightSmall", "LEFT")
        l:SetScript("OnEnter", DicaMaterial)
        l:SetScript("OnMouseUp", function(s) if s.m then VerNoGuia(s.m.id) end end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        linhas[i] = l
    end
    return l
end

local function ColocarMateriais(form, slots, materiais)
    -- Até 4 materiais a janela usa 1 coluna e sobra espaço ao lado. Com 5 ou mais ela usa
    -- 2 colunas: aí o preço vai numa linha pequena embaixo do nome.
    local primeiro = slots[1]
    local direita = 314
    local fl, sl, fw = form:GetLeft(), primeiro:GetLeft(), form:GetWidth()
    if fl and sl and fw then direita = fw - MARGEM_DIR - (sl - fl) end
    local colunas = #slots <= 4 and direita - LARG_TOTAL >= 156

    if not titulo then
        titulo = CreateFrame("Frame", nil, form)
        titulo:SetFrameLevel(form:GetFrameLevel() + 20)
        titulo:SetHeight(20)
        titulo.total = Texto(titulo, "GameFontNormalSmall", "RIGHT")
        titulo.total:SetPoint("RIGHT")
        titulo.total:SetWidth(LARG_TOTAL)
        titulo.total:SetText("Total")
        titulo.total:SetAlpha(0.75)
    end
    titulo:SetShown(colunas)
    if colunas then
        titulo:ClearAllPoints()
        titulo:SetPoint("BOTTOMRIGHT", primeiro, "TOPLEFT", direita, 0)
        titulo:SetWidth(LARG_TOTAL)
    end

    for i, slot in ipairs(slots) do
        local m, l = materiais[i], Linha(i, form)
        l:ClearAllPoints()
        l.m = m
        local til = (m and m.estimado) and "~" or ""
        if not m then
            l:Hide()
        elseif colunas then
            l:SetSize(LARG_TOTAL, 36)
            l:SetPoint("RIGHT", slot, "LEFT", direita, 0)
            l.total:ClearAllPoints()
            l.total:SetPoint("RIGHT"); l.total:SetWidth(LARG_TOTAL)
            l.curto:Hide(); l.total:Show()
            if m.unit then
                l.total:SetText(til .. Moedas(m.unit * m.qtd, 10))
            else
                l.total:SetText("|cff999999sem preço|r")
            end
            l:Show()
        else
            -- o nome fica centralizado no espaço (50 de altura): a linha vai logo abaixo dele
            local alto = slot.Name and slot.Name.GetStringHeight and slot.Name:GetStringHeight() or 12
            if not alto or alto < 10 then alto = 12 end
            alto = math.min(alto, 26)
            l:SetSize(112, 12)
            l:SetPoint("TOPLEFT", slot, "LEFT", 46, -(alto / 2) - 1)
            l.curto:ClearAllPoints()
            l.curto:SetPoint("LEFT"); l.curto:SetWidth(112)
            l.total:Hide(); l.curto:Show()
            if not m.unit then
                l.curto:SetText("|cff999999sem preço|r")
            else
                l.curto:SetText(til .. Moedas(m.unit * m.qtd, 9))
            end
            l:Show()
        end
    end
    for i = #slots + 1, #linhas do linhas[i]:Hide() end
end

----------------------------------------------------------------------
-- Resumo embaixo: preço no leilão, custo e lucro
----------------------------------------------------------------------

local painel
local function Painel(form)
    if painel then return painel end
    painel = CreateFrame("Frame", nil, form)
    painel:SetFrameLevel(form:GetFrameLevel() + 20)
    painel:EnableMouse(true)
    painel.fundo = painel:CreateTexture(nil, "BACKGROUND")
    painel.fundo:SetAllPoints()
    painel.fundo:SetColorTexture(0, 0, 0, 0.32)
    for _, lado in ipairs({ "TOP", "BOTTOM" }) do
        local t = painel:CreateTexture(nil, "BORDER")
        t:SetColorTexture(OURO[1], OURO[2], OURO[3], 0.40)
        t:SetHeight(1)
        t:SetPoint(lado .. "LEFT"); t:SetPoint(lado .. "RIGHT")
    end
    painel.divisor = painel:CreateTexture(nil, "BORDER")
    painel.divisor:SetColorTexture(OURO[1], OURO[2], OURO[3], 0.25)
    painel.divisor:SetHeight(1)
    painel.linhas = {}
    for i = 1, 3 do
        local e = Texto(painel, "GameFontHighlightSmall", "LEFT")
        local d = Texto(painel, "GameFontHighlightSmall", "RIGHT")
        painel.linhas[i] = { e = e, d = d }
    end
    painel:SetScript("OnEnter", function(s)
        local a = s.a
        if not a or not a.id then return end
        GPS:TooltipReceita(s, a)
        if a.onde == "leilão" and not a.semVenda and a.brutoUnit then
            GameTooltip:AddLine("O lucro já desconta a taxa e o depósito do leilão ("
                .. Exato(math.floor(a.brutoUnit * a.n) - a.receita) .. ").", 0.6, 0.6, 0.6, true)
            GameTooltip:Show()
        end
    end)
    painel:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- botão na linha do "Track Recipe", alinhado com o resumo
    painel.guia = GPS.UI.Botao(painel, "Ver no Guia", 100, 22)
    painel.guia:SetPoint("TOPLEFT", painel, "BOTTOMLEFT", BORDA, -7)
    painel.guia:SetScript("OnClick", function() if painel.a then VerNoGuia(painel.a.id) end end)
    painel.guia:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Ver no Guia")
        GameTooltip:AddLine("Abre este item no Guia: histórico de preço, quanto vende e onde vender.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    painel.guia:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return painel
end

local function MontarResumo(a)
    local r = {}
    local til = a.estimado and "|cff66bbff~|r" or ""
    if a.id then
        local un = a.n > 1 and string.format(" (%s un.)", a.n % 1 == 0 and string.format("%d", a.n) or string.format("%.1f", a.n)) or ""
        local vendedor = a.onde == "vendedor" and not a.semVenda
        table.insert(r, { peso = 1, e = (vendedor and "Vendedor paga" or "Preço no leilão") .. un,
            d = a.semVenda and "|cff999999sem preço|r" or vendedor and Exato(a.receita)
                or til .. Exato(math.floor(a.brutoUnit * a.n)) })
    end
    table.insert(r, { peso = 2, e = "Custo para fazer",
        d = (a.faltaPreco and "|cff999999mais de|r " or til) .. Exato(a.custo) })
    if a.id then
        if a.faltaPreco or a.semVenda then
            table.insert(r, { tipo = "lucro", peso = 3, e = "Lucro", d = "|cff999999faltam preços|r" })
        else
            local bom = a.lucro >= 0
            local cor = bom and "|cff4dff66" or "|cffff6655"
            local pct = a.margem and string.format("  %s%s%d%%|r", cor, bom and "+" or "-", math.floor(math.abs(a.margem) * 100 + 0.5)) or ""
            table.insert(r, { tipo = "lucro", peso = 3, e = (bom and "Lucro" or "Prejuízo") .. pct,
                d = til .. cor .. Exato(math.abs(a.lucro)) .. "|r" })
        end
    end
    return r
end

local function AlturaDe(r)
    local h = 10
    for _, x in ipairs(r) do h = h + ALTURA_LINHA + (x.tipo == "lucro" and 5 or 0) end
    return h
end

local function ColocarResumo(form, slots, a)
    local p = Painel(form)
    p.a = a
    p.guia:SetShown(a.id ~= nil)
    local r = MontarResumo(a)
    -- espaço livre entre o fim dos materiais (ou do item a encantar) e o "Track Recipe"
    local livre = 124
    local base = form:GetBottom()
    if base then
        local fim
        for _, s in ipairs(slots) do
            local b = s:GetBottom()
            if b and (not fim or b < fim) then fim = b end
        end
        for _, f in ipairs({ form.OptionalReagents, form.enchantSlot }) do
            if f and f:IsVisible() and f:GetBottom() and (not fim or f:GetBottom() < fim) then fim = f:GetBottom() end
        end
        if fim then livre = fim - base - BASE - 2 end
    end
    -- não coube: tira as linhas menos importantes
    while #r > 1 and AlturaDe(r) > livre do
        local pior = 1
        for i, x in ipairs(r) do if x.peso < r[pior].peso then pior = i end end
        table.remove(r, pior)
    end
    if AlturaDe(r) > livre then p:Hide() return end

    p:ClearAllPoints()
    -- os textos do resumo caem nas mesmas verticais dos ícones (esquerda) e da coluna Total (direita)
    local esq = 27
    if form:GetLeft() and slots[1]:GetLeft() then esq = slots[1]:GetLeft() - form:GetLeft() end
    p:SetPoint("BOTTOMLEFT", form, "BOTTOMLEFT", esq - BORDA, BASE)
    p:SetPoint("BOTTOMRIGHT", form, "BOTTOMRIGHT", -(MARGEM_DIR - BORDA), BASE)
    p:SetHeight(AlturaDe(r))
    p.divisor:Hide()
    local y = 5
    for i, l in ipairs(p.linhas) do
        local x = r[i]
        l.e:SetShown(x ~= nil); l.d:SetShown(x ~= nil)
        if x then
            if x.tipo == "lucro" then
                if i > 1 then
                    p.divisor:ClearAllPoints()
                    p.divisor:SetPoint("TOPLEFT", BORDA, -y - 2); p.divisor:SetPoint("TOPRIGHT", -BORDA, -y - 2)
                    p.divisor:Show()
                end
                y = y + 5
            end
            local meio = -y - ALTURA_LINHA / 2
            l.e:ClearAllPoints(); l.d:ClearAllPoints()
            l.d:SetPoint("RIGHT", p, "TOPRIGHT", -BORDA, meio)
            l.e:SetPoint("LEFT", p, "TOPLEFT", BORDA, meio)
            l.e:SetPoint("RIGHT", l.d, "LEFT", -6, 0)
            l.e:SetText(x.e); l.d:SetText(x.d)
            y = y + ALTURA_LINHA
        end
    end
    p:Show()
end

----------------------------------------------------------------------
-- Ligar tudo
----------------------------------------------------------------------

local function Esconder()
    if titulo then titulo:Hide() end
    if painel then painel:Hide() end
    for _, l in ipairs(linhas) do l:Hide() end
end

local function Atualizar()
    local form = Formulario()
    if not form or not form:IsVisible() then return end
    local info, esq = form.currentRecipeInfo, form.recipeSchematic
    local basico = (Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic) or 1
    local todos = form.reagentSlots and form.reagentSlots[basico]
    if not Ligado() or not info or not esq or not todos or #todos == 0 then Esconder() return end

    local slots, reag = {}, {}
    for _, s in ipairs(todos) do
        local e = s.GetReagentSlotSchematic and s:GetReagentSlotSchematic()
        local id = e and e.reagents and e.reagents[1] and e.reagents[1].itemID
        if id and s:IsShown() then
            slots[#slots + 1] = s
            reag[#reag + 1] = { id, e.quantityRequired or 1 }
        end
    end
    if #slots == 0 then Esconder() return end

    local base = C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetBaseProfessionInfo()
    local produto = esq.outputItemID
    if produto == 0 then produto = nil end -- encantamento: não vira item
    local a = GPS:AnalisarReceita(produto, {
        prof = base and (base.professionName or base.parentProfessionName) or "Profissão",
        n = ((esq.quantityMin or 1) + (esq.quantityMax or esq.quantityMin or 1)) / 2,
        r = reag,
    })
    if not a then Esconder() return end
    if info.learned and not a.sabe then a.sabe = "trivial" end
    ColocarMateriais(form, slots, a.materiais)
    ColocarResumo(form, slots, a)
end

local function Proteger()
    local ok, err = pcall(Atualizar)
    if not ok then
        GPSProfissaoDB.ultimoErro = "PrecosProfissao: " .. tostring(err)
        pcall(Esconder)
    end
end

-- Vários avisos seguidos viram uma conta só
local marcado
local function Agendar(espera)
    if marcado then return end
    marcado = true
    C_Timer.After(espera or 0, function() marcado = nil; Proteger() end)
end
function GPS:AtualizarPrecosProfissao()
    local form = Formulario()
    if form and form:IsVisible() then Agendar(0.2) end
end

local ligado
local antigoBotao = GPS.BotaoNaProfissao
function GPS:BotaoNaProfissao(...)
    if antigoBotao then antigoBotao(self, ...) end
    local form = Formulario()
    if form and form.Init and not ligado then
        ligado = true
        hooksecurefunc(form, "Init", function()
            Agendar(0)
            -- nome e preço de venda de item novo chegam do servidor um instante depois
            C_Timer.After(0.4, function() GPS:AtualizarPrecosProfissao() end)
        end)
    end
    Agendar(0)
end

-- Preços novos (scan, rede, vendedor) ou bolsa mudou
local antigoInvalidar = GPS.InvalidarFazerHoje
function GPS:InvalidarFazerHoje(...)
    if antigoInvalidar then antigoInvalidar(self, ...) end
    self:AtualizarPrecosProfissao()
end
