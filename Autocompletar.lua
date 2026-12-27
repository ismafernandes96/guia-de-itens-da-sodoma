-- Guia de Itens da Sodoma: autocompletar de nomes de itens
-- Digite 2 letras ou mais e aparece a lista de itens (todos os itens negociáveis do jogo,
-- mais os itens novos do Forever que o addon já viu). Aceita várias palavras em qualquer ordem
-- ("mana pot" acha "Major Mana Potion") e também os nomes em português do Guia ("flor-da-paz").
-- Setas para cima/baixo escolhem, Enter ou Tab confirma, Esc fecha. Itens que você tem ou usa vêm primeiro.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local IconeDoItem = (C_Item and C_Item.GetItemIconByID) or GetItemIcon

local MAX_RESULTADOS = 10

local ACENTOS = {
    ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["é"] = "e", ["ê"] = "e", ["è"] = "e",
    ["í"] = "i", ["ì"] = "i", ["î"] = "i", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ò"] = "o", ["ö"] = "o",
    ["ú"] = "u", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c", ["ñ"] = "n",
}
local function Normalizar(t)
    t = (t or ""):lower()
    t = t:gsub("[\195][\128-\191]", function(c) return ACENTOS[c] or ACENTOS[c:lower()] or c end)
    t = t:gsub("[%-']", " "):gsub("%s+", " ")
    return t
end

----------------------------------------------------------------------
-- Índice (montado na primeira vez que alguém digita)
----------------------------------------------------------------------

local indice -- { {id, q, nome, baixo, extra}, ... }
local porId = {}

local function Adicionar(id, q, nome, extra)
    if not id or not nome or nome == "" then return end
    local chave = id .. "|" .. nome
    if porId[chave] then return end
    local e = { id = id, q = q or 1, nome = nome, baixo = Normalizar(nome), extra = extra }
    porId[chave] = e
    table.insert(indice, e)
end

local function MontarIndice()
    if indice then return end
    indice = {}
    local presos = GPS.ITENS_PRESOS or {}
    for id, q, nome in (GPS.ITENS_NOMES or ""):gmatch("(%d+);(%d);([^\n]+)") do
        id = tonumber(id)
        if not presos[id] then Adicionar(id, tonumber(q), nome) end
    end
    -- itens do Guia, receitas e bolsa (inclui os novos do Forever) + nomes em português do Guia
    for id, e in pairs(GPS:CatalogoItens()) do
        local nome, _, q = GetItemInfo(id)
        if nome then Adicionar(id, q, nome) end
        if e.nome and e.nome ~= nome then Adicionar(id, q, e.nome, nome) end
    end
    for id in pairs(GPS.ItensDoPersonagem and GPS:ItensDoPersonagem() or {}) do
        local nome, _, q = GetItemInfo(id)
        if nome then Adicionar(id, q, nome) end
    end
end

-- Quando o addon vê um item novo (Forever), entra no índice
function GPS:LembrarItemParaBusca(id)
    if not indice or not id then return end
    local nome, _, q = GetItemInfo(id)
    if nome then Adicionar(id, q, nome) end
end

----------------------------------------------------------------------
-- Busca
----------------------------------------------------------------------

function GPS:BuscarNomes(texto, max)
    MontarIndice()
    local termos = {}
    for p in Normalizar(texto):gmatch("%S+") do table.insert(termos, p) end
    if #termos == 0 or (#termos == 1 and #termos[1] < 2) then return {} end
    local catalogo = self:CatalogoItens()
    local res = {}
    for _, e in ipairs(indice) do
        local ok, pos1 = true, nil
        for i, t in ipairs(termos) do
            local p = e.baixo:find(t, 1, true)
            if not p then ok = false break end
            if i == 1 then pos1 = p end
        end
        if ok then
            -- nota: começa com o termo < começo de palavra < no meio; bônus para o que você tem/usa
            local inicioPalavra = pos1 == 1 or e.baixo:sub(pos1 - 1, pos1 - 1) == " "
            local nota = (pos1 == 1 and 0) or (inicioPalavra and 1) or 2
            if catalogo[e.id] then nota = nota - 0.4 end
            if self:Quantidade(e.id) > 0 then nota = nota - 0.6 end
            if e.baixo == table.concat(termos, " ") then nota = nota - 3 end
            table.insert(res, { e = e, nota = nota })
        end
    end
    table.sort(res, function(a, b)
        if a.nota ~= b.nota then return a.nota < b.nota end
        if #a.e.nome ~= #b.e.nome then return #a.e.nome < #b.e.nome end
        return a.e.nome < b.e.nome
    end)
    local saida, vistos = {}, {}
    for _, r in ipairs(res) do
        -- o jogo já disse que é vinculado ao pegar ou de missão: ninguém pode vender, não sugere
        local vinculo = not vistos[r.e.id] and select(14, GetItemInfo(r.e.id))
        if not vistos[r.e.id] and vinculo ~= 1 and vinculo ~= 4 then
            vistos[r.e.id] = true
            table.insert(saida, r.e)
            if #saida >= (max or MAX_RESULTADOS) then break end
        end
    end
    return saida, #res
end

----------------------------------------------------------------------
-- Lista suspensa
----------------------------------------------------------------------

local CORES_Q = { [0] = "9d9d9d", [1] = "ffffff", [2] = "1eff00", [3] = "0070dd", [4] = "a335ee", [5] = "ff8000" }

-- Destaca o pedaço digitado no nome (quando dá para mapear letra por letra)
local function Destacar(e, termo)
    if not termo or termo == "" or #e.baixo ~= #e.nome then return e.nome end
    local p = e.baixo:find(termo, 1, true)
    if not p then return e.nome end
    local f = p + #termo - 1
    return e.nome:sub(1, p - 1) .. "|cffffd100" .. e.nome:sub(p, f) .. "|r|cff" .. (CORES_Q[e.q] or "ffffff") .. e.nome:sub(f + 1)
end

local lista
local function CriarLista()
    local UI = GPS.UI
    local l = UI.Caixa(UIParent, { 0.05, 0.06, 0.09, 0.97 }, { 1, 0.82, 0, 0.6 })
    l:SetFrameStrata("FULLSCREEN_DIALOG")
    l:SetSize(380, 10)
    l:SetClampedToScreen(true)
    l.linhas = {}
    for i = 1, MAX_RESULTADOS do
        local b = CreateFrame("Button", nil, l)
        b:SetSize(370, 20)
        b:SetPoint("TOPLEFT", 5, -5 - (i - 1) * 20)
        b.marca = b:CreateTexture(nil, "BACKGROUND")
        b.marca:SetAllPoints()
        b.marca:SetColorTexture(1, 0.82, 0, 0.18)
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b.icone = b:CreateTexture(nil, "ARTWORK")
        b.icone:SetSize(16, 16)
        b.icone:SetPoint("LEFT", 2, 0)
        b.nome = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        b.nome:SetPoint("LEFT", b.icone, "RIGHT", 5, 0)
        b.nome:SetPoint("RIGHT", b, "RIGHT", -110, 0)
        b.nome:SetJustifyH("LEFT")
        if b.nome.SetWordWrap then b.nome:SetWordWrap(false) end
        b.info = b:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        b.info:SetPoint("RIGHT", -4, 0)
        b.info:SetJustifyH("RIGHT")
        b:SetScript("OnClick", function(s) if l.aoEscolher and s.e then l.aoEscolher(s.e) end end)
        b:SetScript("OnEnter", function(s)
            l.sel = s.i; GPS:DesenharSelecao()
            if s.e then
                GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(s.e.id)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b.i = i
        l.linhas[i] = b
    end
    l.rodape = l:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    l.rodape:SetPoint("BOTTOMLEFT", 8, 5)
    l:Hide()
    return l
end

function GPS:DesenharSelecao()
    if not lista then return end
    for i, b in ipairs(lista.linhas) do b.marca:SetShown(i == lista.sel) end
end

local function Mostrar(edit, resultados, total, termo)
    lista = lista or CriarLista()
    lista.resultados = resultados
    lista.sel = #resultados > 0 and 1 or nil
    for i, b in ipairs(lista.linhas) do
        local e = resultados[i]
        b.e = e
        if e then
            b.icone:SetTexture(IconeDoItem(e.id) or 134400)
            local nome = "|cff" .. (CORES_Q[e.q] or "ffffff") .. Destacar(e, termo) .. "|r"
            if e.extra then nome = nome .. " |cff999999(" .. e.extra .. ")|r" end
            b.nome:SetText(nome)
            local tem = GPS:Quantidade(e.id)
            local preco = GPS:Preco(e.id)
            b.info:SetText((tem > 0 and ("|cff4dff66tem " .. tem .. "|r  ") or "") .. (preco and GPS:Ouro(preco) or ""))
            b:Show()
            if C_Item and C_Item.RequestLoadItemDataByID and not GetItemInfo(e.id) then
                pcall(C_Item.RequestLoadItemDataByID, e.id)
            end
        else
            b:Hide()
        end
    end
    local n = math.min(#resultados, MAX_RESULTADOS)
    lista.rodape:SetText(total > n and string.format("mostrando %d de %d — continue digitando", n, total)
        or "setas escolhem  •  Enter confirma  •  Esc fecha")
    lista:SetHeight(10 + n * 20 + 18)
    lista:ClearAllPoints()
    lista:SetPoint("TOPLEFT", edit, "BOTTOMLEFT", -6, -2)
    lista:SetScale(edit:GetEffectiveScale() / UIParent:GetEffectiveScale())
    lista:SetShown(n > 0)
    GPS:DesenharSelecao()
end

local function Esconder() if lista then lista:Hide() end end

-- Liga o autocompletar numa caixa de texto. aoEscolher(id, nome) é chamado quando escolhe.
function GPS:LigarAutocompletar(edit, aoEscolher)
    if edit.gpsAuto then return end
    edit.gpsAuto = true
    edit.esconderLista = Esconder
    if edit.SetAltArrowKeyMode then edit:SetAltArrowKeyMode(false) end
    local function Escolher(e)
        edit.escolhendo = true
        edit:SetText(e.nome)
        edit.escolhendo = nil
        Esconder()
        aoEscolher(e.id, e.nome)
    end
    edit:HookScript("OnTextChanged", function(s, usuario)
        if s.escolhendo or not usuario then return end
        local texto = s:GetText() or ""
        local res, total = GPS:BuscarNomes(texto)
        lista = lista or CriarLista()
        lista.aoEscolher = Escolher
        local termos = {}
        for p in Normalizar(texto):gmatch("%S+") do table.insert(termos, p) end
        Mostrar(s, res, total or 0, termos[1])
    end)
    edit:HookScript("OnArrowPressed", function(_, tecla)
        if not lista or not lista:IsShown() then return end
        local n = #lista.resultados
        if n == 0 then return end
        if tecla == "DOWN" then lista.sel = (lista.sel or 0) % math.min(n, MAX_RESULTADOS) + 1
        elseif tecla == "UP" then lista.sel = ((lista.sel or 2) - 2) % math.min(n, MAX_RESULTADOS) + 1 end
        GPS:DesenharSelecao()
    end)
    local function Confirmar()
        if lista and lista:IsShown() and lista.sel and lista.resultados[lista.sel] then
            Escolher(lista.resultados[lista.sel])
            return true
        end
    end
    edit:SetScript("OnEnterPressed", function(s) if not Confirmar() then s:ClearFocus() end end)
    edit:SetScript("OnTabPressed", function() Confirmar() end)
    edit:HookScript("OnEscapePressed", Esconder)
    edit:HookScript("OnEditFocusLost", function() C_Timer.After(0.2, Esconder) end)
    edit:HookScript("OnHide", Esconder)
end
