-- Rota de Ferraria 1-300 (WoW Forever)
-- Fontes: rota calculada com receitas do Forever (timesaver.gg, nov/2026),
-- treinadores com coordenadas (icy-veins.com).
-- "qtd" = número estimado de crafts para ir de "de" até "ate".

local ADDON, GPS = ...

local function T(nome, mapa, x, y, f, ate)
    local faccao = (f == "A" and "Alliance") or (f == "H" and "Horde") or "todos"
    return { nome = nome, mapa = mapa, x = x / 100, y = y / 100, faccao = faccao, ate = ate }
end
local function R(id, nome, qtd) return { id = id, nome = nome, qtd = qtd } end

-- Reagentes
local PEDRA_BRUTA, PEDRA_PESADA, PEDRA_SOLIDA, PEDRA_DENSA = 2835, 2838, 7912, 12365
local PEDRA_GROSSEIRA = 2836
local B_COBRE, B_BRONZE, B_FERRO, B_ACO, B_MITRIL, B_VERAPRATA, B_TORIO = 2840, 2841, 3575, 3859, 3860, 6037, 12359
local AMOLAR_GROSSEIRA, AMOLAR_PESADA, AMOLAR_SOLIDA = 3478, 3486, 7966
local TINTA_VERDE, COURO_MEDIO, TECIDO_MAGICO = 2605, 2319, 4338
local PEROLA, CITRINO, RUBI_ESTRELA = 5498, 3864, 7910
local CRISTAL_AZUL, CRISTAL_AMARELO, CRISTAL_VERMELHO = 11184, 11188, 11186
local MARTELO = 5956

GPS:RegistrarProfissao({
    chave = "ferraria",
    nome = "Ferraria",
    skillLine = 164,
    icone = "Interface\\Icons\\Trade_BlackSmithing",
    nomes = { "Ferraria", "Blacksmithing" },
    suprimentos = { [MARTELO] = true, [TINTA_VERDE] = true, [2880] = true, [3466] = true, [3857] = true },

    treinadores = {
        -- Aprendiz (até 75)
        T("Dane Lindgren", 1453, 64.1, 37.0, "A", 75),
        T("Groum Stonebeard", 1455, 52.3, 41.9, "A", 75),
        T("Smith Argus", 1429, 41.7, 65.5, "A", 75),
        T("Tognus Flintfire", 1426, 45.3, 51.9, "A", 75),
        T("Delfrum Flintbeard", 1439, 38.2, 40.9, "A", 75),
        T("Alphonse Dumas", 2548, 64.4, 82.0, "A", 75),
        T("Ug'thok", 1454, 80.8, 23.7, "H", 75),
        T("Basil Frye", 1458, 60.2, 29.1, "H", 75),
        T("Thrag Stonehoof", 1456, 39.4, 56.7, "H", 75),
        T("Dwukk Razor", 1411, 52.0, 40.7, "H", 75),
        T("Guillaume Sorouy", 1421, 43.2, 41.1, "H", 75),
        T("Aedi Thriceforged", 2521, 44.8, 44.4, "todos", 75),
        -- Artífice (até 150)
        T("Therum Deepforge", 1453, 63.7, 37.0, "A", 150),
        T("Rotgath Stonebeard", 1455, 52.4, 42.6, "A", 150),
        T("Clarise Gnarltree", 1431, 74.0, 48.5, "A", 150),
        T("Snarl", 1454, 79.6, 23.3, "H", 150),
        T("James Van Brunt", 1458, 61.3, 30.6, "H", 150),
        T("Karn Stonehoof", 1456, 39.4, 55.1, "H", 150),
        T("Traugh", 1413, 51.3, 28.9, "H", 150),
        T("Angus Hammerhand", 1420, 21.1, 46.2, "H", 150),
        T("Daeann Steelwind", 2521, 65.4, 80.2, "todos", 150),
        -- Especialista (até 225)
        T("Bengus Deepforge", 1455, 52.5, 41.5, "A", 225),
        T("Alard Schmied", 1416, 19.6, 63.3, "A", 225),
        T("Saru Steelfury", 1454, 82.3, 23.0, "H", 225),
        -- Artesão (até 300): só em Booty Bay
        T("Brikk Keencraft", 1434, 29.0, 75.6, "todos", 300),
    },

    etapas = {
        {
            tipo = "treinar", max = 75, nivel = 1,
            titulo = "Aprenda Ferraria (Aprendiz)",
            itens = { { id = MARTELO, nome = "Martelo de Ferreiro", qtd = 1 } },
            dica = "Compre o martelo num vendedor de Suprimentos de Ferraria perto do treinador. Para craftar, fique perto de uma bigorna.",
        },
        {
            tipo = "craftar", de = 1, ate = 39, qtd = 50,
            titulo = "Pedra de Afiar Rudimentar",
            receita = { id = 2862, nome = "Pedra de Afiar Rudimentar" },
            reagentes = { R(PEDRA_BRUTA, "Pedra Bruta", 1) },
            dica = "Pedra Bruta sai dos veios de cobre.",
        },
        {
            tipo = "craftar", de = 39, ate = 75, qtd = 139,
            titulo = "Pedra de Amolar Rudimentar",
            receita = { id = 3470, nome = "Pedra de Amolar Rudimentar" },
            reagentes = { R(PEDRA_BRUTA, "Pedra Bruta", 2) },
        },
        {
            tipo = "treinar", max = 150, nivel = 10,
            titulo = "Treine Ferraria (Artífice)",
            dica = "Requer skill 50 e nível 10.",
        },
        {
            tipo = "craftar", de = 75, ate = 85, qtd = 15,
            titulo = "Pedra de Amolar Grosseira",
            receita = { id = AMOLAR_GROSSEIRA, nome = "Pedra de Amolar Grosseira" },
            reagentes = { R(PEDRA_GROSSEIRA, "Pedra Grosseira", 2) },
            dica = "Hotfix de nov/2026: dá ponto até 90. Guarde as pedras: a rota usa 4 delas mais à frente.",
        },
        {
            tipo = "craftar", de = 85, ate = 89, qtd = 7,
            titulo = "Cinto de Malha de Cobre",
            receita = { id = 2851, nome = "Cinto de Malha de Cobre" },
            reagentes = { R(B_COBRE, "Barra de Cobre", 6) },
        },
        {
            tipo = "craftar", de = 89, ate = 100, qtd = 11,
            titulo = "Perneiras de Bronze Rudimentar",
            receita = { id = 2865, nome = "Perneiras de Bronze Rudimentar" },
            reagentes = { R(B_BRONZE, "Barra de Bronze", 6) },
            dica = "Barra de Bronze = Barra de Cobre + Barra de Estanho (Fundição).",
        },
        {
            tipo = "craftar", de = 100, ate = 111, qtd = 19,
            titulo = "Pedra de Afiar Pesada",
            receita = { id = 2871, nome = "Pedra de Afiar Pesada" },
            reagentes = { R(PEDRA_PESADA, "Pedra Pesada", 1) },
        },
        {
            tipo = "craftar", de = 111, ate = 125, qtd = 15,
            titulo = "Perneiras de Bronze Rudimentar",
            receita = { id = 2865, nome = "Perneiras de Bronze Rudimentar" },
            reagentes = { R(B_BRONZE, "Barra de Bronze", 6) },
        },
        {
            tipo = "treinar", max = 225, nivel = 20,
            titulo = "Treine Ferraria (Especialista)",
            dica = "Requer skill 125 e nível 20. Só três treinadores ensinam este rank.",
        },
        {
            tipo = "craftar", de = 125, ate = 130, qtd = 12,
            titulo = "Fivela de Ferro",
            receita = { id = 7071, nome = "Fivela de Ferro" },
            reagentes = { R(B_FERRO, "Barra de Ferro", 1) },
        },
        {
            tipo = "craftar", de = 130, ate = 139, qtd = 18,
            titulo = "Perneiras de Bronze Rudimentar",
            receita = { id = 2865, nome = "Perneiras de Bronze Rudimentar" },
            reagentes = { R(B_BRONZE, "Barra de Bronze", 6) },
        },
        {
            tipo = "craftar", de = 139, ate = 140, qtd = 1,
            titulo = "Manoplas de Ferro Verde",
            receita = { id = 3485, nome = "Manoplas de Ferro Verde" },
            reagentes = {
                R(B_FERRO, "Barra de Ferro", 4), R(PEROLA, "Pérola Lustrosa Pequena", 2),
                R(AMOLAR_GROSSEIRA, "Pedra de Amolar Grosseira", 2), R(TINTA_VERDE, "Tintura Verde", 1),
            },
            dica = "O molde (plano) desta receita se compra no leilão.",
        },
        {
            tipo = "craftar", de = 140, ate = 142, qtd = 3,
            titulo = "Bigorna de Acampamento",
            receita = { id = 279988, nome = "Bigorna (acampamento)" },
            reagentes = {
                R(B_BRONZE, "Barra de Bronze", 5), R(AMOLAR_GROSSEIRA, "Pedra de Amolar Grosseira", 2),
                R(COURO_MEDIO, "Couro Médio", 2),
            },
            dica = "Receita vendida pelo Happy Camper em Dun Morogh.",
        },
        {
            tipo = "craftar", de = 142, ate = 175, qtd = 36,
            titulo = "Braçadeiras de Ferro Verde",
            receita = { id = 3835, nome = "Braçadeiras de Ferro Verde" },
            reagentes = { R(B_FERRO, "Barra de Ferro", 6), R(TINTA_VERDE, "Tintura Verde", 1) },
            dica = "Tintura Verde é vendida nos vendedores de suprimentos.",
        },
        {
            tipo = "craftar", de = 175, ate = 185, qtd = 30,
            titulo = "Pedra de Afiar Sólida",
            receita = { id = 7964, nome = "Pedra de Afiar Sólida" },
            reagentes = { R(PEDRA_SOLIDA, "Pedra Sólida", 1) },
        },
        {
            tipo = "craftar", de = 185, ate = 189, qtd = 10,
            titulo = "Chave-mestra de Veraprata",
            receita = { id = 15871, nome = "Chave-mestra de Veraprata" },
            reagentes = { R(B_VERAPRATA, "Barra de Veraprata", 1), R(AMOLAR_SOLIDA, "Pedra de Amolar Sólida", 1) },
        },
        {
            tipo = "craftar", de = 189, ate = 195, qtd = 9,
            titulo = "Braçadeiras de Escamas Douradas",
            receita = { id = 6040, nome = "Braçadeiras de Escamas Douradas" },
            reagentes = { R(B_ACO, "Barra de Aço", 5), R(AMOLAR_PESADA, "Pedra de Amolar Pesada", 2) },
        },
        {
            tipo = "craftar", de = 195, ate = 207, qtd = 14,
            titulo = "Manopla Pesada de Mitril",
            receita = { id = 7919, nome = "Manopla Pesada de Mitril" },
            reagentes = { R(B_MITRIL, "Barra de Mitril", 6), R(TECIDO_MAGICO, "Tecido Mágico", 4) },
        },
        {
            tipo = "treinar", max = 300, nivel = 35,
            titulo = "Treine Ferraria (Artesão)",
            dica = "Requer skill 200 e nível 35. O único treinador de Artesão fica em Booty Bay.",
        },
        {
            tipo = "craftar", de = 207, ate = 210, qtd = 3,
            titulo = "Braçadeiras de Placas de Mitril",
            receita = { id = 7924, nome = "Braçadeiras de Placas de Mitril" },
            reagentes = { R(B_MITRIL, "Barra de Mitril", 8), R(CITRINO, "Citrino", 2) },
            dica = "Receita vendida pelo Harggan, nas Terras Agrestes.",
        },
        {
            tipo = "craftar", de = 210, ate = 225, qtd = 15,
            titulo = "Esporas de Mitril",
            receita = { id = 7969, nome = "Esporas de Mitril" },
            reagentes = { R(B_MITRIL, "Barra de Mitril", 4), R(AMOLAR_SOLIDA, "Pedra de Amolar Sólida", 3) },
            dica = "O molde (plano) se compra no leilão.",
        },
        {
            tipo = "craftar", de = 225, ate = 235, qtd = 17,
            titulo = "Pedra de Afiar Densa",
            receita = { id = 12404, nome = "Pedra de Afiar Densa" },
            reagentes = { R(PEDRA_DENSA, "Pedra Densa", 1) },
        },
        {
            tipo = "craftar", de = 235, ate = 245, qtd = 21,
            titulo = "Esporas de Mitril",
            receita = { id = 7969, nome = "Esporas de Mitril" },
            reagentes = { R(B_MITRIL, "Barra de Mitril", 4), R(AMOLAR_SOLIDA, "Pedra de Amolar Sólida", 3) },
        },
        {
            tipo = "craftar", de = 245, ate = 260, qtd = 19,
            titulo = "Braçadeiras de Tório",
            receita = { id = 12408, nome = "Braçadeiras de Tório" },
            reagentes = { R(B_TORIO, "Barra de Tório", 12), R(CRISTAL_AZUL, "Cristal de Poder Azul", 4) },
            dica = "O molde (plano) se compra no leilão.",
        },
        {
            tipo = "craftar", de = 260, ate = 272, qtd = 14,
            titulo = "Braçadeiras de Placas Imperiais",
            receita = { id = 12425, nome = "Braçadeiras de Placas Imperiais" },
            reagentes = { R(B_TORIO, "Barra de Tório", 20), R(RUBI_ESTRELA, "Rubi-estrela", 1) },
            dica = "Receita de missão.",
        },
        {
            tipo = "craftar", de = 272, ate = 278, qtd = 7,
            titulo = "Elmo de Tório",
            receita = { id = 12410, nome = "Elmo de Tório" },
            reagentes = {
                R(B_TORIO, "Barra de Tório", 24), R(RUBI_ESTRELA, "Rubi-estrela", 1),
                R(CRISTAL_AMARELO, "Cristal de Poder Amarelo", 4),
            },
        },
        {
            tipo = "craftar", de = 278, ate = 300, qtd = 23,
            titulo = "Perneiras de Tório",
            receita = { id = 12414, nome = "Perneiras de Tório" },
            reagentes = { R(B_TORIO, "Barra de Tório", 26), R(CRISTAL_VERMELHO, "Cristal de Poder Vermelho", 4) },
        },
    },
})
