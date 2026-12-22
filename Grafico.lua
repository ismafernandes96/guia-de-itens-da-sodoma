-- Guia de Itens da Sodoma: gráfico de preços
-- Três vistas para cada item:
--   • Por hora: preço médio em cada hora do dia (mostra a melhor hora para vender e para comprar)
--   • 7 dias e 30 dias: preço médio de cada dia
-- Os dados vêm dos seus scans e dos preços da rede (guilda e amigos). Quanto mais scans em
-- horários diferentes, melhor o gráfico.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local LARGURA_G, ALTURA_AREA = 836, 460 -- largura do Guia; gráfico alto usa a altura toda
local MARGEM_Y = 70          -- espaço para os valores à esquerda
local DIAS_SEMANA = { "dom", "seg", "ter", "qua", "qui", "sex", "sáb" }

local function Cinza(t) return "|cff999999" .. t .. "|r" end
local function Historico(id) return GPSProfissaoDB.historico and GPSProfissaoDB.historico[id] end

----------------------------------------------------------------------
-- Dados
----------------------------------------------------------------------

-- Pontos: { {x = índice, v = preço, rotulo = "20h"}, ... } e quantas posições há no eixo
function GPS:PontosDoGrafico(id, vista)
    local h = Historico(id)
    local pontos = {}
    if not h then return pontos, 0 end
    if vista == "hora" then
        for hora = 0, 23 do
            local b = h.hr and h.hr[hora]
            if b and b.n > 0 then
                table.insert(pontos, { x = hora + 1, v = b.s / b.n, rotulo = hora .. "h", n = b.n })
            end
        end
        return pontos, 24
    end
    local dias = vista == "mes" and 30 or 7
    local hoje = math.floor(self:Agora() / 86400)
    for i = 1, dias do
        local dia = hoje - dias + i
        local d = h[dia]
        if d and d.n > 0 then
            local t = dia * 86400 + 43200
            local rot = vista == "mes" and date("%d/%m", t) or (DIAS_SEMANA[tonumber(date("%w", t)) + 1] .. " " .. date("%d", t))
            table.insert(pontos, { x = i, v = d.s / d.n, rotulo = rot, n = d.n })
        end
    end
    return pontos, dias
end

-- Melhor hora para vender e para comprar (precisa de pelo menos 4 horas com dados)
function GPS:MelhoresHoras(id)
    local pontos = self:PontosDoGrafico(id, "hora")
    if #pontos < 4 then return nil end
    local soma, alto, baixo = 0, pontos[1], pontos[1]
    for _, p in ipairs(pontos) do
        soma = soma + p.v
        if p.v > alto.v then alto = p end
        if p.v < baixo.v then baixo = p end
    end
    local media = soma / #pontos
    if media <= 0 or (alto.v - baixo.v) / media < 0.05 then return nil end -- diferença pequena: não vale a dica
    return { vender = alto, comprar = baixo, media = media,
        pctVender = alto.v / media - 1, pctComprar = 1 - baixo.v / media }
end

function GPS:LinhaMelhorHora(id)
    local m = self:MelhoresHoras(id)
    if not m then return nil end
    return string.format("|cffffd100Melhor hora:|r vender às %s (+%d%%), comprar às %s (-%d%%)",
        m.vender.rotulo, math.floor(m.pctVender * 100 + 0.5), m.comprar.rotulo, math.floor(m.pctComprar * 100 + 0.5))
end

----------------------------------------------------------------------
-- Janela
----------------------------------------------------------------------

local function CriarJanela()
    local UI = GPS.UI
    local COR, M = UI.Cores(), 12
    local j = UI.CriarJanela("GPSProfissaoGrafico", LARGURA_G, "Gráfico de preços")
    j:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    j.fechar:SetScript("OnClick", function() j:Hide() end)

    -- Busca do item (com autocompletar)
    local rot = UI.Texto(j, "GameFontNormalSmall")
    rot:SetPoint("TOPLEFT", M, -40)
    rot:SetText("Item")
    j.busca = CreateFrame("EditBox", nil, j, "InputBoxTemplate")
    j.busca:SetSize(220, 20)
    j.busca:SetPoint("LEFT", rot, "RIGHT", 10, 0)
    j.busca:SetAutoFocus(false)
    j.busca:SetScript("OnEscapePressed", j.busca.ClearFocus)
    GPS:LigarAutocompletar(j.busca, function(id) GPS:AbrirGrafico(id) end)

    -- Vistas
    j.vistas = {}
    local nomes = { { "hora", "Por hora do dia" }, { "semana", "7 dias" }, { "mes", "30 dias" } }
    local x = -M
    for i = #nomes, 1, -1 do
        local v = nomes[i]
        local b = UI.Botao(j, v[2], i == 1 and 120 or 70, 22)
        b:SetPoint("TOPRIGHT", x, -38)
        x = x - (i == 1 and 124 or 74)
        b:SetScript("OnClick", function() GPS.vistaGrafico = v[1]; GPS:DesenharGrafico() end)
        b.chave = v[1]
        j.vistas[v[1]] = b
    end

    -- Item escolhido
    j.icone = j:CreateTexture(nil, "ARTWORK")
    j.icone:SetSize(32, 32)
    j.icone:SetPoint("TOPLEFT", M, -66)
    j.nome = UI.Texto(j, "GameFontNormalLarge")
    j.nome:SetPoint("TOPLEFT", j.icone, "TOPRIGHT", 8, -1)
    j.agora = UI.Texto(j, "GameFontHighlightSmall", LARGURA_G - 2 * M - 50)
    j.agora:SetPoint("BOTTOMLEFT", j.icone, "BOTTOMRIGHT", 8, 0)

    -- Área do gráfico
    j.area = UI.Caixa(j, { 0, 0, 0, 0.35 }, { 1, 1, 1, 0.12 })
    j.area:SetPoint("TOPLEFT", M, -108)
    j.area:SetSize(LARGURA_G - 2 * M, ALTURA_AREA + 26)
    j.grade, j.rotY, j.rotX, j.linhas, j.pontos, j.alvos = {}, {}, {}, {}, {}, {}
    for i = 1, 3 do
        local g = j.area:CreateTexture(nil, "BORDER")
        g:SetColorTexture(1, 1, 1, 0.07)
        g:SetHeight(1)
        j.grade[i] = g
        local r = j.area:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        r:SetJustifyH("RIGHT")
        r:SetWidth(MARGEM_Y - 8)
        j.rotY[i] = r
    end
    j.vazio = UI.Texto(j.area, "GameFontHighlight", LARGURA_G - 2 * M - 40)
    j.vazio:SetPoint("CENTER")
    j.vazio:SetJustifyH("CENTER")

    -- Dicas
    j.dicas = UI.Texto(j, "GameFontHighlightSmall", LARGURA_G - 2 * M)
    j.dicas:SetPoint("TOPLEFT", j.area, "BOTTOMLEFT", 2, -8)
    j.dicas:SetSpacing(3)
    j:SetHeight(108 + ALTURA_AREA + 26 + 24) -- já nasce no tamanho certo
    j:Hide()
    return j
end

local function Linha(j, i)
    if not j.linhas[i] then
        local l
        if j.area.CreateLine then
            l = j.area:CreateLine(nil, "ARTWORK")
            l:SetThickness(2)
        end
        j.linhas[i] = l or false
    end
    return j.linhas[i]
end

local function Ponto(j, i)
    if not j.pontos[i] then
        local p = j.area:CreateTexture(nil, "OVERLAY")
        p:SetSize(7, 7)
        p:SetTexture("Interface\\COMMON\\Indicator-Yellow")
        j.pontos[i] = p
        local alvo = CreateFrame("Frame", nil, j.area)
        alvo:SetSize(16, 16)
        alvo:EnableMouse(true)
        alvo:SetScript("OnEnter", function(s)
            if not s.p then return end
            GameTooltip:SetOwner(s, "ANCHOR_TOP")
            GameTooltip:AddLine(s.p.rotulo, 1, 0.82, 0)
            GameTooltip:AddLine(GPS:Ouro(math.floor(s.p.v)), 1, 1, 1)
            GameTooltip:AddLine(string.format("%d registro(s)", math.floor(s.p.n + 0.5)), 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        alvo:SetScript("OnLeave", function() GameTooltip:Hide() end)
        j.alvos[i] = alvo
    end
    return j.pontos[i], j.alvos[i]
end

local function RotuloX(j, i)
    if not j.rotX[i] then
        local r = j.area:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        j.rotX[i] = r
    end
    return j.rotX[i]
end

function GPS:DesenharGrafico()
    local j = self.janelaGrafico
    if not j or not j:IsShown() then return end
    local id, vista = self.itemGrafico, self.vistaGrafico or "semana"
    for k, b in pairs(j.vistas) do b:SetAlpha(k == vista and 1 or 0.6) end
    for _, l in ipairs(j.linhas) do if l then l:Hide() end end
    for _, p in ipairs(j.pontos) do p:Hide() end
    for _, a in ipairs(j.alvos) do a:Hide() end
    for _, r in ipairs(j.rotX) do r:Hide() end
    for i = 1, 3 do j.grade[i]:Hide(); j.rotY[i]:Hide() end

    if not id then
        j.icone:SetTexture(nil); j.nome:SetText(""); j.agora:SetText("")
        j.vazio:SetText("Digite o nome de um item acima, ou clique em \"Gráfico\" na ficha do Guia.")
        j.vazio:Show(); j.dicas:SetText("")
        j:SetHeight(108 + ALTURA_AREA + 26 + 24)
        return
    end
    local nome, _, q, _, _, _, _, _, _, icone = GetItemInfo(id)
    j.icone:SetTexture(icone or GPS:IconeItem(id))
    j.nome:SetText(nome or GPS:NomeDoItem(id))
    if GetItemQualityColor and q then j.nome:SetTextColor(GetItemQualityColor(q)) end
    local preco = self:Preco(id)
    j.agora:SetText(preco and ("Agora: " .. self:RotuloPreco(id) .. Cinza("  •  você tem " .. self:Quantidade(id))) or Cinza("Ainda sem preço: faça um scan."))

    local pontos, total = self:PontosDoGrafico(id, vista)
    if #pontos < 2 then
        j.vazio:SetText(vista == "hora"
            and "Ainda poucos dados por hora. Escaneie em horários diferentes do dia (ou receba preços da guilda) e o gráfico se monta sozinho."
            or "Ainda poucos dias de preço para este item. O gráfico se monta com os scans dos próximos dias.")
        j.vazio:Show()
    else
        j.vazio:Hide()
    end

    -- Escala
    local minV, maxV = math.huge, 0
    for _, p in ipairs(pontos) do minV = math.min(minV, p.v); maxV = math.max(maxV, p.v) end
    if #pontos > 0 then
        local folga = math.max((maxV - minV) * 0.15, maxV * 0.03, 1)
        minV, maxV = math.max(0, minV - folga), maxV + folga
    end
    local larguraUtil = LARGURA_G - 2 * 12 - MARGEM_Y - 16
    local function X(i) return MARGEM_Y + (total <= 1 and larguraUtil / 2 or (i - 1) / (total - 1) * larguraUtil) end
    local function Y(v) return 10 + (v - minV) / math.max(1, maxV - minV) * (ALTURA_AREA - 20) end

    if #pontos >= 1 then
        for i = 1, 3 do
            local v = minV + (maxV - minV) * (i - 1) / 2
            local y = Y(v)
            j.grade[i]:ClearAllPoints()
            j.grade[i]:SetPoint("BOTTOMLEFT", j.area, "BOTTOMLEFT", MARGEM_Y, 26 + y)
            j.grade[i]:SetPoint("BOTTOMRIGHT", j.area, "BOTTOMRIGHT", -8, 26 + y)
            j.grade[i]:Show()
            j.rotY[i]:ClearAllPoints()
            j.rotY[i]:SetPoint("RIGHT", j.area, "BOTTOMLEFT", MARGEM_Y - 6, 26 + y)
            j.rotY[i]:SetText(self:Ouro(math.floor(v)))
            j.rotY[i]:Show()
        end
    end

    -- Linha e pontos (verde quando sobe, vermelho quando desce)
    for i, p in ipairs(pontos) do
        local px, py = X(p.x), Y(p.v) + 26
        local pt, alvo = Ponto(j, i)
        pt:ClearAllPoints(); pt:SetPoint("CENTER", j.area, "BOTTOMLEFT", px, py); pt:Show()
        alvo:ClearAllPoints(); alvo:SetPoint("CENTER", j.area, "BOTTOMLEFT", px, py); alvo.p = p; alvo:Show()
        if i > 1 then
            local a = pontos[i - 1]
            local l = Linha(j, i)
            if l then
                l:SetStartPoint("BOTTOMLEFT", j.area, X(a.x), Y(a.v) + 26)
                l:SetEndPoint("BOTTOMLEFT", j.area, px, py)
                if p.v >= a.v then l:SetColorTexture(0.3, 0.95, 0.4, 0.9) else l:SetColorTexture(1, 0.4, 0.35, 0.9) end
                l:Show()
            end
        end
    end

    -- Rótulos do eixo X (sem amontoar)
    local passo = vista == "hora" and 3 or (vista == "mes" and 5 or 1)
    local n = 0
    for i = 1, total do
        if (i - 1) % passo == 0 then
            n = n + 1
            local r = RotuloX(j, n)
            local texto
            if vista == "hora" then
                texto = (i - 1) .. "h"
            else
                local hoje = math.floor(self:Agora() / 86400)
                local t = (hoje - total + i) * 86400 + 43200
                texto = vista == "mes" and date("%d/%m", t) or DIAS_SEMANA[tonumber(date("%w", t)) + 1]
            end
            r:ClearAllPoints()
            r:SetPoint("BOTTOM", j.area, "BOTTOMLEFT", X(i), 8)
            r:SetText(texto)
            r:Show()
        end
    end

    -- Dicas
    local dicas = {}
    local mh = self:LinhaMelhorHora(id)
    if mh then table.insert(dicas, mh) end
    for _, v in ipairs({ { "semana", "7 dias" }, { "mes", "30 dias" } }) do
        local pts = self:PontosDoGrafico(id, v[1])
        if #pts >= 2 then
            local pct = pts[#pts].v / pts[1].v - 1
            table.insert(dicas, string.format("%s: %s%s%d%%|r  %s", v[2], pct >= 0 and "|cff4dff66" or "|cffff6655",
                pct >= 0 and "+" or "", math.floor(pct * 100 + 0.5),
                Cinza(string.format("(de %s para %s)", self:Ouro(math.floor(pts[1].v)), self:Ouro(math.floor(pts[#pts].v))))))
        end
    end
    local alta = self.EmAlta and self:EmAlta(id)
    if alta then table.insert(dicas, self:TextoAlta(alta)) end
    local giro = self.TextoGiro and self:TextoGiro(id)
    table.insert(dicas, giro or Cinza("Vendas por hora: aparecem depois de dois scans com 15 min ou mais de diferença."))
    table.insert(dicas, Cinza("Horários do seu computador. Passe o mouse nos pontos para ver o valor."))
    j.dicas:SetText(table.concat(dicas, "\n"))
    j:SetHeight(108 + ALTURA_AREA + 26 + 12 + j.dicas:GetStringHeight() + 14)
end

function GPS:AbrirGrafico(id)
    if not self.UI then return end
    self.janelaGrafico = self.janelaGrafico or CriarJanela()
    if id then
        self.itemGrafico = id
        local nome = GetItemInfo(id)
        if nome then self.janelaGrafico.busca:SetText(nome) end
    end
    self.janelaGrafico:Show()
    self:DesenharGrafico()
end
