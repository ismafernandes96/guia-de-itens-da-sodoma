-- GPS de Profissão - onde ficam os veios e as ervas
-- Os pontos aparecem só no mapinha do guia de profissão (Interface.lua). No mapa-múndi ficam apenas os
-- treinadores da etapa de treinar e o destino que você marca: pontos demais poluíam o mapa do jogador.
--
-- De onde vêm os pontos, nesta ordem:
--  * Dados\NosFixos.lua: minérios, posições vistas no WoW Forever (fixas, já em ordem de rota).
--  * QuestieDB, se estiver instalado (opcional).
--  * Banco embutido (Dados\Nos.lua): posições do CMaNGOS (GPLv3), em coordenadas do mundo.

local ADDON, GPS = ...

local PONTO_COLETA = "Interface\\AddOns\\GPSProfissao\\Icone\\PontoColeta"
local PONTO_TREINADOR = "Interface\\AddOns\\GPSProfissao\\Icone\\PontoTreinador"
local TAMANHO_PONTO = 13   -- tamanho na tela, em pixels
local MAX_PONTOS = 800

-- Item coletado -> IDs dos objetos do jogo (veios e ervas) que dão esse item.
-- São só números de identificação; as posições são lidas do QuestieDB em tempo real.
GPS.OBJETOS = {
    -- Minérios
    [2770] = { 1731, 2055, 3763, 103713 },              -- Cobre
    [2771] = { 1732, 2054, 3764, 103711 },              -- Estanho
    [2775] = { 1733, 73940, 105569 },                   -- Prata
    [2772] = { 1735 },                                  -- Ferro
    [2776] = { 1734, 73941, 150080 },                   -- Ouro
    [3858] = { 2040, 123310, 150079, 176645 },          -- Mitril
    [7911] = { 2047, 123309, 150081 },                  -- Veraprata
    [11370] = { 165658 },                               -- Ferro Negro
    [10620] = { 324, 123848, 150082, 175404, 176643, 177388 }, -- Tório
    [248815] = { 566779 },                              -- Tório Pesado (Heavy Thorium, Mount Hyjal)
    -- Ervas
    [2447] = { 1618, 3724 },     -- Flor-da-paz
    [765] = { 1617, 3725 },      -- Folha-prata
    [2449] = { 1619, 3726 },     -- Raiz-da-terra
    [785] = { 1620, 3727 },      -- Magiroyal
    [2450] = { 1621, 3729 },     -- Espinheira
    [3820] = { 2045 },           -- Alga-estranguladora
    [2453] = { 1622, 3730 },     -- Ervacontusa
    [3355] = { 1623 },           -- Flor-de-aço Selvagem
    [3369] = { 1628 },           -- Musgo Tumular
    [3356] = { 1624 },           -- Sangue-real
    [3357] = { 2041 },           -- Raiz-da-vida
    [3818] = { 2042 },           -- Folha-desbotada
    [3821] = { 2046 },           -- Espinho-de-ouro
    [3358] = { 2043 },           -- Bigode de Khadgar
    [3819] = { 2044 },           -- Mordida-do-inverno
    [4625] = { 2866 },           -- Flor-de-fogo
    [8831] = { 142140, 180165 }, -- Lótus Roxo
    [8836] = { 142141, 176642 }, -- Lágrimas de Arthas
    [8838] = { 142142, 176636, 180164 }, -- Erva-do-sol
    [8839] = { 142143 },         -- Erva-cega
    [8845] = { 142144 },         -- Cogumelo Fantasma
    [8846] = { 142145, 176637 }, -- Sangue-de-grom
    [13464] = { 176583, 176638, 180167 }, -- Sansam Dourado
    [13463] = { 176584, 176639, 180168 }, -- Folha-de-sonho
    [13465] = { 176586, 176640, 180166 }, -- Sálvia-prata-da-montanha
    [13466] = { 176587, 176641 },         -- Flor-da-peste
    [13467] = { 176588 },                 -- Chapéu-de-gelo
    [13468] = { 176589 },                 -- Lótus Negro
}

----------------------------------------------------------------------
-- Leitura do QuestieDB
----------------------------------------------------------------------

function GPS:TemQuestieDB()
    return type(LibQuestieDB) == "table" and type(LibQuestieDB.Object) == "table"
        and type(LibQuestieDB.Object.spawns) == "function"
end

-- O QuestieDB guarda as posições por "área" do jogo; o mapa usa outro número (uiMapID).
function GPS:MapaDaArea(area)
    if self.areaParaMapa == nil then
        self.areaParaMapa = false
        local ok, zonas = pcall(function() return LibQuestieDB.Support.Get("ZoneDB") end)
        if ok and type(zonas) == "table" and type(zonas.private) == "table" then
            local tabela = {}
            for _, campo in ipairs({ "areaIdToUiMapId", "areaIdToUiMapIdOverride" }) do
                local fonte = zonas.private[campo]
                if type(fonte) == "string" and loadstring then
                    local funcao = loadstring(fonte)
                    if funcao then
                        local okF, t = pcall(funcao)
                        fonte = okF and t or nil
                    end
                end
                if type(fonte) == "table" then
                    for a, m in pairs(fonte) do tabela[a] = m end
                end
            end
            self.areaParaMapa = tabela
        end
    end
    return self.areaParaMapa and self.areaParaMapa[area]
end

-- Posições de um item no QuestieDB, agrupadas por mapa: { [uiMapID] = { {x, y, item}, ... } }
-- Usa a leitura "crua" (GetRaw): o Questie esconde veios e ervas da leitura normal.
function GPS:NosDoQuestie(itemID)
    if not self:TemQuestieDB() or not self.OBJETOS[itemID] then return {} end
    self.cacheQuestie = self.cacheQuestie or {}
    if self.cacheQuestie[itemID] then return self.cacheQuestie[itemID] end

    local Objeto = LibQuestieDB.Object
    local porMapa = {}
    for _, objeto in ipairs(self.OBJETOS[itemID]) do
        local ok, spawns
        if Objeto.GetRaw then ok, spawns = pcall(Objeto.GetRaw, objeto, "spawns") end
        if not ok or type(spawns) ~= "table" or next(spawns) == nil then
            ok, spawns = pcall(Objeto.spawns, objeto)
        end
        if ok and type(spawns) == "table" then
            for area, lista in pairs(spawns) do
                local mapa = self:MapaDaArea(area)
                if mapa and mapa > 0 and type(lista) == "table" then
                    porMapa[mapa] = porMapa[mapa] or {}
                    for _, c in ipairs(lista) do
                        if type(c) == "table" and c[1] and c[2] and c[1] >= 0 then
                            table.insert(porMapa[mapa], { x = c[1] / 100, y = c[2] / 100, item = itemID })
                        end
                    end
                end
            end
        end
    end
    self.cacheQuestie[itemID] = porMapa
    return porMapa
end

----------------------------------------------------------------------
-- Banco embutido (coordenadas do mundo -> mapa da zona aberta)
----------------------------------------------------------------------

local function ContinenteDoMapa(mapa)
    local m, voltas = mapa, 0
    while m and voltas < 10 do
        if m == 1415 then return 0, 1415 end -- Reinos do Leste
        if m == 1414 then return 1, 1414 end -- Kalimdor
        local info = C_Map.GetMapInfo(m)
        m = info and info.parentMapID
        voltas = voltas + 1
    end
end

local function Converter(continente, wx, wy, trocar, mapa)
    local v = trocar and CreateVector2D(wy, wx) or CreateVector2D(wx, wy)
    local ok, _, pos = pcall(C_Map.GetMapPosFromWorldPos, continente, v, mapa)
    if ok and pos then return pos:GetXY() end
end

local function Dentro(x, y) return x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 end

function GPS:ConversaoDisponivel()
    return C_Map and C_Map.GetMapPosFromWorldPos and C_Map.GetMapInfo and CreateVector2D and true or false
end

-- Descobre sozinho a ordem dos eixos: testa os veios de cobre dos Reinos do Leste
-- das duas formas e fica com a que cai dentro do mapa do continente.
function GPS:TrocarEixos()
    if self.trocarXY ~= nil then return self.trocarXY end
    local lista = self.NOS_MUNDO and self.NOS_MUNDO[2770] and self.NOS_MUNDO[2770][0]
    local normal, trocado = 0, 0
    if lista and self:ConversaoDisponivel() then
        for i = 1, math.min(#lista - 1, 400), 2 do
            if Dentro(Converter(0, lista[i], lista[i + 1], false, 1415)) then normal = normal + 1 end
            if Dentro(Converter(0, lista[i], lista[i + 1], true, 1415)) then trocado = trocado + 1 end
        end
    end
    self.testeEixos = { normal = normal, trocado = trocado }
    self.trocarXY = trocado > normal
    return self.trocarXY
end

function GPS:NosEmbutidosNoMapa(itemID, mapa)
    self.cacheEmbutido = self.cacheEmbutido or {}
    self.cacheEmbutido[itemID] = self.cacheEmbutido[itemID] or {}
    local cache = self.cacheEmbutido[itemID]
    if cache[mapa] then return cache[mapa] end

    local res = {}
    cache[mapa] = res
    local dados = self.NOS_MUNDO and self.NOS_MUNDO[itemID]
    if not dados or not self:ConversaoDisponivel() then return res end
    local info = C_Map.GetMapInfo(mapa)
    if not info or (info.mapType and info.mapType < 3) then return res end -- só mapas de zona
    local continente, mapaCont = ContinenteDoMapa(mapa)
    local lista = continente and dados[continente]
    if not lista then return res end

    local trocar = self:TrocarEixos()
    local temZona = C_Map.GetMapInfoAtPosition ~= nil
    for i = 1, #lista - 1, 2 do
        local wx, wy = lista[i], lista[i + 1]
        local x, y = Converter(continente, wx, wy, trocar, mapa)
        if Dentro(x, y) then
            -- Tira pontos da zona vizinha que caem no retângulo deste mapa
            local manter = true
            if temZona then
                local cx, cy = Converter(continente, wx, wy, trocar, mapaCont)
                if cx then
                    local zona = C_Map.GetMapInfoAtPosition(mapaCont, cx, cy)
                    if zona and zona.mapID and zona.mapID ~= mapa and zona.mapID ~= mapaCont
                        and zona.parentMapID ~= mapa then
                        manter = false
                    end
                end
            end
            if manter then table.insert(res, { x = x, y = y, item = itemID }) end
        end
    end
    return res
end

-- Pontos fixos (Dados\NosFixos.lua), na ordem da rota. nil = esta zona não tem lista fixa deste minério.
local fixosLidos = {}
function GPS:NosFixos(chaveItem, mapa)
    local porMapa = self.NOS_FIXOS and self.NOS_FIXOS[tostring(chaveItem)]
    local texto = porMapa and porMapa[mapa]
    if not texto then return nil end
    local ck = chaveItem .. ":" .. mapa
    if fixosLidos[ck] then return fixosLidos[ck] end
    local item = tonumber((tostring(chaveItem):match("%d+")))
    local res = {}
    for i = 1, #texto - 3, 4 do
        res[#res + 1] = { x = tonumber(texto:sub(i, i + 1), 36) / 1000, y = tonumber(texto:sub(i + 2, i + 3), 36) / 1000,
            item = item, fixo = true }
    end
    fixosLidos[ck] = res
    return res
end

-- Pontos de um item num mapa: lista fixa, QuestieDB (se tiver ali) ou o banco embutido
function GPS:NosDoItemNoMapa(itemID, mapa)
    local f, rico = self:NosFixos(itemID, mapa), self:NosFixos(itemID .. "r", mapa)
    if f or rico then return f or rico end
    local q = self:NosDoQuestie(itemID)[mapa]
    if q and #q > 0 then return q end
    return self:NosEmbutidosNoMapa(itemID, mapa)
end

-- Pontos de coleta da missão num mapa. São sempre os mesmos: coletar não faz brotar ponto novo.
-- Com lista fixa, vale só o minério principal: os raros (Prata, Ouro, Veraprata) nascem nos mesmos lugares.
function GPS:NosNoMapa(chave, etapa, mapa)
    local res = {}
    if not etapa or etapa.tipo ~= "coletar" or not mapa then return res end
    local fixos
    for _, item in ipairs(etapa.itens or {}) do
        fixos = fixos or self:NosFixos(item.nos or item.id, mapa)
    end
    if fixos then
        -- Ferro Negro tem veio só dele: entra junto, depois da rota
        local negro
        for _, item in ipairs(etapa.itens) do negro = negro or item.id == 11370 end
        local extra = negro and self:NosDoItemNoMapa(11370, mapa) or {}
        if #extra == 0 then return fixos end
        local ck = chave .. ":" .. mapa .. ":" .. #fixos .. ":" .. #extra
        if not fixosLidos[ck] then -- a mesma tabela sempre: o mapinha só redesenha quando ela muda
            for _, no in ipairs(fixos) do res[#res + 1] = no end
            for _, no in ipairs(extra) do res[#res + 1] = { x = no.x, y = no.y, item = 11370 } end
            fixosLidos[ck] = res
        end
        return fixosLidos[ck]
    end
    for _, item in ipairs(etapa.itens or {}) do
        for _, no in ipairs(self:NosDoItemNoMapa(item.id, mapa)) do res[#res + 1] = no end
    end
    return res
end

-- "Próximo ponto": o mais perto de você; clicando de novo, segue a volta da rota.
function GPS:ProximoDaRota(mapa)
    local nos = self.chaveAtual and self.etapaAtual and self:NosNoMapa(self.chaveAtual, self.etapaAtual, mapa) or {}
    if #nos == 0 then return self:Print("esta zona não tem pontos.") end
    local r = self.rotaAtual
    local i
    if r and r.nos == nos and GetTime() - r.t < 900 then
        i = r.i % #nos + 1
    else
        local px, py = self:JogadorNoMapa(mapa)
        local menor
        for k, no in ipairs(nos) do
            local d = px and ((no.x - px) * 1.5) ^ 2 + (no.y - py) ^ 2 or k
            if not menor or d < menor then i, menor = k, d end
        end
    end
    self:MarcarPontoDaRota(mapa, nos, i)
end

function GPS:MarcarPontoDaRota(mapa, nos, i)
    local no = nos[i]
    if not no then return end
    self.rotaAtual = { nos = nos, i = i, t = GetTime(), mapa = mapa }
    self:MarcarNoMapa({ mapa = mapa, x = no.x, y = no.y,
        nome = string.format("%s (ponto %d de %d)", self:NomeItem({ id = no.item }), i, #nos) }, true)
    self:AtualizarInterface()
end

-- Quantos pontos a missão tem em cada zona recomendada
function GPS:ContarNosPorMapa(chave, etapa)
    local contagem = {}
    if not etapa or etapa.tipo ~= "coletar" or not etapa.onde then return contagem end
    for _, grupo in pairs(etapa.onde) do
        for _, p in ipairs(grupo) do
            if not contagem[p.mapa] then contagem[p.mapa] = #self:NosNoMapa(chave, etapa, p.mapa) end
        end
    end
    return contagem
end

----------------------------------------------------------------------
-- Treinadores no mapa-múndi (sistema oficial de marcadores do mapa)
----------------------------------------------------------------------

-- Lista do que desenhar num mapa: { x, y, textura, titulo, detalhe }
-- Pontos compartilhados: em muitos lugares o jogo sorteia qual minério (ou erva) nasce.
-- Ex.: em Stranglethorn o mesmo ponto pode virar Tin, Silver, Iron, Gold ou Mithril.
local MINERIOS = { 2770, 2771, 2775, 2772, 2776, 3858, 7911, 11370, 10620, 248815 }
local function Grupo(itemID)
    for _, id in ipairs(MINERIOS) do if id == itemID then return MINERIOS, "minerio" end end
    local ervas = {}
    for id in pairs(GPS.OBJETOS) do
        local minerio = false
        for _, m in ipairs(MINERIOS) do if m == id then minerio = true end end
        if not minerio then table.insert(ervas, id) end
    end
    return ervas, "erva"
end

local function Chave(x, y) return math.floor(x * 1000 + 0.5) .. ":" .. math.floor(y * 1000 + 0.5) end

-- { ["x:y"] = { itemID, ... } } com todos os minérios (ou ervas) que podem nascer em cada ponto do mapa
function GPS:CandidatosNoMapa(mapa, itemID)
    local grupo, tipo = Grupo(itemID)
    self.cacheCandidatos = self.cacheCandidatos or {}
    local ck = tipo .. mapa
    if self.cacheCandidatos[ck] then return self.cacheCandidatos[ck] end
    local idx = {}
    for _, id in ipairs(grupo) do
        for _, no in ipairs(self:NosDoItemNoMapa(id, mapa)) do
            local k = Chave(no.x, no.y)
            idx[k] = idx[k] or {}
            local ja = false
            for _, v in ipairs(idx[k]) do if v == id then ja = true end end
            if not ja then table.insert(idx[k], id) end
        end
    end
    self.cacheCandidatos[ck] = idx
    return idx
end

function GPS:CandidatosDoPonto(mapa, itemID, x, y)
    return self:CandidatosNoMapa(mapa, itemID)[Chave(x, y)] or { itemID }
end

function GPS:DadosDosPinosRota(mapa)
    local lista = {}
    if GPSProfissaoDB.semPinos or not self.chaveAtual or not self.etapaAtual or not mapa then return lista end
    local chave, etapa = self.chaveAtual, self.etapaAtual
    local def = self.profissoes[chave]

    if etapa.tipo == "treinar" then
        local faccao = UnitFactionGroup("player")
        for _, t in ipairs(def.treinadores or {}) do
            if t.mapa == mapa and (t.faccao == "todos" or t.faccao == faccao) and t.ate >= etapa.max then
                table.insert(lista, {
                    x = t.x, y = t.y, mapa = mapa, textura = PONTO_TREINADOR,
                    titulo = "Treinador de " .. def.nome .. ": " .. t.nome,
                    detalhe = "Ensina até a skill " .. t.ate,
                })
            end
        end
    end
    return lista
end

function GPS:DadosDosPinos(mapa) return self:DadosDosPinosRota(mapa) end

-- Zonas com mais pontos de um minério/erva (banco embutido), da maior para a menor
local zonasCache = {}
function GPS:ZonasDoItem(id)
    if zonasCache[id] then return zonasCache[id] end
    local res = {}
    if not self:ConversaoDisponivel() then return res end
    local porMapa = {}
    for cont, lista in pairs(self.NOS_MUNDO and self.NOS_MUNDO[id] or {}) do
        for i = 1, #lista - 1, 2 do
            local pt = self:PontoDoMundo(cont, lista[i], lista[i + 1])
            if pt then
                porMapa[pt.mapa] = porMapa[pt.mapa] or { mapa = pt.mapa, n = 0, cont = cont, sx = 0, sy = 0 }
                local z = porMapa[pt.mapa]
                z.n, z.sx, z.sy = z.n + 1, z.sx + pt.x, z.sy + pt.y
            end
        end
    end
    -- onde há lista fixa, ela é que vale
    for _, ck in ipairs({ tostring(id), id .. "r" }) do
        for mapa in pairs(self.NOS_FIXOS and self.NOS_FIXOS[ck] or {}) do
            local z = { mapa = mapa, n = 0, cont = ContinenteDoMapa(mapa), sx = 0, sy = 0 }
            for _, no in ipairs(self:NosDoItemNoMapa(id, mapa)) do z.n, z.sx, z.sy = z.n + 1, z.sx + no.x, z.sy + no.y end
            porMapa[mapa] = z
        end
    end
    for _, z in pairs(porMapa) do table.insert(res, z) end
    table.sort(res, function(a, b) return a.n > b.n end)
    zonasCache[id] = res
    return res
end

-- Leva ao lugar com mais deste material: a zona onde você está (se tiver bastante), senão a zona
-- com mais pontos do seu continente, senão a maior de todas. Marca o ponto mais perto (ou o meio
-- dos pontos) com o destino do jogo.
function GPS:LevarAoMaterial(id)
    local nome = self:NomeItem({ id = id })
    local zonas = self:ZonasDoItem(id)
    if #zonas == 0 then
        -- não é coleta: tenta os monstros que derrubam
        local lista = self.DROPS and self.DROPS[id]
        if lista and #lista > 0 then
            local melhor
            for _, d in ipairs(lista) do if not melhor or d[2] > melhor[2] then melhor = d end end
            local pt = self:PontoDoMundo(melhor[5], melhor[6], melhor[7])
            if pt then
                pt.nome = string.format("%s (derruba %s, %s%%)", melhor[1], nome, melhor[2] >= 10 and string.format("%d", melhor[2]) or string.format("%.1f", melhor[2]))
                return self:MarcarNoMapa(pt)
            end
        end
        return self:Print("não sei onde achar " .. nome .. " no mundo.")
    end
    -- 1) Lugares confirmados (você ou a guilda viram este item nascer ali): vai no mais perto
    if self.Nascimentos then
        local melhor
        for mapa, lista in pairs(self:Nascimentos(id)) do
            for _, c in ipairs(lista) do
                local d = self:DistanciaMundo(mapa, c.x, c.y)
                if d < math.huge and (not melhor or d < melhor.d) then melhor = { mapa = mapa, x = c.x, y = c.y, d = d } end
            end
        end
        if melhor then
            self:MarcarNoMapa({ mapa = melhor.mapa, x = melhor.x, y = melhor.y,
                nome = nome .. " (nasce aqui: confirmado)" }, true)
            return
        end
    end
    local mapaAqui = self:PosicaoJogador()
    local _, contAqui = nil, nil
    local escolhida
    for _, z in ipairs(zonas) do
        if z.mapa == mapaAqui and z.n >= 5 then escolhida = z break end
    end
    if not escolhida and mapaAqui then
        local info = C_Map.GetMapInfo(mapaAqui)
        local m, voltas = mapaAqui, 0
        while m and voltas < 10 do
            if m == 1415 then contAqui = 0 break end
            if m == 1414 then contAqui = 1 break end
            local i = C_Map.GetMapInfo(m); m = i and i.parentMapID; voltas = voltas + 1
        end
        for _, z in ipairs(zonas) do if z.cont == contAqui then escolhida = z break end end
    end
    escolhida = escolhida or zonas[1]
    -- ponto: o mais perto de você se estiver na zona; senão o ponto mais perto do meio dos pontos
    local pontos = self:NosDoItemNoMapa(id, escolhida.mapa)
    local alvo
    local _, px, py = self:PosicaoJogador()
    local cx, cy = escolhida.sx / escolhida.n, escolhida.sy / escolhida.n
    if mapaAqui ~= escolhida.mapa then px, py = cx, cy end
    for _, no in ipairs(pontos) do
        local d = (no.x - px) ^ 2 + (no.y - py) ^ 2
        if not alvo or d < alvo.d then alvo = { x = no.x, y = no.y, d = d } end
    end
    alvo = alvo or { x = cx, y = cy }
    self:MarcarNoMapa({ mapa = escolhida.mapa, x = alvo.x, y = alvo.y,
        nome = string.format("%s (%d pontos nesta zona)", nome, escolhida.n) }, true)
    local outras = {}
    for i = 1, math.min(3, #zonas) do
        if zonas[i] ~= escolhida then table.insert(outras, self:NomeZona(zonas[i].mapa) .. " " .. zonas[i].n) end
    end
    if #outras > 0 then self:Print("outras zonas boas de " .. nome .. ": " .. table.concat(outras, ", ") .. ".") end
end

-- Marcador (usa o modelo GPSProfissaoPinTemplate de Pino.xml)
GPSProfissaoPinMixin = CreateFromMixins(MapCanvasPinMixin or {})

function GPSProfissaoPinMixin:OnLoad()
    -- o jogo protege esta função nos marcadores; chamada por um addon, ela gera o aviso de "ação bloqueada"
    self.SetPassThroughButtons = function() end
    if self.UseFrameLevelType then self:UseFrameLevelType("PIN_FRAME_LEVEL_AREA_POI") end
    -- Tamanho constante na tela: maior quando o mapa está com zoom
    if self.SetScalingLimits then self:SetScalingLimits(1, 0.9, 1.3) end
end

function GPSProfissaoPinMixin:OnAcquired(dados)
    self.dados = dados
    self.Textura:SetTexture(dados.textura)
    if self.Brilho then self.Brilho:SetTexture(dados.textura) end
    self:SetPosition(dados.x, dados.y)
    -- menor que antes (24 era grande demais no mapa); ponto que você já coletou fica verde
    local tam = dados.textura == PONTO_COLETA and (dados.aprendido and 14 or 12) or 18
    self:SetSize(tam, tam)
    if dados.aprendido then self.Textura:SetVertexColor(0.35, 1, 0.45) else self.Textura:SetVertexColor(1, 1, 1) end
    -- ponto sorteado fica um pouco mais apagado que o ponto certo
    self:SetAlpha(dados.compartilhado and 0.65 or 1)
end

function GPSProfissaoPinMixin:OnMouseEnter()
    local d = self.dados
    if not d then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(GPS.COR .. "GPS de Profissão|r")
    GameTooltip:AddLine(d.titulo or "", 1, 1, 1)
    if d.sorteio then
        GameTooltip:AddLine(d.sorteio, 1, 0.82, 0, true)
        GameTooltip:AddLine("O jogo sorteia o que nasce neste ponto a cada vez. Confira o nome no minimapa.", 0.7, 0.7, 0.7, true)
    end
    if d.detalhe then GameTooltip:AddLine(d.detalhe, 0.7, 0.7, 0.7) end
    GameTooltip:AddLine("Clique: marcar como destino (aparece ao fechar o mapa)", 0.4, 0.8, 1)
    GameTooltip:Show()
end

function GPSProfissaoPinMixin:OnMouseLeave()
    GameTooltip:Hide()
end

function GPSProfissaoPinMixin:OnClick()
    local d = self.dados
    if d then GPS:MarcarNoMapa({ mapa = d.mapa, x = d.x, y = d.y, nome = d.titulo }, true) end
end

-- Provedor de dados: o mapa chama RefreshAllData ao abrir e ao trocar de zona
local Provedor = CreateFromMixins(MapCanvasDataProviderMixin or {})

function Provedor:RemoveAllData()
    self:GetMap():RemoveAllPinsByTemplate("GPSProfissaoPinTemplate")
end

function Provedor:RefreshAllData()
    self:RemoveAllData()
    local mapa = self:GetMap():GetMapID()
    local dados = GPS:DadosDosPinos(mapa)
    for _, d in ipairs(dados) do
        self:GetMap():AcquirePin("GPSProfissaoPinTemplate", d)
    end
    GPS.pinosNoMapa = #dados
end

function Provedor:OnMapChanged()
    self:RefreshAllData()
end

function GPS:AtualizarPinos()
    if self.provedor and self.provedor:GetMap() and WorldMapFrame:IsShown() then
        self.provedor:RefreshAllData()
    end
end

function GPS:LigarMapa()
    if self.mapaLigado or not WorldMapFrame or not WorldMapFrame.AddDataProvider or not MapCanvasDataProviderMixin then
        return
    end
    self.mapaLigado = true
    self.provedor = Provedor
    WorldMapFrame:AddDataProvider(Provedor)
end

----------------------------------------------------------------------
-- Distâncias (para o "Me leve lá" escolher o ponto mais perto de você)
----------------------------------------------------------------------

local function MundoDe(mapa, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
    local ok, continente, pos = pcall(C_Map.GetWorldPosFromMapPos, mapa, CreateVector2D(x, y))
    if ok and pos then return continente, pos end
end

-- Sua posição projetada no mapa de outra zona (pode dar fora de 0-1)
function GPS:JogadorNoMapa(mapaAlvo)
    local mapa, x, y = self:PosicaoJogador()
    if not mapa then return end
    if mapa == mapaAlvo then return x, y end
    local continente, mundo = MundoDe(mapa, x, y)
    if not mundo then return end
    local ok, _, pos = pcall(C_Map.GetMapPosFromWorldPos, continente, mundo, mapaAlvo)
    if ok and pos then return pos:GetXY() end
end

-- Distância em jardas entre você e um ponto (math.huge se for outro continente)
function GPS:DistanciaMundo(mapa, x, y)
    local m, px, py = self:PosicaoJogador()
    if not m or not x then return math.huge end
    local c1, w1 = MundoDe(m, px, py)
    local c2, w2 = MundoDe(mapa, x, y)
    if not w1 or not w2 or c1 ~= c2 then return math.huge end
    local ax, ay = w1:GetXY()
    local bx, by = w2:GetXY()
    return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
end

-- /gps diag: ajuda a descobrir por que um ponto não aparece
function GPS:Diagnostico()
    self:Print("diagnóstico:")
    local total = 0
    for _, porCont in pairs(self.NOS_MUNDO or {}) do
        for _, lista in pairs(porCont) do total = total + #lista / 2 end
    end
    print("  Banco embutido: " .. total .. " posições")
    print("  Conversão de coordenadas: " .. (self:ConversaoDisponivel() and "|cff40ff40disponível|r" or "|cffff4040indisponível neste cliente|r"))
    self:TrocarEixos()
    print(string.format("  Teste dos eixos: normal %d, trocado %d -> usando %s",
        self.testeEixos.normal, self.testeEixos.trocado, self.trocarXY and "trocado" or "normal"))
    print("  QuestieDB (opcional): " .. (self:TemQuestieDB() and "|cff40ff40instalado|r" or "não instalado"))
    local n = 0
    if self:TemQuestieDB() then
        self:MapaDaArea(0)
        for _ in pairs(self.areaParaMapa or {}) do n = n + 1 end
        print("  Zonas do QuestieDB reconhecidas: " .. n)
    end
    print("  Marcadores no mapa: " .. (self.mapaLigado and "|cff40ff40ativos|r" or "|cffff4040não ativados|r"))
    local etapa = self.etapaAtual
    if etapa then
        print("  Missão: " .. etapa.titulo)
        local mapa = self:PosicaoJogador()
        if mapa then
            print(string.format("  Pontos nesta zona (%s): %d", self:NomeZona(mapa), #self:NosNoMapa(self.chaveAtual, etapa, mapa)))
        end
        if etapa.tipo == "coletar" then
            print("  Zonas recomendadas:")
            for mapaZ, q in pairs(self:ContarNosPorMapa(self.chaveAtual, etapa)) do
                print(string.format("  - %s: %d pontos", self:NomeZona(mapaZ), q))
            end
        end
    end
    print("  Treinadores desenhados no último mapa aberto: " .. tostring(self.pinosNoMapa or 0))
    print("  Pontos recebidos de amigos nesta sessão: " .. tostring(self.recebidos or 0))
end

----------------------------------------------------------------------
-- Onde conseguir: zona de uma posição do mundo e NPCs que derrubam o item
----------------------------------------------------------------------

function GPS:ZonaDoMundo(mapa, wx, wy)
    if mapa ~= 0 and mapa ~= 1 then
        return self.INSTANCIAS and self.INSTANCIAS[mapa] or "masmorra"
    end
    self.cacheZonaMundo = self.cacheZonaMundo or {}
    local chave = mapa .. ":" .. wx .. ":" .. wy
    if self.cacheZonaMundo[chave] then return self.cacheZonaMundo[chave] end
    local nome = mapa == 0 and "Reinos do Leste" or "Kalimdor"
    if self:ConversaoDisponivel() and C_Map.GetMapInfoAtPosition then
        local cont = mapa == 0 and 1415 or 1414
        local x, y = Converter(mapa, wx, wy, self:TrocarEixos(), cont)
        if Dentro(x, y) then
            local info = C_Map.GetMapInfoAtPosition(cont, x, y)
            if info and info.name and info.mapID ~= cont then nome = info.name end
        end
    end
    self.cacheZonaMundo[chave] = nome
    return nome
end

-- { "Riverpaw Gnoll (11-12) - Westfall, 55%", ... }
function GPS:FontesDeDrop(itemID)
    local lista = self.DROPS and self.DROPS[itemID]
    if not lista then return nil end
    local res = {}
    for _, d in ipairs(lista) do
        local nivel = d[3] == d[4] and tostring(d[3]) or (d[3] .. "-" .. d[4])
        table.insert(res, string.format("%s (nv %s) - %s, %s%%", d[1], nivel, self:ZonaDoMundo(d[5], d[6], d[7]),
            (d[2] >= 10 and string.format("%d", d[2]) or string.format("%.1f", d[2]))))
    end
    return res
end

-- Posição do mundo -> ponto no mapa da zona { mapa = uiMapID, x, y } (para "Me leve lá" de monstros)
function GPS:PontoDoMundo(mapa, wx, wy)
    if (mapa ~= 0 and mapa ~= 1) or not self:ConversaoDisponivel() or not C_Map.GetMapInfoAtPosition then return nil end
    local cont = mapa == 0 and 1415 or 1414
    local trocar = self:TrocarEixos()
    local x, y = Converter(mapa, wx, wy, trocar, cont)
    if not Dentro(x, y) then return nil end
    local info = C_Map.GetMapInfoAtPosition(cont, x, y)
    if not info or info.mapID == cont then return nil end
    local zx, zy = Converter(mapa, wx, wy, trocar, info.mapID)
    if not Dentro(zx, zy) then return nil end
    return { mapa = info.mapID, x = zx, y = zy }
end
