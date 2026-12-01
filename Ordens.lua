-- Guia de Itens da Sodoma: Ordens de artesão do WoW Forever (Craftsman's Writ)
--
-- Uma "Craftsman's Writ: <item>" é um pedido: você leva o item pedido (feito por você ou comprado)
-- e a ordem ao cliente indicado. Paga reputação com a facção de suprimentos (Aliança: Azeroth Commerce
-- Authority; Horda: Durotar Supply and Logistics) e uma bolsinha de moedas. Não precisa da profissão;
-- cada ordem pode ser entregue uma vez por dia.
--   Journeyman: 75 de reputação, ~22-45 prata    Expert: 125, ~50-90 prata    Artisan: 200, ~75 prata
--
-- O addon reconhece a ordem, o item pedido e a profissão que faz, e compara:
--   VENDER a ordem no leilão  x  COMPLETAR (bolsinha - custo do item)  x  quanto custa a reputação.

local ADDON, GPS = ...
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo -- no Forever a função global não existe
local CORTE_LEILAO, DEPOSITO = 0.95, 0.60

local NIVEIS = {
    Journeyman = { nome = "Journeyman", pt = "Aprendiz", rep = 75, bolsa = 3300 },
    Expert = { nome = "Expert", pt = "Especialista", rep = 125, bolsa = 7000 },
    Artisan = { nome = "Artisan", pt = "Artesão", rep = 200, bolsa = 7500 },
}
local FACCOES = { "Azeroth Commerce Authority", "Durotar Supply and Logistics" }

-- nome do item -> id (lista embutida; montada uma vez)
local porNome
local function IdPeloNome(nome)
    if not porNome then
        porNome = {}
        for id, _, n in (GPS.ITENS_NOMES or ""):gmatch("(%d+);(%d);([^\n]+)") do porNome[n] = tonumber(id) end
    end
    if porNome[nome] then return porNome[nome] end
    local link = select(2, GetItemInfo(nome))
    return link and tonumber(link:match("item:(%d+)"))
end

-- Linhas da dica do próprio item (para achar Journeyman / Expert / Artisan)
local dica
local function LinhasDoItem(id)
    local linhas = {}
    if C_TooltipInfo and C_TooltipInfo.GetItemByID then
        local info = C_TooltipInfo.GetItemByID(id)
        for _, l in ipairs(info and info.lines or {}) do if l.leftText then linhas[#linhas + 1] = l.leftText end end
        return linhas
    end
    dica = dica or CreateFrame("GameTooltip", "GPSProfissaoDicaOrdem", UIParent, "GameTooltipTemplate")
    dica:SetOwner(WorldFrame, "ANCHOR_NONE")
    dica:ClearLines()
    dica:SetItemByID(id)
    for i = 1, dica:NumLines() do
        local fs = _G["GPSProfissaoDicaOrdemTextLeft" .. i]
        if fs and fs:GetText() then linhas[#linhas + 1] = fs:GetText() end
    end
    dica:Hide()
    return linhas
end

function GPS:LinhasDaDicaDoItem(id)
    local ok, l = pcall(LinhasDoItem, id)
    return ok and l or {}
end

-- Reconhece a ordem: { produto, nivel, prof }  (nil se não for uma ordem)
local cacheOrdem = {}
function GPS:Ordem(id)
    if cacheOrdem[id] ~= nil then return cacheOrdem[id] or nil end
    local nome = GetItemInfo(id)
    if not nome then return nil end -- ainda carregando
    local alvo = nome:match("^Craftsman's Writ: (.+)$")
    if not alvo then cacheOrdem[id] = false; return nil end
    local o = { id = id, alvoNome = alvo, produto = IdPeloNome(alvo) }
    for _, l in ipairs(LinhasDoItem(id)) do
        if NIVEIS[l] then o.nivel = NIVEIS[l] break end
    end
    -- profissão que faz o item (receitas conhecidas pelo addon, suas ou da guilda)
    local rec = o.produto and self.ReceitaDe and self:ReceitaDe(o.produto)
    o.prof = rec and rec.prof
    cacheOrdem[id] = o
    return o
end

-- Sua posição com a facção de suprimentos (nil se não achar)
local function Reputacao()
    local res
    pcall(function()
        local n = (C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetNumFactions()) or (GetNumFactions and GetNumFactions()) or 0
        for i = 1, n do
            local nome, nivel, minimo, maximo, valor
            if C_Reputation and C_Reputation.GetFactionDataByIndex then
                local d = C_Reputation.GetFactionDataByIndex(i)
                if d then nome, nivel, minimo, maximo, valor = d.name, d.reaction, d.currentReactionThreshold, d.nextReactionThreshold, d.currentStanding end
            else
                local _
                nome, _, nivel, minimo, maximo, valor = GetFactionInfo(i)
            end
            for _, f in ipairs(FACCOES) do
                if nome == f then res = { nome = nome, nivel = nivel, exaltado = nivel and nivel >= 8 } return end
            end
        end
    end)
    return res
end

-- Quanto custa conseguir o item pedido: o mais barato entre comprar no leilão e criar (se você sabe)
local function CustoDoPedido(produto)
    local melhor, como
    local compra = GPS.PrecoDeVendaSeguro and GPS:PrecoDeVendaSeguro(produto)
    if compra then melhor, como = compra + 1, "comprar no leilão" end
    local a = GPS.AnalisarReceita and GPS:AnalisarReceita(produto)
    if a and a.sabe and not a.faltaPreco and a.custo > 0 and (not melhor or a.custo / math.max(1, a.n) < melhor) then
        melhor, como = math.floor(a.custo / math.max(1, a.n)), "criar (você sabe)"
    end
    local tem = GPS:Quantidade(produto)
    if tem > 0 then como = (como or "") .. (como and ", " or "") .. "você já tem " .. tem end
    return melhor, como
end

-- Avaliação: { conselho = "completar"|"vender"|"reputacao"|"semPreco", ... }
function GPS:AvaliarOrdem(id)
    local o = self:Ordem(id)
    if not o then return nil end
    local nv = o.nivel or NIVEIS.Journeyman
    local r = { ordem = o, rep = nv.rep, bolsa = nv.bolsa }
    -- vender a ordem no leilão
    local unit = self.PrecoDeVendaSeguro and self:PrecoDeVendaSeguro(id)
    if unit then
        local venda = select(11, GetItemInfo(id)) or 0
        r.vender = math.floor(unit * CORTE_LEILAO) - math.max(1, math.floor(venda * DEPOSITO))
    end
    -- completar
    if o.produto then r.custo, r.como = CustoDoPedido(o.produto) end
    if r.custo then r.ganhoCompletar = r.bolsa - r.custo end
    r.faccao = Reputacao()
    if not r.custo then
        r.conselho = "semPreco"
    elseif r.ganhoCompletar >= (r.vender or 0) then
        r.conselho = "completar"
    elseif r.faccao and r.faccao.exaltado then
        r.conselho = "vender"
    else
        -- dinheiro que você deixa de ganhar por completar = preço da reputação
        r.custoRep = (r.vender or 0) - r.ganhoCompletar
        r.por100 = math.floor(r.custoRep * 100 / r.rep)
        r.conselho = r.vender and "vender" or "reputacao"
    end
    return r
end

-- Dica no item
function GPS:DicaDeOrdem(tooltip, id)
    local o = self:Ordem(id)
    if not o then return false end
    local r = self:AvaliarOrdem(id)
    local nv = o.nivel or NIVEIS.Journeyman
    tooltip:AddLine(" ")
    tooltip:AddLine("|cff33ccffGuia de Itens da Sodoma|r - ordem de artesão")
    local titulo = ({
        completar = "|cff4dff66COMPLETE|r a ordem",
        vender = "|cffffd100VENDA|r a ordem no leilão",
        reputacao = "|cff66bbffCOMPLETE se quer reputação|r",
        semPreco = "|cff999999SEM PREÇO|r: faça um scan",
    })[r.conselho]
    tooltip:AddLine(titulo, 1, 1, 1)
    local pedido = GetItemInfo(o.produto or 0) or o.alvoNome
    tooltip:AddLine(string.format("|cffffd100Pede:|r 1x %s%s", pedido, o.prof and ("  |cff999999(" .. o.prof .. ")|r") or ""), 1, 1, 1, true)
    tooltip:AddLine(string.format("|cffffd100Paga:|r %d de reputação + bolsinha de ~%s |cff999999(%s)|r",
        nv.rep, self:Ouro(nv.bolsa), nv.nome), 1, 1, 1, true)
    if r.custo then
        tooltip:AddLine(string.format("|cffffd100Item custa:|r %s %s", self:Ouro(r.custo), r.como and ("|cff999999(" .. r.como .. ")|r") or ""), 1, 1, 1, true)
        local g = r.ganhoCompletar
        tooltip:AddLine(string.format("|cffffd100Completar:|r %s%s|r de saldo + %d de reputação",
            g >= 0 and "|cff4dff66+" or "|cffff6655-", self:Ouro(math.abs(g)), nv.rep), 1, 1, 1, true)
    elseif o.produto then
        tooltip:AddLine("|cffffd100Item:|r sem preço no leilão ainda (faça um scan).", 1, 1, 1, true)
    end
    if r.vender then
        tooltip:AddLine(string.format("|cffffd100Vender a ordem:|r %s no leilão (sem taxa e depósito)", self:Ouro(r.vender)), 1, 1, 1, true)
    end
    if r.custoRep and r.custoRep > 0 and not (r.faccao and r.faccao.exaltado) then
        tooltip:AddLine(string.format("Completar em vez de vender: a reputação sai a %s por 100.", self:Ouro(r.por100)), 0.8, 0.8, 0.8, true)
    end
    if r.faccao then
        local niveis = { "Odiado", "Hostil", "Inimigo", "Neutro", "Amigável", "Honrado", "Reverenciado", "Exaltado" }
        tooltip:AddLine(string.format("Sua reputação: %s (%s)%s", r.faccao.nome, niveis[r.faccao.nivel] or "?",
            r.faccao.exaltado and " - não precisa mais" or ""), 0.6, 0.6, 0.6, true)
    end
    tooltip:AddLine("Leve o item e a ordem ao cliente indicado. Cada ordem: uma vez por dia. Não precisa da profissão.", 0.6, 0.6, 0.6, true)
    tooltip:Show()
    return true
end
