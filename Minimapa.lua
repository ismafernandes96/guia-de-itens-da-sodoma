-- Guia de Itens da Sodoma: aprender veios e ervas pelo minimapa
--
-- Quando você passa o mouse num ponto do minimapa (rastreamento de minério ou erva) e aparece
-- "Copper Vein", o addon calcula onde esse ponto está no mapa: a sua posição + a distância do
-- cursor até o centro do minimapa (convertida em jardas pelo zoom, e girada se o minimapa gira).
--
-- Para ter CERTEZA do lugar, a posição é encaixada no ponto de coleta conhecido mais perto
-- (banco do jogo, até ~35 jardas). Assim o addon fica sabendo que naquele exato lugar nasce Cobre,
-- e não só que "ali perto tem um veio" - isso resolve os pontos sorteados (Cobre/Estanho/Prata).
-- Pontos novos, longe de tudo que o addon conhece, só valem depois de vistos 2 vezes no mesmo lugar.
--
-- Isso NÃO cria pontos no mapa: vira memória ("aqui nasce Cobre"), usada pelo "Me leve lá"
-- (janela da profissão e GPS de Profissão), que passa a levar primeiro a esses lugares certos.
-- A memória vai para a guilda e os amigos que usam o addon.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo -- no Forever a função global não existe

local ENCAIXE_JARDAS = 35
local NOVO_JARDAS = 25

-- Nome do ponto no minimapa -> item
local MINERIOS = {
    ["Copper Vein"] = 2770, ["Tin Vein"] = 2771, ["Silver Vein"] = 2775, ["Iron Deposit"] = 2772,
    ["Gold Vein"] = 2776, ["Mithril Deposit"] = 3858, ["Truesilver Deposit"] = 7911,
    ["Small Thorium Vein"] = 10620, ["Rich Thorium Vein"] = 10620, ["Dark Iron Deposit"] = 11370,
    ["Heavy Thorium Vein"] = 248815,
    ["Ooze Covered Silver Vein"] = 2775, ["Ooze Covered Gold Vein"] = 2776, ["Ooze Covered Mithril Deposit"] = 3858,
    ["Ooze Covered Truesilver Deposit"] = 7911, ["Ooze Covered Thorium Vein"] = 10620,
    ["Ooze Covered Rich Thorium Vein"] = 10620,
}
local porNome
local function ItemDoNome(nome)
    if MINERIOS[nome] then return MINERIOS[nome] end
    if not porNome then
        -- ervas: o ponto tem o nome da própria erva
        porNome = {}
        for id in pairs(GPS.OBJETOS or {}) do
            local n = GetItemInfo(id)
            if n then porNome[n] = id end
        end
        if not next(porNome) then porNome = nil end -- nomes ainda carregando: tenta de novo depois
    end
    return porNome and porNome[nome]
end

-- Diâmetro do minimapa em jardas para cada zoom (fora e dentro de construções)
local FORA = { [0] = 466.6667, 400, 333.3333, 266.6667, 200, 133.3333 }
local DENTRO = { [0] = 300, 240, 180, 120, 80, 50 }

local function TamanhoDoMapa(mapa)
    if C_Map.GetMapWorldSize then
        local w, h = C_Map.GetMapWorldSize(mapa)
        if w and w > 0 then return w, h end
    end
    local ok, _, a = pcall(C_Map.GetWorldPosFromMapPos, mapa, CreateVector2D(0, 0))
    local ok2, _, b = pcall(C_Map.GetWorldPosFromMapPos, mapa, CreateVector2D(1, 1))
    if ok and ok2 and a and b then
        local ax, ay = a:GetXY()
        local bx, by = b:GetXY()
        return math.abs(ay - by), math.abs(ax - bx)
    end
end

-- Onde está o cursor (no minimapa), em coordenadas do mapa da zona
local function PosicaoDoCursor()
    local mapa = C_Map.GetBestMapForUnit("player")
    local pos = mapa and C_Map.GetPlayerMapPosition(mapa, "player")
    if not pos then return end
    local px, py = pos:GetXY()
    local largura, altura = TamanhoDoMapa(mapa)
    if not largura then return end
    local escala = Minimap:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    cx, cy = cx / escala, cy / escala
    local mx, my = Minimap:GetCenter()
    local dx, dy = cx - mx, cy - my
    local raioPx = Minimap:GetWidth() / 2
    if raioPx <= 0 or (dx * dx + dy * dy) > raioPx * raioPx * 1.05 then return end
    local zoom = Minimap:GetZoom() or 0
    local diametro = ((IsIndoors and IsIndoors()) and DENTRO or FORA)[zoom] or FORA[0]
    local jardasPorPx = (diametro / 2) / raioPx
    local leste, norte = dx * jardasPorPx, dy * jardasPorPx
    if GetCVar and GetCVar("rotateMinimap") == "1" and GetPlayerFacing then
        local t = GetPlayerFacing() or 0
        leste, norte = dx * math.cos(t) - dy * math.sin(t), dx * math.sin(t) + dy * math.cos(t)
        leste, norte = leste * jardasPorPx, norte * jardasPorPx
    end
    return mapa, px + leste / largura, py - norte / altura, largura, altura
end

-- Ponto de coleta conhecido mais perto (de qualquer minério/erva) - para encaixar a posição
local function MaisPerto(mapa, x, y, largura, altura)
    local melhor
    for id in pairs(GPS.OBJETOS or {}) do
        for _, no in ipairs(GPS:NosDoItemNoMapa(id, mapa)) do
            local d = math.sqrt(((no.x - x) * largura) ^ 2 + ((no.y - y) * altura) ^ 2)
            if not melhor or d < melhor.d then melhor = { x = no.x, y = no.y, d = d } end
        end
    end
    return melhor
end

----------------------------------------------------------------------
-- Memória "aqui nasce": GPSProfissaoDB.nascem[item][mapa] = { {x, y, n, t}, ... }
----------------------------------------------------------------------

local MESMO = 0.008
function GPS:LembrarNascimento(id, mapa, x, y)
    GPSProfissaoDB.nascem = GPSProfissaoDB.nascem or {}
    local porItem = GPSProfissaoDB.nascem
    porItem[id] = porItem[id] or {}
    porItem[id][mapa] = porItem[id][mapa] or {}
    local lista = porItem[id][mapa]
    for _, p in ipairs(lista) do
        if math.abs(p.x - x) < MESMO and math.abs(p.y - y) < MESMO then
            p.n, p.t = (p.n or 1) + 1, time()
            return false
        end
    end
    if #lista >= 200 then table.remove(lista, 1) end
    table.insert(lista, { x = x, y = y, n = 1, t = time() })
    return true
end

-- Lugares confirmados de um item num mapa (ou em todos)
function GPS:Nascimentos(id, mapa)
    local t = GPSProfissaoDB.nascem and GPSProfissaoDB.nascem[id]
    if not t then return {} end
    if mapa then return t[mapa] or {} end
    return t
end

-- Guilda e amigos (mesmo canal dos pontos de coleta, mensagem "K:")
function GPS:CompartilharNascimento(id, mapa, x, y)
    if GPSProfissaoDB.semCompartilhar or not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
    local msg = string.format("K:%d:%d:%d:%d", id, mapa, math.floor(x * 10000), math.floor(y * 10000))
    if IsInGuild and IsInGuild() then pcall(C_ChatInfo.SendAddonMessage, "GPSPROF", msg, "GUILD") end
end

local vistos = {}      -- pontos novos esperando a 2ª confirmação
local ultimo = {}      -- evita repetir o mesmo ponto toda hora
local function Aprender(nome)
    local id = ItemDoNome(nome)
    if not id then return end
    local chave = GPS:IndiceColeta()[id]
    if not chave then return end
    local mapa, x, y, largura, altura = PosicaoDoCursor()
    if not mapa or x < 0 or x > 1 or y < 0 or y > 1 then return end
    local perto = MaisPerto(mapa, x, y, largura, altura)
    local confirmado
    if perto and perto.d <= ENCAIXE_JARDAS then
        x, y, confirmado = perto.x, perto.y, true
    else
        -- ponto que o addon não conhecia: só vale se aparecer de novo no mesmo lugar
        local achou
        for _, v in ipairs(vistos) do
            if v.id == id and v.mapa == mapa and math.sqrt(((v.x - x) * largura) ^ 2 + ((v.y - y) * altura) ^ 2) <= NOVO_JARDAS then
                achou = v
                break
            end
        end
        if achou and GetTime() - achou.t > 3 then
            x, y, confirmado = (achou.x + x) / 2, (achou.y + y) / 2, true
        elseif not achou then
            table.insert(vistos, { id = id, mapa = mapa, x = x, y = y, t = GetTime() })
            if #vistos > 50 then table.remove(vistos, 1) end
        end
    end
    if not confirmado then return end
    local k = id .. ":" .. mapa .. ":" .. math.floor(x * 200) .. ":" .. math.floor(y * 200)
    if ultimo[k] and GetTime() - ultimo[k] < 300 then return end
    ultimo[k] = GetTime()
    if GPS:LembrarNascimento(id, mapa, x, y) then
        GPS.pontosMinimapa = (GPS.pontosMinimapa or 0) + 1
        GPS:CompartilharNascimento(id, mapa, x, y)
    end
end

local function LerDica()
    if GPSProfissaoDB.semMinimapa then return end
    if GameTooltip:GetOwner() ~= Minimap then return end
    for i = 1, GameTooltip:NumLines() do
        local fs = _G["GameTooltipTextLeft" .. i]
        local t = fs and fs:GetText()
        if t then
            -- tira ícones e cores; uma linha pode ter vários pontos (um por linha de texto)
            t = t:gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            for nome in t:gmatch("[^\n]+") do
                nome = nome:gsub("^%s+", ""):gsub("%s+$", "")
                if nome ~= "" then pcall(Aprender, nome) end
            end
        end
    end
end

if GameTooltip and Minimap then
    GameTooltip:HookScript("OnShow", function() pcall(LerDica) end)
end
