-- Guia de Itens da Sodoma: abas no estilo da Casa de Leilões (embaixo da janela; /gps abas põe em cima)
--   Itens | Vender agora | Fazer hoje | Pedidos | Gráfico | Onde farmar | GPS de Profissão | Conversa
-- Cada aba mostra a sua parte dentro da mesma janela. A aba GPS abre o painel do GPS ao lado.

local ADDON, GPS = ...

local ALTURA_ABAS = 0      -- as abas ficam por cima da janela: o conteúdo não precisa descer

local ABAS = {
    { chave = "criar", nome = "Fazer hoje", icone = "Interface\\Icons\\Trade_Alchemy" },
    { chave = "vender", nome = "Vender agora", icone = "Interface\\Icons\\INV_Misc_Coin_01" },
    { chave = "itens", nome = "Itens", icone = "Interface\\Icons\\INV_Misc_Book_09" },
    { chave = "pedidos", nome = "Pedidos", icone = "Interface\\Icons\\INV_Letter_15" },
    { chave = "grafico", nome = "Gráfico", icone = "Interface\\Icons\\INV_Misc_Note_01" },
    { chave = "farm", nome = "Onde farmar", icone = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01" },
    { chave = "gps", nome = "GPS de Profissão", icone = "Interface\\AddOns\\GPSProfissao\\Icone\\GPSProfissao" },
    { chave = "conversa", nome = "Conversa", icone = "Interface\\Icons\\INV_Letter_02" },
    { chave = "oport", nome = "Mercado", icone = "Interface\\Icons\\INV_Misc_Coin_02" },

}

-- guarda as funções originais (as abas chamam estas para criar e mostrar cada parte)
local orig = {
    vender = GPS.AlternarVendas, criar = GPS.AlternarCriar, pedidos = GPS.AlternarPedidos, grafico = GPS.AbrirGrafico,
}

local function JanelaDaAba(chave)
    if chave == "vender" then return GPS.vendas end
    if chave == "criar" then return GPS.janelaCriar end
    if chave == "pedidos" or chave == "conversa" then return GPS.janelaPedidos end
    if chave == "grafico" then return GPS.janelaGrafico end
    if chave == "farm" then return GPS.janelaFarm end
    if chave == "gps" then return GPS.rastreador end
    if chave == "oport" then return GPS.janelaOport end
end

-- Coloca uma janela dentro do Guia (sem título, sem borda, sem arrastar)
local function Encaixar(win)
    local g = GPS.guia
    if not win or not g or win.gpsDentroDoGuia then return end
    win.gpsDentroDoGuia = true
    win:SetParent(g)
    win:SetScale(1)
    win:ClearAllPoints()
    win:SetPoint("TOP", g, "TOP", 0, -2)  -- o conteúdo começa logo abaixo do título do Guia
    win:SetMovable(false)
    -- arrastar a parte move o Guia inteiro
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function() g:StartMoving() end)
    win:SetScript("OnDragStop", function() g:StopMovingOrSizing() end)
    if win.barraTitulo then win.barraTitulo:Hide() end
    if win.fechar then win.fechar:Hide() end
    win.gpsSemFundo = true
    if win.moldura then win.moldura:Hide() end
    if win.SetBackdropColor then
        win:SetBackdropColor(0, 0, 0, 0)
        win:SetBackdropBorderColor(0, 0, 0, 0)
    end
    win:SetFrameLevel(g:GetFrameLevel() + 5)
    -- quando a parte muda de tamanho, o Guia acompanha
    win:HookScript("OnSizeChanged", function() GPS:AjustarAlturaDaAba() end)
end

-- As partes estreitas (GPS, Vender agora, Pedidos, Gráfico) ficam MAIORES dentro do Guia, para
-- ocupar o espaço (antes ficavam pequenas no meio, com muito espaço vazio em volta).
-- 1.37.1: cada aba agora é desenhada no tamanho do Guia (836 de largura), com letra no tamanho normal.
-- Não aumenta mais nada (antes ampliava até 35% e a letra ficava grande demais). Só diminui se
-- alguma parte não couber na largura, para nunca sair da caixa.
local ESCALA_MAX = 1
local function EscalaQueCabe(g, win)
    local w = win:GetWidth()
    if w <= 0 then return 1 end
    local s = math.min(ESCALA_MAX, (g:GetWidth() - 24) / w)
    return math.max(0.75, math.floor(s * 100) / 100)
end

-- escolhe a escala ao abrir a aba (não a cada redesenho, para não ficar mudando de tamanho)
function GPS:EscalarAba()
    local g = self.guia
    if not g or (g.aba or "itens") == "itens" then return end
    local win = JanelaDaAba(g.aba)
    if not win then return end
    local s = EscalaQueCabe(g, win)
    if math.abs((win:GetScale() or 1) - s) > 0.001 then win:SetScale(s) end
end

function GPS:AjustarAlturaDaAba()
    local g = self.guia
    if not g or (g.aba or "itens") == "itens" then return end
    local win = JanelaDaAba(g.aba)
    if not win then return end
    local s = win:GetScale() or 1
    -- conteúdo cresceu e não cabe mais com esta escala: diminui a escala (até 1) antes de crescer o Guia
    local alturaGuia = GPSProfissaoDB.alturaGuia or g:GetHeight()
    if math.abs(s - EscalaQueCabe(g, win)) > 0.001 then
        s = EscalaQueCabe(g, win)
        win:SetScale(s)
    end
    self:AlturaDoGuia(win:GetHeight() * s + ALTURA_ABAS + 6)
end

----------------------------------------------------------------------
-- Barra de abas
----------------------------------------------------------------------

-- Uma aba no estilo da Casa de Leilões. Usa o próprio modelo de aba da Blizzard
-- (o mesmo das abas Comprar / Vender / Leilões); se não existir, desenha uma parecida.
local function ModeloExiste(nome)
    if C_XMLUtil and C_XMLUtil.GetTemplateInfo then return C_XMLUtil.GetTemplateInfo(nome) ~= nil end
    return true
end

local function NovaAba(g, i, a, emCima)
    local modelo = emCima and "PanelTopTabButtonTemplate" or "PanelTabButtonTemplate"
    if ModeloExiste(modelo) and PanelTemplates_SelectTab then
        local ok, b = pcall(CreateFrame, "Button", "GuiaDaSodomaAba" .. i, g, modelo)
        if ok and b and b.GetFontString and b:GetFontString() then
            b.blizzard = true
            b:SetID(i)
            b:SetFrameLevel(g:GetFrameLevel() + 6)
            -- abas novas encostam com um espacinho; as antigas se sobrepõem um pouco
            g.espacoAbas = (b.LeftActive or b.Left and b.Left.GetAtlas and b.Left:GetAtlas()) and 2 or -14
            return b
        end
    end
    -- desenho próprio: fundo grafite com moldura de metal, texto dourado (ativa: clara e um pouco maior)
    local b = CreateFrame("Button", nil, g, BackdropTemplateMixin and "BackdropTemplate" or nil)
    b:SetHeight(30)
    b:SetFrameLevel(g:GetFrameLevel() + 6)
    local function Fundo(cor, borda)
        local f = CreateFrame("Frame", nil, b, BackdropTemplateMixin and "BackdropTemplate" or nil)
        f:SetAllPoints()
        f:SetFrameLevel(b:GetFrameLevel())
        if f.SetBackdrop then
            f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
            f:SetBackdropColor(unpack(cor))
            f:SetBackdropBorderColor(unpack(borda))
        end
        return f
    end
    b.fundoInativo = Fundo({ 0.09, 0.09, 0.10, 0.96 }, { 0.45, 0.44, 0.42, 1 })
    b.fundoAtivo = Fundo({ 0.16, 0.15, 0.13, 1 }, { 0.80, 0.76, 0.66, 1 })
    -- brilho suave no lado de dentro da aba, como o metal das abas da Blizzard
    local brilho = b.fundoAtivo:CreateTexture(nil, "ARTWORK")
    brilho:SetPoint("LEFT", 4, 0)
    brilho:SetPoint("RIGHT", -4, 0)
    brilho:SetHeight(10)
    if emCima then brilho:SetPoint("TOP", 0, -4) else brilho:SetPoint("BOTTOM", 0, 4) end
    brilho:SetColorTexture(1, 0.85, 0.4, 0.10)
    b.texto = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.texto:SetPoint("CENTER", 0, emCima and 0 or 1)
    b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    return b
end

local function CriarAbas()
    local g = GPS.guia
    if g.abas then return end
    local UI = GPS.UI
    local COR = UI.Cores()

    -- Tudo o que já existe no Guia (menos título e fechar) vai para um painel "Itens".
    -- Mostrar/esconder um painel só é bem mais rápido que mexer em cada pedaço.
    -- Também desce tudo um pouco, para abrir espaço para as abas no topo.
    local painel = CreateFrame("Frame", nil, g)
    painel:SetAllPoints(g)
    painel:SetFrameLevel(g:GetFrameLevel() + 1)
    g.painelItens = painel
    local function Descer(obj)
        local pontos = {}
        for i = 1, obj:GetNumPoints() do
            local p, rel, rp, x, y = obj:GetPoint(i)
            if rel == g then y = (y or 0) - ALTURA_ABAS end
            pontos[i] = { p, rel, rp, x, y }
        end
        obj:ClearAllPoints()
        for _, pt in ipairs(pontos) do obj:SetPoint(pt[1], pt[2], pt[3], pt[4], pt[5]) end
    end
    for _, f in ipairs({ g:GetChildren() }) do
        if f ~= g.barraTitulo and f ~= g.fechar and f ~= g.bConfig and f ~= g.bUsuarios and f ~= painel and f ~= g.moldura then
            Descer(f)
            f:SetParent(painel)
        end
    end
    for _, r in ipairs({ g:GetRegions() }) do
        if r:GetObjectType() == "FontString" then
            Descer(r)
            r:SetParent(painel)
        end
    end

    -- os botões grandes da faixa e da lateral viram abas
    for _, b in ipairs({ g.bVenderAgora, g.bFazerHoje, g.bGPS, g.bCriar, g.bPedidos }) do if b then b:Hide() end end
    if g.resumo then g.resumo:SetWidth(g:GetWidth() - 2 * UI.M - 30) end

    -- área que prende na tela inclui as abas (embaixo, como na Casa de Leilões, ou em cima)
    local emCima = GPSProfissaoDB.abasEmCima
    if emCima then g:SetClampRectInsets(0, 0, 30, 0) else g:SetClampRectInsets(0, 0, 0, -34) end

    g.abas = {}
    for i, a in ipairs(ABAS) do
        local b = NovaAba(g, i, a, emCima)
        b.chave, b.acao, b.nome = a.chave, a.acao, a.nome
        b:SetScript("OnClick", function()
            if PlaySound and SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_TAB then pcall(PlaySound, SOUNDKIT.IG_CHARACTER_INFO_TAB) end
            if a.acao then GPS:Restaurar() else GPS:MostrarAba(a.chave) end
        end)
        b:SetScript("OnEnter", function(s)
            GameTooltip:SetOwner(s, emCima and "ANCHOR_TOP" or "ANCHOR_BOTTOM")
            GameTooltip:SetText(a.nome)
            local dicas = {
                itens = "Busca de itens: guardar ou vender, leilão ou vendedor, quantos.",
                vender = "O que dá lucro certo vender agora, da bolsa e do banco.",
                criar = "O que vale a pena criar e vender hoje com as suas profissões (e o mercado de todas as receitas).",
                pedidos = "Pedidos de material da guilda e dos amigos que usam o addon.",
                grafico = "Preço de um item por hora do dia, 7 dias e 30 dias.",
                farm = "Quais monstros comuns rendem mais ouro hoje com os materiais que derrubam, e onde ficam.",
                conversa = "Chat só de quem usa o addon na guilda e nos amigos. Nada vai para o chat do jogo.",
                gps = "GPS de Profissão: o guia 1-300 das suas profissões, do nível em que você está.",
                oport = "Mercado: materiais que você usa e estão baratos hoje, quanto você vendeu no leilão e quem da guilda escaneou.",
            }
            GameTooltip:AddLine(dicas[a.chave], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        g.abas[i] = b
    end
    g.aba = "itens"
end

-- Texto da aba (com o contador) e largura que acompanha o texto
local function TextoDaAba(b, n)
    local t = b.nome .. ((n and n > 0) and (" |cff4dff66(" .. n .. ")|r") or "")
    if b.blizzard then
        b:SetText(t)
        if PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, b, 0) end
        if b:GetWidth() < 50 then b:SetWidth(b:GetFontString():GetStringWidth() + 32) end
    else
        b.texto:SetText(t)
        b:SetWidth(math.max(64, b.texto:GetStringWidth() + 28))
    end
end

function GPS:DesenharAbas()
    local g = self.guia
    if not g or not g.abas then return end
    local emCima = GPSProfissaoDB.abasEmCima
    for i, b in ipairs(g.abas) do
        local ativa = b.chave == g.aba
        if not b.textoFeito then TextoDaAba(b); b.textoFeito = true end
        if b.blizzard then
            pcall(ativa and PanelTemplates_SelectTab or PanelTemplates_DeselectTab, b)
        else
            -- abas próprias (quando o modelo da Blizzard não existe): mesmo desenho da Casa de Leilões
            b.fundoAtivo:SetShown(ativa)
            b.fundoInativo:SetShown(not ativa)
            if ativa then b.texto:SetTextColor(1, 1, 1) else b.texto:SetTextColor(1, 0.82, 0) end
        end
        if not b.blizzard then b:SetHeight(ativa and 32 or 28) end -- a ativa fica maior e "sai" da janela
        b:ClearAllPoints()
        if i == 1 then
            if emCima then b:SetPoint("BOTTOMLEFT", g, "TOPLEFT", 10, -2)
            else b:SetPoint("TOPLEFT", g, "BOTTOMLEFT", 10, 2) end
        else
            local ant = g.abas[i - 1]
            if emCima then b:SetPoint("BOTTOMLEFT", ant, "BOTTOMRIGHT", g.espacoAbas or 2, 0)
            else b:SetPoint("TOPLEFT", ant, "TOPRIGHT", g.espacoAbas or 2, 0) end
        end
    end
end

-- Contadores nas abas (no máximo a cada 3 s)
function GPS:AtualizarContadoresAbas()
    local g = self.guia
    if not g or not g.abas or not g:IsShown() then return end
    if GetTime() - (g.contadoEm or 0) < 3 then return end
    g.contadoEm = GetTime()
    local n = {}
    pcall(function() n.vender = #self:VendasDoInventario() end)
    pcall(function() n.criar = #self:FazerHoje() end)
    pcall(function()
        local c = 0
        for _, p in pairs(GPSProfissaoDB.pedidos or {}) do if self:Quantidade(p.item) > 0 then c = c + 1 end end
        n.pedidos = c
    end)
    n.conversa = self.conversaNaoLidas or 0
    -- aviso sutil (pontinho dourado no canto da aba) quando chega conversa ou pedido novo
    local novo = { conversa = (self.conversaNaoLidas or 0) > 0, pedidos = (self.pedidosNovos or 0) > 0 }
    for _, b in ipairs(g.abas) do
        TextoDaAba(b, n[b.chave])
        b.textoFeito = true
        if novo[b.chave] ~= nil then
            if not b.selo then
                b.selo = b:CreateTexture(nil, "OVERLAY", nil, 7)
                b.selo:SetSize(10, 10)
                b.selo:SetPoint("TOPRIGHT", b, "TOPRIGHT", -6, GPSProfissaoDB.abasEmCima and -4 or -6)
                b.selo:SetTexture("Interface\\COMMON\\Indicator-Yellow")
            end
            b.selo:SetShown(novo[b.chave] and g.aba ~= b.chave)
        end
    end
end

----------------------------------------------------------------------
-- Trocar de aba
----------------------------------------------------------------------

function GPS:MostrarAba(chave, ...)
    if not self.guia then self:CriarGuia() end
    local g = self.guia
    CriarAbas()
    g:Show()
    g.aba = chave

    -- esconde as outras partes
    for _, a in ipairs(ABAS) do
        local w = JanelaDaAba(a.chave)
        if w and a.chave ~= chave then w:Hide() end
    end
    local itens = chave == "itens"
    g.painelItens:SetShown(itens)
    if itens then
        self:DesenharFicha()
    else
        -- cria a parte (se ainda não existe), põe dentro do Guia e mostra
        local args = { ... }
        if chave == "vender" then
            if not self.vendas then self:CriarJanelaVendas() end
            Encaixar(self.vendas)
            self.vendas:Show()
            self:AtualizarVendas()
        elseif chave == "criar" then
            if not self.janelaCriar then orig.criar(self, nil, "hoje") end
            Encaixar(self.janelaCriar)
            local prof, modo = args[1], args[2]
            if prof then self.criarProf, self.criarSoMinhas, self.criarModo = prof, true, "todas" end
            if modo then self.criarModo = modo end
            if not prof and not modo and not self.criarModo then self.criarModo = "hoje" end
            self.criarPagina = 0
            self.janelaCriar:Show()
            self:AtualizarCriar()
        elseif chave == "pedidos" or chave == "conversa" then
            if not self.janelaPedidos then orig.pedidos(self, args[1] or "pedidos") end
            Encaixar(self.janelaPedidos)
            if chave == "conversa" then
                self.janelaPedidos.aba = "conversa"
            elseif args[1] and args[1] ~= "conversa" then
                self.janelaPedidos.aba = args[1]
            elseif self.janelaPedidos.aba == "conversa" then
                self.janelaPedidos.aba = "pedidos"
            end
            self.janelaPedidos:Show()
            self:AtualizarPedidos()
        elseif chave == "grafico" then
            orig.grafico(self, args[1])
            Encaixar(self.janelaGrafico)
            self.janelaGrafico:Show()
            self:DesenharGrafico()
        elseif chave == "gps" then
            -- o GPS de Profissão agora é uma aba (antes era uma janela solta na tela)
            if #self:Escolhidas() == 0 then
                self:DetectarProfissoes()
                if #self:Escolhidas() == 0 then g:Hide(); return self:AbrirEscolha() end
            end
            if not self.rastreador then self:CriarInterface() end
            Encaixar(self.rastreador)
            if self.rastreador.trocar then self.rastreador.trocar:Hide() end
            GPSProfissaoChar.minimizado = false
            self.rastreador:Show()
            -- desenha tudo AGORA, no mesmo quadro em que a aba aparece (antes esperava 0,3 s e a
            -- aba abria só com as caixinhas vazias, preenchendo depois)
            local ok = pcall(function() self:AtualizarInterface(self:LerSkills()) end)
            if not ok then self:Atualizar() end
        elseif chave == "farm" then
            self:AbrirFarm()
            Encaixar(self.janelaFarm)
            self.janelaFarm:Show()
            self:AtualizarFarm()
        elseif chave == "oport" then
            if not self.janelaOport then self:AbrirOportunidades() end
            Encaixar(self.janelaOport)
            self.janelaOport:Show()
            self:AtualizarOportunidades()
        end
        self:AjustarAlturaDaAba()
        self:EscalarAba()
        -- o texto às vezes só tem a altura certa no quadro seguinte: ajusta de novo logo depois
        C_Timer.After(0, function() GPS:AjustarAlturaDaAba() end)
    end
    self:DesenharAbas()
    -- contadores das abas depois (não trava a troca de aba)
    C_Timer.After(0.05, function() GPS:AtualizarContadoresAbas() end)
end

-- Os atalhos de sempre (/gps vender, botões, comandos) agora abrem a aba certa
function GPS:AlternarFarm() self:MostrarAba("farm") end
function GPS:AlternarVendas() self:MostrarAba("vender") end
function GPS:AlternarCriar(prof, modo) self:MostrarAba("criar", prof, modo) end
function GPS:AlternarPedidos(aba) self:MostrarAba("pedidos", aba) end
function GPS:AbrirGrafico(id) self:MostrarAba("grafico", id) end

-- O Guia abre sempre na aba "Itens"; a altura da ficha não pode atrapalhar as outras abas
local antigoAlternarGuia = GPS.AlternarGuia
function GPS:AlternarGuia(...)
    local r = antigoAlternarGuia(self, ...)
    if self.guia and self.guia:IsShown() then
        CriarAbas()
        if (self.guia.aba or "itens") ~= "itens" then self:MostrarAba("itens") else self:DesenharAbas() end
        self.guia.contadoEm = 0
        C_Timer.After(0.05, function() GPS:AtualizarContadoresAbas() end)
    end
    return r
end

local antigoFicha = GPS.DesenharFicha
function GPS:DesenharFicha(...)
    local r = antigoFicha(self, ...)
    local g = self.guia
    if g and g.abas then
        if (g.aba or "itens") ~= "itens" then
            self:AjustarAlturaDaAba()
        end
    end
    return r
end

-- Ao trocar tema/tamanho, as partes que estão dentro do Guia continuam sem fundo e sem escala própria
local antigoAparencia = GPS.AplicarAparencia
if antigoAparencia then
    function GPS:AplicarAparencia(...)
        local r = antigoAparencia(self, ...)
        for _, w in ipairs({ self.vendas, self.janelaCriar, self.janelaPedidos, self.janelaGrafico, self.janelaFarm, self.janelaOport }) do
            if w and w.gpsSemFundo then
                w:SetScale(1) -- (a escala certa volta logo abaixo, em EscalarAba)
                if w.SetBackdropColor then w:SetBackdropColor(0, 0, 0, 0); w:SetBackdropBorderColor(0, 0, 0, 0) end
            end
        end
        if self.guia and self.guia.abas then self:DesenharAbas() end
        self:EscalarAba()
        return r
    end
end

-- Cria as abas logo que o Guia nasce (antes de qualquer desenho)
local antigoCriarGuia = GPS.CriarGuia
function GPS:CriarGuia(...)
    local r = antigoCriarGuia(self, ...)
    self:CriarBotaoConfig(self.guia)
    CriarAbas()
    self:DesenharAbas()
    self:DesenharFicha() -- altura já com o espaço das abas
    return r
end

local antigoTabela = GPS.DesenharTabela
function GPS:DesenharTabela(...)
    local r = antigoTabela(self, ...)
    self:AtualizarContadoresAbas()
    return r
end

----------------------------------------------------------------------
-- Botão de configurações (engrenagem) no título do Guia, no mesmo estilo do X vermelho
----------------------------------------------------------------------

function GPS:CriarBotaoConfig(g)
    if not g or g.bConfig then return end
    local b = CreateFrame("Button", nil, g, BackdropTemplateMixin and "BackdropTemplate" or nil)
    b:SetSize(22, 22)
    b:SetPoint("RIGHT", g.fechar, "LEFT", -1, 0)
    if b.SetBackdrop then
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
        b:SetBackdropColor(0.50, 0.06, 0.04, 1)
        b:SetBackdropBorderColor(1, 0.82, 0.2, 1)
    end
    -- brilho de cima, como nos botões da Blizzard
    local brilho = b:CreateTexture(nil, "ARTWORK")
    brilho:SetPoint("TOPLEFT", 3, -3)
    brilho:SetPoint("TOPRIGHT", -3, -3)
    brilho:SetHeight(8)
    brilho:SetColorTexture(1, 0.45, 0.3, 0.25)
    b.engrenagem = b:CreateTexture(nil, "OVERLAY")
    b.engrenagem:SetSize(15, 15)
    b.engrenagem:SetPoint("CENTER", 0, 0)
    b.engrenagem:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    b.engrenagem:SetVertexColor(1, 0.85, 0.25)
    b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    b:SetScript("OnMouseDown", function() b.engrenagem:SetPoint("CENTER", 1, -1) end)
    b:SetScript("OnMouseUp", function() b.engrenagem:SetPoint("CENTER", 0, 0) end)
    b:SetScript("OnClick", function() GPS:AlternarConfig() end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Configurações")
        GameTooltip:AddLine("Tamanho, cores, temas, avisos e profissões.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    g.bConfig = b
    if self.UI.ElevarTopo then self.UI.ElevarTopo(g) end
end
