-- Guia de Itens da Sodoma: Pedidos de material e conversa entre quem usa o addon
-- Tudo acontece só dentro do addon (nada vai para o chat do jogo).
--  • Pedidos: "preciso de 20 Kingsblood, pago 30s cada". Aparece para a guilda e os amigos que usam o addon.
--    Quem tem o item abre o correio, clica em "Enviar" e o addon prepara a carta (destinatário, assunto,
--    itens anexados e cobrança na entrega se o pedido tiver preço). Você só confere e clica em Enviar.
--  • Conversa: um chat só de quem usa o addon.
-- Só aceita pedidos e mensagens de guilda e amigos (contra spam).

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local C = C_Container

local VALIDADE = 24 * 3600
local REENVIO = 10 * 60
local MAX_CONVERSA = 60

local DIGITOS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function B36(n)
    n = math.floor(n or 0)
    if n <= 0 then return "0" end
    local s = ""
    while n > 0 do
        local r = n % 36
        s = DIGITOS:sub(r + 1, r + 1) .. s
        n = math.floor(n / 36)
    end
    return s
end

local function Limpo(t, max)
    t = (t or ""):gsub("|", ""):gsub("[\r\n]", " ")
    return t:sub(1, max or 80)
end

local function DB()
    GPSProfissaoDB.pedidos = GPSProfissaoDB.pedidos or {}          -- pedidos dos outros: [autor#id] = {...}
    GPSProfissaoChar.meusPedidos = GPSProfissaoChar.meusPedidos or {} -- [id] = {...}
    GPSProfissaoDB.conversa = GPSProfissaoDB.conversa or {}
    return GPSProfissaoDB.pedidos, GPSProfissaoChar.meusPedidos, GPSProfissaoDB.conversa
end

local function Eu() return UnitName("player") end

local function Limpar()
    local pedidos, meus = DB()
    local agora = GPS:Agora()
    for k, p in pairs(pedidos) do if agora - p.t > VALIDADE then pedidos[k] = nil end end
    for k, p in pairs(meus) do if agora - p.t > VALIDADE then meus[k] = nil end end
end

----------------------------------------------------------------------
-- Rede
----------------------------------------------------------------------

local function Anunciar(p)
    if not GPS.EnviarParaRede then return end
    GPS:EnviarParaRede(string.format("O:%s:%s:%s:%s:%s", B36(p.id), B36(p.item), B36(p.qtd), B36(p.preco or 0), Limpo(p.nota, 60)), true)
end

function GPS:LancarPedido(item, qtd, preco, nota)
    local _, meus = DB()
    GPSProfissaoChar.proxPedido = (GPSProfissaoChar.proxPedido or 0) + 1
    local p = { id = GPSProfissaoChar.proxPedido, item = item, qtd = qtd, preco = preco, nota = Limpo(nota, 60),
        t = self:Agora(), respostas = {} }
    meus[p.id] = p
    Anunciar(p)
    self:Print(string.format("pedido lançado: %dx %s. Aparece para a guilda e os amigos que usam o addon.",
        qtd, GetItemInfo(item) or ("item " .. item)))
    self:AtualizarPedidos()
end

function GPS:CancelarPedido(id)
    local _, meus = DB()
    if not meus[id] then return end
    meus[id] = nil
    if self.EnviarParaRede then self:EnviarParaRede("X:" .. B36(id), true) end
    self:AtualizarPedidos()
end

function GPS:FalarNaConversa(texto)
    texto = Limpo(texto, 200)
    if texto == "" then return end
    local _, _, conversa = DB()
    table.insert(conversa, { quem = Eu(), texto = texto, t = self:Agora() })
    while #conversa > MAX_CONVERSA do table.remove(conversa, 1) end
    if self.EnviarParaRede then self:EnviarParaRede("M:" .. texto, true) end
    self:AtualizarPedidos()
end

-- Avisa o autor que você vai mandar
local function AvisarEnvio(autor, id, qtd)
    if GPS.EnviarParaRede then GPS:EnviarParaRede(string.format("W:%s:%s:%s", autor, B36(id), B36(qtd)), true) end
end

function GPS:ReceberPedidos(msg, remetente)
    local quem = Ambiguate(remetente, "short")
    local pedidos, meus, conversa = DB()
    local tipo = msg:sub(1, 1)
    if tipo == "O" then
        local id, item, qtd, preco, nota = msg:match("^O:(%w+):(%w+):(%w+):(%w+):?(.*)$")
        id, item, qtd, preco = tonumber(id or "", 36), tonumber(item or "", 36), tonumber(qtd or "", 36), tonumber(preco or "", 36)
        if not (id and item and qtd and qtd > 0 and qtd <= 10000) then return end
        if id > 1000000 or item > 10000000 or (preco or 0) >= 1000000000 then return end
        local chave = quem .. "#" .. id
        local novo = not pedidos[chave]
        pedidos[chave] = { autor = quem, id = id, item = item, qtd = qtd, preco = preco or 0, nota = Limpo(nota, 60),
            t = novo and self:Agora() or pedidos[chave].t, visto = self:Agora() }
        if novo and self:Quantidade(item) > 0 then self.pedidoNovoQueTenho = true end
        if novo and not self:SouEu(quem) then self.pedidosNovos = (self.pedidosNovos or 0) + 1 end
    elseif tipo == "X" then
        local id = tonumber(msg:match("^X:(%w+)") or "", 36)
        if id then pedidos[quem .. "#" .. id] = nil end
    elseif tipo == "W" then
        local autor, id, qtd = msg:match("^W:([^:]+):(%w+):(%w+)$")
        id, qtd = tonumber(id or "", 36), tonumber(qtd or "", 36)
        if self:SouEu(autor) and id and meus[id] then
            meus[id].respostas = meus[id].respostas or {}
            meus[id].respostas[quem] = qtd
            self:Print(string.format("%s vai mandar %dx %s pelo correio.", quem, qtd or 0, GetItemInfo(meus[id].item) or "item"))
        end
    elseif tipo == "M" then
        local texto = Limpo(msg:sub(3), 200)
        if texto ~= "" then
            table.insert(conversa, { quem = quem, texto = texto, t = self:Agora() })
            while #conversa > MAX_CONVERSA do table.remove(conversa, 1) end
            if not self:SouEu(quem) then
                self.conversaNova = true
                self.conversaNaoLidas = (self.conversaNaoLidas or 0) + 1
            end
        end
    end
    self:AtualizarSeloPedidos()
    self:AtualizarPedidos()
    if self.guia then self.guia.contadoEm = 0 end -- o aviso na aba aparece na hora
    if self.AtualizarContadoresAbas then self:AtualizarContadoresAbas() end
end

local antigoMensagem = GPS.MensagemPrecos
function GPS:MensagemPrecos(msg, canal, remetente)
    local cab = msg and msg:sub(1, 2)
    if cab == "O:" or cab == "X:" or cab == "W:" or cab == "M:" then
        if not remetente or self:SouEu(remetente) then return end
        -- só guilda e amigos (o canal aberto não entra aqui)
        if canal == "CHANNEL" or not self:Confiavel(remetente, canal) then return end
        if self.PodeOuvir and not self:PodeOuvir(remetente, canal) then return end
        return self:ReceberPedidos(msg, remetente)
    end
    return antigoMensagem(self, msg, canal, remetente)
end

-- Reanuncia os meus pedidos de tempos em tempos (para quem entrou depois)
if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(REENVIO, function()
        pcall(function()
            Limpar()
            local _, meus = DB()
            for _, p in pairs(meus) do Anunciar(p) end
        end)
    end)
end

local antigoLogin = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLogin then antigoLogin(self, ...) end
    C_Timer.After(20, function()
        pcall(function()
            Limpar()
            local _, meus = DB()
            for _, p in pairs(meus) do Anunciar(p) end
        end)
    end)
end

----------------------------------------------------------------------
-- Correio: prepara a carta para o autor do pedido
----------------------------------------------------------------------

local function NumSlots(b) return (C and C.GetContainerNumSlots or GetContainerNumSlots)(b) or 0 end
local function InfoSlot(b, s)
    if C and C.GetContainerItemInfo then
        local i = C.GetContainerItemInfo(b, s)
        return i and i.itemID, i and i.stackCount, i and i.isLocked
    end
    local _, qtd, travado, _, _, _, link = GetContainerItemInfo(b, s)
    return link and tonumber(link:match("item:(%d+)")), qtd, travado
end
local function Pegar(b, s) (C and C.PickupContainerItem or PickupContainerItem)(b, s) end
local function Dividir(b, s, n) (C and C.SplitContainerItem or SplitContainerItem)(b, s, n) end

function GPS:PrepararCarta(p)
    if not (MailFrame and MailFrame:IsShown()) then
        return self:Print("abra uma caixa de correio primeiro.")
    end
    local tem = GetItemCount(p.item, false) or 0
    local mandar = math.min(p.qtd, tem)
    if mandar <= 0 then return self:Print("você não tem esse item na bolsa (o do banco precisa ir para a bolsa antes).") end
    pcall(function() if MailFrameTab2 then MailFrameTab2:Click() end end)
    C_Timer.After(0.2, function()
        pcall(function()
            SendMailNameEditBox:SetText(p.autor)
            SendMailSubjectEditBox:SetText(Limpo("Pedido: " .. (GetItemInfo(p.item) or "item"), 60))
        end)
        -- anexa pilha por pilha (com intervalo, o jogo precisa de um instante entre um e outro)
        local fila, falta = {}, mandar
        for b = 0, 4 do
            for s = 1, NumSlots(b) do
                local id, n = InfoSlot(b, s)
                if id == p.item and falta > 0 then
                    table.insert(fila, { b, s, math.min(n or 1, falta), n or 1 })
                    falta = falta - math.min(n or 1, falta)
                end
            end
        end
        local anexo = 0
        local function Proximo(i)
            local f = fila[i]
            if not f or anexo >= (ATTACHMENTS_MAX_SEND or 12) then
                -- cobrança na entrega, se o pedido tem preço
                if (p.preco or 0) > 0 then
                    pcall(function()
                        SendMailCODButton:SetChecked(true)
                        if SendMailCODButton:GetScript("OnClick") then SendMailCODButton:GetScript("OnClick")(SendMailCODButton) end
                        MoneyInputFrame_SetCopper(SendMailMoney, (p.preco or 0) * (mandar - falta))
                    end)
                end
                AvisarEnvio(p.autor, p.id, mandar - falta)
                GPS:Print(string.format("carta pronta para %s com %dx %s%s. Confira e clique em Enviar.",
                    p.autor, mandar - falta, GetItemInfo(p.item) or "item",
                    (p.preco or 0) > 0 and (" (cobrança na entrega: " .. GPS:Ouro(p.preco * (mandar - falta)) .. ")") or ""))
                return
            end
            ClearCursor()
            if f[3] < f[4] then Dividir(f[1], f[2], f[3]) else Pegar(f[1], f[2]) end
            anexo = anexo + 1
            ClickSendMailItemButton(anexo)
            C_Timer.After(0.35, function() Proximo(i + 1) end)
        end
        Proximo(1)
    end)
end

----------------------------------------------------------------------
-- Janela: Pedidos / Meus pedidos / Conversa
----------------------------------------------------------------------

local LARGURA_P, LINHAS_P, ALT = 836, 13, 40 -- largura do Guia; 13 linhas usam a altura toda
local GRADE_COLS, GRADE_LINHAS, GRADE_TAM = 18, 2, 38 -- itens para clicar no "Meus pedidos"
local Y_MEUS = 6 -- em "Meus pedidos", seus pedidos abertos começam na 6ª linha (form + grade em cima)
local function Cinza(t) return "|cff999999" .. t .. "|r" end
local function Tempo(seg)
    local m = math.floor(seg / 60)
    if m < 1 then return "agora" elseif m < 60 then return "há " .. m .. " min" end
    return "há " .. math.floor(m / 60) .. " h"
end

local function CriarJanela()
    local UI = GPS.UI
    local COR, M = UI.Cores(), 12
    local j = UI.CriarJanela("GPSProfissaoPedidos", LARGURA_P, "Pedidos da guilda")
    j:SetPoint("CENTER", UIParent, "CENTER", 260, 40)
    j.fechar:SetScript("OnClick", function() j:Hide() end)
    j.aba = "pedidos"

    -- Abas
    j.abas = {}
    for i, a in ipairs({ { "pedidos", "Pedidos" }, { "meus", "Meus pedidos" }, { "conversa", "Conversa" } }) do
        local b = UI.Botao(j, a[2], 120, 22)
        b:SetPoint("TOPLEFT", M + (i - 1) * 124, -40)
        b:SetScript("OnClick", function() j.aba = a[1]; GPS:AtualizarPedidos() end)
        b.chave = a[1]
        j.abas[i] = b
        -- a Conversa virou uma seção própria do Guia (aba "Conversa" embaixo): o botão daqui some
        if a[1] == "conversa" then b:Hide() end
    end

    -- Lista (pedidos dos outros e os meus)
    j.linhas = {}
    for i = 1, LINHAS_P do
        local l = UI.Caixa(j, COR.cartao, COR.bordaCartao)
        l:SetSize(LARGURA_P - 2 * M, ALT - 4)
        l:SetPoint("TOPLEFT", M, -70 - (i - 1) * ALT)
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(28, 28)
        l.icone:SetPoint("LEFT", 4, 0)
        l.nome = UI.Texto(l, "GameFontHighlight")
        l.nome:SetPoint("TOPLEFT", l.icone, "TOPRIGHT", 8, -1)
        l.nome:SetPoint("RIGHT", l, "RIGHT", -100, 0)
        l.info = UI.Texto(l, "GameFontHighlightSmall")
        l.info:SetPoint("BOTTOMLEFT", l.icone, "BOTTOMRIGHT", 8, 1)
        l.info:SetPoint("RIGHT", l, "RIGHT", -100, 0)
        for _, fs in ipairs({ l.nome, l.info }) do
            if fs.SetWordWrap then fs:SetWordWrap(false) end
        end
        l.botao = UI.Botao(l, "Enviar", 88, 22)
        l.botao:SetPoint("RIGHT", -6, 0)
        l:EnableMouse(true)
        l:SetScript("OnEnter", function(s)
            if not s.p then return end
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
            GameTooltip:SetItemByID(s.p.item)
            if s.p.nota and s.p.nota ~= "" then GameTooltip:AddLine(" "); GameTooltip:AddLine("\"" .. s.p.nota .. "\"", 1, 0.82, 0, true) end
            GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        j.linhas[i] = l
    end
    j.vazio = UI.Texto(j, "GameFontHighlight", LARGURA_P - 2 * M)
    j.vazio:SetPoint("TOPLEFT", M, -76)

    -- Formulário de novo pedido (aba "Meus pedidos")
    local f = CreateFrame("Frame", nil, j)
    f:SetPoint("TOPLEFT", M, -70)
    f:SetSize(LARGURA_P - 2 * M, 84)
    j.form = f
    local function Campo(rotulo, largura, x, y, numerico)
        local t = UI.Texto(f, "GameFontNormalSmall")
        t:SetPoint("TOPLEFT", x, y)
        t:SetText(rotulo)
        local e = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
        e:SetSize(largura, 20)
        e:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 6, -2)
        e:SetAutoFocus(false)
        if numerico then e:SetNumeric(true) end
        e:SetScript("OnEscapePressed", e.ClearFocus)
        return e
    end
    f.item = Campo("Item (digite e escolha na lista, ou Shift + clique)", 300, 0, 0)
    f.qtd = Campo("Quantidade", 70, 330, 0, true)
    f.preco = Campo("Pago (prata cada, 0 = a combinar)", 110, 430, 0, true)
    f.nota = Campo("Recado (opcional)", 400, 0, -42)
    f.lancar = UI.Botao(f, "Lançar pedido", 160, 26)
    f.lancar:SetPoint("TOPLEFT", 430, -52)
    f.lancar:SetScript("OnClick", function()
        local id = GPS.itemPedido
        if not id then
            -- não escolheu na lista: usa o resultado se for o nome exato ou se só houver um
            local res, total = GPS:BuscarNomes(f.item:GetText() or "", 2)
            if res[1] and (total == 1 or res[1].nome:lower() == (f.item:GetText() or ""):lower()) then id = res[1].id end
        end
        local qtd = tonumber(f.qtd:GetText() or "")
        if not id then return GPS:Print("não achei esse item. Use Shift + clique no item (bolsa, Guia, leilão ou chat).") end
        if not qtd or qtd <= 0 then return GPS:Print("diga a quantidade.") end
        GPS:LancarPedido(id, qtd, (tonumber(f.preco:GetText() or "") or 0) * 100, f.nota:GetText())
        -- lembra os itens que você pede (aparecem primeiro na grade)
        local rec = GPSProfissaoDB.pedidosRecentes or {}
        for k = #rec, 1, -1 do if rec[k] == id then table.remove(rec, k) end end
        table.insert(rec, 1, id)
        while #rec > 12 do table.remove(rec) end
        GPSProfissaoDB.pedidosRecentes = rec
        f.item:SetText(""); f.qtd:SetText(""); f.preco:SetText(""); f.nota:SetText("")
        GPS.itemPedido = nil
        GPS:AtualizarGradePedido()
    end)

    -- Escolher um item (da grade, da lista do autocompletar ou do Shift + clique)
    local function Escolher(id, falta)
        GPS.itemPedido = id
        local nome = GetItemInfo(id) or GPS:NomeDoItem(id)
        if nome and (f.item:GetText() or "") ~= nome then f.item:SetText(nome) end
        -- sugere o preço do leilão (em prata, arredondado para cima) se você ainda não pôs um
        if (f.preco:GetText() or "") == "" then
            local p = GPS:Preco(id)
            if p then f.preco:SetText(tostring(math.max(1, math.ceil(p / 100)))) end
        end
        if falta and falta > 0 then f.qtd:SetText(tostring(falta))
        elseif (f.qtd:GetText() or "") == "" then f.qtd:SetText("1") end
        f.qtd:SetFocus()
        f.qtd:HighlightText()
        GPS:AtualizarGradePedido()
    end
    GPS.EscolherItemPedido = function(_, id, falta) Escolher(id, falta) end

    local debounce
    f.item:SetScript("OnTextChanged", function(_, usuario)
        if not usuario then return end
        GPS.itemPedido = nil
        -- a grade acompanha o que você digita (com uma pausinha, para não refazer a cada letra)
        if debounce then debounce:Cancel() end
        debounce = C_Timer.NewTimer(0.2, function() GPS:AtualizarGradePedido() end)
    end)
    -- Autocompletar: digite "elix" e escolha na lista
    GPS:LigarAutocompletar(f.item, function(id) Escolher(id) end)

    -- Grade de itens para clicar: sugestões (o que falta nas suas rotas, o que você já pediu)
    -- ou, enquanto você digita, os itens encontrados
    f.gradeTitulo = UI.Texto(f, "GameFontNormalSmall", LARGURA_P - 2 * M)
    f.gradeTitulo:SetPoint("TOPLEFT", 0, -92)
    f.grade = {}
    for k = 1, GRADE_COLS * GRADE_LINHAS do
        local b = CreateFrame("Button", nil, f, "BackdropTemplate")
        b:SetSize(GRADE_TAM, GRADE_TAM)
        local col, lin = (k - 1) % GRADE_COLS, math.floor((k - 1) / GRADE_COLS)
        b:SetPoint("TOPLEFT", col * (GRADE_TAM + 6), -108 - lin * (GRADE_TAM + 6))
        b.icone = b:CreateTexture(nil, "ARTWORK")
        b.icone:SetPoint("TOPLEFT", 2, -2)
        b.icone:SetPoint("BOTTOMRIGHT", -2, 2)
        b.icone:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        b.borda = b:CreateTexture(nil, "BACKGROUND")
        b.borda:SetAllPoints()
        b.borda:SetColorTexture(0.25, 0.25, 0.25, 1)
        b.qtd = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        b.qtd:SetPoint("BOTTOMRIGHT", -2, 2)
        b.marca = b:CreateTexture(nil, "OVERLAY")
        b.marca:SetAllPoints()
        b.marca:SetColorTexture(1, 0.82, 0, 0.25)
        b.marca:Hide()
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        b:SetScript("OnClick", function(s)
            if not s.id then return end
            if IsModifiedClick and IsModifiedClick("CHATLINK") then
                local _, link = GetItemInfo(s.id)
                if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
                return
            end
            Escolher(s.id, s.falta)
        end)
        b:SetScript("OnEnter", function(s)
            if not s.id then return end
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
            GameTooltip:SetItemByID(s.id)
            if s.motivo then GameTooltip:AddLine(" "); GameTooltip:AddLine(s.motivo, 0.4, 0.73, 1, true) end
            GameTooltip:AddLine("Clique para pedir este item.", 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b:Hide()
        f.grade[k] = b
    end
    f:SetHeight(108 + GRADE_LINHAS * (GRADE_TAM + 6))

    -- Conversa
    local c = CreateFrame("ScrollingMessageFrame", nil, j)
    c:SetPoint("TOPLEFT", M, -70)
    c:SetSize(LARGURA_P - 2 * M, LINHAS_P * ALT - 30)
    c:SetFontObject(GameFontHighlightSmall)
    c:SetJustifyH("LEFT")
    c:SetMaxLines(MAX_CONVERSA)
    c:SetFading(false)
    -- as mensagens começam no topo (antes ficavam lá embaixo, com o espaço vazio em cima)
    if c.SetInsertMode then pcall(c.SetInsertMode, c, (SCROLLING_MESSAGE_FRAME_INSERT_MODE_TOP or "TOP")) end
    c:EnableMouseWheel(true)
    c:SetScript("OnMouseWheel", function(s, d) if d > 0 then s:ScrollUp() else s:ScrollDown() end end)
    j.conversa = c
    local e = CreateFrame("EditBox", nil, j, "InputBoxTemplate")
    e:SetSize(LARGURA_P - 2 * M - 90, 22)
    e:SetPoint("TOPLEFT", c, "BOTTOMLEFT", 6, -6)
    e:SetAutoFocus(false)
    e:SetMaxLetters(200)
    e:SetScript("OnEnterPressed", function(s) GPS:FalarNaConversa(s:GetText()); s:SetText(""); s:ClearFocus() end)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    j.falar = e
    j.bFalar = UI.Botao(j, "Enviar", 76, 22)
    j.bFalar:SetPoint("LEFT", e, "RIGHT", 6, 0)
    j.bFalar:SetScript("OnClick", function() GPS:FalarNaConversa(e:GetText()); e:SetText("") end)

    j.rodape = UI.Texto(j, "GameFontDisableSmall", LARGURA_P - 2 * M)
    j.rodape:SetPoint("TOPLEFT", M, -70 - LINHAS_P * ALT - 4)
    j:SetHeight(70 + LINHAS_P * ALT + 34)
    j:SetScript("OnShow", function() GPS.pedidoNovoQueTenho = nil; GPS:AtualizarSeloPedidos() end)
    j:Hide()
    return j
end

local function MostrarLinha(l, p, meu)
    local nome, _, q, _, _, _, _, _, _, icone = GetItemInfo(p.item)
    l.p = p
    l.icone:SetTexture(icone or GPS:IconeItem(p.item))
    local r, g, b = 1, 1, 1
    if GetItemQualityColor and q then r, g, b = GetItemQualityColor(q) end
    l.nome:SetText(string.format("%dx %s", p.qtd, nome or GPS:NomeDoItem(p.item)))
    l.nome:SetTextColor(r, g, b)
    local preco = (p.preco or 0) > 0 and (GPS:Ouro(p.preco) .. " cada") or "a combinar"
    if meu then
        local resp = {}
        for quem, n in pairs(p.respostas or {}) do table.insert(resp, quem .. " vai mandar " .. n) end
        l.info:SetText(preco .. "  •  " .. Tempo(GPS:Agora() - p.t) .. (#resp > 0 and ("  •  |cff4dff66" .. table.concat(resp, ", ") .. "|r") or Cinza("  •  ninguém respondeu ainda")))
        l.botao:SetText("Cancelar")
        l.botao:Enable()
        l.botao:SetScript("OnClick", function() GPS:CancelarPedido(p.id) end)
    else
        local tem = GPS:Quantidade(p.item)
        l.info:SetText(string.format("|cff66bbff%s|r  •  %s  •  %s%s", p.autor, preco, Tempo(GPS:Agora() - p.t),
            tem > 0 and ("  •  |cff4dff66você tem " .. tem .. "|r") or ""))
        l.botao:SetText("Enviar")
        if tem > 0 then l.botao:Enable() else l.botao:Disable() end
        l.botao:SetScript("OnClick", function() GPS:PrepararCarta(p) end)
    end
    l:Show()
end

-- Sugestões para pedir: o que falta nas etapas atuais das suas rotas, e o que você já pediu
function GPS:SugestoesDePedido()
    local lista, vistos = {}, {}
    local function Add(id, falta, motivo)
        if not id or vistos[id] then return end
        vistos[id] = true
        table.insert(lista, { id = id, falta = falta, motivo = motivo })
    end
    local ok, skills = pcall(self.LerSkills, self)
    if ok and skills then
        local chaves = {}
        for _, c in ipairs(self:Primarias() or {}) do chaves[#chaves + 1] = c end
        for _, c in ipairs(self:Secundarias() or {}) do chaves[#chaves + 1] = c end
        for _, chave in ipairs(chaves) do
            local def = self.profissoes[chave]
            local _, etapa, info = self:EtapaAtual(chave, skills)
            if def and etapa and etapa.reagentes then
                local crafts = (etapa.tipo == "craftar" and self.CraftsRestantes) and self:CraftsRestantes(etapa, info) or (etapa.qtd or 1)
                for _, r in ipairs(etapa.reagentes) do
                    local precisa = (r.qtd or 1) * crafts
                    local falta = precisa - self:Quantidade(r.id)
                    if falta > 0 then
                        Add(r.id, falta, string.format("Falta %d para a rota de %s (\"%s\").", falta, def.nome, etapa.titulo or ""))
                    end
                end
            end
        end
    end
    for _, id in ipairs(GPSProfissaoDB.pedidosRecentes or {}) do Add(id, nil, "Você já pediu este item.") end
    return lista
end

function GPS:AtualizarGradePedido()
    local j = self.janelaPedidos
    local f = j and j.form
    if not f or not f.grade or not f:IsVisible() then return end
    local texto = f.item:GetText() or ""
    local itens, titulo = {}, nil
    if not self.itemPedido and #texto >= 2 then
        local res, total = self:BuscarNomes(texto, #f.grade)
        for _, e in ipairs(res) do table.insert(itens, { id = e.id }) end
        titulo = #itens > 0 and string.format("Encontrados para \"%s\"%s: clique para escolher", texto,
            total > #itens and string.format(" (%d de %d)", #itens, total) or "")
            or ("Nada encontrado para \"" .. texto .. "\".")
    else
        itens = self:SugestoesDePedido()
        titulo = #itens > 0 and "Clique para pedir: o que falta nas suas rotas e o que você já pediu"
            or "Digite o nome do item acima (ou Shift + clique num item) para escolher."
    end
    f.gradeTitulo:SetText(titulo)
    for k, b in ipairs(f.grade) do
        local it = itens[k]
        if it then
            b.id, b.falta, b.motivo = it.id, it.falta, it.motivo
            local _, _, q, _, _, _, _, _, _, icone = GetItemInfo(it.id)
            b.icone:SetTexture(icone or self:IconeItem(it.id))
            local r, g, bl = 0.25, 0.25, 0.25
            if q and q >= 1 and GetItemQualityColor then r, g, bl = GetItemQualityColor(q) end
            b.borda:SetColorTexture(r, g, bl, 1)
            b.qtd:SetText(it.falta and it.falta > 1 and tostring(it.falta) or "")
            b.marca:SetShown(self.itemPedido == it.id)
            b:Show()
        else
            b.id = nil
            b:Hide()
        end
    end
end

function GPS:AtualizarPedidos()
    local j = self.janelaPedidos
    if not j or not j:IsVisible() then return end -- só com o Guia aberto (senão marcaria como lido)
    Limpar()
    local pedidos, meus, conversa = DB()
    for _, b in ipairs(j.abas) do b:SetAlpha(b.chave == j.aba and 1 or 0.6) end
    for _, l in ipairs(j.linhas) do l:Hide() end
    j.form:Hide(); j.conversa:Hide(); j.falar:Hide(); j.bFalar:Hide(); j.vazio:Hide()
    -- na seção Conversa, os botões Pedidos / Meus pedidos somem
    for _, b in ipairs(j.abas) do b:SetShown(b.chave ~= "conversa" and j.aba ~= "conversa") end

    -- a conversa ocupa também o espaço dos botões de cima (que somem nela)
    j.conversa:ClearAllPoints()
    j.conversa:SetPoint("TOPLEFT", 12, j.aba == "conversa" and -40 or -70)
    j.conversa:SetHeight(LINHAS_P * ALT - (j.aba == "conversa" and 0 or 30))
    if j.aba == "conversa" then
        j.conversa:Show(); j.falar:Show(); j.bFalar:Show()
        j.conversa:Clear()
        for _, m in ipairs(conversa) do
            local hora = date("%H:%M", m.t)
            j.conversa:AddMessage(string.format("|cff999999%s|r |cff66bbff%s:|r %s", hora, m.quem, m.texto))
        end
        self.conversaNova = nil
        self.conversaNaoLidas = 0
        j.rodape:SetText(Cinza("Só quem usa o addon na guilda e nos amigos vê esta conversa. Nada vai para o chat do jogo."))
    elseif j.aba == "meus" then
        j.form:Show()
        local lista = {}
        for _, p in pairs(meus) do table.insert(lista, p) end
        table.sort(lista, function(a, b) return a.t > b.t end)
        self:AtualizarGradePedido()
        for i = 1, math.min(#lista, LINHAS_P - Y_MEUS + 1) do
            local l = j.linhas[i + Y_MEUS - 1]
            MostrarLinha(l, lista[i], true)
        end
        j.rodape:SetText(Cinza("Os pedidos valem 24 h e são reanunciados a cada 10 min. Quem mandar aparece aqui."))
    else
        self.pedidosNovos = 0 -- viu a lista de pedidos
        local lista = {}
        for _, p in pairs(pedidos) do table.insert(lista, p) end
        -- primeiro os que você pode atender
        table.sort(lista, function(a, b)
            local ta, tb = self:Quantidade(a.item) > 0, self:Quantidade(b.item) > 0
            if ta ~= tb then return ta end
            return a.t > b.t
        end)
        for i = 1, math.min(#lista, LINHAS_P) do MostrarLinha(j.linhas[i], lista[i], false) end
        if #lista == 0 then
            j.vazio:SetText("Nenhum pedido aberto. Na aba \"Meus pedidos\" você pede um material para a guilda.")
            j.vazio:Show()
        end
        j.rodape:SetText(Cinza("Abra uma caixa de correio e clique em \"Enviar\": o addon prepara a carta (com cobrança na entrega se tiver preço)."))
    end
end

function GPS:AlternarPedidos(aba)
    if not self.UI then return end
    self.janelaPedidos = self.janelaPedidos or CriarJanela()
    local j = self.janelaPedidos
    if aba then j.aba = aba end
    if j:IsShown() and not aba then j:Hide() return end
    j:Show()
    self:AtualizarPedidos()
end

-- Shift + clique num item (bolsa, banco, chat, leilão, profissão) com a janela de Pedidos aberta:
-- vai para a aba "Meus pedidos", preenche o item, sugere o preço e põe o cursor na quantidade.
-- (Chamado pelo Guia.lua, que carrega depois e cuida de todos os Shift + cliques.)
function GPS:LinkNosPedidos(link)
    local j = self.janelaPedidos
    if not (j and j:IsVisible() and link) then return false end
    local id = tonumber(link:match("item:(%d+)"))
    if not id then return false end
    if j.aba ~= "meus" then j.aba = "meus"; self:AtualizarPedidos() end
    local f = j.form
    self.itemPedido = id
    f.item:SetText(GetItemInfo(id) or link:match("%[(.-)%]") or "")
    f.item:ClearFocus()
    if f.item.esconderLista then f.item.esconderLista() end
    local p = self:Preco(id)
    if p then f.preco:SetText(tostring(math.max(1, math.ceil(p / 100)))) end
    if (f.qtd:GetText() or "") == "" then f.qtd:SetText("1") end
    f.qtd:SetFocus()
    f.qtd:HighlightText()
    self:AtualizarGradePedido()
    return true
end

-- Bolinha verde discreta no botão: tem pedido novo que você pode atender
function GPS:AtualizarSeloPedidos()
    local mostrar = self.pedidoNovoQueTenho and not (self.janelaPedidos and self.janelaPedidos:IsShown())
    for _, b in ipairs({ self.iconeFlutuante, self.BotaoEncaixado and self:BotaoEncaixado() or false }) do
        if b then
            if not b.seloPedido then
                b.seloPedido = b:CreateTexture(nil, "OVERLAY", nil, 7)
                b.seloPedido:SetSize(10, 10)
                b.seloPedido:SetPoint("TOPLEFT", -2, 2)
                b.seloPedido:SetTexture("Interface\\COMMON\\Indicator-Green")
            end
            b.seloPedido:SetShown(mostrar and true or false)
        end
    end
end

-- Linha no tooltip do botão
local antigoTT = GPS.TooltipAlertas
function GPS:TooltipAlertas(tt)
    if antigoTT then antigoTT(self, tt) end
    local pedidos = DB()
    local n, podem = 0, 0
    for _, p in pairs(pedidos) do
        n = n + 1
        if self:Quantidade(p.item) > 0 then podem = podem + 1 end
    end
    if n > 0 then
        tt:AddLine(" ")
        tt:AddLine(string.format("Pedidos da guilda: %d%s  (/gps pedidos)", n,
            podem > 0 and (" |cff4dff66(" .. podem .. " você pode atender)|r") or ""), 0.4, 0.73, 1)
    end
end
