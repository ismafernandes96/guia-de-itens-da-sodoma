-- Guia de Itens da Sodoma: venda automática no vendedor
--
-- Ao abrir um vendedor, vende sozinho os REAGENTES da bolsa que rendem mais no vendedor do que no leilão.
-- Regras (para nunca vender o que não deve):
--   * só materiais de profissão, reagentes e gemas: nada de equipamento, comida, poção ou consumível;
--   * nunca o que é material de uma receita que você sabe (carne para Culinária, por exemplo);
--   * só com preço de leilão confiável (scan das últimas 8 h, seu ou da guilda, ou média de vários dias);
--   * o vendedor paga igual ou mais do que o leilão daria (já sem a taxa de 5% e o depósito);
--   * nunca vende o que as rotas do GPS ainda usam (bolsa + banco contam), nem o que você comprou;
--   * não vende se o item vale mais transformado numa receita que você sabe, nem se está em alta no leilão;
--   * só da bolsa (o banco fica como está); itens travados ficam de fora.
-- Tudo aparece numa linha no chat; errou? O vendedor tem a aba "Recomprar".
-- Vem desligada: liga nas configurações ("Vender sozinho no vendedor...") ou com /gps autovenda.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo -- no Forever a função global não existe
local CORTE_LEILAO, DEPOSITO = 0.95, 0.60

local function Ligada()
    return GPSProfissaoDB.autoVenda == true -- padrão: DESLIGADA (liga nas configurações ou com /gps autovenda)
end

function GPS:AlternarAutoVenda()
    GPSProfissaoDB.autoVenda = not Ligada()
    self:Print("venda automática no vendedor: " .. (Ligada() and "|cff4dff66ligada|r" or "|cffff6655desligada|r"))
end

-- Este reagente vale mais no vendedor? Devolve true, preço do vendedor, quanto o leilão daria
function GPS:VendeMelhorNoVendedor(id)
    local _, _, qualidade, _, _, _, _, _, _, _, venda = GetItemInfo(id)
    if not venda or venda <= 0 or (qualidade and qualidade > 3) then return false end
    -- só materiais de verdade: material de profissão, reagente ou gema. Comida, poções e outros
    -- consumíveis (ex.: Curiously Tasty Omelet, que dá experiência) nunca são vendidos
    local classe = select(6, (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(id))
    if not (classe == 7 or classe == 5 or classe == 3) then return false end
    -- material de uma receita que você sabe (ex.: carne para Culinária): vale mais você usar
    if self.UsadoNasMinhasReceitas and self:UsadoNasMinhasReceitas(id) then return false end
    -- preço do leilão: scan recente (seu ou da guilda) ou média de vários dias
    -- (preço vindo de desconhecidos nunca decide uma venda)
    local visto = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    if visto and tostring(visto.de or ""):find("^rede") then return false end
    local unit = self.PrecoDeVendaSeguro and self:PrecoDeVendaSeguro(id)
    if not unit then
        local p, _, tipo = self:Preco(id)
        if tipo == "media" then unit = p end
    end
    if not unit then return false end -- sem preço confiável: não arrisca
    local leilao = GPS:LiquidoLeilao(unit, venda)
    if leilao > venda then return false end
    if self.EmAlta and self:EmAlta(id) then return false end
    local uso = self.MelhorUso and self:MelhorUso(id)
    if uso and uso.melhor and uso.melhor.sabe then return false end
    return true, venda, math.max(0, leilao)
end

-- Quantos deste item dá para vender agora (sem tocar no que as rotas usam nem no que foi comprado)
local function QuantosVender(id, naBolsa)
    local total = GPS:Quantidade(id)
    local reserva = GPS.ReservaDasRotas and GPS:ReservaDasRotas(id) or 0
    local o = GPS.OrigemDoItem and GPS:OrigemDoItem(id)
    local comprados = o and o.comprado or 0
    return math.max(0, math.min(naBolsa, total - reserva - comprados))
end

local function PercorrerBolsa(fn)
    local nSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local info = C_Container and C_Container.GetContainerItemInfo
    for bolsa = 0, 4 do
        for slot = 1, (nSlots(bolsa) or 0) do
            local id, qtd, travado
            if info then
                local i = info(bolsa, slot)
                if i then id, qtd, travado = i.itemID, i.stackCount, i.isLocked end
            else
                local _, q, t, _, _, _, link = GetContainerItemInfo(bolsa, slot)
                qtd, travado = q, t
                id = link and tonumber(link:match("item:(%d+)"))
            end
            if id and qtd and not travado then fn(bolsa, slot, id, qtd) end
        end
    end
end

-- Monta a lista do que vender (pilhas inteiras; o resto fica na bolsa)
function GPS:ListaAutoVenda()
    local naBolsa, slots = {}, {}
    PercorrerBolsa(function(bolsa, slot, id, qtd)
        naBolsa[id] = (naBolsa[id] or 0) + qtd
        slots[id] = slots[id] or {}
        table.insert(slots[id], { bolsa = bolsa, slot = slot, qtd = qtd })
    end)
    local plano = {}
    for id, n in pairs(naBolsa) do
        local ok, venda, leilao = self:VendeMelhorNoVendedor(id)
        if ok then
            local podeVender = QuantosVender(id, n)
            -- vende pilhas inteiras, das menores para as maiores, sem passar do que pode
            table.sort(slots[id], function(a, b) return a.qtd < b.qtd end)
            local vendidos, pilhas = 0, {}
            for _, s in ipairs(slots[id]) do
                if vendidos + s.qtd <= podeVender then
                    table.insert(pilhas, s)
                    vendidos = vendidos + s.qtd
                end
            end
            if vendidos > 0 then
                table.insert(plano, { id = id, qtd = vendidos, pilhas = pilhas, valor = venda * vendidos, leilao = leilao * vendidos })
            end
        end
    end
    return plano
end

local vendendo
local function Usar(bolsa, slot)
    if C_Container and C_Container.UseContainerItem then C_Container.UseContainerItem(bolsa, slot)
    else UseContainerItem(bolsa, slot) end
end

function GPS:FazerAutoVenda()
    if not Ligada() or vendendo or InCombatLockdown() then return end
    if not (MerchantFrame and MerchantFrame:IsShown()) then return end
    local plano = self:ListaAutoVenda()
    if #plano == 0 then return end
    vendendo = true
    -- uma pilha a cada 0,2 s (o servidor recusa vendas rápidas demais)
    local fila = {}
    for _, p in ipairs(plano) do for _, s in ipairs(p.pilhas) do table.insert(fila, { id = p.id, bolsa = s.bolsa, slot = s.slot }) end end
    local i = 0
    local function Proximo()
        i = i + 1
        local f = fila[i]
        if not f or not (MerchantFrame and MerchantFrame:IsShown()) then
            vendendo = false
            local total, partes = 0, {}
            for _, p in ipairs(plano) do
                total = total + p.valor
                table.insert(partes, p.qtd .. "x " .. (select(2, GetItemInfo(p.id)) or GetItemInfo(p.id) or ("item " .. p.id)))
            end
            if not f then
                GPS:Print("vendido no vendedor (rende mais que no leilão): " .. table.concat(partes, ", ")
                    .. " - |cff4dff66" .. GPS:Ouro(total) .. "|r. Errou? Aba Recomprar do vendedor. |cff999999(desliga nas configurações)|r")
            end
            if GPS.InvalidarVendas then GPS:InvalidarVendas() end
            return
        end
        -- confere que o item ainda está no lugar antes de vender
        local id
        if C_Container and C_Container.GetContainerItemID then id = C_Container.GetContainerItemID(f.bolsa, f.slot)
        elseif GetContainerItemID then id = GetContainerItemID(f.bolsa, f.slot) end
        if id == f.id then Usar(f.bolsa, f.slot) end
        C_Timer.After(0.2, function() if not pcall(Proximo) then vendendo = false end end)
    end
    if not pcall(Proximo) then vendendo = false end
end

local antigoMerchant = GPS.MERCHANT_SHOW
function GPS:MERCHANT_SHOW(...)
    if antigoMerchant then antigoMerchant(self, ...) end
    -- espera a janela do vendedor terminar de abrir
    C_Timer.After(0.5, function() pcall(GPS.FazerAutoVenda, GPS) end)
end
