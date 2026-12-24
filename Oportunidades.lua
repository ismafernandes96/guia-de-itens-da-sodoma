-- Guia de Itens da Sodoma: aba "Mercado" (oportunidades)
--
-- 1) Materiais em baixa: o que você usa (receitas que sabe e rotas das suas profissões) e está
--    bem abaixo do preço normal agora. Bom momento para comprar e guardar.
-- 2) Suas vendas: o que o leilão pagou (lido das cartas "Auction successful" ao pegar o dinheiro).
-- 3) Scans da guilda e amigos: quem escaneou e quando. Ninguém precisa escanear; é só para
--    saber se os preços já estão em dia.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local QUEDA = 0.75          -- 25% ou mais abaixo do normal = "em baixa"
local FRESCO = 8 * 3600
local DIAS_VENDAS = 30

----------------------------------------------------------------------
-- Materiais que você usa
----------------------------------------------------------------------
local cacheUso, cacheEm = nil, 0
function GPS:MateriaisQueUso()
    if cacheUso and GetTime() - cacheEm < 60 then return cacheUso end
    local uso = {}
    for produto, rec in pairs(GPSProfissaoDB.receitas or {}) do
        if self.SeiFazer and self:SeiFazer(produto) then
            for _, g in ipairs(rec.r or {}) do
                uso[g[1]] = uso[g[1]] or produto -- número = item que você cria (o nome é lido na hora de mostrar)
            end
        end
    end
    for _, chave in ipairs(self.Escolhidas and self:Escolhidas() or {}) do
        local def = self.profissoes and self.profissoes[chave]
        for _, e in ipairs(def and def.etapas or {}) do
            for _, r in ipairs(e.reagentes or {}) do
                uso[r.id] = uso[r.id] or ("rota de " .. def.nome)
            end
        end
    end
    cacheUso, cacheEm = uso, GetTime()
    return uso
end

function GPS:MateriaisEmBaixa()
    local lista = {}
    local agora = self:Agora()
    for id, onde in pairs(self:MateriaisQueUso()) do
        local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
        -- só preço de scan recente, de outras pessoas, e com pelo menos 3 unidades à venda
        if p and p.min and p.t and agora - p.t < FRESCO and not p.meu and (p.q or 0) >= 3 then
            local normal = self.PrecoNormal and self:PrecoNormal(id)
            if normal and normal > 0 and p.min <= normal * QUEDA then
                lista[#lista + 1] = { id = id, preco = p.min, normal = normal, queda = 1 - p.min / normal,
                    uso = onde, q = p.q, de = p.de, t = p.t }
            end
        end
    end
    table.sort(lista, function(a, b) return a.queda > b.queda end)
    return lista
end

-- Depois de cada scan: um aviso curto no chat, se algum material seu caiu
local avisoAntigo = GPS.DepoisDoScanAltas
function GPS:DepoisDoScanAltas(...)
    if avisoAntigo then pcall(avisoAntigo, self, ...) end
    local ok, lista = pcall(self.MateriaisEmBaixa, self)
    -- avisa no máximo a cada 30 min, e só se a lista mudou (scans da guilda também chegam aqui)
    local assinatura = ""
    if ok then for k = 1, math.min(3, #lista) do assinatura = assinatura .. lista[k].id .. "," end end
    local agoraT = GetTime()
    if ok and #lista > 0 and (assinatura ~= self.ultimoAvisoBaixa or agoraT - (self.ultimoAvisoBaixaEm or -9999) > 1800) then
        self.ultimoAvisoBaixa, self.ultimoAvisoBaixaEm = assinatura, agoraT
        local nomes = {}
        for k = 1, math.min(3, #lista) do
            local m = lista[k]
            nomes[#nomes + 1] = string.format("%s (-%d%%)", select(2, GetItemInfo(m.id)) or GetItemInfo(m.id) or ("item " .. m.id),
                math.floor(m.queda * 100 + 0.5))
        end
        self:Print(string.format("materiais que você usa em baixa: %s%s. Veja a aba Mercado.",
            table.concat(nomes, ", "), #lista > 3 and string.format(" e mais %d", #lista - 3) or ""))
    end
    if self.AtualizarOportunidades then self:AtualizarOportunidades() end
end

----------------------------------------------------------------------
-- Scans da rede
----------------------------------------------------------------------
-- O scan mais recente de outra pessoa: nome, hora (do servidor)
function GPS:UltimoScanDaRede()
    local quem, t
    for nome, s in pairs(GPSProfissaoDB.scansRede or {}) do
        if s.t and (not t or s.t > t) then quem, t = nome, s.t end
    end
    return quem, t
end

----------------------------------------------------------------------
-- Suas vendas no leilão (cartas "Auction successful")
----------------------------------------------------------------------
local function Padrao(modelo)
    if GPS.PadraoDoJogo then return GPS.PadraoDoJogo(modelo) end
end
local ASSUNTO_VENDEU = AUCTION_SOLD_MAIL_SUBJECT and Padrao(AUCTION_SOLD_MAIL_SUBJECT)
local registradas = {} -- evita contar a mesma carta duas vezes (TakeInboxMoney + AutoLoot)

local function VendaDoCorreio(indice)
    if not (GetInboxHeaderInfo and GetInboxInvoiceInfo) then return end
    local _, _, _, assunto, dinheiro, _, dias = GetInboxHeaderInfo(indice)
    if not assunto or (ASSUNTO_VENDEU and not assunto:match(ASSUNTO_VENDEU)) then return end
    local inv = { GetInboxInvoiceInfo(indice) }
    if inv[1] ~= "seller" then return end
    local nome, comprador, lance, deposito, comissao, qtd = inv[2], inv[3], inv[4] or 0, inv[6] or 0, inv[7] or 0, inv[11]
    -- o que chega na carta: venda + depósito de volta - comissão do leilão
    local valor = (dinheiro and dinheiro > 0) and dinheiro or (lance + deposito - comissao)
    if valor <= 0 then return end
    local chave = table.concat({ assunto, tostring(lance), tostring(comprador), string.format("%.3f", dias or 0) }, "|")
    if registradas[chave] and GetTime() - registradas[chave] < 120 then return end
    registradas[chave] = GetTime()
    local v = GPSProfissaoDB.vendas or {}
    GPSProfissaoDB.vendas = v
    table.insert(v, { t = GPS:Agora(), nome = nome, valor = valor, lance = lance, qtd = tonumber(qtd) or 1 })
    -- guarda 30 dias
    local limite = GPS:Agora() - DIAS_VENDAS * 86400
    while v[1] and v[1].t < limite do table.remove(v, 1) end
    if GPS.AtualizarOportunidades then GPS:AtualizarOportunidades() end
end

if hooksecurefunc then
    if TakeInboxMoney then hooksecurefunc("TakeInboxMoney", function(i) pcall(VendaDoCorreio, i) end) end
    if AutoLootMailItem then hooksecurefunc("AutoLootMailItem", function(i) pcall(VendaDoCorreio, i) end) end
end

function GPS:ResumoVendas()
    local agora = self:Agora()
    local hoje = agora - (agora % 86400) -- começo do dia (do servidor)
    local r = { hoje = 0, semana = 0, mes = 0, n = 0, recentes = {}, porItem = {} }
    local v = GPSProfissaoDB.vendas or {}
    for k = #v, 1, -1 do
        local s = v[k]
        if s.t >= hoje then r.hoje = r.hoje + s.valor end
        if s.t >= agora - 7 * 86400 then
            r.semana = r.semana + s.valor
            r.porItem[s.nome or "?"] = (r.porItem[s.nome or "?"] or 0) + s.valor
        end
        r.mes = r.mes + s.valor
        r.n = r.n + 1
        if #r.recentes < 6 then r.recentes[#r.recentes + 1] = s end
    end
    -- o que mais rendeu na semana
    local top = {}
    for nome, valor in pairs(r.porItem) do top[#top + 1] = { nome = nome, valor = valor } end
    table.sort(top, function(a, b) return a.valor > b.valor end)
    r.top = top
    return r
end

----------------------------------------------------------------------
-- Ouro do vendedor: com a janela do vendedor aberta, todo ouro que ENTRA é venda para ele
-- (consertar e comprar só tiram ouro; recomprar desconta da última venda).
----------------------------------------------------------------------
local noVendedor, ouroAntes = false, nil
local antigoMS = GPS.MERCHANT_SHOW
function GPS:MERCHANT_SHOW(...)
    if antigoMS then antigoMS(self, ...) end
    noVendedor, ouroAntes = true, GetMoney and GetMoney()
end
function GPS:MERCHANT_CLOSED()
    noVendedor = false
end
function GPS:PLAYER_MONEY()
    if not noVendedor or not GetMoney then ouroAntes = GetMoney and GetMoney() return end
    local agora = GetMoney()
    local d = agora - (ouroAntes or agora)
    ouroAntes = agora
    local v = GPSProfissaoDB.vendasVendedor or {}
    GPSProfissaoDB.vendasVendedor = v
    if d > 0 then
        table.insert(v, { t = self:Agora(), valor = d })
    elseif d < 0 and v[#v] and self:Agora() - v[#v].t < 120 and self.recomprando then
        v[#v].valor = math.max(0, v[#v].valor + d)
    end
    local limite = self:Agora() - DIAS_VENDAS * 86400
    while v[1] and v[1].t < limite do table.remove(v, 1) end
    if self.AtualizarOportunidades then self:AtualizarOportunidades() end
end
-- recomprar (aba "Recomprar" do vendedor) devolve um item vendido: desconta da venda
if hooksecurefunc and BuybackItem then
    hooksecurefunc("BuybackItem", function()
        GPS.recomprando = true
        C_Timer.After(1, function() GPS.recomprando = nil end)
    end)
end
GPS.eventos:RegisterEvent("MERCHANT_CLOSED")
GPS.eventos:RegisterEvent("PLAYER_MONEY")

function GPS:ResumoVendedor()
    local agora = self:Agora()
    local hoje = agora - (agora % 86400)
    local r = { hoje = 0, semana = 0, mes = 0 }
    for _, s in ipairs(GPSProfissaoDB.vendasVendedor or {}) do
        if s.t >= hoje then r.hoje = r.hoje + s.valor end
        if s.t >= agora - 7 * 86400 then r.semana = r.semana + s.valor end
        r.mes = r.mes + s.valor
    end
    return r
end

----------------------------------------------------------------------
-- Janela (aba "Mercado"): três cartões
--   esquerda: materiais em baixa  |  direita: suas vendas (em cima) e scans (embaixo)
----------------------------------------------------------------------
local LARGURA, M = 836, 12                -- largura do Guia
local LE, LD = 416, 836 - 3 * 12 - 416    -- largura dos cartões da esquerda e da direita
local LINHAS_BAIXA, LINHAS_VENDA, LINHAS_SCAN = 16, 8, 9
local TOPO = -40

local function Idade(seg)
    seg = math.max(0, seg or 0)
    if seg < 3600 then return string.format("há %d min", math.max(1, math.floor(seg / 60))) end
    if seg < 48 * 3600 then return string.format("há %d h", math.floor(seg / 3600)) end
    return string.format("há %d dias", math.floor(seg / 86400))
end

local function Cartao(pai, icone, titulo, sub, largura)
    local UI = GPS.UI
    local COR = UI.Cores()
    local k = UI.Caixa(pai, COR.cartao, COR.bordaCartao)
    k:SetWidth(largura)
    k.icone = k:CreateTexture(nil, "ARTWORK")
    k.icone:SetSize(22, 22)
    k.icone:SetPoint("TOPLEFT", 10, -9)
    k.icone:SetTexture(icone)
    k.icone:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    k.titulo = UI.Texto(k, "GameFontNormal", largura - 50)
    k.titulo:SetPoint("TOPLEFT", 38, -9)
    k.titulo:SetText(titulo)
    k.sub = UI.Texto(k, "GameFontDisableSmall", largura - 50)
    k.sub:SetPoint("TOPLEFT", 38, -25)
    if k.sub.SetWordWrap then k.sub:SetWordWrap(false) end
    k.sub:SetText(sub)
    local l = k:CreateTexture(nil, "ARTWORK")
    l:SetColorTexture(1, 0.82, 0, 0.18)
    l:SetPoint("TOPLEFT", 8, -42)
    l:SetPoint("TOPRIGHT", -8, -42)
    l:SetHeight(1)
    k.vazio = UI.Texto(k, "GameFontDisable", largura - 30)
    k.vazio:SetPoint("TOPLEFT", 14, -54)
    return k
end

local function AbrirNoGuia(id)
    if IsModifiedClick and IsModifiedClick("CHATLINK") then
        local _, link = GetItemInfo(id)
        if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
        return
    end
    GPS:MostrarAba("itens")
    local g = GPS.guia
    if g and g.edit and GPS.ExecutarBusca then
        g.edit:SetText(GetItemInfo(id) or GPS:NomeDoItem(id) or "")
        g.edit:ClearFocus()
        GPS.itemGuia = id
        GPS:ExecutarBusca()
    end
end

-- linha de material em baixa: ícone grande, nome em cima, detalhe embaixo, selo verde de "-40%"
local function LinhaBaixa(k, i)
    local UI = GPS.UI
    local l = CreateFrame("Button", nil, k)
    l:SetSize(LE - 20, 32)
    l:SetPoint("TOPLEFT", 10, -48 - (i - 1) * 33)
    l:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    l.icone = l:CreateTexture(nil, "ARTWORK")
    l.icone:SetSize(26, 26)
    l.icone:SetPoint("LEFT", 2, 0)
    l.icone:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    l.nome = UI.Texto(l, "GameFontHighlight", LE - 20 - 34 - 162)
    l.nome:SetPoint("TOPLEFT", 34, -2)
    if l.nome.SetWordWrap then l.nome:SetWordWrap(false) end
    l.det = UI.Texto(l, "GameFontDisableSmall", LE - 20 - 34 - 162)
    l.det:SetPoint("TOPLEFT", 34, -17)
    if l.det.SetWordWrap then l.det:SetWordWrap(false) end
    l.preco = UI.Texto(l, "GameFontHighlight", 100)
    l.preco:SetPoint("TOPRIGHT", -54, -2)
    l.preco:SetJustifyH("RIGHT")
    l.normal = UI.Texto(l, "GameFontDisableSmall", 100)
    l.normal:SetPoint("TOPRIGHT", -54, -17)
    l.normal:SetJustifyH("RIGHT")
    if l.normal.SetWordWrap then l.normal:SetWordWrap(false) end
    l.selo = UI.Caixa(l, { 0.10, 0.35, 0.12, 0.9 }, { 0.3, 1, 0.4, 0.6 }, nil, nil, 8)
    l.selo:SetSize(46, 20)
    l.selo:SetPoint("RIGHT", -2, 0)
    l.selo.texto = UI.Texto(l.selo, "GameFontHighlightSmall")
    l.selo.texto:SetPoint("CENTER")
    l:SetScript("OnEnter", function(s)
        if not s.id then return end
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(s.id)
        if s.aVenda then GameTooltip:AddLine(string.format("%d à venda no último scan", s.aVenda), 1, 1, 1) end
        GameTooltip:AddLine("Clique: abrir no Guia (preço por dia e hora)", 0.4, 0.73, 1)
        GameTooltip:Show()
    end)
    l:SetScript("OnLeave", function() GameTooltip:Hide() end)
    l:SetScript("OnClick", function(s) if s.id then AbrirNoGuia(s.id) end end)
    l:Hide()
    return l
end

local function LinhaSimples(k, y, largura)
    local UI = GPS.UI
    local l = CreateFrame("Frame", nil, k)
    l:SetSize(largura - 20, 18)
    l:SetPoint("TOPLEFT", 10, y)
    l.ponto = l:CreateTexture(nil, "ARTWORK")
    l.ponto:SetSize(8, 8)
    l.ponto:SetPoint("LEFT", 2, 0)
    l.ponto:SetTexture("Interface\\COMMON\\Indicator-Gray")
    l.a = UI.Texto(l, "GameFontHighlightSmall", largura - 150)
    l.a:SetPoint("LEFT", 16, 0)
    if l.a.SetWordWrap then l.a:SetWordWrap(false) end
    l.b = UI.Texto(l, "GameFontHighlightSmall", 120)
    l.b:SetPoint("RIGHT", -2, 0)
    l.b:SetJustifyH("RIGHT")
    l:Hide()
    return l
end


local function CriarJanela()
    local UI = GPS.UI
    local j = UI.CriarJanela("GPSProfissaoOportunidades", LARGURA, "Mercado")
    j:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    j.fechar:SetScript("OnClick", function() j:Hide() end)

    -- esquerda: materiais em baixa
    local altE = 48 + LINHAS_BAIXA * 33 + 8
    j.baixaK = Cartao(j, "Interface\\Icons\\INV_Misc_Coin_17", "Barato hoje: materiais que você usa",
        "25% ou mais abaixo do normal: hora de comprar e guardar.", LE)
    j.baixaK:SetPoint("TOPLEFT", M, TOPO)
    j.baixaK:SetHeight(altE)
    j.baixa = {}
    for i = 1, LINHAS_BAIXA do j.baixa[i] = LinhaBaixa(j.baixaK, i) end

    -- direita, em cima: suas vendas
    -- tabela: Leilão / Vendedor / Total  x  hoje / 7 dias / 30 dias
    local Y_TAB, ALT_T = -50, 22
    local altV = 50 + 20 + 3 * (ALT_T + 2) + 8 + 18 + LINHAS_VENDA * 19 + 10
    j.vendasK = Cartao(j, "Interface\\Icons\\INV_Misc_Coin_02", "Quanto você ganhou",
        "Leilão: ao pegar o dinheiro no correio. Vendedor: ao vender.", LD)
    j.vendasK:SetPoint("TOPLEFT", j.baixaK, "TOPRIGHT", M, 0)
    j.vendasK:SetHeight(altV)
    -- as três colunas têm a mesma largura e a última termina junto com os valores da lista de baixo
    local COLX = { 16, 76, 176, 276 }
    local COLW = { 58, 96, 96, 96 }
    local cab = { "", "hoje", "7 dias", "30 dias" }
    for c = 2, 4 do
        local t = UI.Texto(j.vendasK, "GameFontDisableSmall", COLW[c])
        t:SetPoint("TOPLEFT", COLX[c], Y_TAB - 4)
        t:SetJustifyH("RIGHT")
        t:SetText(cab[c])
    end
    j.tab = {}
    for r, rot in ipairs({ "Leilão", "Vendedor", "Total" }) do
        local y = Y_TAB - 20 - (r - 1) * (ALT_T + 2)
        local fundo = UI.Caixa(j.vendasK, r == 3 and { 1, 0.82, 0, 0.10 } or { 0, 0, 0, 0.30 },
            r == 3 and { 1, 0.82, 0, 0.35 } or { 1, 1, 1, 0.06 }, nil, nil, 8)
        fundo:SetPoint("TOPLEFT", 8, y)
        fundo:SetSize(LD - 16, ALT_T)
        local linha = { rot = UI.Texto(fundo, r == 3 and "GameFontNormalSmall" or "GameFontHighlightSmall", COLW[1]) }
        linha.rot:SetPoint("LEFT", 8, 0)
        linha.rot:SetText(rot)
        for c = 2, 4 do
            local t = UI.Texto(fundo, "GameFontHighlightSmall", COLW[c])
            t:SetPoint("LEFT", COLX[c] - 8, 0)
            t:SetJustifyH("RIGHT")
            linha[c] = t
        end
        j.tab[r] = linha
    end
    local yLista = Y_TAB - 20 - 3 * (ALT_T + 2) - 8
    j.top = UI.Texto(j.vendasK, "GameFontHighlightSmall", LD - 24)
    j.top:SetPoint("TOPLEFT", 12, yLista)
    if j.top.SetWordWrap then j.top:SetWordWrap(false) end
    j.vendas = {}
    for i = 1, LINHAS_VENDA do j.vendas[i] = LinhaSimples(j.vendasK, yLista - 18 - (i - 1) * 19, LD) end
    j.vendasK.vazio:ClearAllPoints()
    j.vendasK.vazio:SetPoint("TOPLEFT", 14, yLista - 20)

    -- direita, embaixo: scans
    j.scansK = Cartao(j, "Interface\\Icons\\INV_Misc_Spyglass_03", "Scans da guilda e dos amigos",
        "Quem escaneia manda os preços para todos.", LD)
    j.scansK:SetPoint("TOPLEFT", j.vendasK, "BOTTOMLEFT", 0, -M)
    j.scansK:SetHeight(altE - altV - M)
    j.scans = {}
    for i = 1, LINHAS_SCAN do j.scans[i] = LinhaSimples(j.scansK, -50 - (i - 1) * 19, LD) end

    j:SetHeight(-TOPO + altE + M)
    j:Hide()
    return j
end

function GPS:AbrirOportunidades()
    if not self.UI then return end
    self.janelaOport = self.janelaOport or CriarJanela()
    self.janelaOport:Show()
    self:AtualizarOportunidades()
end

function GPS:AtualizarOportunidades()
    local j = self.janelaOport
    if not j or not j:IsVisible() then return end
    local agora = self:Agora()

    -- 1) materiais em baixa
    local baixa = self:MateriaisEmBaixa()
    for i, l in ipairs(j.baixa) do
        local m = baixa[i]
        if m then
            local nome, _, q, _, _, _, _, _, _, icone = GetItemInfo(m.id)
            l.id = m.id
            l.icone:SetTexture(icone or self:IconeItem(m.id))
            local cor = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q] and ITEM_QUALITY_COLORS[q].hex or "|cffffffff"
            l.nome:SetText(cor .. (nome or self:NomeDoItem(m.id) or ("item " .. m.id)) .. "|r")
            local uso = m.uso
            if type(uso) == "number" then
                local n = GetItemInfo(uso) or self:NomeDoItem(uso)
                uso = "para " .. ((n and n ~= "") and n or "uma receita sua")
            end
            l.det:SetText(uso)
            l.aVenda = m.q
            self:OuroCabe(l.preco, m.preco)
            l.normal:SetText("normal " .. self:Ouro(m.normal))
            l.selo.texto:SetText(string.format("|cff7dff8a-%d%%|r", math.floor(m.queda * 100 + 0.5)))
            l:Show()
        else
            l.id = nil
            l:Hide()
        end
    end
    local temScan = (GPSProfissaoDB.ultimoScan and agora - GPSProfissaoDB.ultimoScan < FRESCO)
        or (select(2, self:UltimoScanDaRede()) or 0) > agora - FRESCO
    j.baixaK.vazio:SetText(#baixa > 0 and "" or (temScan
        and "Nada barato agora: os materiais que você usa estão no preço normal.\n\nAssim que algum cair, ele aparece aqui e você recebe um aviso no chat."
        or "Sem preços recentes.\n\nQuando você ou alguém da guilda escanear o leilão, os materiais baratos aparecem aqui."))

    -- 2) suas vendas
    local r = self:ResumoVendas()
    local rv = self:ResumoVendedor()
    local function V(fs, n)
        if n > 0 then self:OuroCabe(fs, n) else fs:SetText("|cff666666-|r") end
    end
    local campos = { "hoje", "semana", "mes" }
    for c = 2, 4 do
        local k = campos[c - 1]
        V(j.tab[1][c], r[k])
        V(j.tab[2][c], rv[k])
        V(j.tab[3][c], r[k] + rv[k])
    end
    j.top:SetText(r.top[1] and string.format("|cff999999Leilão, o que mais rendeu na semana:|r |cffffd100%s|r  %s", r.top[1].nome, self:Ouro(r.top[1].valor))
        or "|cff999999Últimas vendas no leilão|r")
    for i, l in ipairs(j.vendas) do
        local s = r.recentes[i]
        if s then
            l.ponto:SetTexture("Interface\\COMMON\\Indicator-Yellow")
            l.a:SetText((s.nome or "?") .. ((s.qtd or 1) > 1 and (" |cffaaaaaax" .. s.qtd .. "|r") or "") .. "  |cff777777" .. Idade(agora - s.t) .. "|r")
            self:OuroCabe(l.b, s.valor)
            l:Show()
        else
            l:Hide()
        end
    end
    j.vendasK.vazio:SetText(#r.recentes > 0 and "" or "Nenhuma venda no leilão ainda. Pegue o dinheiro das vendas no correio.")

    -- 3) scans
    local lista = {}
    if GPSProfissaoDB.ultimoScan then lista[#lista + 1] = { nome = "Você", t = GPSProfissaoDB.ultimoScan } end
    for nome, s in pairs(GPSProfissaoDB.scansRede or {}) do
        if s.t and agora - s.t < 7 * 86400 then lista[#lista + 1] = { nome = nome, t = s.t, n = s.n } end
    end
    table.sort(lista, function(a, b) return a.t > b.t end)
    local emDia = lista[1] and agora - lista[1].t < 30 * 60
    j.scansK.sub:SetText(emDia and "|cff4dff66Preços em dia: ninguém precisa escanear agora.|r"
        or "Quem escaneia manda os preços para todos.")
    for i, l in ipairs(j.scans) do
        local s = lista[i]
        if s then
            local fresco = agora - s.t < 30 * 60
            l.ponto:SetTexture(fresco and "Interface\\COMMON\\Indicator-Green" or "Interface\\COMMON\\Indicator-Gray")
            l.a:SetText((fresco and "|cffffffff" or "|cffaaaaaa") .. s.nome .. "|r" .. (s.n and string.format("  |cff777777%d itens|r", s.n) or ""))
            l.b:SetText((fresco and "|cff4dff66" or "|cff999999") .. Idade(agora - s.t) .. "|r")
            l:Show()
        else
            l:Hide()
        end
    end
    j.scansK.vazio:SetText(#lista > 0 and "" or "Ninguém escaneou ainda.")
end
