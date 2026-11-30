-- Rota de Mineração 1-300 (WoW Forever)
-- Fontes: rotas e zonas por quantidade de nós (timesaver.gg, rankedboost.com),
-- treinadores com coordenadas (timesaver.gg). Dados de novembro de 2026.
-- Os pontos exatos de cada veio o addon aprende sozinho quando você minera.

local ADDON, GPS = ...

local COBRE, ESTANHO, PRATA, FERRO, OURO = 2770, 2771, 2775, 2772, 2776
local MITRILO, VERAPRATA, FERRO_NEGRO, TORIO = 3858, 7911, 11370, 10620
local PICARETA = 2901

-- Treinador: nome, mapa, x, y, facção (A/H/todos), skill máxima que ensina
local function T(nome, mapa, x, y, f, ate)
    local faccao = (f == "A" and "Alliance") or (f == "H" and "Horde") or "todos"
    return { nome = nome, mapa = mapa, x = x / 100, y = y / 100, faccao = faccao, ate = ate }
end

local function Z(mapa) return { mapa = mapa } end

GPS:RegistrarProfissao({
    chave = "mineracao",
    nome = "Mineração",
    skillLine = 186,
    icone = "Interface\\Icons\\Trade_Mining",
    nomes = { "Mineração", "Mining" },
    suprimentos = { [PICARETA] = true },

    treinadores = {
        -- Até 75
        T("Kelsey Fargo", 1429, 47.2, 32.2, "A", 75),
        T("Sally Swiftwrench", 1426, 28.8, 67.8, "A", 75),
        T("Fanorran Stilloak", 1438, 58.2, 41.5, "A", 75),
        T("Vartha Rockmane", 1412, 44.3, 78.4, "H", 75),
        T("Norzsh", 1411, 40.5, 68.1, "H", 75),
        T("Walter Mason", 1420, 32.3, 65.7, "H", 75),
        -- Até 300
        T("Gelman Stonehand", 1453, 59.2, 37.8, "A", 300),
        T("Geofram Bouldertoe", 1455, 50.2, 26.1, "A", 300),
        T("Brock Stoneseeker", 1432, 37.2, 47.8, "A", 300),
        T("Dank Drizzlecut", 1426, 69.3, 55.3, "A", 300),
        T("Yarr Hammerstone", 1426, 50.0, 50.3, "A", 300),
        T("Kurdram Stonehammer", 1439, 38.2, 41.0, "A", 300),
        T("Makaru", 1454, 73.1, 26.4, "H", 300),
        T("Brek Stonehoof", 1456, 34.6, 57.6, "H", 300),
        T("Brom Killian", 1458, 56.0, 37.1, "H", 300),
        T("Johan Focht", 1421, 43.4, 40.5, "H", 300),
        T("Krunn", 1411, 51.9, 41.0, "H", 300),
        T("Pikkle", 1446, 51.1, 28.1, "todos", 300),
        T("Matt Johnson", 1431, 74.2, 49.6, "todos", 300),
        T("Messana Crestwind", 2991, 44.8, 44.5, "todos", 300),
        T("Halavuul Cragwind", 2991, 65.4, 80.4, "todos", 300),
        T("Grungle", 2548, 77.8, 52.0, "todos", 300),
    },

    etapas = {
        {
            tipo = "treinar", max = 75, nivel = 1,
            titulo = "Aprenda Mineração (Aprendiz)",
            itens = { { id = PICARETA, nome = "Picareta de Mineração", qtd = 1 } },
            dica = "Clique em 'Me leve lá' para ir ao treinador mais perto. Compre a picareta num vendedor de Artigos Comerciais e ative 'Encontrar Minerais' no minimapa.",
        },
        {
            tipo = "coletar", de = 1, ate = 65,
            titulo = "Minere Cobre",
            itens = { { id = COBRE, nome = "Minério de Cobre" } },
            dica = "Fundir o cobre em barras também dá pontos. Cada veio dá no máximo 1 ponto de skill.",
            onde = {
                Alliance = { Z(1436), Z(1431), Z(1432) },
                Horde = { Z(1411), Z(1421), Z(1431) },
            },
        },
        {
            tipo = "treinar", max = 150, nivel = 10,
            titulo = "Treine Mineração (Artífice)",
            dica = "Requer skill 50 e nível 10. Treinadores de 'até 75' não ensinam este rank.",
        },
        {
            tipo = "coletar", de = 65, ate = 125,
            titulo = "Minere Estanho (e Prata)",
            itens = {
                { id = ESTANHO, nome = "Minério de Estanho" },
                { id = PRATA, nome = "Minério de Prata" },
            },
            dica = "Prata (skill 75) é rara e costuma valer bem no leilão.",
            onde = {
                Alliance = { Z(1437), Z(1431), Z(1432) },
                Horde = { Z(1437), Z(1431), Z(1421) },
            },
        },
        {
            tipo = "treinar", max = 225, nivel = 20,
            titulo = "Treine Mineração (Especialista)",
            dica = "Requer skill 125 e nível 20.",
        },
        {
            tipo = "coletar", de = 125, ate = 175,
            titulo = "Minere Ferro (e Ouro)",
            itens = {
                { id = FERRO, nome = "Minério de Ferro" },
                { id = OURO, nome = "Minério de Ouro" },
            },
            dica = "Ouro aparece a partir da skill 155.",
            onde = { todos = { Z(1417), Z(1416), Z(1434) } },
        },
        {
            tipo = "coletar", de = 175, ate = 200,
            titulo = "Minere Mitrilo",
            itens = { { id = MITRILO, nome = "Minério de Mitrilo" } },
            onde = { todos = { Z(1418), Z(1425), Z(1416) } },
        },
        {
            tipo = "treinar", max = 300, nivel = 35,
            titulo = "Treine Mineração (Artesão)",
            dica = "Requer skill 200 e nível 35.",
        },
        {
            tipo = "coletar", de = 200, ate = 245,
            titulo = "Minere Mitrilo, Veraprata e Ferro Negro",
            itens = {
                { id = MITRILO, nome = "Minério de Mitrilo" },
                { id = VERAPRATA, nome = "Minério de Veraprata" },
                { id = FERRO_NEGRO, nome = "Minério de Ferro Negro" },
            },
            dica = "Veraprata e Ferro Negro aparecem a partir da skill 230. Ferro Negro só na Garganta Abrasadora.",
            onde = { todos = { Z(1418), Z(1425), Z(1427) } },
        },
        {
            tipo = "coletar", de = 245, ate = 275,
            titulo = "Minere Veio Pequeno de Tório",
            itens = { { id = TORIO, nome = "Minério de Tório" } },
            onde = { todos = { Z(1428), Z(1449), Z(1419), Z(1452) } },
        },
        {
            tipo = "coletar", de = 275, ate = 300,
            titulo = "Minere Veio Rico de Tório",
            itens = { { id = TORIO, nome = "Minério de Tório" } },
            dica = "Veios ricos dão mais minério por coleta. "
                .. "|cffffd100Heavy Thorium Vein|r (novo do Forever, na área da Scourge em Mount Hyjal): "
                .. "não tem pontos no mapa porque ainda nenhuma base de dados (Questie, CMaNGOS, Wowhead) "
                .. "tem as posições dele. Quando você ou alguém da guilda minerar um, o addon aprende o "
                .. "ponto, mostra no mapa e passa para a rede.",
            onde = { todos = { Z(1428), Z(1423), Z(1452), Z(1451), Z(1447) } },
        },
    },
})
