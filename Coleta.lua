-- GPS de Profissão - pontos no mapa
-- 1) Aprende sozinho onde ficam os veios e as ervas: cada coleta grava a posição.
-- 2) Aprende os vendedores de suprimentos quando você abre a janela deles.
-- 3) Monta a lista de locais da missão atual, do mais perto para o mais longe.
-- Cada profissão só usa os próprios pontos (minérios na Mineração, ervas no Herborismo).

local ADDON, GPS = ...

local MESMO_PONTO = 0.01  -- 1% do mapa: coletas tão próximas contam como o mesmo nó

function GPS:PosicaoJogador()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return end
    local mapa = C_Map.GetBestMapForUnit("player")
    if not mapa then return end
    local pos = C_Map.GetPlayerMapPosition(mapa, "player")
    if not pos then return end
    local x, y = pos:GetXY()
    if not x or (x == 0 and y == 0) then return end
    return mapa, x, y
end

-- item coletável -> chave da profissão
function GPS:IndiceColeta()
    if self.indiceColeta then return self.indiceColeta end
    local indice = {}
    for chave, def in pairs(self.profissoes) do
        for _, etapa in ipairs(def.etapas) do
            if etapa.tipo == "coletar" then
                for _, item in ipairs(etapa.itens or {}) do indice[item.id] = chave end
            end
        end
    end
    self.indiceColeta = indice
    return indice
end

----------------------------------------------------------------------
-- Aprender nós (veios e ervas)
----------------------------------------------------------------------

function GPS:RegistrarNo(chave, itemID, mapa, x, y)
    local nos = GPSProfissaoDB.nos
    nos[chave] = nos[chave] or {}
    nos[chave][mapa] = nos[chave][mapa] or {}
    local lista = nos[chave][mapa]
    for _, no in ipairs(lista) do
        if no.item == itemID and math.abs(no.x - x) < MESMO_PONTO and math.abs(no.y - y) < MESMO_PONTO then
            no.n = (no.n or 1) + 1
            return
        end
    end
    if #lista >= 300 then return false end -- zona cheia: a limpeza mantém só os mais coletados
    table.insert(lista, { x = x, y = y, item = itemID, n = 1 })
    self.novosPontos = (self.novosPontos or 0) + 1
    return true
end

function GPS:LOOT_READY()
    if not GetNumLootItems or not GetLootSlotLink then return end
    local mapa, x, y = self:PosicaoJogador()
    if not mapa then return end
    local indice = self:IndiceColeta()
    local gravou = {}
    for slot = 1, GetNumLootItems() do
        local link = GetLootSlotLink(slot)
        local id = link and tonumber(link:match("item:(%d+)"))
        local chave = id and indice[id]
        if chave and not gravou[id] then
            -- Só conta se veio de um objeto do mundo (veio/erva), não de um monstro
            local origem = GetLootSourceInfo and GetLootSourceInfo(slot)
            if not origem or tostring(origem):find("^GameObject") then
                if self:RegistrarNo(chave, id, mapa, x, y) then
                    self:CompartilharNo(id, mapa, x, y)
                end
                gravou[id] = true
            end
        end
    end
end
GPS.eventos:RegisterEvent("LOOT_READY")

----------------------------------------------------------------------
-- Aprender vendedores de suprimentos
----------------------------------------------------------------------

function GPS:MERCHANT_SHOW()
    if not GetMerchantNumItems or not GetMerchantItemID then return end
    local mapa, x, y = self:PosicaoJogador()
    local nome = UnitName("npc")
    if not mapa or not nome then return end
    for chave, def in pairs(self.profissoes) do
        local vende = {}
        for i = 1, GetMerchantNumItems() do
            local id = GetMerchantItemID(i)
            if id and def.suprimentos and def.suprimentos[id] then table.insert(vende, id) end
        end
        if #vende > 0 then
            GPSProfissaoDB.vendedores[chave] = GPSProfissaoDB.vendedores[chave] or {}
            local novo = not GPSProfissaoDB.vendedores[chave][nome]
            GPSProfissaoDB.vendedores[chave][nome] = { mapa = mapa, x = x, y = y, itens = vende }
            if novo then self:Print("vendedor de " .. def.nome .. " salvo no mapa: " .. nome) end
        end
    end
end
GPS.eventos:RegisterEvent("MERCHANT_SHOW")

----------------------------------------------------------------------
-- Locais da missão atual
----------------------------------------------------------------------

local function Contem(lista, id)
    for _, v in ipairs(lista or {}) do
        if (type(v) == "table" and v.id or v) == id then return true end
    end
    return false
end

function GPS:OrdenarPorDistancia(pontos)
    local mapa, px, py = self:PosicaoJogador()
    for i, p in ipairs(pontos) do p._ordem = i end
    table.sort(pontos, function(a, b)
        local aqui_a = (mapa and a.mapa == mapa and a.x) and true or false
        local aqui_b = (mapa and b.mapa == mapa and b.x) and true or false
        if aqui_a and aqui_b then
            return (a.x - px) ^ 2 + (a.y - py) ^ 2 < (b.x - px) ^ 2 + (b.y - py) ^ 2
        end
        if aqui_a ~= aqui_b then return aqui_a end
        return a._ordem < b._ordem
    end)
    return pontos
end

function GPS:VendedoresPara(chave, ids)
    local res = {}
    for nome, v in pairs(GPSProfissaoDB.vendedores[chave] or {}) do
        local serve = (ids == nil)
        for _, id in ipairs(v.itens) do
            if ids and Contem(ids, id) then serve = true end
        end
        if serve then
            table.insert(res, { mapa = v.mapa, x = v.x, y = v.y, nome = "Vendedor " .. nome })
        end
    end
    return res
end

function GPS:PontosDaEtapa(chave, etapa)
    local def = self.profissoes[chave]
    local faccao = UnitFactionGroup("player")
    local res = {}

    if etapa.tipo == "treinar" and etapa.guia then
        -- Missão ou livro: o NPC que dá a missão ou vende o livro
        for _, n in ipairs(etapa.guia.npcs or {}) do
            if n.faccao == "todos" or n.faccao == faccao then
                table.insert(res, { mapa = n.mapa, x = n.x, y = n.y, nome = n.nome })
            end
        end
    elseif etapa.tipo == "treinar" then
        -- Treinadores da sua facção que ensinam este rank
        for _, t in ipairs(def.treinadores or {}) do
            if (t.faccao == "todos" or t.faccao == faccao) and t.ate >= etapa.max then
                table.insert(res, { mapa = t.mapa, x = t.x, y = t.y, nome = "Treinador " .. t.nome })
            end
        end
        if etapa.itens then
            for _, p in ipairs(self:VendedoresPara(chave, etapa.itens)) do table.insert(res, p) end
        end

    elseif etapa.tipo == "coletar" then
        -- 1) Pontos de coleta na zona onde você está, do mais perto para o mais longe
        local mapaAtual = self:PosicaoJogador()
        if mapaAtual then
            local sorteados = {}
            for _, no in ipairs(self:NosNoMapa(chave, etapa, mapaAtual)) do
                local cands = (not no.aprendido and self.CandidatosDoPonto) and self:CandidatosDoPonto(mapaAtual, no.item, no.x, no.y) or { no.item }
                if #cands > 1 then
                    table.insert(sorteados, { mapa = mapaAtual, x = no.x, y = no.y,
                        nome = self:NomeItem({ id = no.item }) .. " (ponto sorteado: pode ser outro minério/erva)" })
                else
                    table.insert(res, { mapa = mapaAtual, x = no.x, y = no.y, nome = self:NomeItem({ id = no.item }) })
                end
            end
            -- primeiro os pontos certos (só desse item), depois os sorteados
            self:OrdenarPorDistancia(res)
            self:OrdenarPorDistancia(sorteados)
            for _, p in ipairs(sorteados) do table.insert(res, p) end
        end
        -- 2) Depois, as zonas recomendadas, da mais perto para a mais longe.
        --    Em cada zona, o destino é o ponto de coleta mais perto de você.
        local zonas, vistas = {}, {}
        for _, grupo in ipairs({ "todos", faccao }) do
            for _, p in ipairs((etapa.onde and etapa.onde[grupo]) or {}) do
                if p.mapa ~= mapaAtual and not vistas[p.mapa] then
                    vistas[p.mapa] = true
                    local nos = self:NosNoMapa(chave, etapa, p.mapa)
                    local px, py = self:JogadorNoMapa(p.mapa)
                    px, py = px or 0.5, py or 0.5
                    local melhor, menor
                    for _, no in ipairs(nos) do
                        local d = (no.x - px) ^ 2 + (no.y - py) ^ 2
                        if not menor or d < menor then melhor, menor = no, d end
                    end
                    table.insert(zonas, {
                        mapa = p.mapa, no = melhor, n = #nos,
                        distancia = melhor and self:DistanciaMundo(p.mapa, melhor.x, melhor.y) or math.huge,
                    })
                end
            end
        end
        table.sort(zonas, function(a, b) return a.distancia < b.distancia end)
        for _, z in ipairs(zonas) do
            table.insert(res, {
                mapa = z.mapa,
                nome = z.no and (self:NomeItem({ id = z.no.item }) .. " mais perto de você") or nil,
                x = z.no and z.no.x, y = z.no and z.no.y,
                dica = z.n > 0 and (z.n .. " pontos de coleta no mapa") or "zona recomendada",
            })
        end
        return res

    elseif etapa.tipo == "craftar" then
        for _, p in ipairs(self:VendedoresPara(chave, etapa.reagentes)) do table.insert(res, p) end
    end

    return self:OrdenarPorDistancia(res)
end

-- Quantos pontos aprendidos a missão atual tem
function GPS:ContarAprendidos(chave, etapa)
    local n = 0
    if etapa.tipo ~= "coletar" then return 0 end
    for _, lista in pairs(GPSProfissaoDB.nos[chave] or {}) do
        for _, no in ipairs(lista) do
            if Contem(etapa.itens, no.item) then n = n + 1 end
        end
    end
    return n
end

----------------------------------------------------------------------
-- Compartilhar pontos novos com a guilda e o grupo (quem usa o GPS)
----------------------------------------------------------------------

local PREFIXO = "GPSPROF"
local Enviar = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIXO)
elseif RegisterAddonMessagePrefix then
    RegisterAddonMessagePrefix(PREFIXO)
end

function GPS:CompartilharNo(itemID, mapa, x, y)
    if not Enviar or GPSProfissaoDB.semCompartilhar then return end
    local msg = string.format("N:%d:%d:%d:%d", itemID, mapa, math.floor(x * 10000), math.floor(y * 10000))
    if IsInGuild and IsInGuild() then pcall(Enviar, PREFIXO, msg, "GUILD") end
    if self.AmigosForaDaGuilda then
        for _, nome in ipairs(self:AmigosForaDaGuilda()) do pcall(Enviar, PREFIXO, msg, "WHISPER", nome) end
    end
    if self.EnviarCanal then self:EnviarCanal(PREFIXO, msg) end
    if IsInRaid and IsInRaid() then
        pcall(Enviar, PREFIXO, msg, "RAID")
    elseif IsInGroup and IsInGroup() then
        pcall(Enviar, PREFIXO, msg, "PARTY")
    end
end

function GPS:CHAT_MSG_ADDON(prefixo, msg, canal, remetente)
    if prefixo == "GPSPRECO" then return self:MensagemPrecos(msg, canal, remetente) end
    if prefixo ~= PREFIXO or GPSProfissaoDB.semCompartilhar then return end
    local eu = UnitName("player")
    if remetente and Ambiguate and Ambiguate(remetente, "short") == eu then return end
    if canal == "CHANNEL" and self.PodeOuvir and not self:PodeOuvir(remetente, canal) then return end
    local item, mapa, x, y = msg:match("^N:(%d+):(%d+):(%d+):(%d+)$")
    item, mapa, x, y = tonumber(item), tonumber(mapa), tonumber(x), tonumber(y)
    if not (item and mapa and x and y) or x > 10000 or y > 10000 then return end
    local chave = self:IndiceColeta()[item]
    if chave and self:RegistrarNo(chave, item, mapa, x / 10000, y / 10000) then
        self.recebidos = (self.recebidos or 0) + 1
    end
end
GPS.eventos:RegisterEvent("CHAT_MSG_ADDON")
