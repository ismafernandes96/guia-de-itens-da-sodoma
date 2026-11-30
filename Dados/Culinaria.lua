-- Rota de Culinária 1-300 (WoW Forever) - profissão secundária
-- Fontes: rota do Forever (timesaver.gg, nov/2026); livro, missão e treinadores
-- (warcrafttavern.com, epiccarry.com). Especialista = Expert Cookbook. Artesão = missão "Clamlette Surprise".

local ADDON, GPS = ...

local function T(nome, mapa, x, y, f, ate)
    local faccao = (f == "A" and "Alliance") or (f == "H" and "Horde") or "todos"
    return { nome = nome, mapa = mapa, x = x / 100, y = y / 100, faccao = faccao, ate = ate }
end
local function R(id, nome, qtd) return { id = id, nome = nome, qtd = qtd } end

GPS:RegistrarProfissao({
    chave = "culinaria",
    nome = "Culinária",
    curto = "Culinária",
    secundaria = true,
    skillLine = 185,
    icone = "Interface\\Icons\\INV_Misc_Food_15",
    nomes = { "Culinária", "Cooking" },

    treinadores = {
        T("Stephen Ryback", 1453, 78.3, 53.1, "A", 150),
        T("Daryl Riknussun", 1455, 60.1, 36.4, "A", 150),
        T("Alegorn", 1457, 48.9, 21.3, "A", 150),
        T("Tomas", 1429, 44.3, 66.0, "A", 150),
        T("Gremlock Pilsnor", 1426, 47.6, 52.4, "A", 150),
        T("Cook Ghilm", 1426, 68.4, 54.5, "A", 150),
        T("Zarrin", 1438, 57.1, 61.2, "A", 150),
        T("Crystal Boughman", 1433, 17.7, 43.6, "A", 150),
        T("Katherine Lee", 1416, 12.5, 65.7, "A", 150),
    },

    etapas = {
        {
            tipo = "treinar", max = 75, nivel = 1,
            titulo = "Aprenda Culinária (Aprendiz)",
            dica = "Qualquer treinador de Culinária ensina. Você vai precisar de uma fogueira para cozinhar.",
        },
        {
            tipo = "craftar", de = 1, ate = 10, qtd = 9,
            titulo = "Cavala Escamosa",
            receita = { id = 787, nome = "Cavala Escamosa" },
            reagentes = { R(6291, "Cavala Escamosa Crua", 1) },
            dica = "Receita: Tansy Puddlefizz, Dun Morogh. O peixe se pesca nas zonas iniciais.",
        },
        {
            tipo = "craftar", de = 10, ate = 50, qtd = 40,
            titulo = "Espetinho de Aranha Kaldorei",
            receita = { id = 5472, nome = "Espetinho de Aranha Kaldorei" },
            reagentes = { R(5465, "Perna de Aranha Pequena", 1) },
            dica = "Receita da missão \"Recipe of the Kaldorei\" (Teldrassil). Pernas caem de aranhas.",
        },
        {
            tipo = "craftar", de = 50, ate = 75, qtd = 49,
            titulo = "Pargo-da-lama Mandíbula-longa",
            receita = { id = 4592, nome = "Pargo-da-lama Mandíbula-longa" },
            reagentes = { R(6289, "Pargo-da-lama Mandíbula-longa Cru", 1) },
            dica = "Receita: Tansy Puddlefizz, Dun Morogh.",
        },
        {
            tipo = "treinar", max = 150, nivel = 10,
            titulo = "Treine Culinária (Artífice)",
            dica = "Requer skill 50 e nível 10.",
        },
        {
            tipo = "craftar", de = 75, ate = 128, qtd = 103,
            titulo = "Pargo-da-lama Mandíbula-longa",
            receita = { id = 4592, nome = "Pargo-da-lama Mandíbula-longa" },
            reagentes = { R(6289, "Pargo-da-lama Mandíbula-longa Cru", 1) },
        },
        {
            tipo = "craftar", de = 128, ate = 150, qtd = 43,
            titulo = "Bagre Bigode-eriçado",
            receita = { id = 4593, nome = "Bagre Bigode-eriçado" },
            reagentes = { R(6308, "Bagre Bigode-eriçado Cru", 1) },
            dica = "Receita: Catherine Leland, Ventobravo.",
        },
        {
            tipo = "treinar", max = 225, nivel = 20, de = 125, ate = 150,
            titulo = "Livro: Culinária Especialista",
            dica = "Compre e leia o Expert Cookbook. Abra o guia da missão para os detalhes.",
            guia = {
                tipo = "livro",
                nome = "Expert Cookbook",
                item = 16072,
                requisitos = { "Nível 20", "Culinária 125" },
                npcs = {
                    { nome = "Shandrina", local_ = "Lago Mystral, Vale Gris", mapa = 1440, x = 0.496, y = 0.670, faccao = "Alliance" },
                    { nome = "Wulan", local_ = "Vila Shadowprey, Desolação", mapa = 1443, x = 0.262, y = 0.698, faccao = "Horde" },
                },
                passos = {
                    "Chegue a 125 de skill e nível 20.",
                    "Compre o Expert Cookbook com a vendedora (ou no leilão, o livro é negociável).",
                    "Clique com o botão direito no livro para ler. Sua skill máxima sobe para 225.",
                },
                dicas = {
                    "Confira o leilão antes de viajar: às vezes sai mais barato do que a viagem.",
                },
            },
        },
        {
            tipo = "craftar", de = 150, ate = 175, qtd = 49,
            titulo = "Bagre Bigode-eriçado",
            receita = { id = 4593, nome = "Bagre Bigode-eriçado" },
            reagentes = { R(6308, "Bagre Bigode-eriçado Cru", 1) },
        },
        {
            tipo = "craftar", de = 175, ate = 225, qtd = 136,
            titulo = "Bacalhau Escama-de-rocha",
            receita = { id = 4594, nome = "Bacalhau Escama-de-rocha" },
            reagentes = { R(6362, "Bacalhau Escama-de-rocha Cru", 1) },
            dica = "Receita: Heldan Galesong, Costa Negra.",
        },
        {
            tipo = "treinar", max = 300, nivel = 35, de = 225, ate = 225,
            titulo = "Missão: Clamlette Surprise (Artesão)",
            dica = "Leve 12 Ovos Gigantes, 10 Carnes de Molusco Picante e 20 Queijos Alterac. Abra o guia da missão.",
            guia = {
                tipo = "missao",
                nome = "Clamlette Surprise",
                requisitos = { "Nível 35", "Culinária 225" },
                npcs = {
                    { nome = "Dirge Quikcleave", local_ = "Estalagem de Gadgetzan, Tanaris", mapa = 1446, x = 0.526, y = 0.281, faccao = "todos" },
                },
                itens = {
                    { id = 12207, nome = "Ovo Gigante", qtd = 12, onde = "Corujaferas nas Terras Agrestes ou rocas em Tanaris (ou leilão)" },
                    { id = 7974, nome = "Carne de Molusco Picante", qtd = 10, onde = "Moluscos Boca-grande, de criaturas aquáticas de Tanaris e Azshara (ou leilão)" },
                    { id = 8932, nome = "Queijo Alterac", qtd = 20, onde = "Ben Trias, loja de queijos de Ventobravo (66.4, 73.7)" },
                },
                passos = {
                    "Junte os três itens ANTES de ir a Gadgetzan, para não precisar voltar.",
                    "Compre os 20 Queijos Alterac em Ventobravo (Ben Trias).",
                    "Consiga os Ovos Gigantes e a Carne de Molusco (caçando ou no leilão).",
                    "Vá até a estalagem de Gadgetzan, fale com Dirge Quikcleave e aceite Clamlette Surprise.",
                    "Entregue os itens: ele ensina Culinária Artesão (até 300) na hora.",
                    "Aproveite e compre as receitas do Gikkix em Gadgetzan, usadas na reta final.",
                },
                dicas = {
                    "Os Moluscos Boca-grande são itens que você abre: nem todos têm Carne de Molusco Picante, junte alguns a mais.",
                    "Ovos Gigantes e Carne de Molusco aparecem bastante no leilão: use o Guia de itens (lupa) para ver o preço.",
                },
            },
        },
        {
            tipo = "craftar", de = 225, ate = 243, qtd = 42,
            titulo = "Truta Cabeça-de-mitrilo",
            receita = { id = 8364, nome = "Truta Cabeça-de-mitrilo" },
            reagentes = { R(8365, "Truta Cabeça-de-mitrilo Crua", 1) },
            dica = "Receita: Heldan Galesong, Costa Negra.",
        },
        {
            tipo = "craftar", de = 243, ate = 300, qtd = 102,
            titulo = "Rabo-amarelo Pintado",
            receita = { id = 6887, nome = "Rabo-amarelo Pintado" },
            reagentes = { R(4603, "Rabo-amarelo Pintado Cru", 1) },
            dica = "Receita: Gikkix, Tanaris.",
        },
    },
})
