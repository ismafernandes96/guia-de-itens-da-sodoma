-- Guia de Itens da Sodoma: de onde veio cada item (dropado, criado, comprado)
-- Um item dropado de um monstro não custou nada: vender é lucro puro.
-- Um item comprado no vendedor só dá lucro se o leilão pagar mais do que você pagou.
-- Itens que você já tinha antes desta versão (ou vieram por correio/troca) ficam como "origem desconhecida".

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo -- no Forever a função global não existe

local function Registros()
    GPSProfissaoChar = GPSProfissaoChar or {}
    GPSProfissaoChar.origem = GPSProfissaoChar.origem or {}
    return GPSProfissaoChar.origem
end

-- r = { d = dropados, c = criados, p = comprados (vendedor ou leilão), custo = total pago,
--       cc = valor dos materiais dos criados, j = recebidos de outro jogador (correio) }
local function Registro(id)
    local R = Registros()
    R[id] = R[id] or { d = 0, c = 0, p = 0, custo = 0, cc = 0, j = 0 }
    R[id].cc = R[id].cc or 0
    R[id].j = R[id].j or 0
    return R[id]
end

-- Correção única: até a 1.35.5 tudo que você CRIAVA era anotado como "dropado".
-- Itens que você sabe fazer (receitas da sua profissão) e estão como dropados passam a "criados".
local function CorrigirCriadosAntigos()
    if (GPSProfissaoChar.origemVersao or 0) >= 2 then return end
    if not GPS.SeiFazer then return end
    local mudou = 0
    for id, r in pairs(Registros()) do
        if (r.d or 0) > 0 and GPS:SeiFazer(id) then
            local a = GPS.AnalisarReceita and GPS:AnalisarReceita(id)
            local custo = a and not a.faltaPreco and a.custo or 0
            r.c, r.cc, r.d = (r.c or 0) + r.d, (r.cc or 0) + custo * r.d, 0
            mudou = mudou + 1
        end
    end
    GPSProfissaoChar.origemVersao = 2
    if mudou > 0 and GPS.InvalidarVendas then GPS:InvalidarVendas() end
end

-- Quanto valiam os materiais de uma criação (preenchido por Conhecimento.lua)
GPS.custoCriacao = GPS.custoCriacao or {}

----------------------------------------------------------------------
-- Entradas
----------------------------------------------------------------------

-- Transforma o texto do jogo ("You create: %sx%d.") em padrão de busca.
-- (Até a 1.35.5 o "%" não era protegido: NENHUM aviso de saque batia e tudo virava "dropado".)
local function Padrao(modelo)
    if not modelo then return nil end
    local p = modelo:gsub("([%%%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
    p = p:gsub("%%%%%d%%%$s", "(.+)"):gsub("%%%%%d%%%$d", "(%%d+)") -- formas "%1$s"
    p = p:gsub("%%%%s", "(.+)"):gsub("%%%%d", "(%%d+)")
    return "^" .. p .. "$"
end
GPS.PadraoDoJogo = Padrao

local TIPOS -- { { padrão, tipo } } montado na primeira vez
local function Tipos()
    if TIPOS then return TIPOS end
    TIPOS = {}
    local lista = {
        { LOOT_ITEM_SELF_MULTIPLE, "d" }, { LOOT_ITEM_SELF, "d" },
        { LOOT_ITEM_CREATED_SELF_MULTIPLE, "c" }, { LOOT_ITEM_CREATED_SELF, "c" },
        { LOOT_ITEM_PUSHED_SELF_MULTIPLE, "e" }, { LOOT_ITEM_PUSHED_SELF, "e" },
    }
    for _, par in ipairs(lista) do
        local p = Padrao(par[1])
        if p then table.insert(TIPOS, { p, par[2] }) end
    end
    return TIPOS
end

-- Compras no vendedor: avisadas por Compras.lua (hook de BuyMerchantItem)
local ultimaCompra = {}
GPS.ultimoCorreio = GPS.ultimoCorreio or {}
-- Itens que este personagem já comprou alguma vez (vendedor ou leilão), para sempre
function GPS:JaComprou(id)
    return GPSProfissaoChar.jaComprou and GPSProfissaoChar.jaComprou[id] or false
end

function GPS:RegistrarCompraOrigem(id, n, custoUnit)
    GPSProfissaoChar.jaComprou = GPSProfissaoChar.jaComprou or {}
    GPSProfissaoChar.jaComprou[id] = true
    local r = Registro(id)
    r.p, r.custo = r.p + n, r.custo + custoUnit * n
    ultimaCompra[id] = GetTime()
end

local antigoLoot = GPS.CHAT_MSG_LOOT
function GPS:CHAT_MSG_LOOT(texto, ...)
    if antigoLoot then antigoLoot(self, texto, ...) end
    if not texto then return end
    local guid = select(11, ...)
    if guid and guid ~= "" and guid ~= UnitGUID("player") then return end
    local id = tonumber(texto:match("|Hitem:(%d+)"))
    if not id then return end
    local tipo, qtd
    for _, par in ipairs(Tipos()) do
        local _, q = texto:match(par[1])
        if texto:match(par[1]) then tipo, qtd = par[2], tonumber(q) or 1 break end
    end
    if not tipo then
        if guid ~= UnitGUID("player") then return end
        tipo, qtd = "d", tonumber(texto:match("x(%d+)")) or 1
    end
    if tipo == "e" then
        -- "Você recebe o item": se acabou de comprar no vendedor, já foi contado; senão é recompensa (de graça)
        if ultimaCompra[id] and GetTime() - ultimaCompra[id] < 3 then return end
        -- veio do correio (leilão que voltou, compra no leilão, item de outra pessoa): NÃO é drop.
        -- O correio é tratado abaixo (o que voltou do leilão recupera a origem de antes).
        if (GPS.ultimoCorreio[id] and GetTime() - GPS.ultimoCorreio[id] < 10) or (MailFrame and MailFrame:IsShown()) then return end
        tipo = "d"
    end
    local r = Registro(id)
    r[tipo] = r[tipo] + qtd
    if tipo == "c" then
        -- o item criado "custou" o que os materiais valiam (dava para vender os materiais)
        local c = GPS.custoCriacao[id]
        if c and GetTime() - c.t < 120 then r.cc = r.cc + c.unit * qtd end
    end
end

----------------------------------------------------------------------
-- Quanto de cada origem você ainda tem
----------------------------------------------------------------------

-- Quando o total cai (usou, vendeu, destruiu), tira das origens na mesma proporção
local function Conciliar(id, r)
    local tem = GPS:Quantidade(id)
    r.j = r.j or 0
    local soma = r.d + r.c + r.p + r.j
    if soma > tem then
        -- Sem conhecer o banco, a conta pode estar incompleta: escala numa cópia, sem apagar nada
        if not GPS:BancoConhecido() then
            local f = tem / soma
            local c = { d = math.floor(r.d * f), c = math.floor(r.c * f), j = math.floor(r.j * f), custo = 0 }
            c.p = tem - c.d - c.c - c.j
            c.custo = (r.p > 0 and r.custo / r.p or 0) * c.p
            c.cc = (r.c > 0 and (r.cc or 0) / r.c or 0) * c.c
            return c, tem
        end
        if tem <= 0 then
            Registros()[id] = nil
            return nil, 0
        end
        local f = tem / soma
        local custoUnit = r.p > 0 and r.custo / r.p or 0
        local ccUnit = r.c > 0 and (r.cc or 0) / r.c or 0
        r.d = math.floor(r.d * f)
        r.c = math.floor(r.c * f)
        r.j = math.floor(r.j * f)
        r.cc = ccUnit * r.c
        r.p = tem - r.d - r.c - r.j    -- o arredondamento sobra para "comprado" (mais seguro)
        r.custo = custoUnit * r.p
    end
    return r, tem
end

-- { gratis = n, comprado = n, custoUnit = c, desconhecido = n, tem = n }
function GPS:OrigemDoItem(id)
    CorrigirCriadosAntigos()
    local r = Registros()[id]
    local tem
    if r then r, tem = Conciliar(id, r) end
    tem = tem or self:Quantidade(id)
    local o
    if not r then
        o = { gratis = 0, criado = 0, custoCriado = 0, comprado = 0, desconhecido = tem, tem = tem }
    else
        o = {
        gratis = r.d,
        criado = r.c,
        custoCriado = r.c > 0 and math.floor((r.cc or 0) / r.c + 0.5) or 0,
        comprado = r.p,
        custoUnit = r.p > 0 and math.floor(r.custo / r.p + 0.5) or nil,
        desconhecido = math.max(0, tem - r.d - r.c - r.p),
        tem = tem,
        }
        -- recebidos de outro jogador: custo desconhecido (contam como "sem origem" para o lucro)
        o.jogador = math.min(r.j or 0, o.desconhecido)
    end
    -- Sem origem, mas com "<Feito por VOCÊ>" no item: foi você que criou. Custo = materiais da receita.
    -- (um item assinado por você também nunca é drop: corrige anotações antigas erradas)
    local mover = o.desconhecido + o.gratis
    if mover > 0 and self:FeitoPorMim(id) then
        local a = self.AnalisarReceita and self:AnalisarReceita(id)
        local custo = a and not a.faltaPreco and a.custo
        if custo then
            o.custoCriado = math.floor(((o.custoCriado or 0) * o.criado + custo * mover) / (o.criado + mover) + 0.5)
            o.criado = o.criado + mover
            o.desconhecido, o.gratis = 0, 0
            if r and r.d > 0 then r.c, r.cc, r.d = r.c + r.d, (r.cc or 0) + custo * r.d, 0 end -- grava a correção
        else
            -- sem preço dos materiais: não dá para saber se lucra, então não conta como de graça
            o.desconhecido, o.gratis = mover, 0
        end
    end
    return o
end

-- Texto curto: "5 dropados, 20 comprados (7s 20c cada)"
function GPS:TextoOrigem(o)
    local partes = {}
    local drop = o.gratis
    if drop > 0 then table.insert(partes, "|cff4dff66" .. drop .. " dropado" .. (drop > 1 and "s" or "") .. "|r") end
    if (o.criado or 0) > 0 then
        table.insert(partes, "|cff4dff66" .. o.criado .. " criado" .. (o.criado > 1 and "s" or "") .. "|r"
            .. ((o.custoCriado or 0) > 0 and (" (materiais " .. self:Ouro(o.custoCriado) .. " cada)") or ""))
    end
    if o.comprado > 0 then
        table.insert(partes, string.format("|cffffcc33%d comprado%s|r%s", o.comprado, o.comprado > 1 and "s" or "",
            o.custoUnit and (" (" .. self:Ouro(o.custoUnit) .. " cada)") or ""))
    end
    local jog = o.jogador or 0
    if jog > 0 then table.insert(partes, "|cffaaccff" .. jog .. " de outro jogador|r") end
    local semOrigem = o.desconhecido - jog
    if semOrigem > 0 then table.insert(partes, "|cff999999" .. semOrigem .. " sem origem conhecida|r") end
    return table.concat(partes, ", ")
end


----------------------------------------------------------------------
-- "Feito por você": o próprio item diz quem criou (armas, armaduras...)
----------------------------------------------------------------------

local feitoCache = {}
local dica
local function LinhasDoItem(bolsa, slot)
    local linhas = {}
    if C_TooltipInfo and C_TooltipInfo.GetBagItem then
        local info = C_TooltipInfo.GetBagItem(bolsa, slot)
        for _, l in ipairs(info and info.lines or {}) do if l.leftText then table.insert(linhas, l.leftText) end end
        return linhas
    end
    if not dica then
        dica = CreateFrame("GameTooltip", "GPSProfissaoDicaOrigem", UIParent, "GameTooltipTemplate")
    end
    dica:SetOwner(WorldFrame, "ANCHOR_NONE")
    dica:ClearLines()
    dica:SetBagItem(bolsa, slot)
    for i = 1, dica:NumLines() do
        local fs = _G["GPSProfissaoDicaOrigemTextLeft" .. i]
        local t = fs and fs:GetText()
        if t then table.insert(linhas, t) end
    end
    dica:Hide()
    return linhas
end

function GPS:FeitoPorMim(id)
    local c = feitoCache[id]
    if c ~= nil and (c == true or GetTime() - c < 30) then return c == true end
    local res = false
    pcall(function()
        local eu = UnitName("player")
        local alvo = ITEM_CREATED_BY and ITEM_CREATED_BY:format(eu)
        local nSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
        local idDo = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
        for bolsa = 0, 4 do
            for slot = 1, (nSlots(bolsa) or 0) do
                if idDo(bolsa, slot) == id then
                    for _, t in ipairs(LinhasDoItem(bolsa, slot)) do
                        if t == alvo or (t:sub(1, 1) == "<" and t:find(eu, 1, true)) then res = true break end
                    end
                    return
                end
            end
        end
    end)
    feitoCache[id] = res or GetTime()
    return res
end

----------------------------------------------------------------------
-- Leilão: o que você anuncia guarda a origem; se voltar pelo correio, a origem volta junto
----------------------------------------------------------------------

local function NoLeilao()
    GPSProfissaoChar.noLeilao = GPSProfissaoChar.noLeilao or {}
    return GPSProfissaoChar.noLeilao
end

local function Encalhes()
    GPSProfissaoDB.encalhe = GPSProfissaoDB.encalhe or {}
    return GPSProfissaoDB.encalhe
end

-- Voltou do leilão sem vender nas últimas `horas` (padrão 48)? Devolve { t, n } ou nil
function GPS:Encalhou(id, horas)
    local e = Encalhes()[id]
    if e and time() - e.t < (horas or 48) * 3600 then return e end
end

-- Tira n unidades das origens (na proporção) e guarda no "anunciado"
local function AnotarPostagem(id, n)
    if not id or not n or n <= 0 then return end
    local L = NoLeilao()
    local e = L[id] or { c = 0, cc = 0, d = 0, p = 0, custo = 0, n = 0, j = 0 }
    e.j = e.j or 0
    local r = Registros()[id]
    if r then
        r.j = r.j or 0
        local soma = r.d + r.c + r.p + r.j
        local tem = math.max(GPS:Quantidade(id), soma, n)
        local function Parte(x) return math.min(x, math.floor(n * x / tem + 0.5)) end
        local nc, nd, np, nj = Parte(r.c), Parte(r.d), Parte(r.p), Parte(r.j)
        -- se toda a quantidade tem origem conhecida, as partes somam exatamente n
        local alvo = math.min(n, soma)
        if soma >= tem then
            local falta = alvo - (nc + nd + np + nj)
            while falta > 0 do
                if r.c - nc > 0 then nc = nc + 1 elseif r.d - nd > 0 then nd = nd + 1
                elseif r.p - np > 0 then np = np + 1 elseif r.j - nj > 0 then nj = nj + 1 else break end
                falta = falta - 1
            end
        end
        r.j, e.j = r.j - nj, e.j + nj
        local ccUnit = r.c > 0 and (r.cc or 0) / r.c or 0
        local custoUnit = r.p > 0 and r.custo / r.p or 0
        r.c, r.cc = r.c - nc, (r.cc or 0) - ccUnit * nc
        r.d = r.d - nd
        r.p, r.custo = r.p - np, r.custo - custoUnit * np
        e.c, e.cc = e.c + nc, e.cc + ccUnit * nc
        e.d = e.d + nd
        e.p, e.custo = e.p + np, e.custo + custoUnit * np
    end
    e.n, e.t = e.n + n, time()
    L[id] = e
end

-- Voltou do leilão (expirou ou foi cancelado): devolve a origem e anota o encalhe
local function VoltouDoLeilao(id, n, cancelado)
    local L = NoLeilao()
    local e = L[id]
    if e then
        e.j = e.j or 0
        local soma = e.c + e.d + e.p + e.j
        local k = math.min(n, soma)
        if k > 0 then
            local function Parte(x) return math.min(x, math.floor(k * x / soma + 0.5)) end
            local nc, nd, np, nj = Parte(e.c), Parte(e.d), Parte(e.p), Parte(e.j)
            local falta = k - (nc + nd + np + nj)
            while falta > 0 do
                if e.c - nc > 0 then nc = nc + 1 elseif e.d - nd > 0 then nd = nd + 1
                elseif e.p - np > 0 then np = np + 1 elseif e.j - nj > 0 then nj = nj + 1 else break end
                falta = falta - 1
            end
            local r = Registro(id)
            r.j, e.j = r.j + nj, e.j - nj
            local ccUnit = e.c > 0 and e.cc / e.c or 0
            local custoUnit = e.p > 0 and e.custo / e.p or 0
            r.c, r.cc = r.c + nc, r.cc + ccUnit * nc
            r.d = r.d + nd
            r.p, r.custo = r.p + np, r.custo + custoUnit * np
            e.c, e.cc = e.c - nc, e.cc - ccUnit * nc
            e.d = e.d - nd
            e.p, e.custo = e.p - np, e.custo - custoUnit * np
        end
        e.n = e.n - n
        if e.n <= 0 or e.c + e.d + e.p + e.j <= 0 then L[id] = nil end
    end
    if not cancelado then
        local x = Encalhes()[id]
        Encalhes()[id] = { t = time(), n = n + ((x and time() - x.t < 48 * 3600) and x.n or 0) }
    end
    if GPS.InvalidarVendas then GPS:InvalidarVendas() end
    if GPS.InvalidarFazerHoje then GPS:InvalidarFazerHoje() end
end

-- Anúncios: leilão moderno (itens e mercadorias) e antigo
if hooksecurefunc and C_AuctionHouse then
    local function IdDoLocal(loc)
        local ok, id = pcall(function() return C_Item.GetItemID(loc) end)
        return ok and id or nil
    end
    if C_AuctionHouse.PostItem then
        hooksecurefunc(C_AuctionHouse, "PostItem", function(loc, duracao, qtd)
            pcall(AnotarPostagem, IdDoLocal(loc), qtd or 1)
        end)
    end
    if C_AuctionHouse.PostCommodity then
        hooksecurefunc(C_AuctionHouse, "PostCommodity", function(loc, duracao, qtd)
            pcall(AnotarPostagem, IdDoLocal(loc), qtd or 1)
        end)
    end
end
if hooksecurefunc and PostAuction then
    hooksecurefunc("PostAuction", function(lance, arremate, tempo, tamanho, pilhas)
        pcall(function()
            local nome = GetAuctionSellItemInfo()
            local link = nome and select(2, GetItemInfo(nome))
            local id = link and tonumber(link:match("item:(%d+)"))
            AnotarPostagem(id, (tamanho or 1) * (pilhas or 1))
        end)
    end)
end

-- Correio: o que você pega da caixa de correio
local ASSUNTO_EXPIROU = AUCTION_EXPIRED_MAIL_SUBJECT and Padrao(AUCTION_EXPIRED_MAIL_SUBJECT)
local ASSUNTO_CANCELOU = AUCTION_REMOVED_MAIL_SUBJECT and Padrao(AUCTION_REMOVED_MAIL_SUBJECT)
local correioPendente = {}

local function AnexoDoCorreio(indice, anexo)
    local link = GetInboxItemLink and GetInboxItemLink(indice, anexo)
    local id = link and tonumber(link:match("item:(%d+)"))
    if not id then return end
    local r = { GetInboxItem(indice, anexo) }
    local qtd = (#r >= 6 and r[4]) or r[3]
    return id, tonumber(qtd) or 1
end

local ASSUNTO_GANHOU = AUCTION_WON_MAIL_SUBJECT and Padrao(AUCTION_WON_MAIL_SUBJECT)

local function PegouDoCorreio(indice, anexo)
    local _, _, remetente, assunto = GetInboxHeaderInfo(indice)
    assunto = assunto or ""
    local expirou = ASSUNTO_EXPIROU and assunto:match(ASSUNTO_EXPIROU)
    local cancelou = ASSUNTO_CANCELOU and assunto:match(ASSUNTO_CANCELOU)
    local ganhou = ASSUNTO_GANHOU and assunto:match(ASSUNTO_GANHOU)
    -- compra no leilão: quanto pagou (fatura do correio)
    local pago
    if ganhou and GetInboxInvoiceInfo then
        local tipo, _, _, lance = GetInboxInvoiceInfo(indice)
        if tipo == "buyer" and lance and lance > 0 then pago = lance end
    end
    -- carta de outra pessoa (não é do leilão nem do sistema)
    local deJogador = not (expirou or cancelou or ganhou) and remetente and remetente ~= ""
        and not (GetInboxInvoiceInfo and GetInboxInvoiceInfo(indice))
    local anexos = anexo and { anexo } or {}
    if not anexo then for a = 1, (ATTACHMENTS_MAX_RECEIVE or 16) do anexos[#anexos + 1] = a end end
    for _, a in ipairs(anexos) do
        local id, qtd = AnexoDoCorreio(indice, a)
        if id then
            GPS.ultimoCorreio[id] = GetTime()
            local p = { id = id, n = qtd, base = GPS:Quantidade(id), t = GetTime() }
            if expirou or cancelou then
                p.tipo, p.cancelado = "voltou", cancelou and true
            elseif ganhou then
                p.tipo, p.custoUnit = "comprou", pago and math.floor(pago / math.max(1, qtd)) or nil
            elseif deJogador then
                p.tipo = "jogador"
            end
            if p.tipo then table.insert(correioPendente, p) end
        end
    end
end

if hooksecurefunc then
    if TakeInboxItem then hooksecurefunc("TakeInboxItem", function(i, a) pcall(PegouDoCorreio, i, a) end) end
    if AutoLootMailItem then hooksecurefunc("AutoLootMailItem", function(i) pcall(PegouDoCorreio, i) end) end
end

-- Confere quando a bolsa muda: o item do correio chegou?
function GPS:ConferirCorreioOrigem()
    for i = #correioPendente, 1, -1 do
        local c = correioPendente[i]
        if self:Quantidade(c.id) >= c.base + c.n then
            if c.tipo == "voltou" then
                VoltouDoLeilao(c.id, c.n, c.cancelado)
            elseif c.tipo == "comprou" then
                self:RegistrarCompraOrigem(c.id, c.n, c.custoUnit or 0)
            elseif c.tipo == "jogador" then
                local r = Registro(c.id); r.j = r.j + c.n
            end
            if self.InvalidarVendas then self:InvalidarVendas() end
            table.remove(correioPendente, i)
        elseif GetTime() - c.t > 60 then
            table.remove(correioPendente, i)
        end
    end
end

local antigoBagOrigem = GPS.BAG_UPDATE_DELAYED
function GPS:BAG_UPDATE_DELAYED(...)
    if #correioPendente > 0 then pcall(self.ConferirCorreioOrigem, self) end
    if antigoBagOrigem then return antigoBagOrigem(self, ...) end
    self:Atualizar()
end

-- Vendeu no leilão: o encalhe some e sai uma unidade do "anunciado" (itens que não empilham)
local VENDEU = ERR_AUCTION_SOLD_S and Padrao(ERR_AUCTION_SOLD_S)
local antigoSistema = GPS.CHAT_MSG_SYSTEM
function GPS:CHAT_MSG_SYSTEM(texto, ...)
    if antigoSistema then antigoSistema(self, texto, ...) end
    local nome = VENDEU and texto and texto:match(VENDEU)
    if not nome then return end
    local link = select(2, GetItemInfo(nome))
    local id = link and tonumber(link:match("item:(%d+)"))
    if not id then return end
    Encalhes()[id] = nil
    local e = NoLeilao()[id]
    local pilha = select(8, GetItemInfo(id)) or 1
    if e and pilha == 1 then
        local soma = e.c + e.d + e.p
        if e.c > 0 then e.cc = e.cc - e.cc / e.c; e.c = e.c - 1
        elseif e.d > 0 then e.d = e.d - 1
        elseif e.p > 0 then e.custo = e.custo - e.custo / e.p; e.p = e.p - 1 end
        e.n = e.n - 1
        if e.n <= 0 or soma <= 1 then NoLeilao()[id] = nil end
    end
end
pcall(GPS.eventos.RegisterEvent, GPS.eventos, "CHAT_MSG_SYSTEM")

-- Limpeza no login: tira registros de itens que você não tem mais
local antigoLogin = GPS.PLAYER_LOGIN
function GPS:PLAYER_LOGIN(...)
    if antigoLogin then antigoLogin(self, ...) end
    C_Timer.After(5, function()
        for id, r in pairs(Registros()) do pcall(Conciliar, id, r) end
        -- anúncios muito antigos (o correio guarda por 30 dias) e encalhes velhos saem
        for id, e in pairs(NoLeilao()) do if time() - (e.t or 0) > 35 * 86400 then NoLeilao()[id] = nil end end
        for id, e in pairs(Encalhes()) do if time() - e.t > 7 * 86400 then Encalhes()[id] = nil end end
    end)
end
