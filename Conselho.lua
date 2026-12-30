-- GPS de Profissão - "guardar ou vender?"
-- Quando você saqueia um item de profissão, aparece um aviso dizendo o que fazer:
--   GUARDE            -> uma das suas 2 profissões vai usar (direto ou depois de fundir)
--   VENDA NO LEILÃO   -> rende mais no leilão do que no vendedor (precisa de scan)
--   VENDA NO VENDEDOR -> o leilão não compensa, ou é lixo
-- A mesma dica aparece no tooltip do item.

local ADDON, GPS = ...

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

local CORTE_LEILAO = 0.95
local DURACAO = 10       -- segundos que o aviso fica na tela (clique pausa)
local MAX_AVISOS = 3
local INTERVALO_PADRAO = 60 -- minutos entre dois avisos do mesmo item

-- Minério -> barra (Fundição)
local FUNDIR = {
    [2770] = 2840,   -- Cobre -> Barra de Cobre
    [2771] = 3576,   -- Estanho -> Barra de Estanho
    [2775] = 2842,   -- Prata -> Barra de Prata
    [2772] = 3575,   -- Ferro -> Barra de Ferro
    [2776] = 3577,   -- Ouro -> Barra de Ouro
    [3858] = 3860,   -- Mitril -> Barra de Mitril
    [7911] = 6037,   -- Veraprata -> Barra de Veraprata
    [10620] = 12359, -- Tório -> Barra de Tório
    [11370] = 11371, -- Ferro Negro -> Barra de Ferro Negro
    [248815] = 251291, -- Heavy Thorium Ore -> Heavy Thorium Bar
}
-- Barra -> ligas que a usam
local LIGAS = {
    [2840] = { 2841 }, -- Cobre -> Bronze
    [3576] = { 2841 }, -- Estanho -> Bronze
    [3575] = { 3859 }, -- Ferro -> Aço
}

GPS.FUNDIR = FUNDIR
GPS.LIGAS = LIGAS

-- Quanto deste item vai em 1 unidade do reagente (nil = não entra). Bronze: 1 cobre + 1 estanho fazem 2 barras.
local RENDE = { [2841] = 2 }
local function Alimenta(itemID, reagente)
    if itemID == reagente then return 1 end
    local barra = FUNDIR[itemID] or itemID
    if barra == reagente then return 1 end
    for _, liga in ipairs(LIGAS[barra] or {}) do
        if liga == reagente then return 1 / (RENDE[liga] or 1) end
    end
end

-- O que você já tem pronto mais adiante e economiza este item (barras prontas para o minério, bronze para o cobre)
-- pedeLiga[liga] = quantas a rota ainda pede: liga sobrando não economiza nada
local function JaPronto(itemID, pedeLiga)
    local barra, n = FUNDIR[itemID], 0
    if barra then n = GPS:Quantidade(barra) end
    for _, liga in ipairs(LIGAS[barra or itemID] or {}) do
        n = n + math.min(GPS:Quantidade(liga), pedeLiga[liga] or 0) / (RENDE[liga] or 1)
    end
    return math.floor(n)
end

-- Onde as suas rotas ainda vão usar este item (da missão atual em diante)
function GPS:UsoNasRotas(itemID)
    local usos, pedeLiga = {}, {}
    if not self.Escolhidas then return usos end
    local skills = self:LerSkills()
    for _, chave in ipairs(self:Escolhidas()) do
        local def = self.profissoes[chave]
        local idx = self:EtapaAtual(chave, skills)
        if idx then
            local info = skills[chave]
            local total, primeira = 0, nil
            for i = idx, #def.etapas do
                local e = def.etapas[i]
                if e.tipo == "treinar" and e.guia and e.guia.itens then
                    for _, it in ipairs(e.guia.itens) do
                        if it.id == itemID then
                            total = total + it.qtd
                            primeira = primeira or e
                        end
                    end
                end
                if e.tipo == "craftar" then
                    local crafts = (i == idx) and self:CraftsRestantes(e, info) or (e.qtd or 0)
                    for _, r in ipairs(e.reagentes or {}) do
                        local parte = crafts > 0 and Alimenta(itemID, r.id)
                        if parte then
                            total = total + r.qtd * crafts * parte
                            pedeLiga[r.id] = (pedeLiga[r.id] or 0) + r.qtd * crafts
                            primeira = primeira or e
                        end
                    end
                end
            end
            total = math.ceil(total)
            if total > 0 then
                table.insert(usos, { def = def, etapa = primeira, precisa = total })
            end
        end
    end
    -- desconta uma vez só o que já está fundido
    local pronto = #usos > 0 and JaPronto(itemID, pedeLiga) or 0
    for i = 1, #usos do
        if pronto <= 0 then break end
        local t = math.min(pronto, usos[i].precisa)
        usos[i].precisa, pronto = usos[i].precisa - t, pronto - t
    end
    local coberto = #usos > 0 -- a rota usa, mas o que você já fundiu dá conta
    for i = #usos, 1, -1 do if usos[i].precisa <= 0 then table.remove(usos, i) end end
    return usos, coberto and #usos == 0
end

-- Só dá conselho para itens de profissão (materiais, receitas e o que as rotas usam)
-- Profissões que usam o item em geral (de Dados\Materiais.lua), como texto
function GPS:QuemUsa(itemID)
    local m = self.MATERIAIS and self.MATERIAIS[itemID]
    if not m or not m.usos or #m.usos == 0 then return nil end
    if #m.usos == 1 then return m.usos[1] end
    return table.concat(m.usos, ", ", 1, #m.usos - 1) .. " e " .. m.usos[#m.usos]
end

function GPS:ItemDeProfissao(itemID)
    if self.MATERIAIS and self.MATERIAIS[itemID] then return true end
    local _, _, _, _, _, _, _, _, _, _, _, classe = GetItemInfo(itemID)
    if classe == 7 or classe == 9 then return true end -- Materiais de profissão, Receitas
    if self:IndiceColeta()[itemID] then return true end
    return #self:UsoNasRotas(itemID) > 0
end

-- Ícones de cada tipo de conselho
local ICONE_ACAO = {
    guardar = "Interface\\RaidFrame\\ReadyCheck-Ready",
    leilao = "Interface\\MoneyFrame\\UI-GoldIcon",
    vendedor = "Interface\\GossipFrame\\VendorGossipIcon",
    desconhecido = "Interface\\Icons\\INV_Misc_QuestionMark",
}

-- Retorna: tipo, titulo, cor, curto (tooltip), motivo, detalhe, progresso (0-1, só para GUARDE)
function GPS:Conselho(itemID)
    local nome, _, qualidade, _, _, _, _, _, _, _, venda, classe = GetItemInfo(itemID)
    if not nome then return nil end
    venda = venda or 0
    local tem = GPS:Quantidade(itemID)

    local usos, coberto = self:UsoNasRotas(itemID)
    if #usos > 0 then
        local u = usos[1]
        local fundir = FUNDIR[itemID] and " depois de fundir" or ""
        local pronto = tem >= u.precisa
        return {
            tipo = "guardar", titulo = "GUARDE", cor = { 0.30, 0.95, 0.40 },
            curto = tem > u.precisa and #usos == 1 and string.format("guarde %d para %s, pode vender %d", u.precisa, u.def.nome, tem - u.precisa)
                or "usado em " .. u.def.nome,
            motivo = string.format("%s vai usar%s em: %s", u.def.nome, fundir, u.etapa.titulo),
            detalhe = pronto and string.format("Você já tem o suficiente: %d de ~%d", tem, u.precisa)
                or string.format("Na bolsa: %d   Precisa: ~%d   Falta: ~%d", tem, u.precisa, u.precisa - tem),
            progresso = math.min(1, tem / math.max(1, u.precisa)),
        }
    end

    if qualidade == 0 then
        return {
            tipo = "vendedor", titulo = "VENDEDOR", cor = { 0.75, 0.75, 0.75 },
            curto = "item cinza", motivo = "Item cinza: não serve para profissão.",
            detalhe = "O vendedor paga " .. self:Ouro(venda),
        }
    end

    -- Suas 2 rotas não usam: diz quem usa e decide pelo preço
    local quem = self:QuemUsa(itemID)
    local naoUsam = quem and ("Suas rotas não usam (quem usa: " .. quem .. "). ") or "Suas profissões não usam. "
    if coberto then naoUsam = "As barras que você já tem bastam para a rota. " end

    local preco = self:Preco(itemID)
    -- líquido de verdade (sem a taxa de 5% e o depósito), igual à lista "Vender agora"; precisa valer 10% a mais
    if preco and self:LiquidoLeilao(preco, venda) > venda * 1.1 then
        local g = self.GiroDoItem and self:GiroDoItem(itemID)
        local parado = g and g.confiavel and g.porHora < 0.05
        return {
            tipo = "leilao", titulo = "LEILÃO", cor = { 1, 0.80, 0.20 },
            curto = "~" .. self:Ouro(preco) .. " cada" .. (select(3, self:Preco(itemID)) ~= "scan" and " (média)" or ""),
            motivo = (classe == 9 and "Receita que suas profissões não usam. " or naoUsam)
                .. "Vale mais no leilão." .. (parado and " Mas quase não vende: pode demorar." or ""),
            detalhe = string.format("Leilão: %s cada   Vendedor: %s", self:RotuloPreco(itemID, true), self:Ouro(venda)),
        }
    end
    if preco then
        return {
            tipo = "vendedor", titulo = "VENDEDOR", cor = { 0.75, 0.75, 0.75 },
            curto = "o leilão não compensa",
            motivo = naoUsam .. "O leilão paga quase o mesmo que o vendedor.",
            detalhe = string.format("Leilão: %s cada   Vendedor: %s", self:RotuloPreco(itemID, true), self:Ouro(venda)),
        }
    end
    return {
        tipo = "desconhecido", titulo = "SEM PREÇO", cor = { 0.45, 0.75, 1 },
        curto = "faça um scan no leilão",
        motivo = naoUsam .. "Faça um scan no leilão para saber se vale vender lá.",
        detalhe = venda > 0 and ("O vendedor paga " .. self:Ouro(venda)) or nil,
    }
end

----------------------------------------------------------------------
-- Avisos na tela
----------------------------------------------------------------------

local LARGURA_AVISO = 132  -- aviso mínimo: ícone + o que fazer
local avisos = {}
local BRANCO = "Interface\\Buttons\\WHITE8X8"

-- Fontes maiores e com sombra, para ler bem sobre qualquer fundo
local FONTE = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local function Fonte(nome, tamanho)
    local f = CreateFont(nome)
    f:SetFont(FONTE, tamanho, "")
    f:SetShadowColor(0, 0, 0, 1)
    f:SetShadowOffset(1, -1)
    return f
end
local F_NOME = Fonte("GPSProfissaoFonteNome", 16)
local F_TIPO = Fonte("GPSProfissaoFonteTipo", 11)
local F_SELO = Fonte("GPSProfissaoFonteSelo", 12)
local F_TEXTO = Fonte("GPSProfissaoFonteTexto", 13)
local F_ROTULO = Fonte("GPSProfissaoFonteRotulo", 12)
local F_DICA = Fonte("GPSProfissaoFonteDica", 10)

local function Escrita(pai, fonte, r, g, b)
    local fs = pai:CreateFontString(nil, "OVERLAY")
    fs:SetFontObject(fonte)
    fs:SetJustifyH("LEFT")
    fs:SetTextColor(r or 1, g or 1, b or 1)
    return fs
end

local function Moldura(pai, nivel)
    local f = CreateFrame("Frame", nil, pai, BackdropTemplateMixin and "BackdropTemplate" or nil)
    if nivel then f:SetFrameLevel(nivel) end
    return f
end

-- Borda arredondada do WoW (a mesma das tooltips)
local function Fundo(f, borda)
    if not f.SetBackdrop then return end
    if borda == 0 then
        f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
    elseif borda == 2 then
        f:SetBackdrop({ edgeFile = BRANCO, edgeSize = 2 }) -- moldura do ícone continua quadrada
    else
        local e = borda or 16
        local m = math.floor(e / 4)
        f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = e, insets = { left = m, right = m, top = m, bottom = m } })
    end
end

-- Aviso compacto: cartão pequeno e arredondado, ícone + nome + uma linha.
-- Os detalhes completos ficam no tooltip (passe o mouse).
local ALTURA_AVISO = 36

local function CriarAviso(i)
    local a = Moldura(UIParent)
    a:SetSize(LARGURA_AVISO, ALTURA_AVISO)
    a:SetFrameStrata("HIGH")
    a:SetClampedToScreen(true)
    Fundo(a, 12)

    -- Brilho suave da cor do conselho à esquerda (degradê)
    a.brilho = a:CreateTexture(nil, "BACKGROUND", nil, 1)
    a.brilho:SetPoint("TOPLEFT", 3, -3)
    a.brilho:SetPoint("BOTTOMLEFT", 3, 3)
    a.brilho:SetWidth(60)
    a.brilho:SetTexture(BRANCO)

    -- Ícone com cantinho na cor da qualidade
    a.moldura = Moldura(a)
    a.moldura:SetSize(28, 28)
    a.moldura:SetPoint("LEFT", 5, 0)
    if a.moldura.SetBackdrop then
        a.moldura:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    end
    a.icone = a.moldura:CreateTexture(nil, "ARTWORK")
    a.icone:SetPoint("TOPLEFT", 2, -2)
    a.icone:SetPoint("BOTTOMRIGHT", -2, 2)
    a.icone:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    a.qtd = a.moldura:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    a.qtd:SetPoint("BOTTOMRIGHT", -2, 2)

    -- Etiqueta (GUARDE / LEILÃO / VENDEDOR / SEM PREÇO), pequena e arredondada
    a.selo = Moldura(a)
    a.selo:SetHeight(16)
    a.selo:SetPoint("TOPRIGHT", -8, -7)
    Fundo(a.selo, 8)
    a.seloTexto = a.selo:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    a.seloTexto:SetPoint("CENTER", 0, 0)

    -- Nome e linha de informação
    a.nome = Escrita(a, F_ROTULO)
    a.nome:SetPoint("TOPLEFT", a.moldura, "TOPRIGHT", 8, -2)
    a.nome:SetPoint("RIGHT", a.selo, "LEFT", -6, 0)
    a.nome:SetWordWrap(false)
    a.linha = Escrita(a, F_DICA, 0.82, 0.82, 0.82)
    a.linha:SetPoint("BOTTOMLEFT", a.moldura, "BOTTOMRIGHT", 8, 2)
    a.linha:SetPoint("RIGHT", a, "RIGHT", -10, 0)
    a.linha:SetWordWrap(false)
    -- Versão compacta: só o ícone e o que fazer (GUARDE / LEILÃO / VENDEDOR / SEM PREÇO).
    -- Nome e detalhes ficam no tooltip ao passar o mouse.
    a.nome:Hide(); a.linha:Hide(); a.selo:Hide()
    a.veredito = a:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    a.veredito:SetPoint("LEFT", a.moldura, "RIGHT", 7, 0)
    a.veredito:SetPoint("RIGHT", a, "RIGHT", -6, 0)
    a.veredito:SetJustifyH("LEFT")
    if a.veredito.SetWordWrap then a.veredito:SetWordWrap(false) end

    -- Linha fininha de tempo, embaixo
    a.tempo = a:CreateTexture(nil, "OVERLAY")
    a.tempo:SetHeight(2)
    a.tempo:SetPoint("BOTTOMLEFT", 5, 3)

    -- Timer: só anda quando não está pausado
    a:SetScript("OnUpdate", function(s, decorrido)
        if not s.resta or s.sumir:IsPlaying() then return end
        if not s.pausado then
            s.resta = s.resta - decorrido
            if s.resta <= 0 then
                s.resta = 0
                s.sumir:Play()
            end
        end
        s.tempo:SetWidth(math.max(1, (LARGURA_AVISO - 10) * s.resta / DURACAO))
    end)

    -- Entra deslizando e some aos poucos
    a.entrar = a:CreateAnimationGroup()
    local surge = a.entrar:CreateAnimation("Alpha")
    surge:SetFromAlpha(0)
    surge:SetToAlpha(1)
    surge:SetDuration(0.25)
    local desliza = a.entrar:CreateAnimation("Translation")
    desliza:SetOffset(24, 0)
    desliza:SetDuration(0)
    desliza:SetOrder(1)
    local volta = a.entrar:CreateAnimation("Translation")
    volta:SetOffset(-24, 0)
    volta:SetDuration(0.25)
    volta:SetSmoothing("OUT")
    volta:SetOrder(1)

    a.sumir = a:CreateAnimationGroup()
    local alpha = a.sumir:CreateAnimation("Alpha")
    alpha:SetFromAlpha(1)
    alpha:SetToAlpha(0)
    alpha:SetDuration(0.4)
    a.sumir:SetScript("OnFinished", function() a:Hide(); a:SetAlpha(1); GPS:ArrumarAvisos() end)

    -- Mouse: clique pausa, arrastar move, botão direito fecha
    a:EnableMouse(true)
    a:SetMovable(true)
    a:RegisterForDrag("LeftButton")
    a:SetScript("OnMouseDown", function(s) s.arrastou = false end)
    a:SetScript("OnDragStart", function(s)
        s.arrastou = true
        GPS.ancoraAvisos:StartMoving()
    end)
    a:SetScript("OnDragStop", function()
        GPS.ancoraAvisos:StopMovingOrSizing()
        local p, _, rp, x, y = GPS.ancoraAvisos:GetPoint()
        GPSProfissaoDB.posAvisos = { p, rp, x, y }
    end)
    a:SetScript("OnMouseUp", function(s, botao)
        if botao == "RightButton" then
            s.sumir:Play()
        elseif botao == "LeftButton" and not s.arrastou then
            GPS:PausarAviso(s, not s.pausado)
        end
    end)
    -- Detalhes completos no tooltip
    a:SetScript("OnEnter", function(s)
        if not s.itemID then return end
        GameTooltip:SetOwner(s, "ANCHOR_LEFT")
        GameTooltip:SetItemByID(s.itemID)
        if s.detalhes then
            GameTooltip:AddLine(" ")
            for _, l in ipairs(s.detalhes) do
                if l[2] then
                    GameTooltip:AddDoubleLine(l[1], l[2], 1, 0.82, 0.25, 1, 1, 1)
                else
                    GameTooltip:AddLine(l[1], 1, 1, 1, true)
                end
            end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Clique: pausar  •  Arrastar: mover  •  Botão direito: fechar", 0.55, 0.55, 0.55)
        end
        GameTooltip:Show()
    end)
    a:SetScript("OnLeave", function() GameTooltip:Hide() end)
    a:Hide()
    avisos[i] = a
    return a
end

function GPS:PausarAviso(a, pausar)
    a.pausado = pausar
    local cor = a.cor or { 1, 1, 1 }
    if a.veredito and a.titulo then a.veredito:SetText(pausar and "PAUSADO" or a.titulo) end
    if pausar then
        a.tempo:SetColorTexture(0.6, 0.6, 0.6, 0.8)
        if a.seloTexto and a.titulo then a.seloTexto:SetText("PAUSADO") end
    else
        a.tempo:SetColorTexture(cor[1], cor[2], cor[3], 0.8)
        if a.seloTexto and a.titulo then a.seloTexto:SetText(a.titulo) end
    end
    if a.selo and a.seloTexto then a.selo:SetWidth(a.seloTexto:GetStringWidth() + 12) end
end

function GPS:ArrumarAvisos()
    local y = 0
    for _, a in ipairs(avisos) do
        if a:IsShown() then
            a:ClearAllPoints()
            a:SetPoint("TOP", self.ancoraAvisos, "TOP", 0, -y)
            y = y + a:GetHeight() + 6
        end
    end
end

local function Montar(a, c, itemID)
    local r, g, b = c.cor[1], c.cor[2], c.cor[3]
    a.cor = c.cor
    local nome, _, qualidade, _, _, tipo, subtipo, pilha, _, icone, venda = GetItemInfo(itemID)
    local info = GPS.InfoItem and GPS:InfoItem(itemID) or { tem = GPS:Quantidade(itemID), venda = venda or 0, precisa = 0, usos = {} }

    -- Cores: fundo escuro do tema, borda suave na cor do conselho
    local fundo = GPS.CoresDoTema and GPS:CoresDoTema().fundo or { 0.04, 0.06, 0.10, 0.94 }
    if a.SetBackdropColor then
        a:SetBackdropColor(fundo[1], fundo[2], fundo[3], 0.92)
        a:SetBackdropBorderColor(r, g, b, 0.55)
    end
    if a.brilho.SetGradient and CreateColor then
        a.brilho:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0.22), CreateColor(r, g, b, 0))
    elseif a.brilho.SetGradientAlpha then
        a.brilho:SetGradientAlpha("HORIZONTAL", r, g, b, 0.22, r, g, b, 0)
    else
        a.brilho:SetColorTexture(r, g, b, 0.08)
    end
    a.tempo:SetColorTexture(r, g, b, 0.8)
    if a.selo.SetBackdropColor then
        a.selo:SetBackdropColor(r, g, b, 0.22)
        a.selo:SetBackdropBorderColor(r, g, b, 0.7)
    end
    a.seloTexto:SetTextColor(r, g, b)
    a.titulo = c.titulo
    a.seloTexto:SetText(c.titulo)
    a.veredito:SetText(c.titulo)
    a.veredito:SetTextColor(r, g, b)
    a.selo:SetWidth(a.seloTexto:GetStringWidth() + 12)

    -- Ícone e nome
    local qr, qg, qb = 1, 1, 1
    if GetItemQualityColor and qualidade then qr, qg, qb = GetItemQualityColor(qualidade) end
    if a.moldura.SetBackdropBorderColor then a.moldura:SetBackdropBorderColor(qr, qg, qb, 0.9) end
    a.icone:SetTexture(icone or 134400)
    a.qtd:SetText(a.total > 1 and a.total or "")
    a.nome:SetText(nome or "")
    a.nome:SetTextColor(qr, qg, qb)

    -- Uma linha só: o essencial
    local melhor = math.max((info.preco or 0) * CORTE_LEILAO, info.venda or 0)
    local partes = {}
    if c.tipo == "guardar" and (info.precisa or 0) > 0 then
        table.insert(partes, string.format("%d/%d para a rota", math.min(info.tem, info.precisa), info.precisa))
    elseif c.curto then
        table.insert(partes, c.curto)
    end
    if melhor > 0 and a.total > 0 then table.insert(partes, "vale " .. GPS:Ouro(melhor * a.total)) end
    a.linha:SetText(table.concat(partes, "  |cff666666•|r  "))

    -- Detalhes para o tooltip
    local d = {}
    table.insert(d, { (c.motivo or "") })
    table.insert(d, { "Na bolsa e banco", info.tem .. "  (+" .. a.total .. " agora)" })
    if c.tipo == "guardar" then
        table.insert(d, { "Guarde até", "~" .. (info.guardar or info.precisa or 0) })
        if info.tem >= (info.precisa or 0) then
            table.insert(d, { "Pode vender", (info.tem - (info.precisa or 0)) .. " (o excedente)" })
        else
            table.insert(d, { "Falta juntar", "~" .. ((info.precisa or 0) - info.tem) })
        end
    end
    table.insert(d, { "Leilão", info.preco and (GPS:RotuloPreco(itemID) .. " cada") or "sem preço (faça um scan)" })
    table.insert(d, { "Vendedor", (info.venda or 0) > 0 and (GPS:Ouro(info.venda) .. " cada") or "não compra" })
    if info.usos and info.usos[1] then
        local u = info.usos[1]
        table.insert(d, { "Usado em", string.format("%s: %s", u.def.nome, u.etapa.titulo) })
    end
    -- a linha curta (ex.: "12/20 para a rota • vale 3s") vai para o topo dos detalhes
    if #partes > 0 then table.insert(d, 1, { table.concat(partes, "  •  ") }) end
    a.detalhes = d
    a:SetHeight(ALTURA_AVISO)
end

function GPS:MostrarAviso(itemID, quantidade)
    if not self.ancoraAvisos then
        local ancora = CreateFrame("Frame", nil, UIParent)
        ancora:SetSize(LARGURA_AVISO, 10)
        ancora:SetMovable(true)
        ancora:SetClampedToScreen(true)
        local p = GPSProfissaoDB.posAvisos
        if p then
            ancora:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        else
            ancora:SetPoint("RIGHT", UIParent, "RIGHT", -300, 140)
        end
        self.ancoraAvisos = ancora
    end

    local c = self:Conselho(itemID)
    if not c then return end

    -- Mesmo item já na tela: só soma a quantidade
    local alvo
    for _, a in ipairs(avisos) do
        if a:IsShown() and a.itemID == itemID then alvo = a end
    end
    if not alvo then
        for i = 1, MAX_AVISOS do
            local a = avisos[i] or CriarAviso(i)
            if not a:IsShown() then alvo = a; break end
        end
    end
    if not alvo then
        alvo = avisos[1]
        for _, a in ipairs(avisos) do
            if (a.mostradoEm or 0) < (alvo.mostradoEm or 0) then alvo = a end
        end
    end

    local novo = alvo.itemID ~= itemID or not alvo:IsShown()
    if novo then
        alvo.total = 0
        self:PausarAviso(alvo, false)
    end
    alvo.itemID = itemID
    alvo.total = (alvo.total or 0) + (quantidade or 1)
    alvo.mostradoEm = GetTime()
    alvo.resta = DURACAO
    alvo:SetScale(self.EscalaInterface and self:EscalaInterface() or 1)

    Montar(alvo, c, itemID)
    if alvo.pausado then self:PausarAviso(alvo, true) end
    alvo.sumir:Stop()
    alvo:SetAlpha(1)
    local jaVisivel = alvo:IsShown()
    alvo:Show()
    self:ArrumarAvisos()
    if not jaVisivel and alvo.entrar then alvo.entrar:Play() end
end

-- Intervalo entre avisos do mesmo item (padrão 1 hora; vale mesmo depois de /reload)
function GPS:IntervaloAvisos()
    return (GPSProfissaoDB.intervaloAvisos or INTERVALO_PADRAO) * 60
end

function GPS:AvisoNaTela(itemID)
    for _, a in ipairs(avisos) do
        if a:IsShown() and a.itemID == itemID then return true end
    end
    return false
end

function GPS:PodeAvisar(itemID)
    GPSProfissaoChar.ultimoAviso = GPSProfissaoChar.ultimoAviso or {}
    local ultimo = GPSProfissaoChar.ultimoAviso[itemID]
    if ultimo and time() - ultimo < self:IntervaloAvisos() then return false end
    GPSProfissaoChar.ultimoAviso[itemID] = time()
    return true
end

----------------------------------------------------------------------
-- Detectar o que você saqueou
----------------------------------------------------------------------

local padroes
local function PadroesDeSaque()
    if padroes then return padroes end
    padroes = {}
    for _, modelo in ipairs({ LOOT_ITEM_SELF_MULTIPLE, LOOT_ITEM_SELF, LOOT_ITEM_PUSHED_SELF_MULTIPLE, LOOT_ITEM_PUSHED_SELF }) do
        if type(modelo) == "string" then
            local p = modelo:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
            p = p:gsub("%%%%s", "(.+)"):gsub("%%%%d", "(%%d+)")
            table.insert(padroes, "^" .. p .. "$")
        end
    end
    return padroes
end

function GPS:CHAT_MSG_LOOT(texto, ...)
    if GPSProfissaoDB.semAvisos or not texto then return end
    local guid = select(11, ...)
    local meu = guid and guid == UnitGUID("player")
    local quantidade = 1
    if not meu then
        for _, p in ipairs(PadroesDeSaque()) do
            local _, q = texto:match(p)
            if texto:match(p) then
                meu = true
                quantidade = tonumber(q) or 1
                break
            end
        end
    else
        quantidade = tonumber(texto:match("x(%d+)")) or 1
    end
    if not meu then return end
    local id = tonumber(texto:match("|Hitem:(%d+)"))
    if id and self:ItemDeProfissao(id) then
        -- Se o aviso ainda está na tela, só soma; senão respeita o intervalo
        if self:AvisoNaTela(id) or self:PodeAvisar(id) then
            self:MostrarAviso(id, quantidade)
        end
    end
end
GPS.eventos:RegisterEvent("CHAT_MSG_LOOT")

----------------------------------------------------------------------
-- Dica no tooltip do item
----------------------------------------------------------------------

-- O que fazer agora com o item (texto curto para o tooltip)
function GPS:ProximoPasso(itemID, c, info)
    if c.tipo == "guardar" then
        local u = info.usos[1]
        if info.tem >= info.precisa and info.precisa > 0 then
            local sobra = info.tem - info.precisa
            return sobra > 0 and string.format("Você já tem o suficiente. Pode vender %d.", sobra)
                or "Você já tem o suficiente para a rota."
        end
        local barra = FUNDIR[itemID]
        if barra then
            local nomeBarra = GetItemInfo(barra) or "barra"
            local passo = "Fundir em " .. nomeBarra
            for _, r in ipairs(u.etapa.reagentes or {}) do
                for _, liga in ipairs(LIGAS[barra] or {}) do
                    if r.id == liga then passo = passo .. ", depois em " .. (GetItemInfo(liga) or "liga") end
                end
            end
            return string.format("%s, para usar em \"%s\" (skill %d).", passo, u.etapa.titulo, u.etapa.de)
        end
        if u.etapa.tipo == "treinar" then
            return string.format("Guarde para entregar na %s (%s). Precisa de %d.", (u.etapa.titulo:gsub("^Missão: ", "missão ")), u.def.nome, u.precisa)
        end
        local rastreada = self:ChaveRastreada()
        local etapaAtual = rastreada and select(2, self:EtapaAtual(rastreada))
        if etapaAtual == u.etapa then
            return string.format("Use agora: é material da sua missão atual (\"%s\").", u.etapa.titulo)
        end
        return string.format("Guarde para \"%s\" (%s, skill %d-%d).", u.etapa.titulo, u.def.nome, u.etapa.de, u.etapa.ate)
    elseif c.tipo == "leilao" then
        local unidade = self:RotuloPreco(itemID, true) .. " cada"
        return info.tem > 0 and string.format("Vender no leilão (%s): %d rendem ~%s.", unidade, info.tem, self:Ouro(math.floor(info.tem * info.preco * CORTE_LEILAO)))
            or ("Vender no leilão (" .. unidade .. ").")
    elseif c.tipo == "vendedor" then
        return info.tem > 0 and info.venda > 0 and string.format("Vender no vendedor: %d rende %s.", info.tem, self:Ouro(info.tem * info.venda))
            or "Vender no vendedor."
    end
    return "Abra a Casa de Leilões e clique em Escanear para saber o preço."
end

local function DicaNoTooltip(tooltip, itemID)
    if not itemID or GPSProfissaoDB == nil or GPSProfissaoDB.semDicaTooltip then return end
    -- Ordens de artesão do Forever (Craftsman's Writ): dica própria (Ordens.lua)
    -- (protegido: um erro aqui nunca pode repetir a cada dica)
    if GPS.DicaDeOrdem then
        local ok, era = pcall(GPS.DicaDeOrdem, GPS, tooltip, itemID)
        if ok and era then return end
    end
    -- Item de receita (Recipe, Plans, Pattern...): para quem serve e se vale aprender ou vender
    if GPS.LinhasItemDeReceita then
        local ok, linhas = pcall(GPS.LinhasItemDeReceita, GPS, itemID)
        if ok and linhas then
            tooltip:AddLine(" ")
            tooltip:AddLine("|cff33ccffGuia de Itens da Sodoma|r")
            for _, t in ipairs(linhas) do tooltip:AddLine(t, 1, 1, 1, true) end
            tooltip:Show()
            return
        end
    end
    if not GPS:ItemDeProfissao(itemID) then
        -- Itens comuns (poções, comida...): só mostra se comprar e revender vale a pena
        local compra = GPS.LinhaDeCompra and GPS:Preco(itemID) and GPS:LinhaDeCompra(itemID)
        local alta = GPS.EmAlta and GPS:EmAlta(itemID)
        local origem = GPS.OrigemDoItem and GPS:OrigemDoItem(itemID)
        local temOrigem = origem and origem.gratis + origem.comprado + (origem.criado or 0) > 0
        if compra or alta then
            tooltip:AddLine(" ")
            tooltip:AddLine("|cff33ccffGuia de Itens da Sodoma|r")
            if alta then tooltip:AddLine(GPS:TextoAlta(alta), 1, 1, 1, true) end
            if compra then tooltip:AddLine(compra, 1, 1, 1, true) end
            if temOrigem then tooltip:AddLine("|cffffd100Seus:|r " .. GPS:TextoOrigem(origem), 1, 1, 1, true) end
            tooltip:Show()
        end
        return
    end
    local c = GPS:Conselho(itemID)
    if not c then return end
    local info = GPS.InfoItem and GPS:InfoItem(itemID)
    local r, g, b = c.cor[1], c.cor[2], c.cor[3]

    tooltip:AddLine(" ")
    tooltip:AddLine("|cff33ccffGuia de Itens da Sodoma|r")
    if c.tipo == "desconhecido" or not info then
        -- Sem preço: uma linha só, já dizendo o que fazer
        tooltip:AddLine(c.titulo .. "  |cffffffffAbra a Casa de Leilões e clique em Escanear.|r", r, g, b, true)
    else
        tooltip:AddLine(c.titulo .. "  |cffffffff" .. GPS:ProximoPasso(itemID, c, info) .. "|r", r, g, b, true)
        if info.precisa > 0 then
            tooltip:AddLine(string.format("|cffffd100Guarde até:|r ~%d   |cffffd100Você tem:|r %d", info.guardar, info.tem), 1, 1, 1)
        end
        -- (o preço do leilão, com a idade do scan, vem numa linha própria: GPS:LinhaLeilaoDica)
    end
    if c.tipo ~= "guardar" and info and info.quem then
        tooltip:AddLine("|cffffd100Quem usa:|r " .. info.quem, 0.8, 0.8, 0.8, true)
    end
    local alta = GPS.EmAlta and GPS:EmAlta(itemID)
    if alta then tooltip:AddLine(GPS:TextoAlta(alta), 1, 1, 1, true) end
    local hora = GPS.LinhaMelhorHora and GPS:LinhaMelhorHora(itemID)
    if hora then tooltip:AddLine(hora, 1, 1, 1, true) end
    local giro = GPS.TextoGiro and GPS:TextoGiro(itemID, true)
    if giro then tooltip:AddLine("|cffffd100Vende:|r " .. giro, 1, 1, 1, true) end
    local uso = GPS.TextoMelhorUso and GPS:TextoMelhorUso(itemID)
    if uso then tooltip:AddLine("|cffffd100Vale mais:|r " .. uso, 1, 1, 1, true) end
    local compra = GPS.LinhaDeCompra and GPS:LinhaDeCompra(itemID)
    if compra then tooltip:AddLine(compra, 1, 1, 1, true) end
    local origem = GPS.OrigemDoItem and GPS:OrigemDoItem(itemID)
    if origem and origem.gratis + origem.comprado + (origem.criado or 0) > 0 then
        tooltip:AddLine("|cffffd100Seus:|r " .. GPS:TextoOrigem(origem), 1, 1, 1, true)
    end
    -- Onde conseguir: NPCs que derrubam (nome, nível, zona e chance)
    local drops = GPS.FontesDeDrop and GPS:FontesDeDrop(itemID)
    if drops then
        tooltip:AddLine("|cffffd100Onde conseguir:|r", 1, 1, 1)
        for _, linha in ipairs(drops) do tooltip:AddLine("  " .. linha, 0.85, 0.85, 0.85) end
    elseif GPS.NOS_MUNDO and GPS.NOS_MUNDO[itemID] then
        tooltip:AddLine("|cffffd100Onde conseguir:|r coleta, os pontos aparecem no mapa do GPS", 1, 1, 1, true)
    end
    tooltip:Show()
end

----------------------------------------------------------------------
-- Preço do leilão na dica de QUALQUER item negociável, sempre com a idade do dado.
-- Vem do scan (seu ou de quem usa o Guia na guilda/amigos) e, com o leilão aberto, da
-- conferência ao vivo do painel. Se o seu preço está velho, pergunta à rede em segundo plano.
----------------------------------------------------------------------
local function Idade(seg)
    seg = math.max(0, seg or 0)
    if seg < 3600 then return string.format("há %d min", math.max(1, math.floor(seg / 60))) end
    if seg < 48 * 3600 then return string.format("há %d h", math.floor(seg / 3600)) end
    return string.format("há %d dias", math.floor(seg / 86400))
end
local PEDIR_SE_MAIS_VELHO = 3600 -- pergunta à rede quando o seu preço tem mais de 1 h

function GPS:LinhaLeilaoDica(id, link)
    if not id then return nil end
    local info = { (C_Item and C_Item.GetItemInfo or GetItemInfo)(id) }
    local bind = info[14]
    if bind == 1 or bind == 4 then return nil end -- vinculado ao pegar / item de missão: não vai ao leilão
    local agora = self:Agora()
    local db = GPSProfissaoDB
    local p = db.precos and db.precos[id]
    -- 1) conferido ao vivo agora há pouco (painel do leilão)
    local vivo, vivoT, ninguem = self.CotacaoRecente and self:CotacaoRecente(id)
    if ninguem then
        return "|cffffd100Leilão:|r |cffff6060ninguém vende|r  |cff999999(conferido " .. Idade(agora - vivoT) .. ")|r"
    end
    if vivo then
        return "|cffffd100Leilão:|r " .. self:Ouro(vivo) .. " cada  |cff999999(conferido ao vivo " .. Idade(agora - vivoT) .. ")|r"
    end
    -- 2) variação exata (sufixo) do equipamento, se o scan leu
    local chave = link and self.Variacao and self:Variacao(link)
    local v = chave and db.precosVar and db.precosVar[chave]
    -- 3) scan
    local texto
    if v and v.min then
        texto = self:Ouro(v.min) .. " cada  |cff999999(esta variação, seu scan " .. Idade(agora - v.t) .. ")|r"
    elseif p and p.min and p.t then
        local menor = math.min(p.min, p.b or p.min)
        local quem = p.de and ("scan de " .. p.de) or "seu scan"
        local extra = {}
        if p.b and p.b < p.min then extra[#extra + 1] = "o mais barato; normal " .. self:Ouro(p.min) end
        if p.meu then extra[#extra + 1] = "só o seu anúncio" end
        extra[#extra + 1] = quem .. ", " .. Idade(agora - p.t)
        texto = self:Ouro(menor) .. " cada  |cff999999(" .. table.concat(extra, " · ") .. ")|r"
    elseif db.ultimoScan and agora - db.ultimoScan < 8 * 3600 and (info[3] or 0) >= 1 then
        texto = "|cffff6060não estava à venda|r  |cff999999(seu scan " .. Idade(agora - db.ultimoScan) .. ")|r"
    else
        local media, _, tipo, dias = self:Preco(id)
        if media and tipo == "media" then
            texto = "~" .. self:Ouro(media) .. " cada  |cff999999(média de " .. (dias or 1) .. " dia(s))|r"
        end
    end
    -- preço velho ou sem preço: pergunta a quem usa o Guia (a resposta chega em segundo plano)
    local t = (v and v.t) or (p and p.t) or 0
    if agora - t > PEDIR_SE_MAIS_VELHO and self.PedirPrecoItem then self:PedirPrecoItem(id, t) end
    return texto and ("|cffffd100Leilão:|r " .. texto) or nil
end

-- O jogo refaz a dica várias vezes por segundo enquanto o mouse está em cima do item.
-- As linhas do Guia são calculadas 1 vez e reaproveitadas por 3 s (ou até mudar bolsa/scan).
local cacheDica, nCache = {}, 0
function GPS:LimparCacheDica() wipe(cacheDica); nCache = 0 end
local Gravador = {}
Gravador.__index = Gravador
function Gravador:AddLine(...) self.n = self.n + 1; self.l[self.n] = { 1, ... } end
function Gravador:AddDoubleLine(...) self.n = self.n + 1; self.l[self.n] = { 2, ... } end
function Gravador:Show() end
local function DicaComCache(tooltip, itemID, link)
    if not itemID then return end
    local chave = link or itemID
    local c = cacheDica[chave]
    if not c or GetTime() - c.t > 3 then
        c = setmetatable({ l = {}, n = 0, t = GetTime() }, Gravador)
        local ok = pcall(DicaNoTooltip, c, itemID)
        if not ok then c.n = 0 end
        -- linha do preço do leilão (para qualquer item negociável)
        if not GPSProfissaoDB.semDicaTooltip then
            local ok2, linha = pcall(GPS.LinhaLeilaoDica, GPS, itemID, link)
            if ok2 and linha then
                if c.n == 0 then
                    c:AddLine(" ")
                    c:AddLine("|cff33ccffGuia de Itens da Sodoma|r")
                    c:AddLine(linha, 1, 1, 1, true)
                else
                    table.insert(c.l, 3, { 1, linha, 1, 1, 1, true }) -- logo abaixo do título do Guia
                    c.n = c.n + 1
                end
            end
        end
        if not cacheDica[chave] then
            nCache = nCache + 1
            if nCache > 400 then wipe(cacheDica); nCache = 1 end -- não deixa crescer sem fim
        end
        cacheDica[chave] = c
    end
    if c.n == 0 then return end
    for i = 1, c.n do
        local linha = c.l[i]
        if linha[1] == 1 then tooltip:AddLine(unpack(linha, 2)) else tooltip:AddDoubleLine(unpack(linha, 2)) end
    end
    tooltip:Show()
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, dados)
        if tooltip == GameTooltip or tooltip == ItemRefTooltip then
            local link = dados and dados.hyperlink
            if not link and tooltip.GetItem then link = select(2, tooltip:GetItem()) end
            DicaComCache(tooltip, dados and dados.id, link)
        end
    end)
elseif GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipSetItem", function(tooltip)
        local _, link = tooltip:GetItem()
        DicaComCache(tooltip, link and tonumber(link:match("item:(%d+)")), link)
    end)
end
