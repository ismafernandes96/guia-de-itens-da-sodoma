-- GPS de Profissão: inventário (bolsa + banco) e finanças da rota
-- 1) Guarda o conteúdo do banco toda vez que você o abre (fica salvo entre sessões).
-- 2) GPS:Quantidade(id) = bolsa + banco, usado na rota, no guia e nos conselhos.
-- 3) Calcula quanto custa terminar a rota e, se faltar ouro, o que vender (bolsa e banco).

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

local CORTE_LEILAO = 0.95

----------------------------------------------------------------------
-- Containers do banco (cliente clássico e moderno)
----------------------------------------------------------------------

local function ContainersDoBanco()
    local lista, visto = {}, {}
    local function add(b)
        if b and not visto[b] then visto[b] = true; table.insert(lista, b) end
    end
    local E = Enum and Enum.BagIndex
    add((E and E.Bank) or BANK_CONTAINER or -1)
    if E then
        for i = 1, 7 do add(E["BankBag_" .. i]) end
        for i = 1, 6 do add(E["CharacterBankTab_" .. i]) end
    end
    local primeira = (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) + 1
    for i = primeira, primeira + (NUM_BANKBAGSLOTS or 6) - 1 do add(i) end
    return lista
end

local function Char()
    GPSProfissaoChar = GPSProfissaoChar or {}
    return GPSProfissaoChar
end

function GPS:LerBanco()
    if not self.bancoAberto or not self.LerContainers then return end
    local ok, todos = pcall(self.LerContainers, ContainersDoBanco(), true)
    local ok2, livres = pcall(self.LerContainers, ContainersDoBanco(), false)
    if not ok or not ok2 then return end
    local c = Char()
    c.banco, c.bancoLivre, c.bancoEm = todos, livres, time()
end

function GPS:BancoConhecido()
    return Char().bancoEm ~= nil
end

-- Quantos você tem: bolsa (ao vivo) + banco (ao vivo se aberto, senão a última foto)
function GPS:Quantidade(id)
    if not id then return 0 end
    local bolsa = GetItemCount(id, false) or 0
    local banco = (Char().banco or {})[id] or 0
    local nativo = GetItemCount(id, true) or 0  -- o cliente às vezes já sabe do banco
    return math.max(bolsa + banco, nativo)
end

function GPS:QuantidadeNoBanco(id)
    return (Char().banco or {})[id] or 0
end

-- { [id] = { bolsa = n, banco = m } } só com itens que dá para vender (não vinculados)
function GPS:ItensDoPersonagem()
    local res = {}
    for id, n in pairs(self.ItensNasBolsas and self.ItensNasBolsas() or {}) do
        res[id] = { bolsa = n, banco = 0 }
    end
    for id, n in pairs(Char().bancoLivre or {}) do
        res[id] = res[id] or { bolsa = 0, banco = 0 }
        res[id].banco = n
    end
    return res
end

----------------------------------------------------------------------
-- Eventos do banco
----------------------------------------------------------------------

function GPS:BANKFRAME_OPENED()
    self.bancoAberto = true
    self:LerBanco()
    self:Atualizar()
end

function GPS:BANKFRAME_CLOSED()
    -- não relê aqui: com o banco fechado o jogo pode devolver slots vazios
    self.bancoAberto = false
    self:Atualizar()
end

function GPS:PLAYERBANKSLOTS_CHANGED()
    self:LerBanco()
    self:Atualizar()
end

function GPS:BAG_UPDATE_DELAYED()
    if self.InvalidarVendas then self:InvalidarVendas() end
    if self.InvalidarFazerHoje then self:InvalidarFazerHoje() end
    if self.LimparCacheDica then self:LimparCacheDica() end
    if self.bancoAberto then self:LerBanco() end
    self:Atualizar()
end

local function Tipo(nome, padrao)
    return (Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType[nome]) or padrao
end

function GPS:PLAYER_INTERACTION_MANAGER_FRAME_SHOW(tipo)
    if tipo == Tipo("Banker") then self:BANKFRAME_OPENED() end
    if tipo == Tipo("Auctioneer", 21) and not self.leilaoAberto then self:AUCTION_HOUSE_SHOW() end
end

function GPS:PLAYER_INTERACTION_MANAGER_FRAME_HIDE(tipo)
    if tipo == Tipo("Banker") and self.bancoAberto then self:BANKFRAME_CLOSED() end
    if tipo == Tipo("Auctioneer", 21) and self.leilaoAberto then self:AUCTION_HOUSE_CLOSED() end
end

for _, ev in ipairs({ "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED",
    "PLAYER_INTERACTION_MANAGER_FRAME_SHOW", "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" }) do
    pcall(GPS.eventos.RegisterEvent, GPS.eventos, ev)
end

----------------------------------------------------------------------
-- O que vender (bolsa + banco), guardando o que as rotas ainda usam
----------------------------------------------------------------------

-- Quanto as rotas ainda usam de cada item (guardado por 5 s: esta conta é pesada)
local cachePrecisa, cachePrecisaEm = {}, 0
local function PrecisaNasRotas(id)
    if GetTime() - cachePrecisaEm > 5 then wipe(cachePrecisa); cachePrecisaEm = GetTime() end
    if cachePrecisa[id] then return cachePrecisa[id] end
    local total = 0
    for _, u in ipairs(GPS.UsoNasRotas and GPS:UsoNasRotas(id) or {}) do total = total + (u.precisa or 0) end
    cachePrecisa[id] = total
    return total
end

-- Regras do "Vender hoje" (só entra o que dá lucro com certeza):
-- 1) Preço de um scan recente (até 8 h). Média, Auctionator ou scan antigo não valem.
-- 2) Preço de venda = o anúncio mais barato de agora menos 1 cobre (para vender de verdade).
-- 3) Já descontados os 5% do leilão e o depósito (que você perde se não vender),
--    tem que render mais do que vender no vendedor.
-- 4) Separa por origem: dropado/criado (custo zero) sempre pode; comprado só se o leilão
--    pagar mais do que você pagou; sem origem conhecida, mais do que o vendedor cobra.
-- 5) Se o preço está 25% ou mais abaixo do normal, espera (não vende na baixa).
-- 6) O que as suas rotas de profissão ainda usam fica guardado.
local FRESCO = 8 * 3600
local BAIXA = 0.75

-- Depósito do leilão, em fração do preço do vendedor: 12 h = 15%, 24 h = 30%, 48 h = 60%.
-- Ele VOLTA quando o item vende; só é perdido se o anúncio expirar. Antes o addon descontava sempre
-- o de 48 h, e itens que valem pouco mais que o vendedor (muitos BoE) sumiam da lista.
local DEPOSITO_DURACAO = { [3] = 0.60, [2] = 0.30, [1] = 0.15 }
local HORAS_DURACAO = { [3] = 48, [2] = 24, [1] = 12 }
-- Escolhe a duração mais longa em que, mesmo perdendo o depósito, o leilão ainda paga mais que o
-- vendedor. Devolve: duração (1/2/3), líquido por unidade, depósito por unidade, arriscado.
-- "arriscado" = só compensa se vender (anuncia por 12 h). nil = o vendedor paga mais.
function GPS:EscolherDuracao(preco, venda)
    venda = venda or 0
    local recebe = math.floor(preco * 0.95)
    for d = 3, 1, -1 do
        local dep = math.max(1, math.floor(venda * DEPOSITO_DURACAO[d]))
        if recebe - dep > venda then return d, recebe - dep, dep, false end
    end
    if recebe > venda then
        local dep = math.max(1, math.floor(venda * DEPOSITO_DURACAO[1]))
        return 1, recebe - dep, dep, true
    end
end
function GPS:HorasDaDuracao(d) return HORAS_DURACAO[d] or 48 end
-- Líquido do leilão por unidade (já com a taxa e o depósito da duração escolhida).
-- Quando o vendedor paga mais, devolve um valor abaixo do vendedor (conta com o depósito de 48 h).
function GPS:LiquidoLeilao(unit, venda)
    local d, liq = self:EscolherDuracao(unit, venda)
    if d then return liq end
    return math.floor(unit * 0.95) - math.max(1, math.floor((venda or 0) * 0.60))
end

function GPS:PrecoDeVendaSeguro(id)
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    if not p or not p.min or not p.t then return nil, "sem scan" end
    if self:Agora() - p.t > FRESCO then return nil, "scan antigo" end
    -- só vale o preço do ÚLTIMO scan (ou mais novo que ele). Item que não apareceu no scan
    -- de agora não usa o preço de um scan anterior.
    local ultimo = GPSProfissaoDB.ultimoScan
    if ultimo and p.t < ultimo then return nil, "não apareceu no último scan" end
    local unit = math.min(p.min, p.b or p.min) - 1
    if unit <= 0 then return nil, "sem scan" end
    return unit
end

-- A lista é guardada por 2 s (abas, tabela e painel pedem várias vezes seguidas)
local cacheVendas, cacheVendasEm = nil, 0
function GPS:InvalidarVendas() cacheVendas = nil end
function GPS:VersaoVendas() return cacheVendas end -- muda (outra tabela) sempre que recalcula
function GPS:VendasDoInventario(n)
    -- recalcula quando algo muda (bolsa, scan, preços da rede, anúncio) ou a cada 30 s
    if not cacheVendas or GetTime() - cacheVendasEm > 30 then
        cacheVendas, cacheVendasEm = self:CalcularVendas(), GetTime()
    end
    local lista = cacheVendas
    if not n then return lista end
    local res = {}
    for i = 1, math.min(n, #lista) do res[i] = lista[i] end
    return res
end

-- Quanto as rotas ainda usam deste item (para outros arquivos, ex.: venda automática no vendedor)
function GPS:ReservaDasRotas(id) return PrecisaNasRotas(id) end

-- Ferramentas de profissão: você usa de novo na próxima criação/coleta, nunca entram para vender
local FERRAMENTAS = {
    [5956] = true,  -- Blacksmith Hammer
    [2901] = true,  -- Mining Pick
    [7005] = true,  -- Skinning Knife
    [6219] = true,  -- Arclight Spanner
    [10498] = true, -- Gyromatic Micro-Adjustor
    [9149] = true,  -- Philosopher's Stone
    [6218] = true, [6339] = true, [11130] = true, [11145] = true, [16207] = true, -- Runed Rods (encantamento)
    [6256] = true, [6365] = true, [6366] = true, [6367] = true, [12225] = true, [19022] = true, [19970] = true, -- varas de pesca
    [4471] = true,  -- Flint and Tinder
    [20815] = true, -- Jeweler's Kit
    [756] = true, [778] = true, [1819] = true, [1893] = true, [1959] = true, [2756] = true, -- picaretas antigas
}

-- Itens de missão (a não ser as ordens de artesão, que têm conselho próprio)
local naoVende = {}
local function ItemDeMissao(id)
    if naoVende[id] ~= nil then return naoVende[id] end
    local classe = select(6, (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(id))
    local res = classe == 12 -- missão
    if not res and GPS.LinhasDaDicaDoItem then
        for _, l in ipairs(GPS:LinhasDaDicaDoItem(id)) do
            if l == ITEM_STARTS_QUEST or l == "This Item Begins a Quest" then res = true break end
        end
    end
    if res and GPS.Ordem and GPS:Ordem(id) then res = false end
    naoVende[id] = res
    return res
end

-- Equipamento (arma/armadura que se veste)
local function EhEquipamento(id)
    local _, _, _, local_, _, classe = (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(id)
    return (classe == 2 or classe == 4) and local_ and local_ ~= "" and local_ ~= "INVTYPE_NON_EQUIP_IGNORE"
        and local_ ~= "INVTYPE_BAG" and local_ ~= "INVTYPE_TABARD" and local_ ~= "INVTYPE_BODY"
end
GPS.EhEquipamento = function(_, id) return EhEquipamento(id) end

local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
    INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
    INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
    INVTYPE_WEAPON = { 16, 17 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_SHIELD = { 17 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_RELIC = { 18 },
}
local NivelDoItem = (C_Item and C_Item.GetDetailedItemLevelInfo) or GetDetailedItemLevelInfo

-- Pode ser melhor que o que você está usando? (você consegue usar e o nível do item é maior
-- que o do item equipado no mesmo lugar, ou o lugar está vazio). Devolve o motivo, ou nil se é downgrade.
-- O jogo pinta de vermelho na dica o que você não pode usar (tipo de arma/armadura, classe).
-- Nível exigido em vermelho não conta: isso só quer dizer "mais tarde".
local function NaoPodeUsar(id)
    local info = C_TooltipInfo and C_TooltipInfo.GetItemByID and C_TooltipInfo.GetItemByID(id)
    if not info or not info.lines then return false end
    for i, l in ipairs(info.lines) do
        local c = l.leftColor
        local r, g, b = c and c.r, c and c.g, c and c.b
        if i > 1 and r and r > 0.9 and g < 0.2 and b < 0.2 then
            local t = l.leftText or ""
            if not t:find("%d") then return true end -- "Dagger", "Plate", "Classes: ..." (sem número de nível)
        end
        local c2 = l.rightColor
        if c2 and c2.r > 0.9 and c2.g < 0.2 and c2.b < 0.2 and l.rightText and not l.rightText:find("%d") then return true end
    end
    return false
end

function GPS:PodeSerMelhoria(id)
    local _, _, _, local_ = (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(id)
    local slots = SLOTS[local_ or ""]
    if not slots then return nil end
    if C_PlayerInfo and C_PlayerInfo.CanUseItem and not C_PlayerInfo.CanUseItem(id) then return nil end
    if NaoPodeUsar(id) then return nil end
    -- arma de uma mão / mão secundária com uma arma de duas mãos equipada: compara com ela
    -- (o lugar da mão secundária "vazio" não quer dizer que falta algo)
    local link2H = GetInventoryItemLink("player", 16)
    local doisMaos = link2H and select(9, (C_Item and C_Item.GetItemInfo or GetItemInfo)(link2H)) == "INVTYPE_2HWEAPON"
    if doisMaos and (local_ == "INVTYPE_WEAPON" or local_ == "INVTYPE_WEAPONOFFHAND" or local_ == "INVTYPE_SHIELD"
        or local_ == "INVTYPE_HOLDABLE" or local_ == "INVTYPE_WEAPONMAINHAND") then
        slots = { 16 }
    end
    local nivel = NivelDoItem and NivelDoItem(id)
    if not nivel then return nil end
    local pior
    for _, slot in ipairs(slots) do
        local link = GetInventoryItemLink("player", slot)
        if not link then return "o lugar dele está vazio no seu personagem" end
        local n = NivelDoItem(link) or 0
        if not pior or n < pior then pior = n end
    end
    if pior and nivel > pior then
        return string.format("nível %d, maior que o seu equipado (%d): pode ser melhoria", nivel, pior)
    end
end

-- Link da primeira unidade sem vínculo deste item na bolsa (para achar a variação dele)
local function LinkNaBolsa(id)
    if not (C_Container and C_Container.GetContainerItemInfo) then return nil end
    for bolsa = 0, 4 do
        for slot = 1, (C_Container.GetContainerNumSlots(bolsa) or 0) do
            local i = C_Container.GetContainerItemInfo(bolsa, slot)
            if i and i.itemID == id and not i.isBound then return i.hyperlink end
        end
    end
end
GPS.LinkNaBolsa = function(_, id) return LinkNaBolsa(id) end

-- Preço da MESMA variação (sufixo) no último scan:
--   unit, nil      = tem anúncio dela (preço do anúncio mais barato - 1c)
--   nil, "outra"   = o item está no leilão, mas só com outro sufixo
--   nil, "fora"    = nenhum anúncio desta variação
--   nil, nil       = item sem sufixo (vale o preço pelo ID)
function GPS:PrecoDaVariacao(id)
    local chave = self.Variacao and self:Variacao(LinkNaBolsa(id))
    if not chave then return nil, nil end
    local v = GPSProfissaoDB.precosVar and GPSProfissaoDB.precosVar[chave]
    local ultimo = GPSProfissaoDB.ultimoScan
    if v and v.t and ultimo and v.t >= ultimo and v.min > 1 then return v.min - 1, nil end
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    if p and p.t and ultimo and p.t >= ultimo then return nil, "outra" end
    return nil, "fora"
end

-- Último preço REAL em que esta peça apareceu à venda (scans anteriores), ou nil
function GPS:UltimoPrecoReal(id)
    local chave = self.Variacao and self:Variacao(LinkNaBolsa(id))
    local v = chave and GPSProfissaoDB.precosVar and GPSProfissaoDB.precosVar[chave]
    if v and v.min then return v.min, v.t end
    if chave then return nil end -- com sufixo: outra variação não serve
    local p = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
    if p and p.min and not p.meu then return p.min, p.t end
end

-- Tem pelo menos um na bolsa que NÃO está vinculado (dá para anunciar)?
function GPS:TemSemVinculo(id)
    if not (C_Container and C_Container.GetContainerItemInfo) then return true end
    local achou = false
    for bolsa = 0, 4 do
        for slot = 1, (C_Container.GetContainerNumSlots(bolsa) or 0) do
            local i = C_Container.GetContainerItemInfo(bolsa, slot)
            if i and i.itemID == id then
                achou = true
                if not i.isBound then return true end
            end
        end
    end
    return not achou -- só no banco: não dá para saber aqui, deixa passar
end

function GPS:NuncaVender(id)
    return FERRAMENTAS[id] or ItemDeMissao(id)
end

function GPS:CalcularVendas()
    local lista, fora = {}, {}
    for id, q in pairs(self:ItensDoPersonagem()) do
      local equip = EhEquipamento(id)
      local melhoria = equip and self:PodeSerMelhoria(id)
      if equip and not self:TemSemVinculo(id) then
          -- vinculado: não vai para o leilão (o vendedor ou a desmontagem cuidam disso)
      elseif not self:NuncaVender(id) then
        -- (item que pode ser melhoria para você continua na lista, só com um aviso)
        local qtd = q.bolsa + q.banco
        local _, _, qualidade, _, _, _, _, _, _, _, venda = GetItemInfo(id)
        venda = venda or 0
        local sobra = qtd - PrecisaNasRotas(id)
        if sobra > 0 then
            local doBanco = math.max(0, sobra - q.bolsa)
            local vendedor = venda * sobra
            local item = { id = id, qtd = sobra, vendedor = vendedor, banco = doBanco, bolsa = sobra - doBanco,
                melhoria = melhoria or nil }
            local unit, motivo = self:PrecoDeVendaSeguro(id)
            -- Equipamento com sufixo ("of the Eagle"): o preço é o da MESMA variação no leilão
            local scanNovo = GPSProfissaoDB.ultimoScan and self:Agora() - GPSProfissaoDB.ultimoScan <= FRESCO
            if equip and scanNovo then
                local vUnit, vEstado = self:PrecoDaVariacao(id)
                if vUnit then unit, motivo = vUnit, nil
                elseif vEstado == "outra" and unit then
                    item.incerto = "no leilão só tem esta peça com outro sufixo"
                end
            end
            if unit and GPSProfissaoDB.precos[id] and GPSProfissaoDB.precos[id].meu then
                item.incerto = item.incerto or "o único anúncio no leilão é o seu"
            end
            -- Não está no leilão: ninguém anunciou este item no último scan (comum com BoE).
            -- Itens verdes ou melhores e equipamentos entram na lista mesmo assim, SEM preço inventado:
            -- o painel avisa e você digita o preço (vem preenchido com o último preço real, se houver).
            if not unit and scanNovo and (motivo == "sem scan" or motivo == "não apareceu no último scan")
                and ((qualidade or 0) >= 2 or equip) and (not equip or self:TemSemVinculo(id)) then
                item.onde, item.fora = "leilao", true
                item.ultimoReal = self:UltimoPrecoReal(id)
                item.leilao, item.valor, item.ganho = 0, 0, 0
                table.insert(lista, item)
                motivo = false
            end
            if unit then
                local recebeUnit = math.floor(unit * CORTE_LEILAO)
                -- depósito: escolhe a duração do anúncio que compensa (ver EscolherDuracao)
                local duracao, liq, depositoUnit, arriscado = self:EscolherDuracao(unit, venda)
                local liquidoUnit = liq or (recebeUnit - math.max(1, math.floor(venda * 0.15)))
                item.duracao = duracao
                if arriscado then
                    item.incerto = item.incerto or string.format(
                        "só compensa se vender: anúncio de 12 h, depósito de %s que você perde se não vender (o vendedor paga %s)",
                        self:Ouro(depositoUnit), self:Ouro(venda))
                end
                local normal = self.PrecoNormal and self:PrecoNormal(id)
                local precoVendedor = self.PrecoDeCompra and self:PrecoDeCompra(id)
                if not duracao then
                    motivo = nil -- o vendedor paga igual ou mais: cai na regra dos itens cinza abaixo
                elseif normal and unit < normal * BAIXA then
                    motivo = "preço abaixo do normal, espere subir"
                else
                    -- Separa por origem. O que as rotas usam sai primeiro dos comprados.
                    local o = self.OrigemDoItem and self:OrigemDoItem(id)
                        or { gratis = 0, comprado = 0, desconhecido = qtd, tem = qtd }
                    local comp, cria, desc, gratis = o.comprado, o.criado or 0, o.desconhecido, o.gratis
                    local reserva = qtd - sobra
                    local function Tirar(n) local t = math.min(n, reserva); reserva = reserva - t; return n - t end
                    comp = Tirar(comp); cria = Tirar(cria); desc = Tirar(desc); gratis = Tirar(gratis)
                    -- não passa do que dá para vender (itens vinculados ficam de fora)
                    local excesso = comp + cria + desc + gratis - sobra
                    local function Cortar(n) local t = math.min(n, math.max(0, excesso)); excesso = excesso - t; return n - t end
                    comp = Cortar(comp); desc = Cortar(desc); cria = Cortar(cria); gratis = Cortar(gratis)

                    -- Comprado: só se o leilão pagar mais do que você pagou
                    local custoComp = o.custoUnit or precoVendedor
                    local okComp = comp > 0 and (not custoComp or liquidoUnit > custoComp)
                    -- Criado: só se o leilão pagar mais do que os materiais valiam
                    local custoCria = o.custoCriado or 0
                    local okCria = cria > 0 and liquidoUnit > custoCria
                    -- Sem origem conhecida (itens de antes do addon anotar, correio, troca):
                    --   vendido por vendedor -> tem que passar o preço do vendedor;
                    --   conhecido como drop/coleta (seu ou da rede) -> conta como de graça;
                    --   nenhum dos dois -> pode ter sido comprado no leilão: fica de fora.
                    local dropavel = self.ItemDropavel and self:ItemDropavel(id)
                    local okDesc, motivoDesc = false, nil
                    if desc > 0 then
                        if precoVendedor then
                            okDesc = liquidoUnit > precoVendedor
                            motivoDesc = string.format("%d sem origem conhecida: o vendedor vende por %s, o leilão paga %s",
                                desc, self:Ouro(precoVendedor), self:Ouro(recebeUnit))
                        elseif dropavel or EhEquipamento(id) or not (self.JaComprou and self:JaComprou(id)) then
                            -- Sem origem, mas o addon nunca viu você comprar este item (nem no vendedor nem
                            -- no leilão): é drop, coleta, baú, presente ou veio de outro personagem.
                            -- Equipamento sem origem (BoE da bolsa) também é quase sempre drop.
                            okDesc = true
                        else
                            motivoDesc = string.format("%d sem origem conhecida e você já comprou este item antes: pode ter custado mais", desc)
                        end
                    end
                    local vGratis = gratis
                    local vComp = okComp and comp or 0
                    local vCria = okCria and cria or 0
                    local vDesc = okDesc and desc or 0
                    local vender = vGratis + vComp + vCria + vDesc

                    -- O que ficou de fora para não dar prejuízo
                    if comp > 0 and not okComp then
                        table.insert(fora, { id = id, motivo = string.format("%d comprado%s: pagou %s, o leilão paga %s",
                            comp, comp > 1 and "s" or "", self:Ouro(custoComp), self:Ouro(recebeUnit)) })
                    end
                    if cria > 0 and not okCria then
                        table.insert(fora, { id = id, motivo = string.format("%d criado%s: os materiais valem %s, o leilão paga %s",
                            cria, cria > 1 and "s" or "", self:Ouro(custoCria), self:Ouro(recebeUnit)) })
                    end
                    if desc > 0 and not okDesc and motivoDesc then
                        table.insert(fora, { id = id, motivo = motivoDesc })
                    end

                    -- Voltou do leilão sem vender há pouco (expirou): ninguém comprou por esse preço.
                    -- Só volta para a lista quando os scans mostrarem que esse item está vendendo.
                    -- Voltou do leilão sem vender: continua na lista (o anúncio novo sai 1c abaixo do
                    -- mais barato de agora, que é o que faz vender); só avisa na linha.
                    local enc = self.Encalhou and self:Encalhou(id, 48)
                    if vender > 0 then
                        local doBancoV = math.min(item.banco, vender)
                        item.qtd, item.banco, item.bolsa = vender, doBancoV, vender - doBancoV
                        item.vendedor = venda * vender
                        item.onde, item.unit = "leilao", unit
                        item.leilao = recebeUnit * vender
                        item.valor = item.leilao
                        item.gratis, item.comprados, item.criados, item.desconhecidos = vGratis, vComp, vCria, vDesc
                        -- ganho: o que é de graça rende tudo; o resto rende o que passa do custo
                        item.ganho = recebeUnit * vGratis + (recebeUnit - (custoComp or 0)) * vComp
                            + (recebeUnit - custoCria) * vCria + (recebeUnit - (precoVendedor or 0)) * vDesc
                        item.custo = (vComp > 0 and custoComp) or (vCria > 0 and custoCria > 0 and custoCria)
                            or (vDesc > 0 and precoVendedor) or nil
                        item.alta = self.EmAlta and self:EmAlta(id)
                        item.origemTexto = self.TextoOrigem and self:TextoOrigem(o)
                        item.encalhou = enc
                        -- Vale mais transformar? (ex.: Coarse Stone -> Coarse Grinding Stone)
                        -- As unidades que viram item saem da linha do reagente cru; o resto continua à venda cru.
                        local plano = self.PlanoDeTransformar and self:PlanoDeTransformar(id, vender, recebeUnit)
                        if plano then
                            local custoMedio = vender > 0 and (item.ganho and (recebeUnit * vender - item.ganho) / vender) or 0
                            table.insert(lista, {
                                id = plano.produto, criar = plano, qtd = plano.gera, banco = 0, bolsa = 0,
                                onde = "criar", unit = plano.recebeUnit,
                                -- dinheiro no bolso: o que o produto rende menos o que falta comprar
                                valor = plano.recebe - plano.custoComprar, leilao = plano.recebe,
                                ganho = plano.recebe - plano.custoOutros - math.floor(custoMedio * plano.usa),
                                alta = self.EmAlta and self:EmAlta(plano.produto),
                            })
                            local resto = vender - plano.usa
                            if resto > 0 then
                                local f = resto / vender
                                item.qtd = resto
                                item.banco = math.min(item.banco, resto)
                                item.bolsa = resto - item.banco
                                item.vendedor = venda * resto
                                item.leilao = recebeUnit * resto
                                item.valor = item.leilao
                                item.ganho = math.floor(item.ganho * f)
                                item.reservadoCriar = plano.usa
                                table.insert(lista, item)
                            end
                        else
                            table.insert(lista, item)
                        end
                        motivo = false
                    elseif not (comp > 0 or desc > 0 or cria > 0) then
                        motivo = nil
                    else
                        motivo = "registrado acima" -- já foi para a lista "de fora"
                    end
                end
            end
            if motivo ~= false then
                if qualidade == 0 and vendedor > 0 then
                    -- itens cinza: vender no vendedor é sempre lucro
                    item.onde, item.valor, item.leilao = "vendedor", vendedor, 0
                    table.insert(lista, item)
                elseif motivo and motivo ~= "sem scan" and motivo ~= "scan antigo" and motivo ~= "registrado acima" then
                    table.insert(fora, { id = id, motivo = motivo })
                end
            end
        end
      end
    end
    -- Ordens de artesão (Craftsman's Writ): decide pela avaliação própria (vender x completar x reputação)
    if self.Ordem and self.AvaliarOrdem then
        local function EhOrdem(id) return self:Ordem(id) ~= nil end
        for i = #lista, 1, -1 do if EhOrdem(lista[i].id) then table.remove(lista, i) end end
        for i = #fora, 1, -1 do if EhOrdem(fora[i].id) then table.remove(fora, i) end end
        for id, q in pairs(self:ItensDoPersonagem()) do
            local r = EhOrdem(id) and self:AvaliarOrdem(id)
            if r then
                local qtd = q.bolsa + q.banco
                local unitOrdem = self:PrecoDeVendaSeguro(id) -- só com preço do último scan
                if r.conselho == "vender" and r.vender and r.vender > 0 and unitOrdem then
                    local unit = unitOrdem
                    table.insert(lista, { id = id, qtd = qtd, banco = q.banco, bolsa = q.bolsa, vendedor = 0,
                        onde = "leilao", unit = unit, leilao = r.vender * qtd, valor = r.vender * qtd, ganho = r.vender * qtd,
                        gratis = qtd, comprados = 0, criados = 0, desconhecidos = 0, origemTexto = "ordem de artesão" })
                elseif r.conselho == "completar" then
                    table.insert(fora, { id = id, motivo = string.format("vale mais completar: %s%s e %d de reputação",
                        r.ganhoCompletar >= 0 and "+" or "-", self:Ouro(math.abs(r.ganhoCompletar)), r.rep) })
                elseif r.conselho == "reputacao" then
                    table.insert(fora, { id = id, motivo = string.format("ninguém vende no leilão; completar custa %s e dá %d de reputação",
                        self:Ouro(math.max(0, -r.ganhoCompletar)), r.rep) })
                end
            end
        end
    end
    table.sort(lista, function(a, b)
        if (a.alta and true or false) ~= (b.alta and true or false) then return a.alta and true or false end
        return a.valor > b.valor
    end)
    self.vendasDeFora = fora
    return lista
end

-- Quanto dá para juntar vendendo o que sobra
function GPS:ValorVendavel()
    local total, doBanco = 0, 0
    for _, it in ipairs(self:VendasDoInventario()) do
        total = total + it.valor
        if it.banco > 0 then doBanco = doBanco + math.floor(it.valor * it.banco / it.qtd) end
    end
    return total, doBanco
end

----------------------------------------------------------------------
-- Finanças: quanto custa terminar a rota com o que você já tem
----------------------------------------------------------------------

-- Minérios que você tem e que viram esta barra
local function TemContandoMinerio(id)
    local tem = GPS:Quantidade(id)
    for minerio, barra in pairs(GPS.FUNDIR or {}) do
        if barra == id then tem = tem + GPS:Quantidade(minerio) end
    end
    return tem
end

local function PrecoDeCompra(def, id)
    local preco = GPS:Preco(id)
    if preco then return preco, "leilao" end
    if def.suprimentos and def.suprimentos[id] then
        local venda = select(11, GetItemInfo(id))
        if venda and venda > 0 then return venda * 4, "vendedor" end  -- vendedor cobra ~4x
    end
    return nil
end

function GPS:FinancasDaRota(chave)
    local def = chave and self.profissoes[chave]
    if not def then return nil end
    local skills = self:LerSkills()
    local idx = self:EtapaAtual(chave, skills)
    local res = { custo = 0, semPreco = 0, falta = {}, ouro = GetMoney() or 0, temTudo = true }
    if not idx then return res end

    local precisa, nomes = {}, {}
    for i = idx, #def.etapas do
        local e = def.etapas[i]
        if e.tipo == "craftar" then
            local crafts = (i == idx) and self:CraftsRestantes(e, skills[chave]) or (e.qtd or 0)
            for _, r in ipairs(e.reagentes or {}) do
                precisa[r.id] = (precisa[r.id] or 0) + r.qtd * crafts
                nomes[r.id] = r.nome
            end
        elseif e.tipo == "treinar" and e.guia and e.guia.itens then
            for _, it in ipairs(e.guia.itens) do
                precisa[it.id] = (precisa[it.id] or 0) + it.qtd
                nomes[it.id] = it.nome
            end
        end
    end

    for id, qtd in pairs(precisa) do
        local falta = qtd - TemContandoMinerio(id)
        if falta > 0 then
            res.temTudo = false
            local unit, fonte = PrecoDeCompra(def, id)
            local item = { id = id, nome = nomes[id], qtd = falta, unit = unit, fonte = fonte }
            if unit then
                item.total = unit * falta
                res.custo = res.custo + item.total
            else
                res.semPreco = res.semPreco + 1
            end
            table.insert(res.falta, item)
        end
    end
    table.sort(res.falta, function(a, b) return (a.total or 0) > (b.total or 0) end)
    return res
end

-- Texto curto para o painel (nil se não houver nada a dizer)
function GPS:TextoFinancas(chave)
    local f = self:FinancasDaRota(chave)
    if not f then return nil end
    local linhas, faltaOuro = {}, false
    if f.temTudo then
        table.insert(linhas, "|cff4dff66Você já tem todo o material da rota|r (bolsa + banco).")
    elseif f.custo > 0 then
        table.insert(linhas, string.format("Comprar o que falta até o fim: ~%s  |cff999999•|r  Você tem %s",
            self:Ouro(f.custo), self:Ouro(f.ouro)))
        if f.ouro < f.custo then
            faltaOuro = true
            local total, doBanco = self:ValorVendavel()
            local txt = string.format("|cffff6655Faltam ~%s.|r", self:Ouro(f.custo - f.ouro))
            if total > 0 then
                txt = txt .. string.format(" Vendendo o que sobra você junta ~%s", self:Ouro(total))
                if doBanco > 0 then txt = txt .. string.format(" (|cff66bbff%s está no banco|r)", self:Ouro(doBanco)) end
                txt = txt .. "."
            end
            table.insert(linhas, txt)
        end
    end
    if f.semPreco > 0 then
        table.insert(linhas, string.format("|cff999999%d material(is) sem preço — faça um scan.|r", f.semPreco))
    end
    if not self:BancoConhecido() then
        table.insert(linhas, "|cff999999Abra o banco uma vez para eu contar o que está lá.|r")
    end
    if #linhas == 0 then return nil end
    return table.concat(linhas, "\n"), faltaOuro
end
