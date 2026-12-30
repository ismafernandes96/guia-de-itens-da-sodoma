-- GPS de Profissão - rede de preços (guilda e lista de amigos)
-- Quando alguém da sua guilda ou da sua lista de amigos que usa o GPS escaneia o
-- leilão, os preços dos materiais de profissão chegam para você também.
-- Ao entrar no jogo, o GPS pergunta aos que estão online se eles têm preços mais
-- novos que os seus. Vale sempre o scan mais recente.
-- Guilda e amigos são de confiança. Quem aceitar a "rede aberta" entra também num
-- canal oculto com todos os usuários do GPS no servidor; preços de estranhos só
-- valem com consenso (vários jogadores mandando valores parecidos).

local ADDON, GPS = ...

local PREFIXO = "GPSPRECO"
local TAMANHO_MAX = 250
local Enviar = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIXO)
elseif RegisterAddonMessagePrefix then
    RegisterAddonMessagePrefix(PREFIXO)
end

-- Hora do servidor: igual para todo mundo (o relógio do PC de cada um pode variar)
-- Preço vindo da rede: só traz o valor. O que o SEU último scan sabe (quantos à venda, quanto custa comprar
-- 20 ou 100) continua valendo por 8 h, ajustado ao preço novo; antes isso se perdia e o item sumia das listas.
local function PrecoDaRede(antes, preco, t, de)
    local p = { min = preco, t = t, de = de }
    if antes and antes.q and antes.min and antes.min > 0 then
        local visto = antes.qt or antes.t or 0
        if t - visto < 8 * 3600 then
            local k = preco / antes.min
            p.q, p.qt = antes.q, visto
            for _, campo in ipairs({ "b", "c", "d" }) do
                if antes[campo] then p[campo] = math.max(1, math.floor(antes[campo] * k + 0.5)) end
            end
        end
    end
    return p
end

function GPS:Agora()
    return (GetServerTime and GetServerTime()) or time()
end

local function MinhaFaccao()
    return UnitFactionGroup("player") == "Horde" and "H" or "A"
end

local DIGITOS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function B36(n)
    n = math.floor(n or 0)
    if n <= 0 then return "0" end
    local s = ""
    while n > 0 do
        local r = n % 36
        s = DIGITOS:sub(r + 1, r + 1) .. s
        n = math.floor(n / 36)
    end
    return s
end

----------------------------------------------------------------------
-- Fila de envio (o WoW limita quantas mensagens um addon manda por segundo)
----------------------------------------------------------------------

local fila, relogio = {}, nil
local function ProcessarFila()
    local item = table.remove(fila, 1)
    if not item then
        if relogio then relogio:Cancel() end
        relogio = nil
        return
    end
    pcall(Enviar, PREFIXO, item[1], item[2], item[3])
end
local function Enfileirar(msg, canal, alvo)
    table.insert(fila, { msg, canal, alvo })
    if not relogio and C_Timer.NewTicker then
        relogio = C_Timer.NewTicker(0.3, ProcessarFila)
    elseif not C_Timer.NewTicker then
        ProcessarFila()
    end
end

----------------------------------------------------------------------
-- Quem é de confiança: guilda e lista de amigos
----------------------------------------------------------------------

function GPS:MembrosDaGuilda()
    if not (IsInGuild and IsInGuild()) then return {} end
    if self.guilda and GetTime() - (self.guildaEm or 0) < 60 then return self.guilda end
    local membros = {}
    for i = 1, (GetNumGuildMembers and GetNumGuildMembers() or 0) do
        local nome = GetGuildRosterInfo(i)
        if nome then membros[Ambiguate(nome, "short")] = true end
    end
    self.guilda, self.guildaEm = membros, GetTime()
    return membros
end

function GPS:AmigosOnline()
    local lista = {}
    if C_FriendList and C_FriendList.GetNumFriends then
        for i = 1, C_FriendList.GetNumFriends() do
            local info = C_FriendList.GetFriendInfoByIndex(i)
            if info and info.connected and info.name then table.insert(lista, info.name) end
        end
    end
    return lista
end

-- Amigos online que não são da guilda (os da guilda já recebem pelo canal da guilda)
function GPS:AmigosForaDaGuilda()
    local guilda, lista = self:MembrosDaGuilda(), {}
    for _, nome in ipairs(self:AmigosOnline()) do
        if not guilda[Ambiguate(nome, "short")] then table.insert(lista, nome) end
    end
    return lista
end

function GPS:Confiavel(remetente, canal)
    local curto = Ambiguate(remetente, "short")
    -- O canal da guilda é garantido pelo servidor. Guarda o nome exato de quem falou nele: no Forever
    -- o nome pode vir com sobrenome e não bater com a lista da guilda quando a pessoa sussurra depois.
    self.vistosNaGuilda = self.vistosNaGuilda or {}
    if canal == "GUILD" then
        self.vistosNaGuilda[curto] = true
        return true
    end
    if self.vistosNaGuilda[curto] then return true end
    if self:MembrosDaGuilda()[curto] then return true end
    if C_FriendList and C_FriendList.GetFriendInfo then
        if C_FriendList.GetFriendInfo(curto) or C_FriendList.GetFriendInfo(remetente) then return true end
    end
    return false
end

-- Manda uma mensagem para a guilda e para cada amigo online fora dela
function GPS:EnviarParaRede(msg, semCanal)
    if IsInGuild and IsInGuild() then Enfileirar(msg, "GUILD") end
    for _, nome in ipairs(self:AmigosForaDaGuilda()) do Enfileirar(msg, "WHISPER", nome) end
    local id = not semCanal and self:IdCanalRede()
    if id then Enfileirar(msg, "CHANNEL", tostring(id)) end
end

----------------------------------------------------------------------
-- Pacotes de preços
----------------------------------------------------------------------

-- Monta as mensagens com os preços dos materiais mais novos que "desde"
function GPS:MontarPacotes(desde)
    local grupos = {}
    for id in pairs(self:CatalogoItens()) do
        local p = GPSProfissaoDB.precos[id]
        if p and p.min and p.t and p.t > (desde or 0) then
            grupos[p.t] = grupos[p.t] or {}
            table.insert(grupos[p.t], B36(id) .. "." .. B36(p.min))
        end
    end
    local msgs = {}
    -- "B": o anúncio MAIS BARATO de cada item (o "P" leva o preço justo). Quem recebe usa os dois
    -- para calcular a venda segura. Versões antigas ignoram o "B".
    local baratos = {}
    for id in pairs(self:CatalogoItens()) do
        local p = GPSProfissaoDB.precos[id]
        if p and p.b and p.min and p.b < p.min and p.t and p.t > (desde or 0) then
            baratos[p.t] = baratos[p.t] or {}
            table.insert(baratos[p.t], B36(id) .. "." .. B36(p.b))
        end
    end
    local function Empacotar(tipo, tabela)
        for t, pares in pairs(tabela) do
            local cabecalho = tipo .. ":" .. B36(t) .. ":" .. MinhaFaccao() .. ":"
            local atual = cabecalho
            for _, par in ipairs(pares) do
                if #atual + #par + 1 > TAMANHO_MAX then
                    table.insert(msgs, atual)
                    atual = cabecalho
                end
                atual = atual .. par .. ","
            end
            if atual ~= cabecalho then table.insert(msgs, atual) end
        end
    end
    Empacotar("P", grupos)
    Empacotar("B", baratos)
    return msgs
end

function GPS:MeuScanMaisNovo()
    return math.max(GPSProfissaoDB.ultimoScan or 0, GPSProfissaoDB.ultimoRede or 0)
end

-- Chamado depois do seu scan: avisa a rede
function GPS:CompartilharPrecos()
    if GPSProfissaoDB.semPrecosRede then return end
    local msgs = self:MontarPacotes((GPSProfissaoDB.ultimoScan or 1) - 1)
    for _, m in ipairs(msgs) do self:EnviarParaRede(m) end
    if #msgs > 0 then
        self:Print("preços enviados para a guilda e os amigos que usam o GPS.")
    end
end

-- Ao entrar no jogo: "alguém tem preços mais novos que os meus?"
function GPS:PedirPrecos()
    if GPSProfissaoDB.semPrecosRede then return end
    self.pediEm = GetTime()
    self:EnviarParaRede("Q:" .. B36(self:MeuScanMaisNovo()) .. ":" .. MinhaFaccao())
end

----------------------------------------------------------------------
-- Recebendo
----------------------------------------------------------------------

local function LerPacote(msg)
    local t36, faccao, corpo = msg:match("^[PB]:(%w+):(%a):(.*)$")
    if not t36 or faccao ~= MinhaFaccao() then return end
    local t = tonumber(t36, 36)
    if not t or t > GPS:Agora() + 600 then return end
    return t, corpo
end

function GPS:ReceberPrecos(msg, remetente)
    local t, corpo = LerPacote(msg)
    if not t then return end

    local n = 0
    local agora = self:Agora()
    for id36, p36 in corpo:gmatch("(%w+)%.(%w+),") do
        local id, preco = tonumber(id36, 36), tonumber(p36, 36)
        if id and preco and preco > 0 and preco < 1000000000 then
            local atual = GPSProfissaoDB.precos[id]
            if not atual or (atual.t or 0) < t then
                -- Ignora valores absurdos perto de um preço recente
                local absurdo = atual and atual.min and agora - (atual.t or 0) < 6 * 3600
                    and (preco > atual.min * 50 or preco * 50 < atual.min)
                if not absurdo then
                    GPSProfissaoDB.precos[id] = PrecoDaRede(atual, preco, t, Ambiguate(remetente, "short"))
                    self:RegistrarHistorico(id, preco, t)
                    n = n + 1
                end
            end
        end
    end
    if n == 0 then return end

    GPSProfissaoDB.ultimoRede = math.max(GPSProfissaoDB.ultimoRede or 0, t)
    -- Junta os pacotes que chegam em sequência num aviso só
    local quem = Ambiguate(remetente, "short")
    self.recebendo = self.recebendo or {}
    local r = self.recebendo[quem]
    if not r then
        r = { n = 0, t = t }
        self.recebendo[quem] = r
        C_Timer.After(4, function()
            local minutos = math.max(0, math.floor((GPS:Agora() - r.t) / 60))
            -- respostas de 1 item (dica do mouse) não enchem o chat
            if r.n >= 5 then
                GPS:Print(string.format("preços do leilão atualizados por |cffffd100%s|r: %d itens (scan de %d min atrás).", quem, r.n, minutos))
                -- quem escaneou e quando (aba Mercado e painel do leilão: "não precisa escanear")
                local sr = GPSProfissaoDB.scansRede or {}
                GPSProfissaoDB.scansRede = sr
                if not sr[quem] or r.t >= (sr[quem].t or 0) then sr[quem] = { t = r.t, n = r.n } end
            end
            if GPS.LimparCacheDica then GPS:LimparCacheDica() end
            GPS.recebendo[quem] = nil
            -- preços novos da rede: refaz o "Vender agora" e o "Fazer hoje" com eles
            if GPS.InvalidarVendas then GPS:InvalidarVendas() end
            if GPS.InvalidarFazerHoje then GPS:InvalidarFazerHoje() end
            GPS:Atualizar()
        end)
    end
    r.n = r.n + n
end

-- "B": anúncio mais barato do mesmo scan de um "P" já recebido
function GPS:ReceberMaisBaratos(msg)
    local t, corpo = LerPacote(msg)
    if not t then return end
    for id36, p36 in corpo:gmatch("(%w+)%.(%w+),") do
        local id, preco = tonumber(id36, 36), tonumber(p36, 36)
        local atual = id and GPSProfissaoDB.precos[id]
        if atual and atual.t == t and preco and preco > 0 and preco <= (atual.min or 0) then atual.b = preco end
    end
    if self.InvalidarVendas then self:InvalidarVendas() end
    if self.InvalidarFazerHoje then self:InvalidarFazerHoje() end
end

-- Alguém pediu preços: responde só se tiver algo mais novo, com uma pequena espera
-- aleatória para não responderem todos ao mesmo tempo
function GPS:ResponderPedido(msg, remetente, canal)
    local t36, faccao = msg:match("^Q:(%w+):(%a)$")
    if not t36 or faccao ~= MinhaFaccao() then return end
    local deles = tonumber(t36, 36) or 0
    local meu = self:MeuScanMaisNovo()
    if meu <= deles + 60 then return end
    local quem = Ambiguate(remetente, "short")
    -- Desconhecidos: uma resposta a cada 10 min e nunca com a fila cheia (contra enxurrada de pedidos)
    if not self:Confiavel(remetente, canal) then
        self.respondiEstranho = self.respondiEstranho or {}
        local antes = self.respondiEstranho[quem]
        if #fila > 60 or (antes and GetTime() - antes < 600) then return end
        self.respondiEstranho[quem] = GetTime()
    end
    self.respostas = self.respostas or {}
    self.respostas[quem] = meu
    C_Timer.After(1 + math.random() * 6, function()
        if GPS.respostas[quem] ~= meu then return end -- alguém já respondeu com algo igual ou mais novo
        GPS.respostas[quem] = nil
        if canal == "GUILD" then
            Enfileirar("R:" .. quem .. ":" .. B36(meu), "GUILD")
        elseif canal == "CHANNEL" and GPS:IdCanalRede() then
            Enfileirar("R:" .. quem .. ":" .. B36(meu), "CHANNEL", tostring(GPS:IdCanalRede()))
        end
        for _, m in ipairs(GPS:MontarPacotes(deles)) do Enfileirar(m, "WHISPER", remetente) end
    end)
end

-- Preço de UM item (dica do mouse): "I:<id>:<facção>:<hora do preço que eu tenho>".
-- Só quem fez o scan responde (preço dele, com menos de 8 h e mais novo que o de quem pediu),
-- direto para quem pediu. Uma pergunta por item a cada 10 min, no máximo 1 a cada 2 s.
local pedidosItem, ultimoPedidoItem = {}, 0
function GPS:PedirPrecoItem(id, temT)
    if GPSProfissaoDB.semPrecosRede then return end
    local agora = GetTime()
    if pedidosItem[id] and agora - pedidosItem[id] < 600 then return end
    if agora - ultimoPedidoItem < 2 then return end
    pedidosItem[id], ultimoPedidoItem = agora, agora
    local msg = "I:" .. B36(id) .. ":" .. MinhaFaccao() .. ":" .. B36(temT or 0)
    if IsInGuild and IsInGuild() then Enfileirar(msg, "GUILD") end
    for _, nome in ipairs(self:AmigosForaDaGuilda()) do Enfileirar(msg, "WHISPER", nome) end
end

function GPS:ResponderPrecoItem(msg, remetente)
    local id36, faccao, t36 = msg:match("^I:(%w+):(%a):(%w+)$")
    if not id36 or faccao ~= MinhaFaccao() then return end
    local id, deles = tonumber(id36, 36), tonumber(t36, 36) or 0
    local p = id and GPSProfissaoDB.precos[id]
    if not p or not p.min or not p.t or p.de then return end -- só responde quem escaneou
    if p.t <= deles + 60 or self:Agora() - p.t > 8 * 3600 then return end
    C_Timer.After(0.3 + math.random() * 2, function()
        local corpo = B36(p.t) .. ":" .. MinhaFaccao() .. ":" .. B36(id) .. "." .. B36(p.min) .. ","
        Enfileirar("P:" .. corpo, "WHISPER", remetente)
        if p.b and p.b < p.min then
            Enfileirar("B:" .. B36(p.t) .. ":" .. MinhaFaccao() .. ":" .. B36(id) .. "." .. B36(p.b) .. ",", "WHISPER", remetente)
        end
    end)
end

function GPS:VerResposta(msg)
    local alvo, t36 = msg:match("^R:([^:]+):(%w+)$")
    local t = t36 and tonumber(t36, 36)
    if alvo and t and self.respostas and self.respostas[alvo] and t >= self.respostas[alvo] then
        self.respostas[alvo] = false
    end
end

-- Estranhos (canal aberto): bloqueados ou mandando mensagens demais são ignorados
function GPS:PodeOuvir(remetente, canal)
    local curto = Ambiguate(remetente, "short")
    GPSProfissaoDB.bloqueados = GPSProfissaoDB.bloqueados or {}
    if GPSProfissaoDB.bloqueados[curto] then return false end
    if self:Confiavel(remetente, canal) then return true end
    -- Sussurro de desconhecido: só nos 2 min depois que EU pedi preços (é a resposta), e com consenso
    if canal ~= "CHANNEL" and not (canal == "WHISPER" and self:RedeAberta() and self.pediEm and GetTime() - self.pediEm < 120) then
        return false
    end
    self.contagem = self.contagem or {}
    local c = self.contagem[curto]
    local agora = GetTime()
    if c and c.ate and agora < c.ate then return false end
    if not c or agora - c.inicio > 60 then
        c = { inicio = agora, n = 0 }
        self.contagem[curto] = c
    end
    c.n = c.n + 1
    if c.n > 40 then
        c.ate = agora + 600 -- 10 minutos ignorado
        return false
    end
    return true
end

function GPS:MensagemPrecos(msg, canal, remetente)
    if not remetente then return end
    if self:SouEu(remetente) then return end
    if not self:PodeOuvir(remetente, canal) then return end
    local confiavel = self:Confiavel(remetente, canal)
    local tipo = msg:sub(1, 1)
    -- Presença: "H" = estou online, "h" = resposta
    if tipo == "H" or tipo == "h" then
        local versao, inicial = msg:match("^%a:([^:]*):?(%d?)$")
        if not (versao and #versao <= 12 and versao:match("^%d+%.%d+%.%d+$")) then versao = nil end
        self:RegistrarPresenca(remetente, versao, not confiavel and "Rede" or nil)
        -- Só responde a guilda/amigos que acabaram de entrar (no canal aberto seria uma enxurrada)
        if tipo == "H" and inicial == "1" and confiavel then
            C_Timer.After(math.random() * 3, function() GPS:AnunciarPresenca(true, remetente) end)
        end
        return
    end
    if GPSProfissaoDB.semPrecosRede then return end
    if tipo == "P" then
        if confiavel then
            self:ReceberPrecos(msg, remetente)
        else
            self:ReceberPrecosEstranho(msg, remetente)
        end
    elseif tipo == "B" then
        if confiavel then self:ReceberMaisBaratos(msg) end
    elseif tipo == "Q" then
        self:ResponderPedido(msg, remetente, canal)
    elseif tipo == "I" then
        if confiavel then self:ResponderPrecoItem(msg, remetente) end
    elseif tipo == "R" then
        self:VerResposta(msg)
    end
end

----------------------------------------------------------------------
-- Ao entrar no jogo
----------------------------------------------------------------------

function GPS:PLAYER_ENTERING_WORLD(inicial, recarregou)
    if not (inicial or recarregou) then return end
    if C_GuildInfo and C_GuildInfo.GuildRoster then
        C_GuildInfo.GuildRoster()
    elseif GuildRoster then
        GuildRoster()
    end
    C_Timer.After(15, function() GPS:PedirPrecos() end)
    C_Timer.After(8, function() GPS:IniciarPresenca() end)
    if inicial or recarregou then
        C_Timer.After(recarregou and 4 or 20, function() GPS:IniciarRedeAberta() end)
    end
end
GPS.eventos:RegisterEvent("PLAYER_ENTERING_WORLD")

-- /gps rede
function GPS:StatusRede()
    local daRede, quem = 0, {}
    for _, p in pairs(GPSProfissaoDB.precos or {}) do
        if p.de then
            daRede = daRede + 1
            quem[p.de] = true
        end
    end
    local nomes = {}
    for n in pairs(quem) do table.insert(nomes, n) end
    local membros = 0
    for _ in pairs(self:MembrosDaGuilda()) do membros = membros + 1 end
    self:Print("rede de preços:")
    print("  Compartilhamento: " .. (GPSProfissaoDB.semPrecosRede and "|cffff4040desligado|r" or "|cff40ff40ligado|r"))
    print("  Guilda: " .. ((IsInGuild and IsInGuild()) and (membros .. " membros") or "sem guilda"))
    print("  Amigos online fora da guilda: " .. #self:AmigosForaDaGuilda())
    print("  Rede aberta do servidor: " .. (self:IdCanalRede() and ("|cff40ff40conectado|r (" .. (#self:ListaOnline() - #self:ListaOnline(true)) .. " jogadores vistos)")
        or (self:RedeAberta() and "conectando..." or "desligada")))
    print("  Preços vindos de outros jogadores: " .. daRede .. (#nomes > 0 and (" (" .. table.concat(nomes, ", ") .. ")") or ""))
    local ultimo = self:MeuScanMaisNovo()
    print("  Scan mais recente: " .. (ultimo > 0 and (math.floor((self:Agora() - ultimo) / 60) .. " min atrás") or "nenhum"))
end

----------------------------------------------------------------------
-- Quem está online com o GPS (guilda e amigos)
----------------------------------------------------------------------

local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
local VERSAO = (GetMetadata and GetMetadata(ADDON, "Version")) or "?"
local EXPIRA = 11 * 60 -- sem notícias por 11 min = considera offline

GPS.online = {}

function GPS:AnunciarPresenca(resposta, alvo, inicial)
    local msg = (resposta and "h:" or "H:") .. VERSAO .. (inicial and ":1" or "")
    if alvo then
        Enfileirar(msg, "WHISPER", alvo)
    else
        self:EnviarParaRede(msg)
    end
end

function GPS:RegistrarPresenca(remetente, versao, origem)
    local curto = Ambiguate(remetente, "short")
    local novo = not self.online[curto]
    self.online[curto] = {
        visto = GetTime(),
        versao = versao,
        origem = origem or (self:MembrosDaGuilda()[curto] and "Guilda" or "Amigo"),
    }
    if novo then self:AtualizarPresenca() end
end

function GPS:RemoverPresenca(nome)
    local curto = Ambiguate(nome, "short")
    if self.online[curto] then
        self.online[curto] = nil
        self:AtualizarPresenca()
    end
end

-- soAmigos = true: só guilda e amigos (sem os estranhos da rede aberta)
function GPS:ListaOnline(soAmigos)
    local lista = {}
    for nome, d in pairs(self.online) do
        if not soAmigos or d.origem ~= "Rede" then
            table.insert(lista, { nome = nome, origem = d.origem, versao = d.versao })
        end
    end
    table.sort(lista, function(a, b) return a.nome < b.nome end)
    return lista
end

function GPS:IniciarPresenca()
    if self.presencaIniciada then return end
    self.presencaIniciada = true
    self:AnunciarPresenca(false, nil, true)
    if C_Timer.NewTicker then
        C_Timer.NewTicker(300, function() GPS:AnunciarPresenca(false) end)
        -- Limpa quem sumiu sem avisar
        C_Timer.NewTicker(30, function()
            local mudou = false
            for nome, d in pairs(GPS.online) do
                if GetTime() - d.visto > EXPIRA then
                    GPS.online[nome] = nil
                    mudou = true
                end
            end
            if mudou then GPS:AtualizarPresenca() end
        end)
    end
end

-- "Fulano ficou offline." (amigos e guilda) -> sai da lista na hora
local padraoOffline
local antigoSistemaRede = GPS.CHAT_MSG_SYSTEM   -- Origem.lua (vendas no leilão) vem antes
function GPS:CHAT_MSG_SYSTEM(texto, ...)
    if antigoSistemaRede then pcall(antigoSistemaRede, self, texto, ...) end
    if not texto or not ERR_FRIEND_OFFLINE_S then return end
    if not padraoOffline then
        padraoOffline = "^" .. ERR_FRIEND_OFFLINE_S:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%%%s", "(.+)") .. "$"
    end
    local nome = texto:match(padraoOffline)
    if nome then self:RemoverPresenca(nome:gsub("|H.-|h", ""):gsub("|h", ""):gsub("[%[%]]", "")) end
end
GPS.eventos:RegisterEvent("CHAT_MSG_SYSTEM")

-- Linhas para os tooltips do indicador
function GPS:TooltipOnline(tooltip)
    local lista = self:ListaOnline(true)
    local estranhos = #self:ListaOnline() - #lista
    tooltip:AddLine(string.format("Guilda e amigos com o GPS: %d", #lista), 0.4, 1, 0.4)
    if self:IdCanalRede() then
        tooltip:AddLine(string.format("Rede aberta do servidor: +%d jogadores", estranhos), 0.4, 0.8, 1)
    end
    if #lista == 0 then
        tooltip:AddLine("Ninguém da guilda ou da lista de amigos agora.", 0.7, 0.7, 0.7, true)
        return
    end
    for _, p in ipairs(lista) do
        local extra = p.origem
        if p.versao and p.versao ~= VERSAO then extra = extra .. ", versão " .. p.versao end
        tooltip:AddDoubleLine(p.nome, extra, 1, 1, 1, 0.6, 0.6, 0.6)
    end
end

----------------------------------------------------------------------
-- Rede aberta: canal oculto com todos os usuários do GPS no servidor
----------------------------------------------------------------------

local CANAIS = { "GPSProfissaoRede", "GPSProfissaoRede2", "GPSProfissaoRede3" }

function GPS:RedeAberta()
    return GPSProfissaoDB.redeAberta == true
end

function GPS:IdCanalRede()
    if not self.canalRede or not self:RedeAberta() then return nil end
    local id = GetChannelName(self.canalRede)
    if id and id > 0 then return id end
end

local function NossoCanal(nome)
    if type(nome) ~= "string" then return false end
    for _, c in ipairs(CANAIS) do
        if nome:lower():find(c:lower(), 1, true) then return true end
    end
    return false
end

-- Esconde o canal das janelas de chat e as mensagens de "entrou no canal"
local function EsconderCanal(nome)
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local janela = _G["ChatFrame" .. i]
        if janela and ChatFrame_RemoveChannel then pcall(ChatFrame_RemoveChannel, janela, nome) end
    end
end
if ChatFrame_AddMessageEventFilter then
    local function Filtro(_, _, ...)
        for i = 1, select("#", ...) do
            if NossoCanal(select(i, ...)) then return true end
        end
        return false
    end
    ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL_NOTICE", Filtro)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL_NOTICE_USER", Filtro)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", Filtro)
end

function GPS:EntrarNaRede(tentativa)
    if not self:RedeAberta() then return end
    tentativa = tentativa or 1
    local nome = CANAIS[tentativa]
    if not nome then
        self:Print("não deu para entrar na rede aberta (o limite é de 10 canais por personagem). Guilda e amigos continuam funcionando.")
        return
    end
    if GetChannelName(nome) == 0 then
        local Entrar = JoinTemporaryChannel or JoinChannelByName
        if Entrar then pcall(Entrar, nome) end
    end
    C_Timer.After(3, function()
        local id = GetChannelName(nome)
        if id and id > 0 then
            GPS.canalRede = nome
            EsconderCanal(nome)
            GPS:AnunciarPresenca(false, nil, false)
            GPS:AtualizarPresenca()
        else
            GPS:EntrarNaRede(tentativa + 1) -- canal ocupado ou com senha: tenta o próximo
        end
    end)
end

function GPS:SairDaRede()
    if self.canalRede and LeaveChannelByName then pcall(LeaveChannelByName, self.canalRede) end
    self.canalRede = nil
    for nome, d in pairs(self.online) do
        if d.origem == "Rede" then self.online[nome] = nil end
    end
    self:AtualizarPresenca()
end

-- Usado pela Coleta.lua para mandar pontos novos no canal aberto
function GPS:EnviarCanal(prefixo, msg)
    local id = self:IdCanalRede()
    if id then pcall(Enviar, prefixo, msg, "CHANNEL", tostring(id)) end
end

----------------------------------------------------------------------
-- Preços de estranhos: só valem com consenso
----------------------------------------------------------------------

local function Mediana(valores)
    table.sort(valores)
    local n = #valores
    if n % 2 == 1 then return valores[(n + 1) / 2] end
    return math.floor((valores[n / 2] + valores[n / 2 + 1]) / 2)
end

function GPS:ReceberPrecosEstranho(msg, remetente)
    local t, corpo = LerPacote(msg)
    if not t then return end
    local quem = Ambiguate(remetente, "short")
    local agora = self:Agora()
    self.relatos = self.relatos or {}
    local aceitos = 0
    local catalogo = self:CatalogoItens() -- de desconhecidos, só itens que o addon conhece

    local function aceitar(id, preco, quando, de)
        GPSProfissaoDB.precos[id] = PrecoDaRede(GPSProfissaoDB.precos[id], preco, quando, de)
        self:RegistrarHistorico(id, preco, quando)
        self.relatos[id] = nil
        aceitos = aceitos + 1
    end

    for id36, p36 in corpo:gmatch("(%w+)%.(%w+),") do
        local id, preco = tonumber(id36, 36), tonumber(p36, 36)
        local atual = id and GPSProfissaoDB.precos[id]
        if id and catalogo[id] and preco and preco > 0 and preco < 1000000000 and (not atual or (atual.t or 0) < t) then
            -- (preço que já veio da rede aberta não serve de base: senão um só jogador iria empurrando o valor aos poucos)
            if atual and atual.min and not tostring(atual.de or ""):find("^rede") and agora - (atual.t or 0) < 86400
                and math.abs(preco - atual.min) <= atual.min * 0.3 then
                -- Bate com um preço seu de menos de 24 h: confirmado
                aceitar(id, preco, t, "rede")
            else
                -- Guarda o relato e espera outro jogador confirmar
                self.relatos[id] = self.relatos[id] or {}
                self.relatos[id][quem] = { preco = preco, t = t, chegou = agora }
                local valores, recentes = {}, {}
                for nome, rel in pairs(self.relatos[id]) do
                    if agora - rel.chegou < 7200 then
                        table.insert(valores, rel.preco)
                        recentes[nome] = rel
                    end
                end
                self.relatos[id] = recentes
                if #valores >= 2 then
                    local mediana = Mediana(valores)
                    local concordam, maisNovo = 0, 0
                    for _, rel in pairs(recentes) do
                        if math.abs(rel.preco - mediana) <= mediana * 0.25 then
                            concordam = concordam + 1
                            maisNovo = math.max(maisNovo, rel.t)
                        end
                    end
                    if concordam >= 2 then aceitar(id, mediana, maisNovo, "rede (" .. concordam .. " jogadores)") end
                end
            end
        end
    end

    if aceitos > 0 then
        self.aceitosRede = (self.aceitosRede or 0) + aceitos
        if not self.avisoRedeAgendado then
            self.avisoRedeAgendado = true
            C_Timer.After(5, function()
                GPS:Print(string.format("rede aberta: %d preços confirmados por outros jogadores.", GPS.aceitosRede or 0))
                GPS.aceitosRede, GPS.avisoRedeAgendado = 0, false
                GPS:Atualizar()
            end)
        end
    end
end

----------------------------------------------------------------------
-- Aviso da primeira vez (participar ou não da rede aberta)
----------------------------------------------------------------------

function GPS:MostrarAvisoRede()
    if self.janelaAvisoRede then
        self.janelaAvisoRede:Show()
        return
    end
    local UI = self.UI
    local M = UI.M
    local largura = 430
    local j = UI.CriarJanela("GPSProfissaoAvisoRede", largura, "Rede do GPS de Profissão")
    self.janelaAvisoRede = j
    j:SetFrameStrata("DIALOG")
    j:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    j.fechar:Hide()

    local texto = UI.Texto(j, "GameFontHighlight", largura - 2 * M)
    texto:SetSpacing(3)
    texto:SetPoint("TOPLEFT", M, -42)
    texto:SetText(
        "Ao usar o GPS, você entra num |cff66bbffgrupo oculto|r: um canal de chat invisível com todos que usam o addon no seu servidor.\n\n"
        .. "Por ele são compartilhados:\n"
        .. "  |cff66bbff•|r preços escaneados na Casa de Leilões\n"
        .. "  |cff66bbff•|r pontos de coleta de minérios e ervas\n"
        .. "  |cff66bbff•|r quem está online com o GPS\n"
        .. "  |cff66bbff•|r receitas, itens que caem e preços de vendedor que você viu\n\n"
        .. "Vão junto o nome do personagem e a versão do addon. Nada da sua conta. "
        .. "No canal aberto, o lugar onde você coletou só sai minutos depois.")

    local pedido = UI.Caixa(j, { 1, 0.82, 0.2, 0.08 }, { 1, 0.82, 0.2, 0.5 })
    pedido:SetPoint("TOPLEFT", texto, "BOTTOMLEFT", 0, -14)
    pedido:SetPoint("RIGHT", j, "RIGHT", -M, 0)
    local textoPedido = UI.Texto(pedido, "GameFontHighlight", largura - 2 * M - 20)
    textoPedido:SetSpacing(3)
    textoPedido:SetPoint("TOPLEFT", 10, -10)
    textoPedido:SetText(
        "|cffffd100Um pedido, para o bem de todos:|r não altere o addon nem envie preços falsos. "
        .. "A rede só funciona se todo mundo jogar limpo. O GPS confere os preços com vários jogadores "
        .. "e ignora quem tenta enganar.")
    pedido:SetHeight(textoPedido:GetStringHeight() + 20)

    local participar = UI.Botao(j, "Participar", 150, 28)
    participar:SetPoint("TOPLEFT", pedido, "BOTTOMLEFT", 0, -16)
    participar:SetScript("OnClick", function()
        GPSProfissaoDB.avisoRedeVisto = true
        GPSProfissaoDB.redeAberta = true
        j:Hide()
        GPS:Print("você entrou na rede aberta do GPS. Obrigado por jogar limpo!")
        GPS:EntrarNaRede()
    end)
    local soAmigos = UI.Botao(j, "Só guilda e amigos", 170, 28)
    soAmigos:SetPoint("LEFT", participar, "RIGHT", 8, 0)
    soAmigos:SetScript("OnClick", function()
        GPSProfissaoDB.avisoRedeVisto = true
        GPSProfissaoDB.redeAberta = false
        j:Hide()
        GPS:Print("ok: o GPS vai trocar informações só com a guilda e os amigos.")
    end)

    local rodape = UI.Texto(j, "GameFontDisableSmall", largura - 2 * M)
    rodape:SetPoint("TOPLEFT", participar, "BOTTOMLEFT", 0, -10)
    rodape:SetText("Dá para mudar isso depois nas Configurações (engrenagem do painel).")

    j:SetHeight(42 + texto:GetStringHeight() + 14 + pedido:GetHeight() + 16 + 28 + 10 + 14 + M)
    j:Show()
end

-- Depois de entrar no jogo: mostra o aviso uma vez, ou entra na rede se já aceitou
function GPS:IniciarRedeAberta()
    if not GPSProfissaoDB.avisoRedeVisto then
        -- Espera a tela de escolha de profissões fechar
        if self.escolha and self.escolha:IsShown() then
            C_Timer.After(2, function() GPS:IniciarRedeAberta() end)
            return
        end
        self:MostrarAvisoRede()
    elseif self:RedeAberta() then
        self:EntrarNaRede()
    end
end
