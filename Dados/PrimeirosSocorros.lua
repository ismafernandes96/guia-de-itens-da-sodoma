-- Rota de Primeiros Socorros 1-300 (WoW Forever) - profissão secundária
-- Fontes: rota do Forever (timesaver.gg, nov/2026); livro, missão e treinadores (icy-veins.com).
-- Especialista = livro "Expert First Aid - Under Wraps". Artesão = missão "Triage".

local ADDON, GPS = ...

local function T(nome, mapa, x, y, f, ate)
    local faccao = (f == "A" and "Alliance") or (f == "H" and "Horde") or "todos"
    return { nome = nome, mapa = mapa, x = x / 100, y = y / 100, faccao = faccao, ate = ate }
end
local function R(id, nome, qtd) return { id = id, nome = nome, qtd = qtd } end

local LINHO, LA, SEDA, MAGICO, RUNAS = 2589, 2592, 4306, 4338, 14047

GPS:RegistrarProfissao({
    chave = "socorros",
    nome = "Primeiros Socorros",
    curto = "Socorros",
    secundaria = true,
    skillLine = 129,
    icone = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
    nomes = { "Primeiros Socorros", "First Aid" },

    treinadores = {
        T("Shaina Fuller", 1453, 53.0, 44.7, "A", 150),
        T("Nissa Firestone", 1455, 54.8, 58.6, "A", 150),
        T("Dannelor", 1457, 51.6, 12.6, "A", 150),
        T("Michelle Belle", 1429, 43.4, 65.6, "A", 150),
        T("Thamner Pol", 1426, 47.2, 52.6, "A", 150),
        T("Byancie", 1438, 55.2, 56.8, "A", 150),
        T("Fremal Doohickey", 1437, 10.8, 61.2, "A", 150),
        T("Angelique Butler", 1416, 17.2, 61.0, "A", 150),
        T("Arnok", 1454, 34.0, 84.4, "H", 150),
        T("Mary Edras", 1458, 73.6, 55.6, "H", 150),
        T("Pand Stonebinder", 1456, 29.6, 21.4, "H", 150),
        T("Rawrk", 1411, 54.0, 42.0, "H", 150),
        T("Nurse Neela", 1420, 61.8, 52.8, "H", 150),
        T("Vira Younghoof", 1412, 46.1, 64.0, "H", 150),
    },

    etapas = {
        {
            tipo = "treinar", max = 75, nivel = 1,
            titulo = "Aprenda Primeiros Socorros (Aprendiz)",
            dica = "Qualquer treinador de Primeiros Socorros ensina. Junte o tecido que cai de humanoides.",
        },
        {
            tipo = "craftar", de = 1, ate = 48, qtd = 56,
            titulo = "Atadura de Linho",
            receita = { id = 1251, nome = "Atadura de Linho" },
            reagentes = { R(LINHO, "Tecido de Linho", 1) },
        },
        {
            tipo = "craftar", de = 48, ate = 75, qtd = 47,
            titulo = "Atadura de Linho Grossa",
            receita = { id = 2581, nome = "Atadura de Linho Grossa" },
            reagentes = { R(LINHO, "Tecido de Linho", 2) },
            dica = "Receita no treinador (skill 40).",
        },
        {
            tipo = "treinar", max = 150, nivel = 10,
            titulo = "Treine Primeiros Socorros (Artífice)",
            dica = "Requer skill 50 e nível 10.",
        },
        {
            tipo = "craftar", de = 75, ate = 87, qtd = 21,
            titulo = "Atadura de Linho Grossa",
            receita = { id = 2581, nome = "Atadura de Linho Grossa" },
            reagentes = { R(LINHO, "Tecido de Linho", 2) },
        },
        {
            tipo = "craftar", de = 87, ate = 125, qtd = 64,
            titulo = "Atadura de Lã",
            receita = { id = 3530, nome = "Atadura de Lã" },
            reagentes = { R(LA, "Tecido de Lã", 1) },
            dica = "Receita no treinador (skill 80).",
        },
        {
            tipo = "craftar", de = 125, ate = 131, qtd = 8,
            titulo = "Atadura de Lã Grossa",
            receita = { id = 3531, nome = "Atadura de Lã Grossa" },
            reagentes = { R(LA, "Tecido de Lã", 2) },
        },
        {
            tipo = "craftar", de = 131, ate = 135, qtd = 5,
            titulo = "Antiveneno Forte",
            receita = { id = 6453, nome = "Antiveneno Forte" },
            reagentes = { R(1475, "Bolsa de Veneno Grande", 1) },
            dica = "O molde vem do leilão. Se estiver caro, pule direto para a Poção de Cura.",
        },
        {
            tipo = "craftar", de = 135, ate = 150, qtd = 19,
            titulo = "Poção de Cura",
            receita = { id = 929, nome = "Poção de Cura" },
            reagentes = { R(3372, "Frasco com Chumbo", 1), R(2678, "Especiarias Picantes", 1), R(2453, "Ervacontusa", 1) },
            dica = "No Forever as poções de cura passaram da Alquimia para Primeiros Socorros.",
        },
        {
            tipo = "treinar", max = 225, nivel = 1, de = 125, ate = 150,
            titulo = "Livro: Primeiros Socorros Especialista",
            dica = "Compre e leia o livro \"Expert First Aid - Under Wraps\". Abra o guia da missão para os detalhes.",
            guia = {
                tipo = "livro",
                nome = "Expert First Aid - Under Wraps",
                item = 16084,
                requisitos = { "Primeiros Socorros 125" },
                npcs = {
                    { nome = "Deneb Walker", local_ = "Fortaleza de Stromgarde, Planalto Arathi", mapa = 1417, x = 0.270, y = 0.588, faccao = "Alliance" },
                    { nome = "Balai Lok'Wein", local_ = "Vila Brackenwall, Pântano Dustwallow", mapa = 1445, x = 0.364, y = 0.304, faccao = "Horde" },
                },
                passos = {
                    "Chegue a 125 de skill antes de viajar (o livro só pode ser lido a partir daí).",
                    "Vá até o vendedor e compre o livro. Ele também vende os manuais de Atadura de Seda Grossa e Atadura de Tecido Mágico: compre já, você vai precisar deles depois.",
                    "Clique com o botão direito no livro para ler. Sua skill máxima sobe para 225.",
                },
                dicas = {
                    "Stromgarde tem inimigos de nível 30 ou mais perto da entrada. Entre pelo lado do vendedor e evite puxar grupos.",
                    "O livro pode ser vendido e comprado no leilão: confira antes de viajar.",
                },
            },
        },
        {
            tipo = "craftar", de = 150, ate = 190, qtd = 65,
            titulo = "Atadura de Seda",
            receita = { id = 6450, nome = "Atadura de Seda" },
            reagentes = { R(SEDA, "Tecido de Seda", 1) },
        },
        {
            tipo = "craftar", de = 190, ate = 210, qtd = 31,
            titulo = "Atadura de Seda Grossa",
            receita = { id = 6451, nome = "Atadura de Seda Grossa" },
            reagentes = { R(SEDA, "Tecido de Seda", 2) },
            dica = "Manual vendido pelo Deneb Walker (Planalto Arathi).",
        },
        {
            tipo = "craftar", de = 210, ate = 225, qtd = 23,
            titulo = "Atadura de Tecido Mágico",
            receita = { id = 8544, nome = "Atadura de Tecido Mágico" },
            reagentes = { R(MAGICO, "Tecido Mágico", 1) },
            dica = "Manual vendido pelo Deneb Walker (Planalto Arathi).",
        },
        {
            tipo = "treinar", max = 300, nivel = 35, de = 225, ate = 225,
            titulo = "Missão: Triage (Artesão)",
            dica = "Salve 15 pacientes antes que 6 morram. Abra o guia da missão: tem macro e dicas.",
            guia = {
                tipo = "missao",
                nome = "Triage",
                requisitos = { "Nível 35", "Primeiros Socorros 225" },
                npcs = {
                    { nome = "Doctor Gustaf VanHowzen", local_ = "Cidadela de Theramore, Pântano Dustwallow", mapa = 1445, x = 0.676, y = 0.488, faccao = "Alliance" },
                    { nome = "Doctor Gregory Victor", local_ = "Hammerfall, Planalto Arathi", mapa = 1417, x = 0.734, y = 0.368, faccao = "Horde" },
                },
                prequest = {
                    { nome = "Alliance Trauma (opcional)", local_ = "Nissa Firestone, Grande Forja de Altaforja", mapa = 1455, x = 0.548, y = 0.586, faccao = "Alliance" },
                    { nome = "Horde Trauma (opcional)", local_ = "Arnok, Vale dos Espíritos de Orgrimmar", mapa = 1454, x = 0.340, y = 0.844, faccao = "Horde" },
                },
                passos = {
                    "Fale com o doutor e aceite Triage. Ele te dá as Ataduras de Triagem: não precisa levar as suas.",
                    "Coloque a Atadura de Triagem na barra de ações e fique entre as camas, onde alcança todas rápido.",
                    "Ligue as placas de nome de aliados (Shift+V) para ver e clicar nos pacientes com facilidade.",
                    "Cuide primeiro dos Criticamente Feridos (morrem mais rápido), depois dos Gravemente Feridos e por último dos Feridos.",
                    "Espere cada atadura terminar antes da próxima e já escolha o próximo paciente enquanto a atual termina.",
                    "Ao salvar 15 pacientes, volte ao doutor e entregue. Ele ensina Primeiros Socorros Artesão (até 300).",
                    "Se 6 morrerem você falha: é só aceitar de novo e repetir.",
                },
                dicas = {
                    "Macro que ajuda muito (crie com /macro):  /target Critically  e na linha de baixo  /use Triage Bandage. Faça outras iguais para Badly e Injured.",
                    "Jogadores costumam ficar entre os colchonetes 5 e 6, de frente para o doutor: dá para alcançar todos.",
                    "Se outra pessoa estiver fazendo a missão, espere ela terminar: o doutor pode não oferecer a missão nesse momento.",
                    "Não ataque nada e não se mova muito: movimento cancela a atadura.",
                },
            },
        },
        {
            tipo = "craftar", de = 225, ate = 247, qtd = 34,
            titulo = "Atadura de Tecido Mágico",
            receita = { id = 8544, nome = "Atadura de Tecido Mágico" },
            reagentes = { R(MAGICO, "Tecido Mágico", 1) },
        },
        {
            tipo = "craftar", de = 247, ate = 260, qtd = 17,
            titulo = "Atadura de Tecido Mágico Grossa",
            receita = { id = 8545, nome = "Atadura de Tecido Mágico Grossa" },
            reagentes = { R(MAGICO, "Tecido Mágico", 2) },
            dica = "Ensinada pelo doutor da missão Triage.",
        },
        {
            tipo = "craftar", de = 260, ate = 297, qtd = 57,
            titulo = "Atadura de Tecido de Runas",
            receita = { id = 14529, nome = "Atadura de Tecido de Runas" },
            reagentes = { R(RUNAS, "Tecido de Runas", 1) },
            dica = "Ensinada pelo doutor da missão Triage.",
        },
        {
            tipo = "craftar", de = 297, ate = 300, qtd = 4,
            titulo = "Atadura de Tecido de Runas Grossa",
            receita = { id = 14530, nome = "Atadura de Tecido de Runas Grossa" },
            reagentes = { R(RUNAS, "Tecido de Runas", 2) },
        },
    },
})
