-- GPS de Profissão - núcleo
-- Lê as profissões do jogador, descobre a etapa atual de cada rota
-- e anuncia "Missão concluída" quando uma etapa termina.

local ADDON, GPS = ...

-- A mensagem é minha? No Forever o nome que os outros recebem pode vir com sobrenome
-- ("Dala Pino") enquanto UnitName devolve só "Dala": compara as duas formas.
-- Ícone e nome de um item mesmo antes de o jogo carregar o item (nada de "?" na tela):
-- o ícone vem do próprio cliente; o nome, da última vez que foi visto ou da lista embutida.
function GPS:IconeItem(id)
    if not id then return 134400 end
    local i = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or (GetItemIcon and GetItemIcon(id))
    return i or 134400
end
local nomesEmbutidos
function GPS:NomeDoItem(id)
    if not id then return "" end
    local nome = ((C_Item and C_Item.GetItemInfo) or GetItemInfo)(id)
    GPSProfissaoDB = GPSProfissaoDB or {}
    GPSProfissaoDB.nomesItens = GPSProfissaoDB.nomesItens or {}
    if nome then
        GPSProfissaoDB.nomesItens[id] = nome
        return nome
    end
    -- ainda carregando: pede ao jogo e usa o nome guardado
    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    if GPSProfissaoDB.nomesItens[id] then return GPSProfissaoDB.nomesItens[id] end
    if not nomesEmbutidos then
        nomesEmbutidos = {}
        for i, _, n in (GPS.ITENS_NOMES or ""):gmatch("(%d+);(%d);([^\n]+)") do nomesEmbutidos[tonumber(i)] = n end
    end
    return nomesEmbutidos[id] or ("item " .. id)
end

function GPS:SouEu(remetente)
    if not remetente then return false end
    local curto = Ambiguate(remetente, "short")
    local eu = UnitName("player")
    if not eu then return false end
    if curto == eu then return true end
    if GetUnitName then
        local cheio = GetUnitName("player", false)
        if cheio and curto == cheio then return true end
    end
    if self.meuNomeRede and curto == self.meuNomeRede then return true end
    -- "Dala Pino" começa com "Dala " (nome + sobrenome)
    return curto:sub(1, #eu + 1) == eu .. " "
end

-- Compatibilidade: no cliente moderno estas funções ficam em C_Item
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
_G.GPSProfissao = GPS

GPS.profissoes = {}   -- chave -> definição (vem dos arquivos em Dados\)
GPS.ordem = {}        -- ordem em que as profissões foram registradas
GPS.COR = "|cff33ccff"

function GPS:Print(...)
    print(self.COR .. "Guia da Sodoma|r:", ...)
end

function GPS:RegistrarProfissao(def)
    self.profissoes[def.chave] = def
    table.insert(self.ordem, def.chave)
end

----------------------------------------------------------------------
-- Utilidades
----------------------------------------------------------------------

-- Nome do item no idioma do cliente (o jogo traduz sozinho).
-- Se o item ainda não estiver no cache, usa o nome escrito nos dados.
function GPS:NomeItem(item)
    local nome = item.id and GetItemInfo(item.id)
    return nome or item.nome or ("Item " .. tostring(item.id))
end

function GPS:Ouro(cobre)
    cobre = math.floor(cobre or 0)
    local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
    if f then return f(cobre) end
    local g = math.floor(cobre / 10000)
    local s = math.floor((cobre % 10000) / 100)
    local c = cobre % 100
    return string.format("%dg %ds %dc", g, s, c)
end

-- Escreve o valor numa coluna sem nunca quebrar a linha: se não couber, tira o cobre e depois a prata.
function GPS:OuroCabe(fs, cobre)
    cobre = math.floor(cobre or 0)
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    fs:SetText(self:Ouro(cobre))
    local medir = fs.GetUnboundedStringWidth
    if not medir then return end
    local largura = fs:GetWidth()
    for _, parte in ipairs({ 100, 10000 }) do
        if cobre < 10000 or medir(fs) <= largura then return end
        fs:SetText(self:Ouro(cobre - cobre % parte))
    end
end

function GPS:NomeZona(mapa)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapa)
    return (info and info.name) or ("Mapa " .. tostring(mapa))
end

----------------------------------------------------------------------
-- Leitura das profissões (funciona na API moderna e na antiga)
----------------------------------------------------------------------

local function Corresponde(def, nome, skillLine)
    if skillLine and def.skillLine == skillLine then return true end
    if nome then
        for _, n in ipairs(def.nomes) do
            if n == nome then return true end
        end
    end
    return false
end

function GPS:LerSkills()
    local res = {}
    local function registrar(nome, rank, max, skillLine)
        for chave, def in pairs(self.profissoes) do
            if Corresponde(def, nome, skillLine) then
                res[chave] = { skill = rank or 0, max = max or 0 }
            end
        end
    end

    -- API moderna
    if GetProfessions and GetProfessionInfo then
        local lista = { GetProfessions() }
        for i = 1, 6 do
            local idx = lista[i]
            if idx then
                local nome, _, rank, max, _, _, skillLine = GetProfessionInfo(idx)
                registrar(nome, rank, max, skillLine)
            end
        end
    end

    -- API clássica (lista de skills)
    if next(res) == nil and GetNumSkillLines and GetSkillLineInfo then
        for i = 1, GetNumSkillLines() do
            local nome, isHeader, _, rank, _, _, max = GetSkillLineInfo(i)
            if not isHeader then registrar(nome, rank, max) end
        end
    end

    return res
end

----------------------------------------------------------------------
-- Etapas (as "missões")
----------------------------------------------------------------------

function GPS:EtapaConcluida(etapa, info)
    if not info then return false end -- profissão ainda não aprendida
    if etapa.tipo == "treinar" then
        return info.max >= etapa.max
    end
    return info.skill >= etapa.ate
end

-- Retorna: índice, etapa, info  (índice nil = rota completa)
function GPS:EtapaAtual(chave, skills)
    local def = self.profissoes[chave]
    local info = (skills or self:LerSkills())[chave]
    for i, etapa in ipairs(def.etapas) do
        if not self:EtapaConcluida(etapa, info) then
            return i, etapa, info
        end
    end
    return nil, nil, info
end

-- Quantos crafts ainda faltam numa etapa de craft, proporcional à skill.
function GPS:CraftsRestantes(etapa, info)
    local skill = info and info.skill or etapa.de
    local total = etapa.ate - etapa.de
    if total <= 0 then return etapa.qtd or 0 end
    local falta = math.max(0, etapa.ate - math.max(skill, etapa.de))
    return math.ceil((etapa.qtd or 0) * falta / total)
end

-- Não abre o mapa sozinho: abrir o mapa por código "contamina" os marcadores da Blizzard
-- e o jogo bloqueia o addon quando você clica para tirar o destino. Só avisa e atualiza os pontinhos.
function GPS:AbrirMapa(mapa)
    if WorldMapFrame and WorldMapFrame:IsShown() then
        if self.AtualizarPinos then self:AtualizarPinos() end
    else
        self:Print("aperte |cffffd100M|r para ver o destino e os pontinhos no mapa.")
    end
end

-- Destino da Blizzard (o alfinete com a seta na tela). Só é marcado com o mapa FECHADO:
-- marcado com o mapa aberto, o alfinete nasce "contaminado" pelo addon e o jogo bloqueia quem tentar tirá-lo.
local destinoPendente
local function PorDestino(mapa, x, y)
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapa, x, y))
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end
end
local function MarcarDestinoBlizzard(mapa, x, y)
    if WorldMapFrame and WorldMapFrame:IsShown() then
        destinoPendente = { mapa, x, y }
        if not GPS.ganchoMapaFechado and WorldMapFrame.HookScript then
            GPS.ganchoMapaFechado = true
            WorldMapFrame:HookScript("OnHide", function()
                local d = destinoPendente
                destinoPendente = nil
                if d then C_Timer.After(0.1, function() pcall(PorDestino, d[1], d[2], d[3]) end) end
            end)
        end
        return "pendente"
    end
    destinoPendente = nil
    return pcall(PorDestino, mapa, x, y)
end

-- Marca o destino (waypoint) e abre o mapa na zona, onde aparecem os pontinhos
function GPS:MarcarNoMapa(ponto, semAbrirMapa)
    local zona = self:NomeZona(ponto.mapa)
    local rotulo = ponto.nome and (ponto.nome .. " - " .. zona) or zona

    -- Alguns mapas (cidades, cavernas) não aceitam o alfinete da Blizzard: sobe para a zona de cima
    -- convertendo a coordenada (Stormwind -> Elwynn Forest, por exemplo)
    local mapaW, xW, yW = ponto.mapa, ponto.x, ponto.y
    if ponto.x and C_Map and C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(mapaW) then
        pcall(function()
            local _, mundo = C_Map.GetWorldPosFromMapPos(mapaW, CreateVector2D(xW, yW))
            local info = C_Map.GetMapInfo(mapaW)
            while info and info.parentMapID and info.parentMapID > 0 do
                local pai = info.parentMapID
                if C_Map.CanSetUserWaypointOnMap(pai) then
                    local _, pos = C_Map.GetMapPosFromWorldPos(nil, mundo, pai)
                    if pos then mapaW, xW, yW = pai, pos.x, pos.y end
                    return
                end
                info = C_Map.GetMapInfo(pai)
            end
        end)
    end

    if ponto.x and ponto.y then
        if C_Map and C_Map.SetUserWaypoint and UiMapPoint
            and (not C_Map.CanSetUserWaypointOnMap or C_Map.CanSetUserWaypointOnMap(mapaW)) then
            local r = MarcarDestinoBlizzard(mapaW, xW, yW)
            if r == "pendente" then self:Print("o destino aparece assim que você fechar o mapa.") end
            local d = self.DistanciaMundo and self:DistanciaMundo(ponto.mapa, ponto.x, ponto.y) or math.huge
            local distancia = d < math.huge and string.format(" - a %d jardas", d) or ""
            self:Print(string.format("destino marcado: %s (%.1f, %.1f)%s", rotulo, ponto.x * 100, ponto.y * 100, distancia))
        elseif TomTom and TomTom.AddWaypoint then
            TomTom:AddWaypoint(ponto.mapa, ponto.x, ponto.y, { title = rotulo })
            self:Print("destino marcado no TomTom: " .. rotulo)
        else
            self:Print(string.format("vá para %s (%.1f, %.1f)", rotulo, ponto.x * 100, ponto.y * 100))
        end
    else
        self:Print("vá para: " .. rotulo .. (ponto.dica and (" - " .. ponto.dica) or ""))
    end
    if not semAbrirMapa then self:AbrirMapa(ponto.mapa) end
    self.ultimoDestino = { mapa = ponto.mapa, x = ponto.x, y = ponto.y }
end

----------------------------------------------------------------------
-- Missão concluída
----------------------------------------------------------------------

function GPS:Anunciar(etapa)
    local txt = "Missão concluída: " .. etapa.titulo
    if UIErrorsFrame then UIErrorsFrame:AddMessage(txt, 1, 0.82, 0) end
    self:Print("|cffffd100" .. txt .. "|r")
    pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE) or 878)
end

function GPS:VerificarProgresso(skills)
    local prog = GPSProfissaoChar.progresso
    -- Só acompanha as profissões que o jogador escolheu
    for _, chave in ipairs(self.Escolhidas and self:Escolhidas() or {}) do
        if skills[chave] then
            local def = self.profissoes[chave]
            local idx = self:EtapaAtual(chave, skills) or (#def.etapas + 1)
            local antes = prog[chave]
            if not antes then
                -- Primeira vez que o addon vê esta profissão: começa de onde o jogador está
                local info = skills[chave]
                local etapa = def.etapas[idx]
                self:Print(string.format("detectei %s %d/%d. %s",
                    def.nome, info.skill, info.max,
                    etapa and string.format("O guia começa em: |cffffd100%s|r (%d missões já concluídas).", etapa.titulo, idx - 1)
                        or "Você já completou esta rota!"))
            elseif idx > antes then
                for i = antes, idx - 1 do
                    self:Anunciar(def.etapas[i])
                end
                if idx > #def.etapas then
                    self:Print("|cff00ff00Parabéns! Você completou a rota de " .. def.nome .. "!|r")
                end
            end
            prog[chave] = idx
        end
    end
end

----------------------------------------------------------------------
-- Atualização (com limite para não pesar)
----------------------------------------------------------------------

function GPS:Atualizar()
    if self.atualizacaoPendente then return end
    self.atualizacaoPendente = true
    C_Timer.After(0.3, function()
        self.atualizacaoPendente = false
        local skills = self:LerSkills()
        if self.DetectarProfissoes then self:DetectarProfissoes(skills) end
        self:VerificarProgresso(skills)
        if self.AtualizarInterface then self:AtualizarInterface(skills) end
        if self.AtualizarVendas then self:AtualizarVendas() end
        if self.AtualizarPinos then self:AtualizarPinos() end
        if self.AtualizarGuia then self:AtualizarGuia() end
    end)
end

----------------------------------------------------------------------
-- Eventos
----------------------------------------------------------------------

local eventos = CreateFrame("Frame")
GPS.eventos = eventos

eventos:RegisterEvent("ADDON_LOADED")
eventos:RegisterEvent("PLAYER_LOGIN")
eventos:RegisterEvent("SKILL_LINES_CHANGED")
eventos:RegisterEvent("CHAT_MSG_SKILL")
eventos:RegisterEvent("BAG_UPDATE_DELAYED")
eventos:RegisterEvent("AUCTION_HOUSE_SHOW")
eventos:RegisterEvent("AUCTION_HOUSE_CLOSED")

eventos:SetScript("OnEvent", function(_, evento, ...)
    if evento == "ADDON_LOADED" then
        if ... ~= ADDON then
            if GPS.OutroAddonCarregado then GPS:OutroAddonCarregado(...) end
            return
        end
        GPSProfissaoDB = GPSProfissaoDB or {}
        GPSProfissaoDB.precos = GPSProfissaoDB.precos or {}
        GPSProfissaoDB.nos = GPSProfissaoDB.nos or {}
        GPSProfissaoDB.vendedores = GPSProfissaoDB.vendedores or {}
        GPSProfissaoChar = GPSProfissaoChar or {}
        GPSProfissaoChar.progresso = GPSProfissaoChar.progresso or {}
        if GPS.CriarInterface then GPS:CriarInterface() end
        return
    end
    if GPS[evento] then
        GPS[evento](GPS, ...)
    else
        GPS:Atualizar()
    end
end)

function GPS:PLAYER_LOGIN()
    if self.MigrarHistorico then self:MigrarHistorico() end
    if self.Limpeza then self:Limpeza() end
    if self.LigarMapa then self:LigarMapa() end

    self:Print("carregado. Digite |cffffd100/gps|r para abrir ou |cffffd100/gps ajuda|r.")
    self:Atualizar()
end

----------------------------------------------------------------------
-- Comandos
----------------------------------------------------------------------

SLASH_GPSPROFISSAO1 = "/gps"
SlashCmdList.GPSPROFISSAO = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "" then
        GPS:AlternarGuia()
    elseif msg == "gps" or msg == "profissao" or msg == "profissão" then
        GPS:AlternarRastreador()
    elseif msg == "vender" then
        GPS:AlternarVendas()
    elseif msg == "scan" or msg == "escanear" then
        GPS:EscanearLeilao()
    elseif msg:match("^teste") then
        -- /gps teste 2770 : mostra o aviso de um item, sem precisar saquear
        local id = tonumber(msg:match("(%d+)")) or 2770
        GPS:MostrarAviso(id, 1)
    elseif msg == "itens" or msg == "item" then
        GPS:AlternarGuia()
    elseif msg:match("^item ") or msg:match("^itens ") then
        GPS:AlternarGuia(msg:match("^itens? (.+)$"))
    elseif msg:match("^intervalo") then
        local minutos = tonumber(msg:match("(%d+)"))
        if minutos then
            GPSProfissaoDB.intervaloAvisos = minutos
            GPSProfissaoChar.ultimoAviso = {}
            GPS:Print(minutos == 0 and "avisos do mesmo item sem intervalo."
                or ("intervalo entre avisos do mesmo item: " .. minutos .. " min."))
        else
            GPS:Print("intervalo atual: " .. (GPSProfissaoDB.intervaloAvisos or 60) .. " min. Use /gps intervalo 30 (em minutos, 0 = sem intervalo).")
        end
    elseif msg == "online" then
        local lista = GPS:ListaOnline()
        GPS:Print(#lista .. " online com o GPS" .. (#lista > 0 and ":" or "."))
        for _, p in ipairs(lista) do print("  " .. p.nome .. " (" .. p.origem .. ")") end
    elseif msg:match("^bloquear ") or msg:match("^desbloquear ") then
        local acao, nome = msg:match("^(%a+) (.+)$")
        nome = nome:gsub("^%l", string.upper)
        GPSProfissaoDB.bloqueados = GPSProfissaoDB.bloqueados or {}
        GPSProfissaoDB.bloqueados[nome] = (acao == "bloquear") or nil
        GPS:Print(nome .. (acao == "bloquear" and " bloqueado: o GPS vai ignorar os dados dele." or " desbloqueado."))
    elseif msg == "aviso" then
        GPS:MostrarAvisoRede()
    elseif msg == "dados" then
        GPS:TamanhoDados()
    elseif msg == "rede" then
        GPS:StatusRede()
    elseif msg == "sincronizar" then
        GPS:PedirPrecos()
        GPS:Print("pedindo preços mais novos para a guilda e os amigos...")
    elseif msg == "pedidos" or msg == "pedido" then
        GPS:AlternarPedidos("pedidos")
    elseif msg == "chat" or msg == "conversa" then
        GPS:AlternarPedidos("conversa")
    elseif msg == "grafico" or msg == "gráfico" or msg:match("^gr[aá]fico ") then
        local nome = msg:match("^gr[aá]fico%s+(.+)$")
        local id
        if nome and GPS.BuscarNomes then
            local res = GPS:BuscarNomes(nome, 1)
            id = res[1] and res[1].id
        end
        GPS:AbrirGrafico(id)
    elseif msg == "farm" or msg == "farmar" then
        GPS:AlternarFarm()
    elseif msg == "quem" or msg == "usuarios" then
        GPS:AlternarUsuarios()
    elseif msg == "confianca" or msg == "confiança" then
        GPS:Print("guilda e amigos valem direto; da rede aberta, só vale o que 2 pessoas confirmarem. Por segurança, essa regra fica sempre ligada.")
    elseif msg == "sincronizar" or msg == "sync" then
        GPS:SincronizarConhecimento(true)
    elseif msg == "minimapa" then
        GPSProfissaoDB.semMinimapa = not GPSProfissaoDB.semMinimapa
        GPS:Print("aprender veios e ervas pelo minimapa: " .. (GPSProfissaoDB.semMinimapa and "|cffff6655desligado|r" or "|cff4dff66ligado|r")
            .. (GPS.pontosMinimapa and (" (" .. GPS.pontosMinimapa .. " pontos aprendidos nesta sessão)") or ""))
    elseif msg == "autoprofissao" then
        GPSProfissaoDB.autoProfissoes = nil
        GPS:Print("abrir as profissões sozinho não é possível no Forever: o jogo bloqueia addons de abrir essa janela. Abra a profissão uma vez que o addon lê as receitas.")
    elseif msg == "autovenda" then
        GPS:AlternarAutoVenda()
    elseif msg == "receitas" then
        GPS:DiagnosticoReceitas()
    elseif msg == "abas" then
        GPSProfissaoDB.abasEmCima = not GPSProfissaoDB.abasEmCima
        GPS:Print("as abas vão ficar " .. (GPSProfissaoDB.abasEmCima and "em cima" or "embaixo (como na Casa de Leilões)") .. " da janela. Digite /reload para aplicar.")
    elseif msg == "hoje" or msg == "fazer" then
        GPS:AlternarCriar(nil, "hoje")
    elseif msg == "criar" or msg == "lucro" then
        GPS:AlternarCriar()
    elseif msg == "revender" then
        local ops = GPS:Oportunidades(5)
        if #ops == 0 then
            GPS:Print("nada compensa comprar no vendedor e revender agora (precisa de scan recente e alguns dias de histórico).")
        else
            GPS:Print("comprar no vendedor e revender (|cffff9933arriscado: só lucra se alguém comprar|r):")
            for _, o in ipairs(ops) do
                local _, link = GetItemInfo(o.id)
                print(string.format("  %s: paga %s, leilão dá %s (+%s cada)", link or o.id, GPS:Ouro(o.custo), GPS:Ouro(o.recebe), GPS:Ouro(o.lucro)))
            end
        end
    elseif msg == "alta" then
        local lista = GPS:ItensEmAlta()
        if #lista > 0 then GPS:MostrarAltas(lista) else GPS:Print("nenhum item seu está em alta agora (precisa de scan recente e alguns dias de histórico).") end
    elseif msg == "botao" or msg == "botão" then
        GPS:Desencaixar()
    elseif msg == "encaixar" then
        GPS:Encaixar()
    elseif msg == "desencaixar" or msg == "soltar" then
        GPS:Desencaixar()
    elseif msg == "config" then
        GPS:AlternarConfig()
    elseif msg == "profissoes" or msg == "profissões" then
        GPS:AbrirEscolha()
    elseif msg == "diag" then
        GPS:Diagnostico()
    elseif msg == "compartilhar" then
        GPSProfissaoDB.semCompartilhar = not GPSProfissaoDB.semCompartilhar
        GPS:Print(GPSProfissaoDB.semCompartilhar and "compartilhamento de pontos desligado."
            or "compartilhamento de pontos ligado (guilda e grupo).")
    elseif msg == "pinos" then
        GPSProfissaoDB.semPinos = not GPSProfissaoDB.semPinos
        GPS:Print(GPSProfissaoDB.semPinos and "pontinhos no mapa desligados." or "pontinhos no mapa ligados.")
        GPS:AtualizarPinos()
    elseif msg == "pontos" then
        for _, chave in ipairs(GPS.ordem) do
            local n, v = 0, 0
            for _, lista in pairs(GPSProfissaoDB.nos[chave] or {}) do n = n + #lista end
            for _ in pairs(GPSProfissaoDB.vendedores[chave] or {}) do v = v + 1 end
            local def = GPS.profissoes[chave]
            print(string.format("  %s: %d pontos de coleta, %d vendedores, %d treinadores", def.nome, n, v, #(def.treinadores or {})))
        end
    elseif msg:match("^tamanho") then
        local valor = msg:match("^tamanho%s+([%d%.,]+)")
        local n = valor and tonumber((valor:gsub(",", ".")))
        if n then
            GPS:TamanhoIcone(n)
            GPS:Print("tamanho do botão: " .. GPSProfissaoChar.escalaIcone)
        else
            GPS:Print("use /gps tamanho 0.8 (menor) até 2 (maior). Padrão: 1")
        end
    elseif msg == "reset" then
        GPSProfissaoChar.pos = nil
        GPSProfissaoChar.posIcone = nil
        GPS:PosicionarRastreador()
        GPS:PosicionarIcone()
        GPS:Print("posição do painel e do ícone restaurada.")
    else
        GPS:Print("comandos:")
        print("  /gps - abre o Guia de Itens da Sodoma (ou clique no botão)")
        print("  /gps profissao - abre o GPS de Profissão (ou botão direito no botão)")
        print("  /gps vender - o que vale mais vender hoje")
        print("  /gps scan - escaneia a Casa de Leilões (com ela aberta)")
        print("  /gps pontos - quantos locais o addon já conhece")
        print("  /gps pinos - liga/desliga os pontinhos no mapa")
        print("  /gps compartilhar - liga/desliga a troca de pontos com guilda e grupo")
        print("  /gps item estanho - abre o Guia de Itens da Sodoma já pesquisando")
        print("  /gps config - tamanho, cores, temas e avisos")
        print("  /gps alta - itens seus que estão vendendo acima do normal")
        print("  /gps pedidos | chat - pedidos de material e conversa de quem usa o addon")
        print("  /gps grafico [item] - gráfico de preço por hora, 7 dias e 30 dias")
        print("  /gps farm - onde farmar: monstros que rendem mais ouro hoje")
        print("  /gps quem - quem usa o addon (online agora, versão de cada um)")
        print("  /gps confianca - explica em quem o addon confia (guilda e amigos)")
        print("  /gps sincronizar - manda agora tudo o que você sabe de profissões para a rede")
        print("  /gps minimapa - liga/desliga aprender veios e ervas passando o mouse no minimapa")
        print("  /gps autovenda - liga/desliga a venda automática no vendedor (só reagentes que rendem mais lá)")
        print("  /gps receitas - lista as receitas que o addon acha que você sabe")
        print("  /gps abas - abas embaixo (como na Casa de Leilões) ou em cima da janela")
        print("  /gps hoje - o que vale a pena fazer e vender hoje com as suas profissões")
        print("  /gps criar - criar para vender: o que vale a pena fazer com a sua profissão")
        print("  /gps revender - itens que valem comprar no vendedor e revender (arriscado)")
        print("  /gps botao - traz o botão do addon de volta para a tela")
        print("  /gps encaixar | desencaixar - prende ou solta o botão na barra do OneForAll")
        print("  /gps rede - status da troca de preços com guilda e amigos")
        print("  /gps online - quem da guilda e dos amigos está com o GPS agora")
        print("  /gps sincronizar - pede os preços mais novos agora")
        print("  /gps bloquear Nome - ignora os dados de um jogador (desbloquear Nome desfaz)")
        print("  /gps aviso - mostra de novo o aviso da rede aberta")
        print("  /gps dados - quanto o addon guarda no seu PC")
        print("  /gps teste 2770 - mostra o aviso de guardar/vender de um item")
        print("  /gps intervalo 60 - minutos entre avisos do mesmo item (padrão 60)")
        print("  /gps profissoes - trocar as 2 profissões do guia")
        print("  /gps diag - mostra por que um ponto não aparece no mapa")
        print("  /gps tamanho 1.2 - muda o tamanho do botão (padrão 1)")
        print("  /gps reset - volta o painel e o botão para a posição padrão")
    end
end
