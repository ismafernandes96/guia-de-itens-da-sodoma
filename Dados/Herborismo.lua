-- Rota de Herborismo 1-300 (WoW Forever)
-- Fontes: rotas e zonas por quantidade de nós (timesaver.gg, rankedboost.com),
-- treinadores com coordenadas (timesaver.gg). Dados de novembro de 2026.
-- Os pontos exatos de cada erva o addon aprende sozinho quando você colhe.

local ADDON, GPS = ...

local function T(nome, mapa, x, y, f, ate)
    local faccao = (f == "A" and "Alliance") or (f == "H" and "Horde") or "todos"
    return { nome = nome, mapa = mapa, x = x / 100, y = y / 100, faccao = faccao, ate = ate }
end
local function Z(mapa) return { mapa = mapa } end
local function E(id, nome) return { id = id, nome = nome } end

GPS:RegistrarProfissao({
    chave = "herborismo",
    nome = "Herborismo",
    skillLine = 182,
    icone = "Interface\\Icons\\Trade_Herbalism",
    nomes = { "Herborismo", "Herbalism" },

    treinadores = {
        -- Até 75
        T("Nancy Songflower", 1429, 52.2, 43.4, "A", 75),
        T("Eleyna Duskbreeze", 1438, 59.8, 41.4, "A", 75),
        T("Emrys Flintbeard", 1426, 28.8, 66.4, "A", 75),
        T("Garan Sunstrider", 1412, 44.2, 78.0, "H", 75),
        T("Zor'la", 1411, 42.6, 67.4, "H", 75),
        T("Florence Nightshade", 1420, 32.4, 65.2, "H", 75),
        -- Até 300
        T("Tel'Athir", 1453, 55.6, 85.7, "A", 300),
        T("Shylamiir", 1453, 31.4, 63.0, "A", 300),
        T("Tannysa", 1453, 54.4, 84.0, "A", 300),
        T("Reyna Stonebranch", 1455, 55.7, 59.0, "A", 300),
        T("Firodren Mooncaller", 1457, 47.9, 68.6, "A", 300),
        T("Herbalist Pomeroy", 1429, 39.9, 48.4, "A", 300),
        T("Malorne Bladeleaf", 1438, 57.7, 60.6, "A", 300),
        T("Kali Healtouch", 1432, 36.5, 48.3, "A", 300),
        T("Alma Jainrose", 1433, 16.7, 45.7, "A", 300),
        T("Telurinon Moonshadow", 1437, 8.1, 56.0, "A", 300),
        T("Edward Egan", 1416, 18.4, 63.2, "A", 300),
        T("Brant Jasperbloom", 1445, 64.0, 47.6, "A", 300),
        T("Jandi", 1454, 55.5, 39.7, "H", 300),
        T("Komin Winterhoof", 1456, 50.0, 40.1, "H", 300),
        T("Martha Alliestar", 1458, 54.3, 49.6, "H", 300),
        T("Mishiki", 1411, 55.5, 75.1, "H", 300),
        T("Faruza", 1420, 59.9, 52.1, "H", 300),
        T("Angrun", 1434, 32.2, 27.5, "H", 300),
        T("Aranae Venomblood", 1424, 61.7, 19.6, "todos", 300),
        T("Cylania Rootstalker", 1440, 50.6, 67.2, "todos", 300),
        T("Flora Silverwind", 1434, 27.7, 77.8, "todos", 300),
        T("Malvor", 1450, 45.6, 47.0, "todos", 300),
        T("Ruw", 1444, 76.0, 43.3, "todos", 300),
        T("Syriel Nightrain", 2521, 57.9, 75.4, "todos", 300),
        T("Halassa Fernbreeze", 2521, 43.0, 43.5, "todos", 300),
    },

    etapas = {
        {
            tipo = "treinar", max = 75, nivel = 1,
            titulo = "Aprenda Herborismo (Aprendiz)",
            dica = "Não precisa de ferramenta. Ative 'Encontrar Ervas' no minimapa.",
        },
        {
            tipo = "coletar", de = 1, ate = 50,
            titulo = "Colha Flor-da-paz e Folha-prata",
            itens = { E(2447, "Flor-da-paz"), E(765, "Folha-prata"), E(2449, "Raiz-da-terra") },
            dica = "Raiz-da-terra aparece a partir da skill 15.",
            onde = {
                Alliance = { Z(1429), Z(1426), Z(1438), Z(2521) },
                Horde = { Z(1412), Z(1420), Z(1411), Z(2521) },
            },
        },
        {
            tipo = "treinar", max = 150, nivel = 10,
            titulo = "Treine Herborismo (Artífice)",
            dica = "Requer skill 50 e nível 10. Treinadores de 'até 75' não ensinam este rank.",
        },
        {
            tipo = "coletar", de = 50, ate = 100,
            titulo = "Colha Magiroyal",
            itens = { E(785, "Magiroyal"), E(2450, "Espinheira"), E(3820, "Alga-estranguladora") },
            dica = "Espinheira a partir de 70 e Alga-estranguladora (na água) a partir de 85.",
            onde = {
                Alliance = { Z(1433), Z(1436), Z(1432), Z(1439), Z(1440) },
                Horde = { Z(1413), Z(1440), Z(1421) },
            },
        },
        {
            tipo = "coletar", de = 100, ate = 150,
            titulo = "Colha Ervacontusa",
            itens = {
                E(2453, "Ervacontusa"), E(3355, "Flor-de-aço Selvagem"),
                E(3369, "Musgo Tumular"), E(3356, "Sangue-real"),
            },
            dica = "Flor-de-aço 115, Musgo Tumular 120 (cemitérios) e Sangue-real 125.",
            onde = {
                Alliance = { Z(1433), Z(1431), Z(1442), Z(1424), Z(1437) },
                Horde = { Z(1442), Z(1413), Z(1424) },
            },
        },
        {
            tipo = "treinar", max = 225, nivel = 20,
            titulo = "Treine Herborismo (Especialista)",
            dica = "Requer skill 125 e nível 20.",
        },
        {
            tipo = "coletar", de = 150, ate = 205,
            titulo = "Colha Raiz-da-vida",
            itens = {
                E(3357, "Raiz-da-vida"), E(3818, "Folha-desbotada"), E(3821, "Espinho-de-ouro"),
                E(3358, "Bigode de Khadgar"), E(3819, "Mordida-do-inverno"),
            },
            dica = "Folha-desbotada 160, Espinho-de-ouro 170, Bigode de Khadgar 185. Mordida-do-inverno (195) só no Alterac.",
            onde = { todos = { Z(1434), Z(2548), Z(1445), Z(1417), Z(1435), Z(1416) } },
        },
        {
            tipo = "treinar", max = 300, nivel = 35,
            titulo = "Treine Herborismo (Artesão)",
            dica = "Requer skill 200 e nível 35.",
        },
        {
            tipo = "coletar", de = 205, ate = 250,
            titulo = "Colha Flor-de-fogo",
            itens = {
                E(4625, "Flor-de-fogo"), E(8831, "Lótus Roxo"), E(8836, "Lágrimas de Arthas"),
                E(8838, "Erva-do-sol"), E(8839, "Erva-cega"), E(8845, "Cogumelo Fantasma"),
            },
            dica = "Lótus Roxo 210, Lágrimas de Arthas 220, Erva-do-sol 230, Erva-cega 235, Cogumelo Fantasma 245.",
            onde = { todos = { Z(1446), Z(1427), Z(1425), Z(1435), Z(1444), Z(1447) } },
        },
        {
            tipo = "coletar", de = 250, ate = 300,
            titulo = "Colha Sangue-de-grom",
            itens = {
                E(8846, "Sangue-de-grom"), E(13464, "Sansam Dourado"), E(13463, "Folha-de-sonho"),
                E(13465, "Sálvia-prata-da-montanha"), E(13466, "Flor-da-peste"), E(13467, "Chapéu-de-gelo"),
            },
            dica = "Sansam Dourado 260, Folha-de-sonho 270, Sálvia-prata 280, Flor-da-peste 285, Chapéu-de-gelo 290.",
            onde = { todos = { Z(2482), Z(1423), Z(1447), Z(1449), Z(1452), Z(1419), Z(1448) } },
        },
    },
})
