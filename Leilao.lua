-- GPS de Profissão - Casa de Leilões
-- Scan completo (API moderna ou antiga), preços salvos e "o que vender hoje".

local ADDON, GPS = ...

-- Compatibilidade: no cliente moderno estas funções ficam em C_Item
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

local CORTE_LEILAO = 0.95  -- a Casa de Leilões fica com 5% da venda

----------------------------------------------------------------------
-- Histórico de scans e média
-- Cada scan (seu ou recebido da rede) entra no histórico do dia. Sem um scan
-- recente, o GPS usa a média do histórico e avisa com "~" e "(média)".
----------------------------------------------------------------------

local DIAS_HISTORICO = 30  -- 30 dias para o gráfico do mês
local FRESCO = 8 * 3600 -- scan com menos de 8 horas é "recente"

function GPS:RegistrarHistorico(id, preco, t, horaPronta)
    if not id or not preco or preco <= 0 then return end
    -- Materiais de profissão, itens que você tem (bolsa/banco) e itens que vendedores vendem
    if self.CatalogoItens and not self:CatalogoItens()[id] then
        local tem = self.Quantidade and self:Quantidade(id) > 0
        local vendedor = GPSProfissaoDB.compraVendedor and GPSProfissaoDB.compraVendedor[id]
        if not tem and not vendedor and not (GPSProfissaoDB.historico and GPSProfissaoDB.historico[id]) then return end
    end
    GPSProfissaoDB.historico = GPSProfissaoDB.historico or {}
    local h = GPSProfissaoDB.historico[id] or {}
    GPSProfissaoDB.historico[id] = h
    t = t or GPS:Agora()
    if h.ultimoT == t then return end -- o mesmo scan chegando de mais de uma pessoa
    -- anúncio fora da realidade (mais de 3x o normal) não entra no histórico, senão o "normal"
    -- vai subindo com anúncios que ninguém compra. Mas se o preço alto CONTINUA (3+ scans ao longo
    -- de 36 h, ex.: ervas de raide depois de um patch), é o mercado que mudou: passa a valer.
    local normal = GPS.PrecoNormal and GPS:PrecoNormal(id)
    if normal and normal > 0 and preco > normal * 3 then
        local a = h.alto
        if not a then a = { t0 = t, n = 0 }; h.alto = a end
        if not a.ok then
            -- 1 ou 2 unidades caras à venda (ex.: uma espada a 333g) nunca confirmam: precisa de 3+
            local pr = GPSProfissaoDB.precos and GPSProfissaoDB.precos[id]
            if not pr or (pr.q or 0) < 3 then return end
            a.n = a.n + 1
            if a.n >= 3 and t - a.t0 >= 36 * 3600 then a.ok = true else return end
        end
    else
        h.alto = nil
    end
    h.ultimoT = t
    local dia = math.floor(t / 86400)
    local d = h[dia] or { s = 0, n = 0 }
    d.s, d.n = math.floor(d.s + preco), d.n + 1
    h[dia] = d
    -- Média por hora do dia (horário do seu computador). Os registros antigos perdem peso aos poucos,
    -- então o perfil acompanha o mercado das últimas semanas sem crescer.
    local hora = horaPronta or tonumber(date("%H", t)) or 0
    h.hr = h.hr or {}
    local b = h.hr[hora] or { s = 0, n = 0 }
    b.s, b.n = b.s + preco, b.n + 1
    if b.n > 20 then b.s, b.n = b.s * 0.75, b.n * 0.75 end
    h.hr[hora] = b
    local limite = math.floor(GPS:Agora() / 86400) - DIAS_HISTORICO
    for k in pairs(h) do
        if type(k) == "number" and k < limite then h[k] = nil end
    end
end

-- Preço usado: só os últimos 7 dias com preço. Com o mês inteiro, depois de um patch
-- (ex.: raides em 9/dez, ervas mais baratas nas receitas em 11/dez) o preço ficava semanas atrasado.
local DIAS_MEDIA = 7

-- Média recente (mediana das médias de cada dia: um dia estranho não distorce)
function GPS:MediaHistorico(id)
    local h = GPSProfissaoDB.historico and GPSProfissaoDB.historico[id]
    if not h then return end
    local dias, porDia = {}, {}
    for k, d in pairs(h) do
        if type(k) == "number" and d.n > 0 then
            table.insert(dias, k)
            porDia[k] = d.s / d.n
        end
    end
    if #dias == 0 then return end
    table.sort(dias)
    -- o mercado mudou de patamar (alta confirmada): vale só o preço de depois da mudança
    if h.alto and h.alto.ok then
        local desde = math.floor(h.alto.t0 / 86400)
        local novos = {}
        for _, k in ipairs(dias) do if k >= desde then novos[#novos + 1] = k end end
        if #novos > 0 then dias = novos end
    end
    while #dias > DIAS_MEDIA do table.remove(dias, 1) end
    local valores = {}
    for _, k in ipairs(dias) do table.insert(valores, porDia[k]) end
    table.sort(valores)
    local n = #valores
    local mediana = n % 2 == 1 and valores[(n + 1) / 2] or (valores[n / 2] + valores[n / 2 + 1]) / 2
    -- Tendência: o dia mais recente comparado com a média
    table.sort(dias)
    local ultimo = porDia[dias[#dias]]
    local tendencia
    if n >= 3 then
        if ultimo > mediana * 1.15 then tendencia = "subindo"
        elseif ultimo < mediana * 0.85 then tendencia = "caindo"
        else tendencia = "estável" end
    end
    return math.floor(mediana), n, tendencia
end

-- Preço que o Auctionator (se instalado) tem para o item
local function PrecoAuctionator(id)
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    if not api or not api.GetAuctionPriceByItemID then return nil end
    local ok, preco = pcall(api.GetAuctionPriceByItemID, "GPSProfissao", id)
    if ok and type(preco) == "number" and preco > 0 then return preco end
end

-- Preço do item: valor, quando, tipo
--   "scan" = scan recente do GPS, "media" = média do histórico,
--   "auctionator" = preço do addon Auctionator, "antigo" = último scan, já velho
function GPS:Preco(id)
    local p = GPSProfissaoDB.precos[id]
    if p and p.t and GPS:Agora() - p.t < FRESCO then return p.min, p.t, "scan" end
    local media, dias = self:MediaHistorico(id)
    if media then return media, p and p.t, "media", dias end
    local outro = PrecoAuctionator(id)
    if outro then return outro, nil, "auctionator" end
    if p then return p.min, p.t, "antigo" end
end

----------------------------------------------------------------------
-- Limpeza: mantém os dados salvos pequenos (roda ao entrar e depois de cada scan)
----------------------------------------------------------------------

local MAX_PONTOS_POR_MAPA = 300  -- pontos aprendidos por profissão em cada zona
local DIAS_PRECO_OUTROS = 7      -- itens que não são de profissão saem depois de 7 dias
local DIAS_PRECO_MATERIAL = 30   -- materiais de profissão saem depois de 30 dias sem scan

function GPS:Limpeza()
    local agora = GPS:Agora()
    local catalogo = self.CatalogoItens and self:CatalogoItens() or {}

    -- Preços: só o último de cada item; os velhos saem
    for id, p in pairs(GPSProfissaoDB.precos or {}) do
        local limite = (catalogo[id] and DIAS_PRECO_MATERIAL or DIAS_PRECO_OUTROS) * 86400
        if not p.t or agora - p.t > limite then
            GPSProfissaoDB.precos[id] = nil
        else
            p.menor = nil -- não é usado depois do scan
        end
    end

    -- Histórico: só os últimos DIAS_HISTORICO dias
    local hoje = math.floor(agora / 86400)
    for id, h in pairs(GPSProfissaoDB.historico or {}) do
        local temDia = false
        for k in pairs(h) do
            if type(k) == "number" then
                if k < hoje - DIAS_HISTORICO then h[k] = nil else temDia = true end
            end
        end
        -- itens fora do catálogo ficam só enquanto tiverem dias recentes (são os que você tem ou vende)
        if not temDia then GPSProfissaoDB.historico[id] = nil end
    end

    -- Pontos aprendidos: no máximo 300 por zona, ficam os mais coletados
    for _, porMapa in pairs(GPSProfissaoDB.nos or {}) do
        for mapa, lista in pairs(porMapa) do
            if #lista > MAX_PONTOS_POR_MAPA then
                table.sort(lista, function(a, b) return (a.n or 1) > (b.n or 1) end)
                for i = #lista, MAX_PONTOS_POR_MAPA + 1, -1 do lista[i] = nil end
            end
            if #lista == 0 then porMapa[mapa] = nil end
        end
    end

    -- Intervalo dos avisos: só precisa lembrar do último dia
    local hora = time()
    for id, t in pairs((GPSProfissaoChar and GPSProfissaoChar.ultimoAviso) or {}) do
        if hora - t > 86400 then GPSProfissaoChar.ultimoAviso[id] = nil end
    end
end

-- /gps dados: quanto o addon guarda
function GPS:TamanhoDados()
    local function contar(t)
        local n = 0
        for _ in pairs(t or {}) do n = n + 1 end
        return n
    end
    local pontos = 0
    for _, porMapa in pairs(GPSProfissaoDB.nos or {}) do
        for _, lista in pairs(porMapa) do pontos = pontos + #lista end
    end
    self:Print("dados salvos:")
    print("  Preços: " .. contar(GPSProfissaoDB.precos) .. " itens (sem scan há 7 dias saem; materiais, 30 dias)")
    print("  Histórico: " .. contar(GPSProfissaoDB.historico) .. " materiais (últimos " .. DIAS_HISTORICO .. " dias)")
    print("  Pontos aprendidos: " .. pontos .. " (máximo 300 por zona em cada profissão)")
    print("  Vendedores salvos: " .. (function() local n = 0 for _, v in pairs(GPSProfissaoDB.vendedores or {}) do n = n + contar(v) end return n end)())
end

-- Primeira vez nesta versão: os preços já salvos entram no histórico
function GPS:MigrarHistorico()
    if GPSProfissaoDB.historicoIniciado then return end
    GPSProfissaoDB.historicoIniciado = true
    for id, p in pairs(GPSProfissaoDB.precos or {}) do
        if p.min and p.t then self:RegistrarHistorico(id, p.min, p.t) end
    end
end

-- Texto do preço, avisando quando não vem de um scan recente
function GPS:RotuloPreco(id, curto)
    local valor, _, tipo, dias = self:Preco(id)
    if not valor then return nil end
    if tipo == "scan" then return self:Ouro(valor) end
    local extra
    if tipo == "media" then
        extra = curto and "média" or ("média de " .. dias .. (dias == 1 and " dia" or " dias"))
    elseif tipo == "auctionator" then
        extra = "Auctionator"
    else
        extra = "scan antigo"
    end
    return "~" .. self:Ouro(valor) .. " |cff66bbff(" .. extra .. ")|r"
end

function GPS:IdadeDoScan()
    local t = GPSProfissaoDB.ultimoScan
    if not t then return nil end
    return math.floor((GPS:Agora() - t) / 60)
end

----------------------------------------------------------------------
-- Scan
----------------------------------------------------------------------

-- Preço "justo": média das unidades mais baratas que somam 15% do que está à venda.
-- Um único anúncio absurdo (1 unidade por 1 cobre, por exemplo) não distorce o valor.
local FATIA_JUSTA = 0.15

-- Só os anúncios de OUTRAS pessoas (os seus não são preço de mercado). Se só tem os seus, usa os seus.
local function DosOutros(anuncios)
    local outros = {}
    for _, a in ipairs(anuncios) do if not a[5] then outros[#outros + 1] = a end end
    if #outros == 0 then return anuncios, true end
    return outros, false
end

local function PrecoJusto(anuncios)
    table.sort(anuncios, function(a, b) return a[1] < b[1] end)
    local total = 0
    for _, a in ipairs(anuncios) do total = total + a[2] end
    local alvo = math.max(1, total * FATIA_JUSTA)
    local soma, unidades = 0, 0
    for _, a in ipairs(anuncios) do
        local usar = math.min(a[2], alvo - unidades)
        soma = soma + a[1] * usar
        unidades = unidades + usar
        if unidades >= alvo then break end
    end
    return math.floor(soma / math.max(1, unidades) + 0.001), anuncios[1][1], total -- 0,001: fração não vira 1 cobre a menos
end

-- Quanto custa, em média, comprar as N unidades mais baratas (para comprar materiais de verdade)
local function CustoDeCompra(anuncios, n)
    local soma, pegou = 0, 0
    for _, a in ipairs(anuncios) do
        local usar = math.min(a[2], n - pegou)
        soma = soma + a[1] * usar
        pegou = pegou + usar
        if pegou >= n then break end
    end
    return pegou > 0 and math.floor(soma / pegou) or nil
end

-- Tempo de trabalho por quadro: o scan usa só a folga do quadro. Mede quanto o resto do jogo gastou
-- desde o último pedaço e completa até ~33 ms (30 fps), sempre entre 8 e 25 ms.
local QUADRO_MS, MIN_MS, MAX_MS = 33, 8, 25
local relogio = debugprofilestop or function() return GetTime() * 1000 end
local fimDoPedaco
local function Orcamento(inicio)
    local resto = fimDoPedaco and (inicio - fimDoPedaco) or QUADRO_MS
    return math.max(MIN_MS, math.min(MAX_MS, QUADRO_MS - resto))
end

-- Erro no meio do scan: libera o botão em vez de ficar "lendo" para sempre
local function Protegido(f)
    return function()
        local ok, erro = pcall(f)
        if ok then return end
        GPSProfissaoDB.dbgScan = tostring(erro)
        GPS.escaneando, GPS.scanFase, GPS.scanEtapa = nil, "falhou", nil
        GPS:Print("o scan parou por um erro. Os preços antigos continuam valendo.")
        if GPS.AtualizarPainelScan then pcall(GPS.AtualizarPainelScan, GPS) end
    end
end

local function AvisarPainel()
    local agora = GetTime()
    if GPS.AtualizarPainelScan and agora - (GPS.ultimoAvisoPainel or 0) > 0.2 then
        GPS.ultimoAvisoPainel = agora
        GPS:AtualizarPainelScan()
    end
end

-- Variação do item (como o One for All faz): o mesmo item com sufixo diferente ("of the Eagle",
-- "of the Bear") é outra peça, com outro preço. Chave = o link sem encantamento, gemas, ID único e nível,
-- só com o ID e os bônus. Devolve nil para item sem bônus (aí vale o preço pelo ID).
function GPS:Variacao(link)
    local s = type(link) == "string" and link:match("item:[%-%d:]+")
    if not s then return nil end
    local f, n = {}, 0
    for v in (s .. ":"):gmatch("([^:]*):") do n = n + 1; f[n] = v end
    local id = tonumber(f[2])
    local nb = tonumber(f[14]) or 0
    local suf = tonumber(f[8]) or 0 -- sufixo aleatório (clientes clássicos)
    if not id or (nb == 0 and suf == 0) then return nil end
    local out = { f[2], tostring(suf), tostring(nb) }
    for k = 1, nb do out[#out + 1] = f[14 + k] or "" end
    return table.concat(out, ":"), id
end

-- Equipamento (arma/armadura): só nele a variação importa (guardado por ID: chamada barata)
local ehEquip = {}
local function EquipDoScan(id)
    local e = ehEquip[id]
    if e == nil then
        local classe = select(6, (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(id))
        e = classe == 2 or classe == 4
        ehEquip[id] = e
    end
    return e
end

-- Etapa 1: ler os anúncios do servidor.
-- Os SEUS anúncios entram na lista (as vendas por hora contam por vendedor), mas ficam marcados
-- e não servem de preço: senão o addon rebaixava o próprio anúncio.
local function ProcessarEmLotes(total, lerLinha, aoTerminar, linkDe)
    local anuncios, variacoes, pendentes, i = {}, {}, {}, 1
    local eu = UnitName and UnitName("player")
    -- Preço por variação (sufixo) só para o equipamento que está na SUA bolsa: pedir o link de cada
    -- anúncio de equipamento do leilão inteiro era o passo mais caro do scan.
    local naBolsa = {}
    -- diagnóstico do preço por sufixo (fica no SavedVariables: GPSProfissaoDB.dbgVar)
    local dbg = { linkDe = linkDe and true or false, equipBolsa = 0, chaves = 0, itensNaBolsa = 0 }
    GPSProfissaoDB.dbgVar = dbg
    if C_Container and C_Container.GetContainerItemInfo then
        for bolsa = 0, 4 do
            for slot = 1, (C_Container.GetContainerNumSlots(bolsa) or 0) do
                local it = C_Container.GetContainerItemInfo(bolsa, slot)
                if it and it.itemID and not it.isBound then naBolsa[it.itemID] = true; dbg.itensNaBolsa = dbg.itensNaBolsa + 1 end
            end
        end
    end
    GPS.scanFase, GPS.scanLidos, GPS.scanTotal = "lendo", 0, total
    GPS.scanEtapa = 1
    local function AnotarVariacao(chave, unit)
        local v = variacoes[chave]
        if not v then variacoes[chave] = { min = unit, q = 1 } else
            v.q = v.q + 1
            if unit < v.min then v.min = unit end
        end
    end
    -- itens com bônus que o jogo ainda não carregou: confere a cada 0,3 s, por até 4 s
    local function Resolver(tentativa)
        local faltam = {}
        for _, pd in ipairs(pendentes) do
            local chave = GPS:Variacao(linkDe(pd[1]))
            if chave then AnotarVariacao(chave, pd[2]) else faltam[#faltam + 1] = pd end
        end
        pendentes = faltam
        if #pendentes > 0 and tentativa < 14 then
            C_Timer.After(0.3, Protegido(function() Resolver(tentativa + 1) end))
        else
            aoTerminar(anuncios, variacoes)
        end
    end
    -- vendedor e tempo restante só servem para as vendas por hora: nos outros itens nem pergunta
    local relevante = {}
    local function Interessa(id)
        local r = relevante[id]
        if r == nil then
            r = not GPS.RelevanteGiro or GPS:RelevanteGiro(id) or false
            relevante[id] = r
        end
        return r
    end
    fimDoPedaco = nil
    local continuar
    local function lote()
        local inicio = relogio()
        local limite = Orcamento(inicio)
        while i <= total and relogio() - inicio < limite do
            local qtd, arremate, id, dono, tempo = lerLinha(i, Interessa)
            if id and arremate and arremate > 0 and qtd and qtd > 0 then
                local l = anuncios[id]
                if not l then l = {}; anuncios[id] = l end
                local meu = eu and dono == eu or nil
                local unit = math.floor(arremate / qtd)
                -- { preço por unidade, quantidade, vendedor, tempo restante (1 a 4), é seu }
                -- (anúncio igual ao anterior do mesmo vendedor: soma na mesma linha, gasta menos memória)
                local u = l[#l]
                dono, tempo = dono or "?", tempo or 4
                if u and u[1] == unit and u[3] == dono and u[4] == tempo and u[5] == meu then
                    u[2] = u[2] + qtd
                else
                    l[#l + 1] = { unit, qtd, dono, tempo, meu }
                end
                if linkDe and qtd == 1 and not meu and naBolsa[id] and EquipDoScan(id) then
                    local link = linkDe(i)
                    dbg.equipBolsa = dbg.equipBolsa + 1
                    if link then
                        local chave = GPS:Variacao(link)
                        if chave then AnotarVariacao(chave, unit); dbg.chaves = dbg.chaves + 1
                        elseif dbg.exemplo == nil then dbg.exemplo = link:gsub("|", "!") end
                    else
                        pendentes[#pendentes + 1] = { i, unit }
                        if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
                    end
                end
            end
            i = i + 1
        end
        GPS.scanLidos = i - 1
        AvisarPainel()
        fimDoPedaco = relogio()
        if i <= total then
            C_Timer.After(0, continuar)
        elseif #pendentes > 0 then
            Resolver(1)
        else
            aoTerminar(anuncios, variacoes)
        end
    end
    continuar = Protegido(lote)
    continuar()
end

-- Etapas 2 a 4, cada uma em pedaços pequenos (o jogo nunca trava):
--   2) calcular o preço de cada item e guardar o histórico
--   3) vendas por hora (comparando com o scan anterior)
--   4) limpar dados velhos e refazer as listas (Vender agora, Fazer hoje...)
-- Depois, com o scan já pronto na tela: preços para a guilda (2 s), alertas (4 s) e o conhecimento (20 s).
local DIAS_VARIACAO = 14 -- o último preço de cada variação fica guardado 14 dias ("último preço real")

function GPS:FinalizarScan(anuncios, variacoes)
    local agora, n = GPS:Agora(), 0
    -- preço de cada variação (sufixo) de equipamento
    if variacoes then
        local pv = GPSProfissaoDB.precosVar or {}
        GPSProfissaoDB.precosVar = pv
        for chave, v in pairs(variacoes) do pv[chave] = { min = v.min, q = v.q, t = agora } end
        for chave, v in pairs(pv) do
            if not v.t or agora - v.t > DIAS_VARIACAO * 86400 then pv[chave] = nil end
        end
    end
    self.catalogoCompleto = nil -- itens novos do leilão entram no Guia
    local ids = {}
    for id in pairs(anuncios) do ids[#ids + 1] = id end
    local hora = tonumber(date("%H", agora)) or 0
    self.scanFase, self.scanEtapa, self.scanLidos, self.scanTotal = "calculando", 2, 0, #ids
    local k = 1
    local continuar
    local function Precos()
        local inicio = relogio()
        local limite = Orcamento(inicio)
        while k <= #ids and relogio() - inicio < limite do
            local id = ids[k]
            local lista, soMeus = DosOutros(anuncios[id])
            local justo, menor, total = PrecoJusto(lista)
            local c20 = CustoDeCompra(lista, 20)
            local c100 = total > 20 and CustoDeCompra(lista, 100) or nil -- comprar muito sai mais caro
            GPSProfissaoDB.precos[id] = { min = justo, t = agora, b = menor ~= justo and menor or nil,
                q = total, c = (c20 and c20 ~= justo) and c20 or nil,
                d = (c100 and c100 ~= c20) and c100 or nil, meu = soMeus or nil }
            if not soMeus then self:RegistrarHistorico(id, justo, agora, hora) end
            n = n + 1
            k = k + 1
        end
        self.scanLidos = k - 1
        AvisarPainel()
        fimDoPedaco = relogio()
        if k <= #ids then C_Timer.After(0, continuar); return end

        -- 3) vendas por hora
        self.scanFase, self.scanEtapa = "giro", 3
        AvisarPainel()
        local function Etapa4()
            -- 4) limpeza e listas
            self.scanFase, self.scanEtapa = "listas", 4
            AvisarPainel()
            C_Timer.After(0, Protegido(function()
                GPSProfissaoDB.ultimoScan = agora
                self.escaneando = nil
                if self.ZerarPainelDoScan then pcall(self.ZerarPainelDoScan, self) end
                if self.InvalidarVendas then self:InvalidarVendas() end
                if self.InvalidarFazerHoje then self:InvalidarFazerHoje() end
                if self.LimparCacheDica then self:LimparCacheDica() end
                self.scanFase, self.scanResultado, self.scanEtapa = "pronto", n, nil
                pcall(self.Limpeza, self)
                self:Print(string.format("scan concluído: %d itens com preço.", n))
                self:Atualizar()
                if self.AtualizarVendas then self:AtualizarVendas() end
                if self.AtualizarPainelScan then self:AtualizarPainelScan() end
                -- o resto vai depois, sem pressa
                if self.CompartilharPrecos then C_Timer.After(2, function() pcall(GPS.CompartilharPrecos, GPS) end) end
                if self.DepoisDoScanAltas then C_Timer.After(4, function() pcall(GPS.DepoisDoScanAltas, GPS) end) end
            end))
        end
        -- vendas por hora aos poucos; quando acabar, segue para a etapa 4
        local ok = self.RegistrarGiro and pcall(self.RegistrarGiro, self, anuncios, agora, function() pcall(Etapa4) end)
        if not ok then Etapa4() end
    end
    continuar = Protegido(Precos)
    continuar()
end

-- Se a resposta do servidor nunca chegar, libera o botão de novo
-- O servidor às vezes demora para mandar a lista (leilão cheio, horário de pico). Antes o addon
-- desistia aos 2 min e você perdia a espera de 15 min. Agora espera até 6 min, e mesmo depois disso
-- continua ouvindo: se a lista chegar atrasada (ou chegar enquanto o leilão estava fechado e ainda
-- estiver no jogo quando você reabrir), ela é lida.
local function VigiarScan(id)
    C_Timer.After(120, function()
        if GPS.escaneando and GPS.scanId == id and GPS.scanFase == "aguardando" then
            GPS:Print("o servidor ainda não mandou a lista do leilão. Continuo esperando: deixe a Casa de Leilões aberta.")
        end
    end)
    C_Timer.After(360, function()
        if GPS.escaneando and GPS.scanId == id and GPS.scanFase == "aguardando" then
            GPS.escaneando, GPS.scanFase = nil, "falhou"
            GPS.scanPendente = id -- se a lista ainda chegar, é lida (ver REPLICATE_ITEM_LIST_UPDATE)
            GPS:Print("o servidor não mandou a lista em 6 min. Se ela chegar depois, eu leio sozinho.")
            if GPS.AtualizarPainelScan then GPS:AtualizarPainelScan() end
        end
    end)
end

-- Ao reabrir o leilão: um scan pedido nos últimos 15 min e ainda não lido? Tenta ler o que o jogo
-- já tem guardado (a lista chega mesmo com o leilão fechado em alguns casos).
function GPS:LerScanPendente()
    local AH = C_AuctionHouse
    if not (AH and AH.GetNumReplicateItems) or self.escaneando then return end
    local pedido = GPSProfissaoDB.ultimoPedidoScan
    if not pedido or time() - pedido > 15 * 60 then return end
    if (GPSProfissaoDB.ultimoScan or 0) >= GPS:Agora() - (time() - pedido) then return end -- já lido
    if (AH.GetNumReplicateItems() or 0) > 0 then
        self.scanPendente = self.scanId or 0
        self:REPLICATE_ITEM_LIST_UPDATE()
    end
end

-- Segundos até poder fazer outro scan completo (0 = pode agora)
function GPS:EsperaDoScan()
    if C_AuctionHouse and C_AuctionHouse.ReplicateItems then
        local t = GPSProfissaoDB.ultimoPedidoScan
        if t then return math.max(0, 15 * 60 - (time() - t)) end
        return 0
    end
    if CanSendAuctionQuery then
        local _, podeTudo = CanSendAuctionQuery()
        if podeTudo then return 0 end
        local t = GPSProfissaoDB.ultimoPedidoScan
        return t and math.max(1, 15 * 60 - (time() - t)) or 60
    end
    return 0
end

function GPS:EscanearLeilao()
    if not self.leilaoAberto then
        return self:Print("abra a Casa de Leilões primeiro.")
    end
    if self.escaneando then
        return self:Print("o scan já está em andamento...")
    end
    if self.AtualizarPainelScan then C_Timer.After(0, function() GPS:AtualizarPainelScan() end) end

    if C_AuctionHouse and C_AuctionHouse.ReplicateItems then
        self.escaneando = "moderno"
        self.scanFase, self.scanId = "aguardando", (self.scanId or 0) + 1
        GPSProfissaoDB.ultimoPedidoScan = time()
        self.eventos:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
        C_AuctionHouse.ReplicateItems()
        VigiarScan(self.scanId)
        self:Print("escaneando a Casa de Leilões... pode levar alguns segundos.")
    elseif QueryAuctionItems and CanSendAuctionQuery then
        local _, podeTudo = CanSendAuctionQuery()
        if not podeTudo then
            return self:Print("o scan completo só pode ser feito a cada 15 minutos. Tente daqui a pouco.")
        end
        self.escaneando = "antigo"
        self.scanFase, self.scanId = "aguardando", (self.scanId or 0) + 1
        GPSProfissaoDB.ultimoPedidoScan = time()
        self.eventos:RegisterEvent("AUCTION_ITEM_LIST_UPDATE")
        QueryAuctionItems("", nil, nil, 0, nil, nil, true)
        VigiarScan(self.scanId)
        self:Print("escaneando a Casa de Leilões... pode levar alguns segundos.")
    else
        self:Print("não encontrei a API da Casa de Leilões neste cliente.")
    end
end

-- API moderna: a lista completa chega de uma vez.
-- Também lê junto o scan completo de OUTRO addon (Auctionator, One for All): preços novos sem gastar
-- a espera de 15 min (que vale para todos os addons juntos).
-- O jogo repete o aviso da MESMA lista minutos depois. Como só existe um scan novo a cada 15 min, um aviso
-- antes disso só é lido se a lista veio maior (a primeira estava incompleta).
local MESMA_LISTA = 14 * 60
function GPS:REPLICATE_ITEM_LIST_UPDATE()
    local AH = C_AuctionHouse
    local total = AH.GetNumReplicateItems() or 0
    if self.escaneando ~= "moderno" then
        -- scan de outro addon (ou o nosso que chegou atrasado): sem nenhum scan nosso em andamento,
        -- e uma vez só (o evento pode chegar mais de uma vez)
        if self.escaneando then return end
        if not self.leilaoAberto and not self.scanPendente then return end
        if total == 0 then return end
        local desde = GetTime() - (self.ultimoScanLido or -100000)
        if desde < 60 then return end
        local repetida = desde < MESMA_LISTA
        if not repetida and not self.scanPendente then
            -- depois de um /reload: o último pedido já foi lido?
            local pedido = GPSProfissaoDB.ultimoPedidoScan
            local idade = pedido and time() - pedido
            repetida = idade and idade >= 0 and idade < MESMA_LISTA
                and (GPSProfissaoDB.ultimoScan or 0) >= GPS:Agora() - idade or false
        end
        if repetida and total <= (GPSProfissaoDB.ultimoScanTotal or 0) then return end
        local atrasado = self.scanPendente
        self.scanPendente = nil
        self.escaneando = "moderno"
        self.scanId = (self.scanId or 0) + 1
        if atrasado then
            self:Print("a lista do leilão chegou: lendo agora...")
        elseif repetida then
            self:Print("a lista do leilão chegou mais completa: lendo de novo...")
        else
            GPSProfissaoDB.ultimoPedidoScan = time()
            self:Print("lendo junto o scan completo de outro addon...")
        end
    elseif self.scanFase ~= "aguardando" then
        return -- o mesmo scan chegando de novo
    elseif total == 0 then
        return -- lista vazia: continua esperando, sem apagar os preços que já temos
    end
    self.ultimoScanLido = GetTime()
    GPSProfissaoDB.ultimoScanTotal = total
    ProcessarEmLotes(total, function(k, interessa)
        local _, _, qtd, _, _, _, _, _, _, arremate, _, _, _, dono, _, _, id =
            AH.GetReplicateItemInfo(k - 1) -- índice começa em 0
        local tempo = id and interessa(id) and AH.GetReplicateItemTimeLeft and AH.GetReplicateItemTimeLeft(k - 1) or nil
        return qtd, arremate, id, dono, tempo
    end, function(menores, variacoes) self:FinalizarScan(menores, variacoes) end,
    AH.GetReplicateItemLink and function(k) return AH.GetReplicateItemLink(k - 1) end)
end

-- API antiga (getAll)
function GPS:AUCTION_ITEM_LIST_UPDATE()
    if self.escaneando ~= "antigo" then return end
    self.eventos:UnregisterEvent("AUCTION_ITEM_LIST_UPDATE")
    local total = GetNumAuctionItems("list")
    ProcessarEmLotes(total, function(k)
        local _, _, qtd, _, _, _, _, _, _, arremate, _, _, _, dono, _, _, id = GetAuctionItemInfo("list", k)
        local tempo = GetAuctionItemTimeLeft and GetAuctionItemTimeLeft("list", k)
        return qtd, arremate, id, dono, tempo
    end, function(menores) self:FinalizarScan(menores) end)
end

function GPS:AUCTION_HOUSE_SHOW()
    self.leilaoAberto = true
    -- fica ouvindo enquanto o leilão está aberto (para ler junto o scan de outros addons)
    if C_AuctionHouse and C_AuctionHouse.ReplicateItems then pcall(self.eventos.RegisterEvent, self.eventos, "REPLICATE_ITEM_LIST_UPDATE") end
    C_Timer.After(1, function() pcall(GPS.LerScanPendente, GPS) end)
    if self.MostrarPainelScan then self:MostrarPainelScan() end
    if self.AtualizarInterface then self:Atualizar() end
end

function GPS:AUCTION_HOUSE_CLOSED()
    self.leilaoAberto = false
    if self.escaneando and self.scanFase == "aguardando" then
        -- fechou esperando a lista: continua ouvindo (se chegar, lê); senão tenta ao reabrir
        self.scanPendente = self.scanId
        self.escaneando, self.scanFase = nil, nil
        self:Print("você fechou o leilão antes da lista chegar. Se ela chegar, eu leio; ou reabra o leilão.")
    end
    if not self.escaneando and not self.scanPendente then pcall(self.eventos.UnregisterEvent, self.eventos, "REPLICATE_ITEM_LIST_UPDATE") end
    if self.EsconderPainelScan then self:EsconderPainelScan() end
    if self.AtualizarInterface then self:Atualizar() end
end

----------------------------------------------------------------------
-- O que vender hoje
----------------------------------------------------------------------

-- Lê uma lista de containers (bolsas ou banco). Itens presos (vinculados) ficam de fora,
-- a não ser que incluirPresos seja true.
local function LerContainers(lista, incluirPresos)
    local total = {}
    local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local idDoItem = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
    local infoModerna = C_Container and C_Container.GetContainerItemInfo
    if not numSlots or not idDoItem then return total end

    for _, bolsa in ipairs(lista) do
        for slot = 1, (numSlots(bolsa) or 0) do
            local id = idDoItem(bolsa, slot)
            if id then
                local qtd, preso = 1, false
                if infoModerna then
                    local t = infoModerna(bolsa, slot)
                    qtd = (t and t.stackCount) or 1
                    preso = t and t.isBound
                elseif GetContainerItemInfo then
                    local _, c = GetContainerItemInfo(bolsa, slot)
                    qtd = c or 1
                end
                if incluirPresos or not preso then total[id] = (total[id] or 0) + qtd end
            end
        end
    end
    return total
end

local function ItensNasBolsas(incluirPresos)
    return LerContainers({ 0, 1, 2, 3, 4 }, incluirPresos)
end

GPS.LerContainers = LerContainers
GPS.ItensNasBolsas = ItensNasBolsas

-- Itens da bolsa que rendem mais no leilão do que no vendedor
function GPS:MelhoresVendas(n)
    if self.VendasDoInventario then return self:VendasDoInventario(n) end
    local lista = {}
    for id, qtd in pairs(ItensNasBolsas()) do
        local preco, _, tipo = self:Preco(id)
        if preco then
            local leilao = math.floor(preco * qtd * CORTE_LEILAO)
            local vendedor = (select(11, GetItemInfo(id)) or 0) * qtd
            if leilao > vendedor then
                table.insert(lista, {
                    id = id, qtd = qtd, leilao = leilao, vendedor = vendedor,
                    unit = preco, estimado = tipo ~= "scan",
                })
            end
        end
    end
    table.sort(lista, function(a, b) return (a.leilao - a.vendedor) > (b.leilao - b.vendedor) end)
    local res = {}
    for i = 1, math.min(n or 5, #lista) do res[i] = lista[i] end
    return res
end

-- Tem preço recente de alguém (seu scan ou da guilda) nas últimas 8 h?
function GPS:PrecoRecenteDaRede()
    local agora = self:Agora()
    for _, p in pairs(GPSProfissaoDB.precos or {}) do
        if p.t and agora - p.t < 8 * 3600 then return true end
    end
    return false
end
