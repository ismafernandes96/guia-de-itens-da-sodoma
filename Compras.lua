-- Guia de Itens da Sodoma: preço de compra
-- 1) Aprende quanto cada vendedor cobra por item (toda vez que você abre um vendedor).
-- 2) Lembra quanto você pagou nas suas compras no vendedor.
-- 3) Diz se vender no leilão dá lucro ou prejuízo, e acha itens que valem comprar e revender.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local CORTE_LEILAO = 0.95
local DIAS_COMPRA = 60

local function DB()
    GPSProfissaoDB.compraVendedor = GPSProfissaoDB.compraVendedor or {}
    return GPSProfissaoDB.compraVendedor
end

local function Char()
    GPSProfissaoChar = GPSProfissaoChar or {}
    GPSProfissaoChar.pago = GPSProfissaoChar.pago or {}
    return GPSProfissaoChar.pago
end

-- Linha do vendedor: id, preço por unidade, limitado?
local function LerLinha(i)
    local id = GetMerchantItemID and GetMerchantItemID(i)
    if not id and GetMerchantItemLink then
        local link = GetMerchantItemLink(i)
        id = link and tonumber(link:match("item:(%d+)"))
    end
    if not id then return end
    local preco, pilha, disponivel, custoExtra
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local t = C_MerchantFrame.GetItemInfo(i)
        if t then
            preco, pilha, disponivel, custoExtra = t.price, t.stackCount, t.numAvailable, t.hasExtendedCost
        end
    end
    if not preco and GetMerchantItemInfo then
        local _, _, p, q, n, _, _, extra = GetMerchantItemInfo(i)
        preco, pilha, disponivel, custoExtra = p, q, n, extra
    end
    if not preco or preco <= 0 or custoExtra then return end
    return id, preco / math.max(1, pilha or 1), (disponivel or -1) >= 0, pilha or 1
end

function GPS:LerPrecosDoVendedor()
    if not GetMerchantNumItems then return end
    local db, agora = DB(), self:Agora()
    for i = 1, GetMerchantNumItems() do
        local id, unit, limitado = LerLinha(i)
        if id then db[id] = { p = math.floor(unit + 0.5), t = agora, lim = limitado or nil } end
    end
end

-- Preço que o vendedor cobra por unidade (nil se nunca viu)
function GPS:PrecoDeCompra(id)
    local c = DB()[id]
    return c and c.p, c and c.lim
end

-- Quanto você pagou em média por unidade (compras no vendedor)
function GPS:PrecoPago(id)
    local p = Char()[id]
    if p and p.n > 0 then return math.floor(p.total / p.n + 0.5) end
end

-- Encaixa no evento do vendedor que já existe (Coleta.lua)
local antigoMerchant = GPS.MERCHANT_SHOW
function GPS:MERCHANT_SHOW(...)
    if antigoMerchant then antigoMerchant(self, ...) end
    self:LerPrecosDoVendedor()
    -- a lista do vendedor às vezes termina de carregar um instante depois
    C_Timer.After(1, function() GPS:LerPrecosDoVendedor() end)
end

-- Guarda o que você comprou e quanto pagou
if hooksecurefunc and BuyMerchantItem then
    hooksecurefunc("BuyMerchantItem", function(i, qtd)
        local id, unit, _, pilha = LerLinha(i)
        if not id then return end
        local n = qtd or pilha or 1
        local p = Char()[id] or { n = 0, total = 0 }
        p.n, p.total, p.t = p.n + n, p.total + unit * n, time()
        Char()[id] = p
        if GPS.RegistrarCompraOrigem then GPS:RegistrarCompraOrigem(id, n, unit) end
    end)
end

-- Limpeza: preços de vendedor muito antigos saem
local function Limpar()
    local agora = GPS:Agora()
    for id, c in pairs(DB()) do
        if not c.t or agora - c.t > DIAS_COMPRA * 86400 then DB()[id] = nil end
    end
    for id, p in pairs(Char()) do
        if not p.t or time() - p.t > DIAS_COMPRA * 86400 then Char()[id] = nil end
    end
end
local antigoLogin = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLogin then antigoLogin(self, ...) end
    pcall(Limpar)
end

----------------------------------------------------------------------
-- Lucro ou prejuízo
----------------------------------------------------------------------

-- Custo por unidade que conta: o que você pagou; senão, o preço do vendedor
function GPS:CustoDoItem(id)
    local pago = self:PrecoPago(id)
    if pago then return pago, "pago" end
    local vend = self:PrecoDeCompra(id)
    if vend then return vend, "vendedor" end
end

-- Para um item da lista "Vender hoje": acrescenta custo, lucro e um aviso
function GPS:AvaliarRevenda(item)
    local custo, fonte = self:CustoDoItem(item.id)
    if not custo or not item.unit then return item end
    local recebe = math.floor(item.unit * CORTE_LEILAO)
    item.custo, item.fonteCusto = custo, fonte
    item.lucroUnit = recebe - custo
    item.lucro = item.lucroUnit * item.qtd
    item.prejuizo = item.lucroUnit < 0
    return item
end

-- Itens que o vendedor vende mais barato do que o leilão paga (comprar e revender)
function GPS:Oportunidades(n)
    local lista = {}
    for id, c in pairs(DB()) do
        -- só com preço de scan recente, vendendo abaixo do anúncio mais barato e pagando o depósito
        local preco = self.PrecoDeVendaSeguro and self:PrecoDeVendaSeguro(id)
        local tipo = "scan"
        -- só com alguns dias de histórico, e nunca acima do preço normal (anúncio caro que ninguém compra)
        local normal = self.PrecoNormal and self:PrecoNormal(id)
        if not normal then preco = nil elseif preco then preco = math.min(preco, normal) end
        if preco and not c.lim then
            local venda = select(11, GetItemInfo(id)) or 0
            local recebe = math.floor(preco * CORTE_LEILAO)
            local lucro = recebe - c.p - math.max(1, math.floor(venda * 0.60))
            -- só se vale a pena de verdade: 25% ou mais e pelo menos 50 cobre por unidade
            if lucro >= 50 and lucro >= c.p * 0.25 then
                table.insert(lista, { id = id, custo = c.p, recebe = recebe, lucro = lucro, estimado = tipo ~= "scan" })
            end
        end
    end
    table.sort(lista, function(a, b) return a.lucro > b.lucro end)
    local res = {}
    for i = 1, math.min(n or 3, #lista) do res[i] = lista[i] end
    return res
end

-- Linha extra no tooltip dos itens
function GPS:LinhaDeCompra(id)
    local custo, fonte = self:CustoDoItem(id)
    if not custo then return nil end
    local preco = self:Preco(id)
    local txt = (fonte == "pago" and "|cffffd100Você pagou:|r " or "|cffffd100Vendedor cobra:|r ")
        .. self:Ouro(custo) .. " cada"
    if preco then
        local lucro = math.floor(preco * CORTE_LEILAO) - custo
        if lucro >= 0 then
            txt = txt .. "  |cff4dff66(leilão dá +" .. self:Ouro(lucro) .. ")|r"
        else
            txt = txt .. "  |cffff6655(leilão dá prejuízo de " .. self:Ouro(-lucro) .. ")|r"
        end
    end
    return txt
end
