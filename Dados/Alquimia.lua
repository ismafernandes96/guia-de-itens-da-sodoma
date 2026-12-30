-- Rota de Alquimia 1-300 (WoW Forever)
-- Fonte: guia de Alquimia do Wowhead para o WoW Forever (passos conferidos com os dados do Forever).
-- No Forever as poções de cura passaram para Primeiros Socorros, então a rota usa elixires e poções de mana.
-- Treinadores: coordenadas da base do Questie para o Forever. "qtd" = crafts estimados de "de" até "ate".

local ADDON, GPS = ...

local function T(nome, mapa, x, y, f, ate)
    local faccao = (f == "A" and "Alliance") or (f == "H" and "Horde") or "todos"
    return { nome = nome, mapa = mapa, x = x / 100, y = y / 100, faccao = faccao, ate = ate }
end
local function R(id, nome, qtd) return { id = id, nome = nome, qtd = qtd } end

-- Ervas e frascos
local FOLHA_PRATA, FLOR_PAZ, MAGIRREAL, RAIZ_TERRA, ESPINHEIRO = 765, 2447, 785, 2449, 2450
local ALGA, SANGUE_REI, ESPINHO_OURO, BIGODE_KHADGAR = 3820, 3356, 3821, 3358
local LAGRIMAS_ARTHAS, CAPIM_SOL, ERVA_CEGA, FLOR_PRAGA = 8836, 8838, 8839, 13466
local LOTUS_ROXO, FLOR_FOGO, VITRIOLO, BARRA_FERRO, OLHO_MURLOC = 8831, 4625, 9262, 3575, 730
local FRASCO_VAZIO, FRASCO_CHUMBO, FRASCO_CRISTAL = 3371, 3372, 8925

GPS:RegistrarProfissao({
    chave = "alquimia",
    nome = "Alquimia",
    skillLine = 171,
    icone = "Interface\\Icons\\Trade_Alchemy",
    nomes = { "Alquimia", "Alchemy" },
    suprimentos = { [FRASCO_VAZIO] = true, [FRASCO_CHUMBO] = true, [FRASCO_CRISTAL] = true },

    treinadores = {
        -- Aprendiz (até 75)
        T("Alchemist Mallory", 1429, 39.8, 48.2, "A", 75),
        T("Cyndra Kindwhisper", 1438, 57.6, 60.8, "A", 75),
        -- Artífice (até 150)
        T("Ghak Healtouch", 1432, 37.1, 49.4, "A", 150),
        T("Kylanna", 1440, 50.9, 67.1, "A", 150),
        -- Cidades: até Especialista (225)
        T("Lilyssia Nightbreeze", 1453, 55.7, 86.1, "A", 225),
        T("Tally Berryfizz", 1455, 66.6, 55.7, "A", 225),
        T("Vosur Brakthel", 1455, 66.3, 55.7, "A", 225),
        T("Ainethil", 1457, 54.9, 24.0, "A", 225),
        T("Milla Fairancora", 1457, 55.4, 22.7, "A", 225),
        T("Yelmak", 1454, 56.8, 33.0, "H", 225),
        T("Whuut", 1454, 55.8, 32.9, "H", 225),
        T("Doctor Herbert Halsey", 1458, 47.8, 73.3, "H", 225),
        T("Doctor Marsh", 1458, 50.9, 74.6, "H", 225),
        T("Bena Winterhoof", 1456, 46.6, 33.2, "H", 225),
        T("Kray", 1456, 46.7, 34.4, "H", 225),
        -- Artesão (até 300)
        T("Kylanna Windwhisper", 1444, 32.6, 43.8, "A", 300),
        T("Rogvar", 1435, 48.5, 55.9, "H", 300),
    },

    etapas = {
        {
            tipo = "treinar", max = 75, nivel = 1,
            titulo = "Aprenda Alquimia (Aprendiz)",
            dica = "No Forever não precisa de nível. Frascos vazios no vendedor de suprimentos de Alquimia.",
        },
        {
            tipo = "craftar", de = 1, ate = 12, qtd = 11,
            titulo = "Elixir of Minor Force",
            receita = { id = 247755, nome = "Elixir of Minor Force" },
            reagentes = { R(FOLHA_PRATA, "Folha-prata", 1), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
            dica = "Receita que você já sabe ao aprender a profissão.",
        },
        {
            tipo = "craftar", de = 12, ate = 55, qtd = 43,
            titulo = "Elixir of Minor Defense",
            receita = { id = 5997, nome = "Elixir of Minor Defense" },
            reagentes = { R(FOLHA_PRATA, "Folha-prata", 1), R(FLOR_PAZ, "Flor-da-paz", 1), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
        },
        {
            tipo = "treinar", max = 150, nivel = 10,
            titulo = "Treine Alquimia (Artífice)",
            dica = "Requer skill 50.",
        },
        {
            tipo = "craftar", de = 55, ate = 65, qtd = 10,
            titulo = "Minor Mana Potion",
            receita = { id = 2455, nome = "Minor Mana Potion" },
            reagentes = { R(MAGIRREAL, "Magirreal", 1), R(FLOR_PAZ, "Flor-da-paz", 1), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
        },
        {
            tipo = "craftar", de = 65, ate = 90, qtd = 26,
            titulo = "Elixir of Minor Fortitude",
            receita = { id = 2458, nome = "Elixir of Minor Fortitude" },
            reagentes = { R(RAIZ_TERRA, "Raiz-da-terra", 2), R(FLOR_PAZ, "Flor-da-paz", 1), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
        },
        {
            tipo = "craftar", de = 90, ate = 120, qtd = 30,
            titulo = "Elixir of Wisdom",
            receita = { id = 3383, nome = "Elixir of Wisdom" },
            reagentes = { R(MAGIRREAL, "Magirreal", 1), R(ESPINHEIRO, "Espinheiro", 2), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
        },
        {
            tipo = "craftar", de = 120, ate = 150, qtd = 32,
            titulo = "Lesser Mana Potion",
            receita = { id = 3385, nome = "Lesser Mana Potion" },
            reagentes = { R(MAGIRREAL, "Magirreal", 1), R(ALGA, "Alga-estranguladora", 1), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
            dica = "Treine Especialista ao chegar em 125, antes do limite de 150.",
        },
        {
            tipo = "treinar", max = 225, nivel = 20,
            titulo = "Treine Alquimia (Especialista)",
            dica = "Requer skill 125. Os treinadores das capitais ensinam.",
        },
        {
            tipo = "craftar", de = 150, ate = 160, qtd = 11,
            titulo = "Lesser Mana Potion",
            receita = { id = 3385, nome = "Lesser Mana Potion" },
            reagentes = { R(MAGIRREAL, "Magirreal", 1), R(ALGA, "Alga-estranguladora", 1), R(FRASCO_VAZIO, "Frasco Vazio", 1) },
        },
        {
            tipo = "craftar", de = 160, ate = 195, qtd = 38,
            titulo = "Mana Potion",
            receita = { id = 3827, nome = "Mana Potion" },
            reagentes = { R(ALGA, "Alga-estranguladora", 1), R(SANGUE_REI, "Sangue-real", 1), R(FRASCO_CHUMBO, "Frasco de Chumbo", 1) },
        },
        {
            tipo = "craftar", de = 195, ate = 205, qtd = 10,
            titulo = "Elixir of Agility",
            receita = { id = 8949, nome = "Elixir of Agility" },
            reagentes = { R(ALGA, "Alga-estranguladora", 1), R(ESPINHO_OURO, "Espinho-de-ouro", 1), R(FRASCO_CHUMBO, "Frasco de Chumbo", 1) },
            dica = "Treine Artesão ao chegar em 200 (nível 35).",
        },
        {
            tipo = "craftar", de = 205, ate = 225, qtd = 20,
            titulo = "Greater Mana Potion",
            receita = { id = 6149, nome = "Greater Mana Potion" },
            reagentes = { R(BIGODE_KHADGAR, "Bigode de Khadgar", 1), R(ESPINHO_OURO, "Espinho-de-ouro", 1), R(FRASCO_CHUMBO, "Frasco de Chumbo", 1) },
        },
        {
            tipo = "treinar", max = 300, nivel = 35,
            titulo = "Treine Alquimia (Artesão)",
            dica = "Requer skill 200. Aliança: Kylanna Windwhisper (Feralas). Horda: Rogvar (Stonard, Swamp of Sorrows).",
        },
        {
            tipo = "craftar", de = 225, ate = 226, qtd = 1,
            titulo = "Philosopher's Stone",
            receita = { id = 9149, nome = "Philosopher's Stone" },
            reagentes = { R(BARRA_FERRO, "Barra de Ferro", 4), R(VITRIOLO, "Vitríolo Negro", 1), R(LOTUS_ROXO, "Lótus Roxo", 4), R(FLOR_FOGO, "Flor-de-fogo", 4) },
            dica = "Receita no vendedor Alchemist Pestlezugg (Gadgetzan, Tanaris 50.9, 27.0). Guarde a pedra: as transmutações precisam dela.",
        },
        {
            tipo = "craftar", de = 226, ate = 240, qtd = 20,
            titulo = "Greater Mana Potion",
            receita = { id = 6149, nome = "Greater Mana Potion" },
            reagentes = { R(BIGODE_KHADGAR, "Bigode de Khadgar", 1), R(ESPINHO_OURO, "Espinho-de-ouro", 1), R(FRASCO_CHUMBO, "Frasco de Chumbo", 1) },
        },
        {
            tipo = "craftar", de = 240, ate = 260, qtd = 23,
            titulo = "Draught of Detect Undead",
            receita = { id = 9154, nome = "Draught of Detect Undead" },
            reagentes = { R(LAGRIMAS_ARTHAS, "Lágrimas de Arthas", 1), R(FRASCO_CRISTAL, "Frasco de Cristal", 1) },
        },
        {
            tipo = "craftar", de = 260, ate = 270, qtd = 10,
            titulo = "Superior Mana Potion",
            receita = { id = 13443, nome = "Superior Mana Potion" },
            reagentes = { R(CAPIM_SOL, "Capim-do-sol", 1), R(ERVA_CEGA, "Erva-cega", 1), R(FRASCO_CRISTAL, "Frasco de Cristal", 1) }, -- hotfix 11/dez: era 2 + 2
            dica = "Receita no vendedor: Ulthir (Darnassus, Aliança) ou Algernon (Undercity, Horda).",
        },
        {
            tipo = "craftar", de = 270, ate = 300, qtd = 31,
            titulo = "Major Discolored Healing Potion",
            receita = { id = 241650, nome = "Major Discolored Healing Potion" },
            reagentes = { R(FRASCO_CRISTAL, "Frasco de Cristal", 1), R(FLOR_PRAGA, "Flor-da-praga", 1), R(OLHO_MURLOC, "Olho de Murloc", 1) },
            dica = "Ensinada por treinadores especiais depois de uma pequena série de missões: Odd Child (Westfall, Aliança) ou Apothecary Renferrel (The Sepulcher, Silverpine Forest, Horda).",
        },
    },
})
