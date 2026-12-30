-- Guia de Itens da Sodoma: quantos itens vendem por hora (estimativa pelos scans)
-- O jogo não mostra as vendas do leilão. O addon compara dois scans seguidos:
-- um anúncio que estava lá e sumiu antes de expirar provavelmente foi vendido.
--  • Anúncios que podiam ter expirado no intervalo (pouco tempo restante) não contam.
--  • Conta por vendedor: se ele repôs (outro preço ou quantidade), o total dele não cai, não é venda.
--  • Anúncios muito caros (mais de 1,5x o preço justo) que somem quase sempre foram cancelados: não contam.
-- Precisa de dois scans com 15 min a 6 h de diferença. Quanto mais scans, melhor a média.

local ADDON, GPS = ...

local MIN_INTERVALO, MAX_INTERVALO = 15 * 60, 6 * 3600
-- duração máxima de cada faixa de tempo restante do leilão (1 curto, 2 médio, 3 longo, 4 muito longo)
local MAXIMO_RESTANTE = { [1] = 30 * 60, [2] = 2 * 3600, [3] = 12 * 3600, [4] = 48 * 3600 }
local DIAS_GIRO = 14

local function DB()
    GPSProfissaoDB.giro = GPSProfissaoDB.giro or {}
    return GPSProfissaoDB.giro
end

-- Só guarda o que interessa: itens do Guia, de receitas e o que você tem
local function Relevante(id)
    if GPS:CatalogoItens()[id] then return true end
    if GPSProfissaoDB.receitas and GPSProfissaoDB.receitas[id] then return true end
    return GPS:Quantidade(id) > 0
end

function GPS:RelevanteGiro(id) return Relevante(id) end

-- "dono|qtd|preço|tempo;..." (texto compacto para guardar o scan anterior)
local function Compactar(lista)
    local partes = {}
    for _, a in ipairs(lista) do
        table.insert(partes, (a[3] or "?"):gsub("[|;]", "") .. "|" .. a[2] .. "|" .. a[1] .. "|" .. (a[4] or 4))
    end
    return table.concat(partes, ";")
end

local function Ler(texto)
    local lista = {}
    for dono, q, p, t in (texto or ""):gmatch("([^|;]*)|(%d+)|(%d+)|(%d)") do
        table.insert(lista, { tonumber(p), tonumber(q), dono, tonumber(t) })
    end
    return lista
end

-- Feito aos poucos (uns 8 ms por quadro), para o fim do scan não dar uma travadinha.
-- aoTerminar é chamada quando acaba (ou na hora, se não houver nada a comparar).
local relogioGiro = debugprofilestop or function() return GetTime() * 1000 end
function GPS:RegistrarGiro(anuncios, agora, aoTerminar)
    local foto = GPSProfissaoDB.giroFoto
    local giro = DB()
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
            -- Conta POR VENDEDOR: o que sumiu dos anúncios dele entre os dois scans.
            --  • se ele repôs (outro preço ou outra quantidade), o total dele não cai: não é venda;
            --  • anúncio que podia ter expirado no intervalo, ou caro demais (cancelado), não conta.
            local antesV, elegivelV, agoraV = {}, {}, {}
            for _, a in ipairs(antes) do
                local v = a[3] or "?"
                antesV[v] = (antesV[v] or 0) + a[2]
                local podeTerExpirado = dt >= (MAXIMO_RESTANTE[a[4]] or 0)
                local caroDemais = justo and a[1] > justo * 1.5
                if not podeTerExpirado and not caroDemais then elegivelV[v] = (elegivelV[v] or 0) + a[2] end
            end
            for _, a in ipairs(agoraL) do
                local v = a[3] or "?"
                agoraV[v] = (agoraV[v] or 0) + a[2]
            end
            local vendidos = 0
            for v, qAntes in pairs(antesV) do
                local sumiu = math.max(0, qAntes - (agoraV[v] or 0))
                vendidos = vendidos + math.min(elegivelV[v] or 0, sumiu)
            end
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
