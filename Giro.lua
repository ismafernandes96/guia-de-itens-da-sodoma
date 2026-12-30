-- Guia de Itens da Sodoma: quantos itens vendem por hora (estimativa pelos scans)
-- O jogo não mostra as vendas do leilão, nem o nome dos vendedores no scan completo. O addon compara
-- dois scans seguidos, preço por preço, e conta como venda o que sumiu, com estes cuidados:
--  • quem compra leva o mais barato: anúncio que sumiu enquanto outros mais baratos continuaram lá
--    foi cancelado, não vendido (não vale para equipamento, em que cada peça pode ser diferente);
--  • anúncio que podia ter expirado no intervalo conta só pela chance de ainda estar no ar;
--  • sumiu e apareceu a mesma quantidade um pouco mais barata: pode ser o dono baixando o preço.
--    Desconta três quartos (não dá para saber; valor escolhido em mercados simulados);
--  • anúncio muito caro (mais de 1,5x o preço justo) que some quase sempre foi cancelado: não conta.
-- É estimativa, e para item que gira muito é um MÍNIMO: o que foi posto e vendido entre dois scans não aparece.
-- Precisa de dois scans com 15 min a 6 h de diferença. Quanto mais scans, melhor.

local ADDON, GPS = ...

local MIN_INTERVALO, MAX_INTERVALO = 15 * 60, 6 * 3600
-- tempo que ainda falta em cada faixa do leilão: mínimo e máximo (1 curto, 2 médio, 3 longo, 4 muito longo)
local FAIXA = { [1] = { 0, 30 * 60 }, [2] = { 30 * 60, 2 * 3600 }, [3] = { 2 * 3600, 12 * 3600 }, [4] = { 12 * 3600, 48 * 3600 } }
local VERSAO_GIRO = 2 -- 2 = conta por preço (30/12/2026). A conta antiga era por vendedor, que o jogo não informa.
local DIAS_GIRO = 14

local function DB()
    GPSProfissaoDB.giro = GPSProfissaoDB.giro or {}
    if GPSProfissaoDB.giroVersao ~= VERSAO_GIRO then
        -- medidas da conta antiga contavam cancelamento como venda (até 7x a mais): começa do zero
        GPSProfissaoDB.giroVersao, GPSProfissaoDB.giroFoto = VERSAO_GIRO, nil
        GPSProfissaoDB.giro = {}
    end
    return GPSProfissaoDB.giro
end

-- Só guarda o que interessa: itens do Guia, de receitas e o que você tem
local function Relevante(id)
    if GPS:CatalogoItens()[id] then return true end
    if GPSProfissaoDB.receitas and GPSProfissaoDB.receitas[id] then return true end
    return GPS:Quantidade(id) > 0
end

function GPS:RelevanteGiro(id) return Relevante(id) end

-- "preço|qtd|tempo;..." com os anúncios iguais somados (texto compacto para guardar o scan anterior)
local function Compactar(lista)
    local soma, partes = {}, {}
    for _, a in ipairs(lista) do
        local k = a[1] .. "|" .. (a[4] or 4)
        soma[k] = (soma[k] or 0) + a[2]
    end
    for k, q in pairs(soma) do
        local p, t = k:match("^(%d+)|(%d)$")
        partes[#partes + 1] = p .. "|" .. q .. "|" .. t
    end
    return table.concat(partes, ";")
end

local function Ler(texto)
    local lista = {}
    for p, q, t in (texto or ""):gmatch("(%d+)|(%d+)|(%d)") do
        lista[#lista + 1] = { tonumber(p), tonumber(q), tonumber(t) }
    end
    return lista
end

local function EhEquip(id)
    local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local classe = f and select(6, f(id))
    return classe == 2 or classe == 4
end

-- Quantas unidades foram vendidas entre dois scans (dt em segundos). antes = { {preço, qtd, tempo}, ... };
-- agora = anúncios do scan novo { preço, qtd, ... }; justo = preço de mercado (pode ser nil).
function GPS:VendidosEntre(antes, agora, dt, justo, equip)
    local eraQ, conta, temQ = {}, {}, {}
    for _, a in ipairs(antes) do
        local p, f = a[1], FAIXA[a[3]] or FAIXA[4]
        -- chance de não ter expirado neste intervalo
        local chance = dt <= f[1] and 1 or (dt >= f[2] and 0 or 1 - (dt - f[1]) / (f[2] - f[1]))
        eraQ[p] = (eraQ[p] or 0) + a[2]
        conta[p] = (conta[p] or 0) + a[2] * chance
    end
    for _, a in ipairs(agora) do temQ[a[1]] = (temQ[a[1]] or 0) + a[2] end
    -- o mais barato que já estava lá e continua à venda: acima dele ninguém estava comprando
    local fica
    if not equip then
        for p in pairs(eraQ) do
            if temQ[p] and (not fica or p < fica) then fica = p end
        end
    end
    local sumiu, maisCaro = 0, 0
    for p, q in pairs(eraQ) do
        local foi = q - (temQ[p] or 0)
        if foi > 0 and (not fica or p <= fica * 1.03) and (not justo or p <= justo * 1.5) then
            sumiu = sumiu + foi * conta[p] / q
            if p > maisCaro then maisCaro = p end
        end
    end
    if sumiu <= 0 then return 0 end
    -- entrou anúncio novo mais barato do que os que sumiram: parte é o mesmo dono baixando o preço
    local novos = 0
    for p, q in pairs(temQ) do
        if p < maisCaro and p >= maisCaro * 0.7 then novos = novos + math.max(0, q - (eraQ[p] or 0)) end
    end
    return sumiu - math.min(sumiu, novos) * 0.75
end

-- Feito aos poucos (uns 8 ms por quadro), para o fim do scan não dar uma travadinha.
-- aoTerminar é chamada quando acaba (ou na hora, se não houver nada a comparar).
local relogioGiro = debugprofilestop or function() return GetTime() * 1000 end
function GPS:RegistrarGiro(anuncios, agora, aoTerminar)
    local giro = DB() -- antes de ler a foto: na primeira vez da versão nova, a foto antiga é descartada
    local foto = GPSProfissaoDB.giroFoto
    local dt = foto and foto.t and (agora - foto.t)
    local comparar = dt and dt >= MIN_INTERVALO and dt <= MAX_INTERVALO
    local fila = {}
    if comparar then
        for id in pairs(foto.itens or {}) do fila[#fila + 1] = id end
    end
    local horas = comparar and dt / 3600 or 0
    local k = 1

    local acabou
    local function Fim()
        if acabou then return end
        acabou = true
        if aoTerminar then aoTerminar() end
    end

    -- guarda este scan para comparar com o próximo (também aos poucos: antes era tudo num quadro só)
    local ids, itens, j = nil, {}, 1
    local function Fotografar()
        if not ids then
            ids = {}
            for id in pairs(anuncios) do ids[#ids + 1] = id end
        end
        local inicio = relogioGiro()
        while j <= #ids and relogioGiro() - inicio < 8 do
            local id = ids[j]
            j = j + 1
            if Relevante(id) then itens[id] = Compactar(anuncios[id]) end
        end
        if j <= #ids then
            C_Timer.After(0, function() if not pcall(Fotografar) then Fim() end end)
            return
        end
        GPSProfissaoDB.giroFoto = { t = agora, itens = itens }
        -- limpeza
        for id, g in pairs(giro) do
            if not g.t or agora - g.t > DIAS_GIRO * 86400 then giro[id] = nil end
        end
        Fim()
    end

    local function Lote()
      local inicio = relogioGiro()
      while k <= #fila and relogioGiro() - inicio < 8 do
        local id = fila[k]
        k = k + 1
        do
            local antes = Ler(foto.itens[id])
            local agoraL = anuncios[id] or {}
            local justo = GPSProfissaoDB.precos[id] and GPSProfissaoDB.precos[id].min
            local vendidos = GPS:VendidosEntre(antes, agoraL, dt, justo, EhEquip(id))
            -- Soma com "esquecimento" (meia-vida de ~3 dias): vendas / horas observadas.
            -- Mais certo que tirar média de taxas, porque intervalos longos pesam mais.
            local g = giro[id] or { s = 0, h = 0, n = 0 }
            if not g.h then g.s, g.h = (g.r or 0), 1 end -- registros antigos (só a taxa)
            local fator = g.t and 0.5 ^ ((agora - g.t) / (3 * 86400)) or 1
            g.s = g.s * fator + vendidos
            g.h = g.h * fator + horas
            g.r = g.h > 0 and g.s / g.h or 0
            g.n, g.t = math.min((g.n or 0) + 1, 99), agora
            local dia = math.floor(agora / 86400)
            g.dia, g.hoje = dia, (g.dia == dia and (g.hoje or 0) or 0) + vendidos
            giro[id] = g
        end
      end
      if k <= #fila then
          C_Timer.After(0, function()
              if not pcall(Lote) then Fim() end -- erro: não deixa o scan parado
          end)
      else
          Fotografar()
      end
    end
    Lote()
end

-- { porHora = 2.4, amostras = 3, hoje = 12 } ou nil se ainda não há dados
-- confiável = pelo menos 3 comparações cobrindo 2 h ou mais de leilão observado
function GPS:GiroDoItem(id)
    local g = DB()[id]
    if not g or (g.n or 0) == 0 then return nil end
    local horas = g.h or g.n
    return { porHora = g.r, amostras = g.n, horas = horas, confiavel = g.n >= 3 and horas >= 2,
        hoje = (g.dia == math.floor(self:Agora() / 86400)) and g.hoje or 0 }
end

function GPS:TextoGiro(id, curto)
    local g = self:GiroDoItem(id)
    if not g then return nil end
    local r = g.porHora
    local txt
    if r < 0.05 then
        txt = "quase não vende"
    elseif r < 1 then
        txt = string.format("~%d por dia", math.max(1, math.floor(r * 24 + 0.5)))
    else
        txt = string.format("~%s por hora", r >= 10 and tostring(math.floor(r + 0.5)) or string.format("%.1f", r))
    end
    if not g.confiavel then txt = "~" .. txt:gsub("^~", "") end -- pouca medida ainda: estimativa
    if curto then return txt end
    return "|cffffd100Vende:|r " .. txt .. string.format(" |cff999999(medido em %d comparação(ões) de scans, %s de leilão%s)|r",
        g.amostras, g.horas >= 1 and string.format("%.0f h", g.horas) or string.format("%.0f min", g.horas * 60),
        g.confiavel and "" or "; ainda pouca medida")
end

-- Quantas unidades dá para vender em um dia, mais ou menos, sendo o mais barato
-- (metade das vendas do dia: você divide o mercado com os outros vendedores)
function GPS:VendaPorDia(id)
    local g = self:GiroDoItem(id)
    if not g then return nil end
    return math.floor(g.porHora * 24 * 0.5)
end
