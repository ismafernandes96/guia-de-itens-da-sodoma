-- Guia de Itens da Sodoma: a rede que evolui sozinha
--
-- Cada vez que você faz um scan da Casa de Leilões, o addon manda para a rede (guilda, amigos e
-- o canal do addon) tudo o que aprendeu sobre profissões desde a última vez:
--   * receitas (o que cada uma usa, quanto rende, recarga)      -> "C:" (já existia)
--   * itens que dropam / se coletam                              -> "L:" (já existia)
--   * preço dos vendedores                                       -> "V:" (já existia)
--   * lugares confirmados onde nasce cada minério/erva (minimapa) -> "Y:K:"
--   * pontos de coleta que você coletou                           -> "Y:N:"
-- Uma vez por dia vai TUDO (não só o novo), para quem entrou depois também receber.
-- Quem recebe junta com o que já sabe; de desconhecidos (canal aberto) só vale o que 2 pessoas
-- diferentes confirmarem. As mensagens saem devagar (fila da rede), sem travar o jogo nem o chat.

local ADDON, GPS = ...
local MAX_MENSAGENS = 150  -- por sincronia
local TAMANHO = 240

local function B36(n)
    n = math.floor(n or 0)
    if n == 0 then return "0" end
    local s, d = "", "0123456789abcdefghijklmnopqrstuvwxyz"
    while n > 0 do
        local r = n % 36
        s = d:sub(r + 1, r + 1) .. s
        n = math.floor(n / 36)
    end
    return s
end

-- Junta pedaços em mensagens de até 240 caracteres
local function Empacotar(cabecalho, pedacos, saida)
    local msg = cabecalho
    for _, p in ipairs(pedacos) do
        if #msg + #p + 1 > TAMANHO then
            table.insert(saida, msg)
            msg = cabecalho
        end
        msg = msg .. (msg == cabecalho and "" or ",") .. p
    end
    if msg ~= cabecalho then table.insert(saida, msg) end
end

function GPS:SincronizarConhecimento(forcarTudo)
    if GPSProfissaoDB.semPrecosRede or not self.EnviarParaRede then return end
    local agora = self:Agora()
    local ultima = GPSProfissaoDB.ultimaSincronia or 0
    local tudo = forcarTudo or (agora - (GPSProfissaoDB.ultimaSincroniaTotal or 0) > 86400)
    local desde = tudo and 0 or ultima
    local saida = {}

    -- Receitas
    local receitas = {}
    for produto, r in pairs(GPSProfissaoDB.receitas or {}) do
        if (r.t or 0) > desde and self.LinhaDeReceita then
            local l = self:LinhaDeReceita(produto)
            if l then table.insert(receitas, l) end
        end
    end
    Empacotar("C:", receitas, saida)

    -- Itens que dropam / se coletam
    local drops = {}
    for id, t in pairs(GPSProfissaoDB.dropavel or {}) do
        if (tonumber(t) or 0) > desde then table.insert(drops, B36(id)) end
    end
    Empacotar("L:", drops, saida)

    -- Preço dos vendedores (só os que você mesmo viu)
    local vend = {}
    for id, v in pairs(GPSProfissaoDB.compraVendedor or {}) do
        if v.p and not v.rede and (v.t or 0) > desde then table.insert(vend, B36(id) .. "." .. B36(v.p)) end
    end
    Empacotar("V:", vend, saida)

    -- Lugares confirmados (minimapa)
    local conf = {}
    for id, porMapa in pairs(GPSProfissaoDB.nascem or {}) do
        for mapa, lista in pairs(porMapa) do
            for _, p in ipairs(lista) do
                if (p.t or 0) > desde then
                    table.insert(conf, B36(id) .. "." .. B36(mapa) .. "." .. B36(p.x * 10000) .. "." .. B36(p.y * 10000))
                end
            end
        end
    end
    Empacotar("Y:K:", conf, saida)

    -- Pontos que você coletou (uma vez por dia, junto com o "tudo")
    if tudo then
        local nos = {}
        for _, porMapa in pairs(GPSProfissaoDB.nos or {}) do
            for mapa, lista in pairs(porMapa) do
                for _, no in ipairs(lista) do
                    table.insert(nos, B36(no.item) .. "." .. B36(mapa) .. "." .. B36(no.x * 10000) .. "." .. B36(no.y * 10000))
                end
            end
        end
        Empacotar("Y:N:", nos, saida)
    end

    local n = math.min(#saida, MAX_MENSAGENS)
    for i = 1, n do self:EnviarParaRede(saida[i]) end
    GPSProfissaoDB.ultimaSincronia = agora
    if tudo then GPSProfissaoDB.ultimaSincroniaTotal = agora end
    if n > 0 then
        self:Print(string.format("conhecimento de profissões enviado para a rede (%d pacote%s%s).",
            n, n > 1 and "s" or "", tudo and ", tudo o que você sabe" or ", só o que é novo"))
    end
end

-- Depois do seu scan (os preços já saem; o conhecimento vai junto, um pouco depois)
local antigoDepois = GPS.DepoisDoScanAltas
function GPS:DepoisDoScanAltas(...)
    if antigoDepois then antigoDepois(self, ...) end
    C_Timer.After(20, function() pcall(GPS.SincronizarConhecimento, GPS) end)
end

----------------------------------------------------------------------
-- Recebendo "Y:" (lugares e pontos de coleta)
----------------------------------------------------------------------

local relatos = {}
local function Confirmado(chave, quem)
    relatos[chave] = relatos[chave] or {}
    relatos[chave][quem] = true
    local n = 0
    for _ in pairs(relatos[chave]) do n = n + 1 end
    return n >= 2
end

function GPS:ReceberLugares(msg, remetente, confiavel)
    local tipo, corpo = msg:match("^Y:(%a):(.+)$")
    if not corpo then return end
    local quem = Ambiguate(remetente, "short")
    local indice = self:IndiceColeta()
    local novos = 0
    for a, b, c, d in corpo:gmatch("(%w+)%.(%w+)%.(%w+)%.(%w+)") do
        local id, mapa, x, y = tonumber(a, 36), tonumber(b, 36), tonumber(c, 36), tonumber(d, 36)
        if id and mapa and x and y and x <= 10000 and y <= 10000 and indice[id] then
            local chave = tipo .. id .. ":" .. mapa .. ":" .. math.floor(x / 50) .. ":" .. math.floor(y / 50)
            if confiavel or Confirmado(chave, quem) then
                if tipo == "K" and self.LembrarNascimento then
                    if self:LembrarNascimento(id, mapa, x / 10000, y / 10000) then novos = novos + 1 end
                elseif tipo == "N" then
                    if self:RegistrarNo(indice[id], id, mapa, x / 10000, y / 10000) then novos = novos + 1 end
                end
            end
        end
    end
    if novos > 0 then
        self.lugaresRecebidos = (self.lugaresRecebidos or 0) + novos
        if self.AtualizarPinos then self:AtualizarPinos() end
    end
end

local antigoMensagem = GPS.MensagemPrecos
function GPS:MensagemPrecos(msg, canal, remetente)
    if msg and msg:sub(1, 2) == "Y:" then
        if not remetente or self:SouEu(remetente) then return end
        if GPSProfissaoDB.semPrecosRede or (self.PodeOuvir and not self:PodeOuvir(remetente, canal)) then return end
        return self:ReceberLugares(msg, remetente, self:Confiavel(remetente, canal))
    end
    return antigoMensagem(self, msg, canal, remetente)
end

----------------------------------------------------------------------
-- Segurança: a confiança vale só para guilda e amigos (Rede.lua). Até a 1.37.1 tudo que chegava valia
-- na hora, porque só conhecidos usavam o addon; com ele público, isso deixaria qualquer jogador mandar
-- preço falso. E uma mensagem malformada nunca pode virar erro na tela.
----------------------------------------------------------------------
local antigoReceberTudo = GPS.CHAT_MSG_ADDON
function GPS:CHAT_MSG_ADDON(...)
    if antigoReceberTudo then pcall(antigoReceberTudo, self, ...) end
end
