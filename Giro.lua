-- Guia de Itens da Sodoma: quantos itens vendem por hora (estimativa pelos scans)
-- O jogo não mostra as vendas do leilão. O addon compara dois scans seguidos:
-- um anúncio que estava lá e sumiu antes de expirar provavelmente foi vendido.
--  • Anúncios que podiam ter expirado no intervalo (pouco tempo restante) não contam.
--  • Se o mesmo vendedor repôs a mesma quantidade com outro preço, é troca de preço, não venda.
--  • Anúncios muito caros (mais de 1,5x o preço justo) que somem quase sempre foram cancelados: não contam.
-- Precisa de dois scans com 15 min a 6 h de diferença. Quanto mais scans, melhor a média.

local ADDON, GPS = ...

local MIN_INTERVALO, MAX_INTERVALO = 15 * 60, 6 * 3600
-- duração máxima de cada faixa de tempo restante do leilão (1 curto, 2 médio, 3 longo, 4 muito longo)
local MAXIMO_RESTANTE = { [1] = 30 * 60, [2] = 2 * 3600, [3] = 12 * 3600, [4] = 48 * 3600 }
local PESO_NOVO = 0.35        -- média que acompanha o mercado (35% para a medida nova)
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

function GPS:RegistrarGiro(anuncios, agora)
    local foto = GPSProfissaoDB.giroFoto
    local giro = DB()
    local dt = foto and foto.t and (agora - foto.t)
    local comparar = dt and dt >= MIN_INTERVALO and dt <= MAX_INTERVALO

    if comparar then
        local horas = dt / 3600
        local ids = {}
        for id in pairs(foto.itens or {}) do ids[id] = true end
        for id in pairs(anuncios) do if foto.itens and foto.itens[id] then ids[id] = true end end
        for id in pairs(ids) do
            local antes = Ler(foto.itens[id])
            local agoraL = anuncios[id] or {}
            local justo = GPSProfissaoDB.precos[id] and GPSProfissaoDB.precos[id].min
            -- o que continua no leilão (mesmo vendedor, quantidade e preço) e trocas de preço (mesmo vendedor e quantidade)
            local iguais, trocas = {}, {}
            for _, a in ipairs(agoraL) do
                local k = (a[3] or "?") .. "|" .. a[2] .. "|" .. a[1]
                iguais[k] = (iguais[k] or 0) + 1
                local k2 = (a[3] or "?") .. "|" .. a[2]
                trocas[k2] = (trocas[k2] or 0) + 1
            end
            local vendidos = 0
            for _, a in ipairs(antes) do
                local k = (a[3] or "?") .. "|" .. a[2] .. "|" .. a[1]
                local k2 = (a[3] or "?") .. "|" .. a[2]
                if (iguais[k] or 0) > 0 then
                    iguais[k] = iguais[k] - 1
                    trocas[k2] = (trocas[k2] or 0) - 1
                elseif (trocas[k2] or 0) > 0 then
                    trocas[k2] = trocas[k2] - 1           -- repôs com outro preço: não é venda
                elseif dt >= (MAXIMO_RESTANTE[a[4]] or 0) then
                    -- podia ter expirado no intervalo: não conta
                elseif justo and a[1] > justo * 1.5 then
                    -- muito caro: quase sempre foi cancelado
                else
                    vendidos = vendidos + a[2]
                end
            end
            local porHora = vendidos / horas
            local g = giro[id] or { r = porHora, n = 0 }
            g.r = g.n == 0 and porHora or (g.r * (1 - PESO_NOVO) + porHora * PESO_NOVO)
            g.n, g.t = math.min(g.n + 1, 99), agora
            local dia = math.floor(agora / 86400)
            g.dia, g.hoje = dia, (g.dia == dia and (g.hoje or 0) or 0) + vendidos
            giro[id] = g
        end
    end

    -- guarda este scan para comparar com o próximo
    local itens = {}
    for id, lista in pairs(anuncios) do
        if Relevante(id) then itens[id] = Compactar(lista) end
    end
    GPSProfissaoDB.giroFoto = { t = agora, itens = itens }

    -- limpeza
    for id, g in pairs(giro) do
        if not g.t or agora - g.t > DIAS_GIRO * 86400 then giro[id] = nil end
    end
end

-- { porHora = 2.4, amostras = 3, hoje = 12 } ou nil se ainda não há dados
function GPS:GiroDoItem(id)
    local g = DB()[id]
    if not g or (g.n or 0) == 0 then return nil end
    return { porHora = g.r, amostras = g.n, hoje = (g.dia == math.floor(self:Agora() / 86400)) and g.hoje or 0 }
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
    if curto then return txt end
    return "|cffffd100Vende:|r " .. txt .. string.format(" |cff999999(estimado em %d comparação(ões) de scans)|r", g.amostras)
end

-- Quantas unidades dá para vender em um dia, mais ou menos, sendo o mais barato
-- (metade das vendas do dia: você divide o mercado com os outros vendedores)
function GPS:VendaPorDia(id)
    local g = self:GiroDoItem(id)
    if not g then return nil end
    return math.floor(g.porHora * 24 * 0.5)
end
