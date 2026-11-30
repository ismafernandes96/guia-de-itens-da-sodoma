-- GPS de Profissão - guia das missões e livros que liberam ranks de profissão
-- Ex.: Triage (Primeiros Socorros Artesão), Clamlette Surprise (Culinária Artesão),
-- livros de Especialista. Mostra requisitos (com ✓), onde ir, itens, passo a passo e dicas.

local ADDON, GPS = ...

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local function IconeDoItem(id)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
    if GetItemIcon then return GetItemIcon(id) end
end

local LARGURA_M = 460
local OK = "|TInterface\\COMMON\\Indicator-Green:14|t"
local NAO = "|TInterface\\COMMON\\Indicator-Red:14|t"
local function Cinza(t) return "|cff9a9a9a" .. t .. "|r" end

-- Confere um requisito do tipo "Nível 35" ou "Culinária 225"
local function Requisito(texto, def)
    local numero = tonumber(texto:match("(%d+)%s*$"))
    if not numero then return nil end
    if texto:find("^Nível") then
        return UnitLevel("player") >= numero, UnitLevel("player")
    end
    local info = GPS:LerSkills()[def.chave]
    local skill = info and info.skill or 0
    return skill >= numero, skill
end

function GPS:CriarJanelaMissao()
    local UI = self.UI
    local j = UI.CriarJanela("GPSProfissaoMissao", LARGURA_M, "Guia da missão")
    self.janelaMissao = j
    j:SetFrameStrata("DIALOG")
    j:SetPoint("CENTER", UIParent, "CENTER", 220, 40)
    j:Hide()
    j.fechar:SetScript("OnClick", function() j:Hide() end)
    j.textos, j.botoes, j.icones = {}, {}, {}
end

local function Texto(j, i, fonte)
    if not j.textos[i] then
        j.textos[i] = GPS.UI.Texto(j, fonte or "GameFontHighlight", LARGURA_M - 2 * GPS.UI.M - 8)
        j.textos[i]:SetSpacing(2)
    end
    j.textos[i]:SetFontObject(fonte or "GameFontHighlight")
    return j.textos[i]
end

local function BotaoMapa(j, i)
    if not j.botoes[i] then
        j.botoes[i] = GPS.UI.Botao(j, "Mapa", 64, 20)
    end
    return j.botoes[i]
end

function GPS:AbrirGuiaMissao(etapa, def)
    if not etapa or not etapa.guia then return end
    if not self.janelaMissao then self:CriarJanelaMissao() end
    local j = self.janelaMissao
    local g = etapa.guia
    local M = self.UI.M
    local faccao = UnitFactionGroup("player")
    j:SetScale(self.EscalaInterface and self:EscalaInterface() or 1)
    j.titulo:SetText((g.tipo == "missao" and "Missão: " or "Livro: ") .. g.nome)

    for _, t in ipairs(j.textos) do t:Hide() end
    for _, b in ipairs(j.botoes) do b:Hide() end
    local nt, nb = 0, 0
    local y = 40

    local function linha(texto, fonte, recuo, espaco)
        nt = nt + 1
        local fs = Texto(j, nt, fonte)
        fs:SetWidth(LARGURA_M - 2 * M - 8 - (recuo or 0))
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", M + (recuo or 0), -y)
        fs:SetText(texto)
        fs:Show()
        y = y + fs:GetStringHeight() + (espaco or 5)
        return fs
    end
    local function secao(titulo)
        y = y + 4
        linha(titulo, "GameFontNormal", 0, 4)
    end
    local function local_(npc)
        local fs = linha(string.format("|cffffffff%s|r  %s", npc.nome, Cinza(npc.local_ or self:NomeZona(npc.mapa))), "GameFontHighlight", 8, 7)
        if npc.mapa and npc.x then
            nb = nb + 1
            local b = BotaoMapa(j, nb)
            b:ClearAllPoints()
            b:SetPoint("RIGHT", j, "RIGHT", -M, 0)
            b:SetPoint("TOP", fs, "TOP", 0, 3)
            b:SetScript("OnClick", function()
                GPS:MarcarNoMapa({ mapa = npc.mapa, x = npc.x, y = npc.y, nome = npc.nome })
            end)
            b:Show()
            fs:SetWidth(LARGURA_M - 2 * M - 8 - 8 - 72)
        end
    end

    linha(string.format("%s  •  %s", def.nome, g.tipo == "missao" and "libera o próximo rank pela missão" or "libera o próximo rank pelo livro"),
        "GameFontDisableSmall", 0, 8)

    -- Requisitos
    secao("Requisitos")
    for _, r in ipairs(g.requisitos or {}) do
        local ok, atual = Requisito(r, def)
        if ok == nil then
            linha("•  " .. r, "GameFontHighlight", 8)
        else
            linha((ok and OK or NAO) .. "  " .. r .. (ok and "" or Cinza("  (você: " .. atual .. ")")), "GameFontHighlight", 8)
        end
    end

    -- Onde ir
    secao(g.tipo == "missao" and "Quem dá a missão" or "Onde comprar")
    for _, npc in ipairs(g.npcs or {}) do
        if npc.faccao == "todos" or npc.faccao == faccao then local_(npc) end
    end
    if g.item then
        local tem = GPS:Quantidade(g.item) > 0
        linha((tem and OK or NAO) .. "  " .. (GetItemInfo(g.item) or g.nome) .. (tem and " (já está com você)" or ""), "GameFontHighlight", 8)
    end

    -- Missão anterior (opcional)
    local temPre = false
    for _, p in ipairs(g.prequest or {}) do
        if p.faccao == "todos" or p.faccao == faccao then
            if not temPre then secao("Missão anterior") temPre = true end
            local_({ nome = p.nome, local_ = p.local_, mapa = p.mapa, x = p.x, y = p.y })
        end
    end

    -- Itens que a missão pede
    if g.itens and #g.itens > 0 then
        secao("Itens para entregar")
        for _, it in ipairs(g.itens) do
            local tem = GPS:Quantidade(it.id)
            local ic = IconeDoItem(it.id)
            local nome = GetItemInfo(it.id) or it.nome
            linha(string.format("%s  %s%s: |cffffffff%d/%d|r", tem >= it.qtd and OK or NAO,
                ic and ("|T" .. ic .. ":16|t ") or "", nome, math.min(tem, it.qtd), it.qtd), "GameFontHighlight", 8, 1)
            linha(Cinza(it.onde), "GameFontHighlightSmall", 34, 6)
        end
    end

    -- Passo a passo
    secao("Passo a passo")
    for n, p in ipairs(g.passos or {}) do
        linha("|cffffd100" .. n .. ".|r  " .. p, "GameFontHighlight", 8)
    end

    -- Dicas
    if g.dicas and #g.dicas > 0 then
        secao("Dicas para facilitar")
        for _, d in ipairs(g.dicas) do
            linha("|TInterface\\COMMON\\help-i:14|t  " .. d, "GameFontHighlight", 8)
        end
    end

    j:SetHeight(y + M)
    j:Show()
end
