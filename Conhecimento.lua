-- Guia de Itens da Sodoma: conhecimento compartilhado para o "Vender agora"
-- 1) Aprende quais itens caem de monstros (quando você ou alguém da rede saqueia um corpo).
-- 2) Compartilha com a rede os preços dos vendedores que cada um abre.
-- 3) Anota compras no leilão (chegam pelo correio) com o preço pago.
-- 4) Anota quanto valiam os materiais quando você cria um item.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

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

local DIAS_DROP = 90
local DIAS_VENDEDOR = 60

local function Dropavel()
    GPSProfissaoDB.dropavel = GPSProfissaoDB.dropavel or {}
    return GPSProfissaoDB.dropavel
end

-- Item conhecido como drop/coleta: aprendido por você, pela rede ou pelos dados do addon
function GPS:ItemDropavel(id)
    if Dropavel()[id] then return true end
    if self.DROPS and self.DROPS[id] then return true end
    if self.NOS_MUNDO and self.NOS_MUNDO[id] then return true end
    return false
end

----------------------------------------------------------------------
-- Fila de envio para a rede (junta e manda a cada minuto)
----------------------------------------------------------------------

local filaDrop, filaVend = {}, {}

local function MandarFilas()
    if GPSProfissaoDB.semPrecosRede or not GPS.EnviarParaRede then
        wipe(filaDrop); wipe(filaVend); return
    end
    local function Enviar(prefixo, itens)
        local msg = prefixo
        for _, pedaco in ipairs(itens) do
            if #msg + #pedaco + 1 > 240 then
                GPS:EnviarParaRede(msg)
                msg = prefixo
            end
            msg = msg .. (msg == prefixo and "" or ",") .. pedaco
        end
        if msg ~= prefixo then GPS:EnviarParaRede(msg) end
    end
    local d, v = {}, {}
    for id in pairs(filaDrop) do table.insert(d, B36(id)) end
    for id, p in pairs(filaVend) do table.insert(v, B36(id) .. "." .. B36(p)) end
    wipe(filaDrop); wipe(filaVend)
    if #d > 0 then Enviar("L:", d) end
    if #v > 0 then Enviar("V:", v) end
end

if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(60, function() pcall(MandarFilas) end) end

----------------------------------------------------------------------
-- 1) Itens que caem de monstros
----------------------------------------------------------------------

local antigoLootReady = GPS.LOOT_READY
function GPS:LOOT_READY(...)
    if antigoLootReady then antigoLootReady(self, ...) end
    if not GetNumLootItems or not GetLootSlotLink or not GetLootSourceInfo then return end
    local agora = self:Agora()
    for slot = 1, GetNumLootItems() do
        local link = GetLootSlotLink(slot)
        local id = link and tonumber(link:match("item:(%d+)"))
        local fonte = GetLootSourceInfo(slot)
        if id and fonte and tostring(fonte):find("^Creature") then
            if not Dropavel()[id] then filaDrop[id] = true end
            Dropavel()[id] = agora
        end
    end
end

----------------------------------------------------------------------
-- 2) Preços dos vendedores para a rede
----------------------------------------------------------------------

local antigoLerVendedor = GPS.LerPrecosDoVendedor
if antigoLerVendedor then
    function GPS:LerPrecosDoVendedor(...)
        local db = GPSProfissaoDB.compraVendedor or {}
        local antes = {}
        for id, c in pairs(db) do antes[id] = c.p end
        antigoLerVendedor(self, ...)
        for id, c in pairs(GPSProfissaoDB.compraVendedor or {}) do
            if antes[id] ~= c.p and not c.lim and not c.rede then filaVend[id] = c.p end
        end
    end
end

-- Relatos de quem não é da guilda/amigos só valem quando 2 pessoas dizem a mesma coisa
local relatos = {}
local function Confirmado(chave, quem)
    relatos[chave] = relatos[chave] or {}
    relatos[chave][quem] = true
    local n = 0
    for _ in pairs(relatos[chave]) do n = n + 1 end
    return n >= 2
end

function GPS:ReceberConhecimento(msg, remetente, confiavel)
    local tipo, corpo = msg:match("^(%a):(.+)$")
    if not corpo then return end
    local quem, agora = Ambiguate(remetente, "short"), self:Agora()
    if tipo == "L" then
        for id36 in corpo:gmatch("[%w]+") do
            local id = tonumber(id36, 36)
            if id and (confiavel or Confirmado("L" .. id, quem)) then Dropavel()[id] = agora end
        end
    elseif tipo == "V" then
        GPSProfissaoDB.compraVendedor = GPSProfissaoDB.compraVendedor or {}
        local db = GPSProfissaoDB.compraVendedor
        for id36, p36 in corpo:gmatch("([%w]+)%.([%w]+)") do
            local id, p = tonumber(id36, 36), tonumber(p36, 36)
            if id and p and p > 0 and (confiavel or Confirmado("V" .. id .. "." .. p, quem)) then
                local meu = db[id]
                -- o seu próprio dado manda; da rede, guarda o preço mais alto (mais seguro para não ter prejuízo)
                if not meu or meu.rede then
                    db[id] = { p = math.max(p, meu and meu.p or 0), t = agora, rede = true }
                end
            end
        end
    end
end

local antigoMensagem = GPS.MensagemPrecos
function GPS:MensagemPrecos(msg, canal, remetente)
    local cab = msg and msg:sub(1, 2)
    if cab == "L:" or cab == "V:" then
        if not remetente or Ambiguate(remetente, "short") == UnitName("player") then return end
        if GPSProfissaoDB.semPrecosRede then return end
        if not self:PodeOuvir(remetente, canal) then return end
        return self:ReceberConhecimento(msg, remetente, self:Confiavel(remetente, canal))
    end
    return antigoMensagem(self, msg, canal, remetente)
end

----------------------------------------------------------------------
-- 3) Compras no leilão (o item chega depois, pelo correio)
----------------------------------------------------------------------

local function Pendentes()
    GPSProfissaoChar.compraLeilao = GPSProfissaoChar.compraLeilao or {}
    return GPSProfissaoChar.compraLeilao
end

local function AnotarCompraLeilao(id, n, total)
    if not id or not n or n <= 0 or not total then return end
    table.insert(Pendentes(), { id = id, n = n, total = total, base = GPS:Quantidade(id), t = time() })
end

-- Quando a quantidade sobe (pegou no correio), passa a contar como "comprado" com o preço pago
function GPS:ConferirComprasLeilao()
    local lista = Pendentes()
    for i = #lista, 1, -1 do
        local c = lista[i]
        if self:Quantidade(c.id) >= c.base + c.n then
            if self.RegistrarCompraOrigem then self:RegistrarCompraOrigem(c.id, c.n, c.total / c.n) end
            table.remove(lista, i)
        elseif time() - c.t > 30 * 86400 then
            table.remove(lista, i)
        end
    end
end

-- Leilão antigo: compra pelo preço de arremate
if hooksecurefunc and PlaceAuctionBid then
    hooksecurefunc("PlaceAuctionBid", function(tipo, indice, lance)
        pcall(function()
            local _, _, qtd, _, _, _, _, _, _, arremate = GetAuctionItemInfo(tipo, indice)
            local link = GetAuctionItemLink(tipo, indice)
            local id = link and tonumber(link:match("item:(%d+)"))
            if arremate and arremate > 0 and lance >= arremate then AnotarCompraLeilao(id, qtd or 1, lance) end
        end)
    end)
end

-- Leilão moderno: mercadorias (minérios, ervas...) e itens
if C_AuctionHouse and hooksecurefunc then
    local compraMercadoria
    if C_AuctionHouse.StartCommoditiesPurchase then
        hooksecurefunc(C_AuctionHouse, "StartCommoditiesPurchase", function(id, qtd)
            compraMercadoria = { id = id, n = qtd }
        end)
    end
    if C_AuctionHouse.ConfirmCommoditiesPurchase then
        hooksecurefunc(C_AuctionHouse, "ConfirmCommoditiesPurchase", function(id, qtd)
            local c = compraMercadoria
            if c and c.id == id and c.total then AnotarCompraLeilao(id, qtd, c.total * qtd / c.n) end
            compraMercadoria = nil
        end)
    end
    function GPS:COMMODITY_PRICE_UPDATED(unit, total)
        if compraMercadoria then compraMercadoria.total = total end
    end
    pcall(GPS.eventos.RegisterEvent, GPS.eventos, "COMMODITY_PRICE_UPDATED")
    if C_AuctionHouse.PlaceBid then
        hooksecurefunc(C_AuctionHouse, "PlaceBid", function(auctionID, lance)
            pcall(function()
                local info = C_AuctionHouse.GetAuctionInfoByID and C_AuctionHouse.GetAuctionInfoByID(auctionID)
                local id = info and info.itemKey and info.itemKey.itemID
                if id and info.buyoutAmount and lance >= info.buyoutAmount then
                    AnotarCompraLeilao(id, info.quantity or 1, lance)
                end
            end)
        end)
    end
end

-- Confere quando a bolsa muda ou o correio é usado
local antigoBag = GPS.BAG_UPDATE_DELAYED
function GPS:BAG_UPDATE_DELAYED(...)
    if #Pendentes() > 0 then pcall(self.ConferirComprasLeilao, self) end
    if antigoBag then return antigoBag(self, ...) end
    self:Atualizar()
end

----------------------------------------------------------------------
-- 4) Valor dos materiais quando você cria um item
----------------------------------------------------------------------

local function ValorDoMaterial(id)
    local preco = GPS:Preco(id)
    local vend = GPS.PrecoDeCompra and GPS:PrecoDeCompra(id)
    -- o que esse material valeria: o maior entre leilão e vendedor (mais seguro)
    return math.max(preco or 0, vend or 0)
end

local function AnotarCriacao(produto, porCriacao, materiais)
    if not produto then return end
    local total = 0
    for _, m in ipairs(materiais) do total = total + ValorDoMaterial(m.id) * m.n end
    GPS.custoCriacao = GPS.custoCriacao or {}
    GPS.custoCriacao[produto] = { unit = total / math.max(1, porCriacao or 1), t = GetTime() }
end

-- Janela de profissão antiga
if hooksecurefunc and DoTradeSkill then
    hooksecurefunc("DoTradeSkill", function(indice)
        pcall(function()
            local link = GetTradeSkillItemLink(indice)
            local produto = link and tonumber(link:match("item:(%d+)"))
            local feitos = GetTradeSkillNumMade and GetTradeSkillNumMade(indice) or 1
            local materiais = {}
            for r = 1, GetTradeSkillNumReagents(indice) do
                local l = GetTradeSkillReagentItemLink(indice, r)
                local _, _, n = GetTradeSkillReagentInfo(indice, r)
                local id = l and tonumber(l:match("item:(%d+)"))
                if id and n then table.insert(materiais, { id = id, n = n }) end
            end
            AnotarCriacao(produto, feitos, materiais)
        end)
    end)
end

-- Janela de profissão moderna
if hooksecurefunc and C_TradeSkillUI and C_TradeSkillUI.CraftRecipe then
    hooksecurefunc(C_TradeSkillUI, "CraftRecipe", function(receita)
        pcall(function()
            local esq = C_TradeSkillUI.GetRecipeSchematic(receita, false)
            if not esq then return end
            local materiais = {}
            for _, slot in ipairs(esq.reagentSlotSchematics or {}) do
                local r = slot.reagents and slot.reagents[1]
                if r and r.itemID then table.insert(materiais, { id = r.itemID, n = slot.quantityRequired or 1 }) end
            end
            AnotarCriacao(esq.outputItemID, esq.quantityMin or 1, materiais)
        end)
    end)
end

----------------------------------------------------------------------
-- Limpeza
----------------------------------------------------------------------

local antigoLogin = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLogin then antigoLogin(self, ...) end
    local agora = self:Agora()
    for id, t in pairs(Dropavel()) do
        if agora - t > DIAS_DROP * 86400 then Dropavel()[id] = nil end
    end
    for id, c in pairs(GPSProfissaoDB.compraVendedor or {}) do
        if c.rede and agora - (c.t or 0) > DIAS_VENDEDOR * 86400 then GPSProfissaoDB.compraVendedor[id] = nil end
    end
end

----------------------------------------------------------------------
-- Heavy Thorium Vein (novo do Forever, Mount Hyjal)
-- Nenhuma base de dados tem as posições nem o número do item ainda. O addon descobre
-- o item pelo nome quando alguém minera um, guarda o ponto e passa para a rede.
----------------------------------------------------------------------

local NOMES_HEAVY = { ["Heavy Thorium Ore"] = true, ["Minério de Tório Pesado"] = true }

function GPS:RegistrarHeavyThorium(id)
    if not id then return end
    GPSProfissaoDB.heavyThoriumId = id
    local def = self.profissoes and self.profissoes.mineracao
    if not def then return end
    -- entra na última etapa de coleta (Tório 275-300): os pontos aprendidos aparecem no mapa
    local ultima
    for _, e in ipairs(def.etapas) do if e.tipo == "coletar" then ultima = e end end
    if not ultima then return end
    for _, it in ipairs(ultima.itens) do if it.id == id then return end end
    table.insert(ultima.itens, { id = id, nome = "Minério de Tório Pesado (Heavy Thorium)" })
    self.indiceColeta = nil
end

local function EhHeavy(id)
    local nome = id and GetItemInfo(id)
    return nome and NOMES_HEAVY[nome]
end

-- Ao saquear: reconhece pelo nome antes de o addon aprender o ponto
local antigoLootHeavy = GPS.LOOT_READY
function GPS:LOOT_READY(...)
    if not GPSProfissaoDB.heavyThoriumId and GetNumLootItems and GetLootSlotLink then
        for slot = 1, GetNumLootItems() do
            local link = GetLootSlotLink(slot)
            local id = link and tonumber(link:match("item:(%d+)"))
            if EhHeavy(id) then self:RegistrarHeavyThorium(id) end
        end
    end
    if antigoLootHeavy then return antigoLootHeavy(self, ...) end
end

-- Ponto recebido da rede com um item que eu ainda não conheço: confere se é o Heavy Thorium
local antigoAddon = GPS.CHAT_MSG_ADDON
function GPS:CHAT_MSG_ADDON(prefixo, msg, ...)
    if prefixo == "GPSPROF" and not GPSProfissaoDB.heavyThoriumId then
        local item = tonumber(msg:match("^N:(%d+):"))
        if item and not self:IndiceColeta()[item] and EhHeavy(item) then self:RegistrarHeavyThorium(item) end
    end
    return antigoAddon(self, prefixo, msg, ...)
end

local antigoLoginHeavy = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLoginHeavy then antigoLoginHeavy(self, ...) end
    if GPSProfissaoDB.heavyThoriumId then self:RegistrarHeavyThorium(GPSProfissaoDB.heavyThoriumId) end
end
