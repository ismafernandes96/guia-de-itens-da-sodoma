-- Guia de Itens da Sodoma: "Em alta no leilão"
-- Compara o preço do scan de agora com o preço normal dos dias anteriores (mediana).
-- Se um item que você tem está bem acima do normal, avisa: janela depois do scan,
-- marca no "Vender hoje" e linha no tooltip.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local ALTA_MIN = 0.30     -- 30% acima do normal
local DIAS_MIN = 3        -- precisa de pelo menos 3 dias anteriores com preço
local FRESCO = 8 * 3600   -- o preço de agora tem que ser de um scan recente
local CORTE_LEILAO = 0.95
local SETA = "|TInterface\\Buttons\\Arrow-Up-Up:12:12:0:2|t"

-- Preço normal: mediana das médias diárias dos últimos 14 dias com preço, sem contar hoje
-- (o mês inteiro deixava o "normal" preso no preço de antes de um patch)
local DIAS_NORMAL = 14
local function PrecoNormal(id)
    local h = GPSProfissaoDB.historico and GPSProfissaoDB.historico[id]
    if not h then return end
    local hoje = math.floor(GPS:Agora() / 86400)
    local dias = {}
    for dia, d in pairs(h) do
        if type(dia) == "number" and dia < hoje and d.n > 0 then table.insert(dias, dia) end
    end
    table.sort(dias)
    while #dias > DIAS_NORMAL do table.remove(dias, 1) end
    local valores = {}
    for _, dia in ipairs(dias) do table.insert(valores, h[dia].s / h[dia].n) end
    local n = #valores
    if n < DIAS_MIN then return nil, n end
    table.sort(valores)
    local mediana = n % 2 == 1 and valores[(n + 1) / 2] or (valores[n / 2] + valores[n / 2 + 1]) / 2
    return math.floor(mediana), n
end

function GPS:PrecoNormal(id) return (PrecoNormal(id)) end

-- Preço "fora da realidade": o anúncio mais barato está muito acima do normal (ex.: espada de
-- 16s anunciada a 333g). O addon MOSTRA e USA o preço real do leilão, mas avisa que
-- normalmente não vende por esse valor.
local LIMITE_REAL = 3
-- O preço alto já se confirmou em vários scans (o mercado mudou): não é anúncio fora da realidade
local function AltaConfirmada(id)
    local h = GPSProfissaoDB.historico and GPSProfissaoDB.historico[id]
    return h and h.alto and h.alto.ok
end

function GPS:ForaDoNormal(id, preco)
    if not preco or AltaConfirmada(id) then return nil end
    local normal = PrecoNormal(id)
    if normal and normal > 0 and preco > normal * LIMITE_REAL then return normal end
end
function GPS:TextoForaDoNormal(id, preco, curto)
    local normal = self:ForaDoNormal(id, preco)
    if not normal then return nil end
    if curto then return "|cffff6060normalmente não vende|r" end
    return string.format("|cffff6060Normalmente não vende por esse preço|r |cff999999(o normal é %s)|r", self:Ouro(normal))
end

function GPS:EmAlta(id)
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    if not p or not p.min or not p.t or self:Agora() - p.t > FRESCO then return nil end
    local normal, dias = PrecoNormal(id)
    if not normal or normal <= 0 then return nil end
    local pct = p.min / normal - 1
    -- muito acima do normal: não é "alta", é anúncio que ninguém compra (aviso no lugar do %)
    if p.min > normal * LIMITE_REAL and not AltaConfirmada(id) then
        return { atual = p.min, normal = normal, pct = pct, dias = dias, fora = true }
    end
    -- precisa subir 30% e pelo menos 20 cobre por unidade (evita alarme em item de 1 cobre)
    if pct >= ALTA_MIN and p.min - normal >= 20 then
        return { atual = p.min, normal = normal, pct = pct, dias = dias }
    end
end

function GPS:TextoAlta(alta, curto)
    if alta.fora then
        if curto then return "|cffff6060normalmente não vende|r" end
        return string.format("|cffff6060Normalmente não vende por esse preço|r |cff999999(normal %s, %d dias)|r", self:Ouro(alta.normal), alta.dias)
    end
    local pct = math.floor(alta.pct * 100 + 0.5)
    if curto then return SETA .. "|cffffd100+" .. pct .. "%|r" end
    return string.format("%s |cffffd100Em alta: +%d%% acima do normal|r |cff999999(normal %s, %d dias)|r",
        SETA, pct, self:Ouro(alta.normal), alta.dias)
end

-- Itens que você tem (bolsa + banco) e que estão em alta, já descontando o que as rotas usam
function GPS:ItensEmAlta()
    local lista = {}
    local itens = self.ItensDoPersonagem and self:ItensDoPersonagem() or {}
    for id, q in pairs(itens) do
        local alta = self:EmAlta(id)
        if alta and not alta.fora then -- a janela "Em alta" não mostra anúncios fora da realidade
            local qtd = q.bolsa + q.banco
            local precisa = 0
            for _, u in ipairs(self.UsoNasRotas and self:UsoNasRotas(id) or {}) do precisa = precisa + (u.precisa or 0) end
            local vender = qtd - precisa
            if vender > 0 then
                table.insert(lista, {
                    id = id, alta = alta, qtd = vender, banco = math.min(q.banco, vender),
                    valor = math.floor(alta.atual * vender * CORTE_LEILAO),
                    extra = math.floor((alta.atual - alta.normal) * vender * CORTE_LEILAO),
                })
            end
        end
    end
    table.sort(lista, function(a, b) return a.extra > b.extra end)
    return lista
end

----------------------------------------------------------------------
-- Janela "Em alta no leilão"
----------------------------------------------------------------------

local LARGURA_J, LINHAS_J = 340, 5

local function CriarJanela()
    local UI = GPS.UI
    local COR, M = UI.Cores(), 12
    local j = UI.CriarJanela("GPSProfissaoAlta", LARGURA_J, "Em alta no leilão")
    j:SetFrameStrata("DIALOG")
    j:SetPoint("TOP", UIParent, "TOP", 0, -140)

    j.sub = UI.Texto(j, "GameFontHighlightSmall", LARGURA_J - 2 * M)
    j.sub:SetPoint("TOPLEFT", M, -40)
    j.sub:SetTextColor(0.85, 0.85, 0.85)

    j.linhas = {}
    for i = 1, LINHAS_J do
        local l = UI.Caixa(j, COR.cartao, COR.bordaCartao)
        l:SetSize(LARGURA_J - 2 * M, 40)
        l:SetPoint("TOPLEFT", M, -72 - (i - 1) * 44)
        l.icone = l:CreateTexture(nil, "ARTWORK")
        l.icone:SetSize(30, 30)
        l.icone:SetPoint("LEFT", 5, 0)
        l.nome = UI.Texto(l, "GameFontHighlight")
        l.nome:SetPoint("TOPLEFT", l.icone, "TOPRIGHT", 8, -1)
        l.nome:SetPoint("RIGHT", l, "RIGHT", -6, 0)
        l.valor = UI.Texto(l, "GameFontHighlightSmall")
        l.valor:SetPoint("BOTTOMLEFT", l.icone, "BOTTOMRIGHT", 8, 1)
        l.valor:SetPoint("RIGHT", l, "RIGHT", -6, 0)
        -- uma linha só: o que não cabe vira "..." em vez de sair da caixa
        for _, fs in ipairs({ l.nome, l.valor }) do
            if fs.SetWordWrap then fs:SetWordWrap(false) end
            if fs.SetMaxLines then fs:SetMaxLines(1) end
        end
        l:EnableMouse(true)
        l:SetScript("OnEnter", function(s)
            if not s.id then return end
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
            GameTooltip:SetItemByID(s.id)
            GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        j.linhas[i] = l
    end

    j.total = UI.Texto(j, "GameFontNormal", LARGURA_J - 2 * M)
    j.bVender = UI.Botao(j, "Ver no Vender hoje", 150, 24)
    j.bVender:SetScript("OnClick", function()
        if not GPS.vendas:IsShown() then GPS:AlternarVendas() end
        j:Hide()
    end)
    j.bOk = UI.Botao(j, "Entendi", 100, 24)
    j.bOk:SetScript("OnClick", function() j:Hide() end)
    j:Hide()
    return j
end

function GPS:MostrarAltas(lista)
    if not self.UI then return end
    self.janelaAlta = self.janelaAlta or CriarJanela()
    local j, M = self.janelaAlta, 12
    j.sub:SetText("Estes itens que você tem estão vendendo bem acima do normal.\nBoa hora para vender no leilão.")
    local n, totalExtra, total = 0, 0, 0
    for i, l in ipairs(j.linhas) do
        local it = lista[i]
        if it then
            n = i
            local nome, _, _, _, _, _, _, _, _, icone = GetItemInfo(it.id)
            l.id = it.id
            l.icone:SetTexture(icone or GPS:IconeItem(l.id))
            local onde = it.banco > 0 and (" |cff66bbff(" .. it.banco .. " no banco)|r") or ""
            l.nome:SetText(string.format("%s x%d%s  %s", nome or GPS:NomeDoItem(it.id), it.qtd, onde, self:TextoAlta(it.alta, true)))
            l.valor:SetText(string.format("Agora %s  |cff999999normal %s|r  |cff4dff66+%s a mais|r",
                self:Ouro(it.alta.atual), self:Ouro(it.alta.normal), self:Ouro(it.extra)))
            l:Show()
        else
            l.id = nil
            l:Hide()
        end
    end
    for _, it in ipairs(lista) do
        totalExtra = totalExtra + it.extra
        total = total + it.valor
    end
    local y = 72 + n * 44 + 4
    j.total:ClearAllPoints()
    j.total:SetPoint("TOPLEFT", M, -y)
    j.total:SetText(string.format("Vendendo tudo: ~%s  |cff4dff66(~%s a mais que o normal)|r", self:Ouro(total), self:Ouro(totalExtra)))
    y = y + math.ceil(j.total:GetStringHeight()) + 8
    j.bVender:ClearAllPoints()
    j.bVender:SetPoint("TOPLEFT", M, -y)
    j.bOk:ClearAllPoints()
    j.bOk:SetPoint("LEFT", j.bVender, "RIGHT", 6, 0)
    j:SetHeight(y + 24 + M)
    j:Show()
    if PlaySound and SOUNDKIT and SOUNDKIT.AUCTION_WINDOW_OPEN then pcall(PlaySound, SOUNDKIT.AUCTION_WINDOW_OPEN) end
end

-- Chamado depois do scan (e quando chegam preços da rede).
-- Só avisa uma vez por item por dia, para não incomodar.
function GPS:VerificarAltas(mostrar)
    if GPSProfissaoDB.semAvisoAlta then return end
    local lista = self:ItensEmAlta()
    if #lista == 0 then return end
    GPSProfissaoDB.avisoAlta = GPSProfissaoDB.avisoAlta or {}
    local hoje = math.floor(self:Agora() / 86400)
    for id, dia in pairs(GPSProfissaoDB.avisoAlta) do
        if dia < hoje - 1 then GPSProfissaoDB.avisoAlta[id] = nil end
    end
    local novos = {}
    for _, it in ipairs(lista) do
        if GPSProfissaoDB.avisoAlta[it.id] ~= hoje then table.insert(novos, it) end
    end
    if #novos == 0 then return end
    for _, it in ipairs(novos) do GPSProfissaoDB.avisoAlta[it.id] = hoje end
    local primeiro = GetItemInfo(novos[1].id) or "um item"
    self:Print(string.format("|cffffd100Em alta no leilão:|r %s%s. Veja em /gps vender.",
        primeiro, #novos > 1 and (" e mais " .. (#novos - 1)) or ""))
    if mostrar then self:MostrarAltas(lista) end
end

-- Depois do meu scan: confere os meus itens e avisa a rede (o aviso da rede sai mesmo sem itens meus)
function GPS:DepoisDoScanAltas()
    self:VerificarAltas(true)
    self:AvisarRedeDeAltas()
    self:AtualizarSeloAlerta()
end

-- Preços recebidos da rede: confere com calma (vários pacotes chegam juntos)
local antigoReceber = GPS.ReceberPrecos
if antigoReceber then
    function GPS:ReceberPrecos(...)
        local r = { antigoReceber(self, ...) }
        if not self.altaAgendada then
            self.altaAgendada = true
            C_Timer.After(15, function()
                GPS.altaAgendada = nil
                GPS:VerificarAltas(false) -- preços de outros: só a linha no chat, sem janela
                GPS:AtualizarSeloAlerta()
            end)
        end
        return unpack(r)
    end
end

----------------------------------------------------------------------
-- Alertas da rede: quem escaneia avisa os outros quando acha algo muito acima do normal.
-- Discreto: uma linha no chat, uma bolinha no botão do addon e a lista no tooltip do botão.
-- Nada de janela no meio da tela.
----------------------------------------------------------------------

local ALTA_REDE = 0.50        -- para avisar a rede: 50% acima do normal
local GANHO_MIN_REDE = 100    -- e pelo menos 1 prata a mais por unidade
local VALIDADE_ALERTA = 8 * 3600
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

local function Faccao() return UnitFactionGroup("player") == "Horde" and "H" or "A" end

local function Alertas()
    GPSProfissaoDB.alertasRede = GPSProfissaoDB.alertasRede or {}
    local agora = GPS:Agora()
    for id, a in pairs(GPSProfissaoDB.alertasRede) do
        if not a.t or agora - a.t > VALIDADE_ALERTA then GPSProfissaoDB.alertasRede[id] = nil end
    end
    return GPSProfissaoDB.alertasRede
end

-- Depois do MEU scan: os itens do mercado todo muito acima do normal (até 5)
function GPS:AltasDoMercado()
    local lista, ultimo = {}, GPSProfissaoDB.ultimoScan
    for id, p in pairs(GPSProfissaoDB.precos or {}) do
        if p.t == ultimo then
            local alta = self:EmAlta(id)
            if alta and alta.pct >= ALTA_REDE and alta.atual - alta.normal >= GANHO_MIN_REDE then
                table.insert(lista, { id = id, alta = alta })
            end
        end
    end
    table.sort(lista, function(a, b) return (a.alta.atual - a.alta.normal) > (b.alta.atual - b.alta.normal) end)
    local res = {}
    for i = 1, math.min(5, #lista) do res[i] = lista[i] end
    return res
end

function GPS:AvisarRedeDeAltas()
    if GPSProfissaoDB.semPrecosRede or not self.EnviarParaRede then return end
    local lista = self:AltasDoMercado()
    if #lista == 0 then return end
    local partes = {}
    for _, it in ipairs(lista) do
        table.insert(partes, B36(it.id) .. "." .. B36(it.alta.atual) .. "." .. B36(it.alta.normal))
    end
    self:EnviarParaRede("A:" .. Faccao() .. ":" .. table.concat(partes, ","))
end

local function LinkDoItem(id)
    local _, link = GetItemInfo(id)
    return link or ("item " .. id)
end

-- Chegou um alerta de outro jogador
function GPS:ReceberAlerta(msg, remetente, confiavel)
    local faccao, corpo = msg:match("^A:(%a):(.+)$")
    if not corpo or faccao ~= Faccao() then return end -- cada facção tem o seu leilão
    local quem = Ambiguate(remetente, "short")
    local hoje = math.floor(self:Agora() / 86400)
    GPSProfissaoDB.avisoAlta = GPSProfissaoDB.avisoAlta or {}
    local novos = {}
    for id36, a36, n36 in corpo:gmatch("([%w]+)%.([%w]+)%.([%w]+)") do
        local id, atual, normal = tonumber(id36, 36), tonumber(a36, 36), tonumber(n36, 36)
        if id and atual and normal and normal > 0 and atual > normal and atual < 1000000000 then
            -- Confere com o MEU histórico quando eu tenho; sem histórico, só aceito de guilda/amigos
            local meu = self:PrecoNormal(id)
            local base = meu or (confiavel and normal)
            if base and atual >= base * (1 + ALTA_MIN) and atual - base >= 20 then
                Alertas()[id] = { atual = atual, normal = base, quem = quem, t = self:Agora() }
                if GPSProfissaoDB.avisoAlta[id] ~= hoje then
                    GPSProfissaoDB.avisoAlta[id] = hoje
                    table.insert(novos, id)
                end
            end
        end
    end
    if #novos == 0 then return end
    -- Uma linha só no chat, com os itens clicáveis
    local itens = {}
    for i = 1, math.min(3, #novos) do
        local id = novos[i]
        local a = Alertas()[id]
        local tem = self:Quantidade(id)
        table.insert(itens, string.format("%s |cffffd100+%d%%|r%s", LinkDoItem(id),
            math.floor((a.atual / a.normal - 1) * 100 + 0.5), tem > 0 and (" |cff4dff66(você tem " .. tem .. ")|r") or ""))
    end
    self:Print(string.format("|cff999999%s achou em alta:|r %s%s", quem, table.concat(itens, ", "),
        #novos > 3 and (" e mais " .. (#novos - 3)) or ""))
    self:AtualizarSeloAlerta()
end

-- Lista para o tooltip do botão
function GPS:TooltipAlertas(tt)
    local lista = {}
    for id, a in pairs(Alertas()) do table.insert(lista, { id = id, a = a }) end
    if #lista == 0 then return end
    table.sort(lista, function(x, y) return x.a.atual / x.a.normal > y.a.atual / y.a.normal end)
    tt:AddLine(" ")
    tt:AddLine("Em alta no leilão (rede):", 1, 0.82, 0)
    for i = 1, math.min(5, #lista) do
        local it = lista[i]
        local nome = GetItemInfo(it.id) or ("Item " .. it.id)
        local tem = self:Quantidade(it.id)
        tt:AddDoubleLine(string.format("%s  |cffffd100+%d%%|r%s", nome, math.floor((it.a.atual / it.a.normal - 1) * 100 + 0.5),
            tem > 0 and " |cff4dff66(tem " .. tem .. ")|r" or ""), self:Ouro(it.a.atual), 1, 1, 1, 1, 1, 1)
    end
end

-- Bolinha dourada discreta no botão quando há alerta de item que você tem
function GPS:AtualizarSeloAlerta()
    local tem = false
    for id in pairs(Alertas()) do
        if self:Quantidade(id) > 0 then tem = true break end
    end
    for _, b in ipairs({ self.iconeFlutuante, self.BotaoEncaixado and self:BotaoEncaixado() or false }) do
        if b then
            if not b.seloAlerta then
                b.seloAlerta = b:CreateTexture(nil, "OVERLAY", nil, 7)
                b.seloAlerta:SetSize(10, 10)
                b.seloAlerta:SetPoint("TOPRIGHT", 2, 2)
                b.seloAlerta:SetTexture("Interface\\COMMON\\Indicator-Yellow")
            end
            b.seloAlerta:SetShown(tem)
        end
    end
end

-- Liga o tipo "A" no receptor de mensagens da rede
local antigoMensagem = GPS.MensagemPrecos
function GPS:MensagemPrecos(msg, canal, remetente)
    if msg and msg:sub(1, 2) == "A:" then
        if not remetente or GPS:SouEu(remetente) then return end
        if GPSProfissaoDB.semPrecosRede or GPSProfissaoDB.semAvisoAlta then return end
        if not self:PodeOuvir(remetente, canal) then return end
        -- alerta escreve no seu chat: só de guilda e amigos
        if not self:Confiavel(remetente, canal) then return end
        return self:ReceberAlerta(msg, remetente, true)
    end
    return antigoMensagem(self, msg, canal, remetente)
end

-- Tooltip dos botões do addon: acrescenta os alertas
local function LigarTooltips()
    for _, b in ipairs({ GPS.iconeFlutuante }) do
        if b and not b.gpsAlertaTT then
            b.gpsAlertaTT = true
            b:HookScript("OnEnter", function()
                if GameTooltip:IsOwned(b) then GPS:TooltipAlertas(GameTooltip); GameTooltip:Show() end
            end)
        end
    end
end

local antigoLogin = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLogin then antigoLogin(self, ...) end
    C_Timer.After(2, function() LigarTooltips(); GPS:AtualizarSeloAlerta() end)
end

local antigoEncaixar = GPS.Encaixar
if antigoEncaixar then
    function GPS:Encaixar(...)
        antigoEncaixar(self, ...)
        LigarTooltips()
        self:AtualizarSeloAlerta()
    end
end
