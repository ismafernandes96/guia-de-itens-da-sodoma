-- Materiais de todas as profissões (para o Guia de itens e os avisos de saque)
-- Diz quais profissões usam cada material, mesmo as que você não escolheu,
-- e a categoria (como nas categorias da Casa de Leilões).
-- Os nomes aqui são só reserva: o jogo mostra o nome oficial pelo ID do item.

local ADDON, GPS = ...

local ALF, COU, FER, ENG = "Alfaiataria", "Couraria", "Ferraria", "Engenharia"
local ALQ, ENC, CUL, PS = "Alquimia", "Encantamento", "Culinária", "Primeiros Socorros"

local M = {}
local function add(categoria, usos, nota, lista)
    for _, item in ipairs(lista) do
        M[item[1]] = { nome = item[2], usos = usos, nota = nota, cat = categoria }
    end
end

-- Tecidos (caem de humanoides)
add("Tecido", { ALF, PS }, "Tecido cai de inimigos humanoides. Alfaiates e quem faz bandagens compram bastante.", {
    { 2589, "Tecido de Linho" }, { 2592, "Tecido de Lã" }, { 4306, "Tecido de Seda" },
    { 4338, "Tecido Mágico" }, { 14047, "Tecido de Runas" },
})
add("Tecido", { ALF }, "Tecido raro, usado em peças de alfaiataria de nível alto.", {
    { 14256, "Tecido Vil" },
})
add("Tecido", { ALF }, "Rolo de tecido: feito por alfaiates a partir do tecido.", {
    { 2996, "Rolo de Linho" }, { 2997, "Rolo de Lã" }, { 4305, "Rolo de Seda" },
    { 4339, "Rolo de Tecido Mágico" }, { 14048, "Rolo de Tecido de Runas" },
})

-- Couros e peles (Esfolamento)
add("Couro e pele", { COU, ALF, ENG }, "Vem do Esfolamento. Couraria é quem mais usa.", {
    { 2934, "Retalho de Couro Arruinado" }, { 2318, "Couro Leve" }, { 2319, "Couro Médio" },
    { 4234, "Couro Pesado" }, { 4304, "Couro Grosso" }, { 8170, "Couro Robusto" },
})
add("Couro e pele", { COU }, "Pele curtida vira couro em Couraria.", {
    { 783, "Pele Leve" }, { 4232, "Pele Média" }, { 4235, "Pele Pesada" },
    { 8169, "Pele Grossa" }, { 8171, "Pele Robusta" },
})

-- Encantamento (desencantar itens)
add("Encantamento", { ENC }, "Material de Encantamento: sai ao desencantar itens verdes, azuis e roxos.", {
    { 10940, "Pó Estranho" }, { 11083, "Pó da Alma" }, { 11137, "Pó da Visão" },
    { 11176, "Pó do Sonho" }, { 16204, "Pó da Ilusão" },
    { 10938, "Essência Mágica Menor" }, { 10939, "Essência Mágica Maior" },
    { 10998, "Essência Astral Menor" }, { 11082, "Essência Astral Maior" },
    { 11134, "Essência Mística Menor" }, { 11135, "Essência Mística Maior" },
    { 11174, "Essência Inferior Menor" }, { 11175, "Essência Inferior Maior" },
    { 16202, "Essência Eterna Menor" }, { 16203, "Essência Eterna Maior" },
    { 10978, "Fragmento Cintilante Pequeno" }, { 11084, "Fragmento Cintilante Grande" },
    { 11138, "Fragmento Brilhante Pequeno" }, { 11139, "Fragmento Brilhante Grande" },
    { 11177, "Fragmento Radiante Pequeno" }, { 11178, "Fragmento Radiante Grande" },
    { 14343, "Fragmento Fulgurante Pequeno" }, { 14344, "Fragmento Fulgurante Grande" },
})

-- Elementais
add("Elemental", { ALQ, FER, COU, ALF, ENG }, "Elemental: usado por várias profissões em receitas de nível médio e alto.", {
    { 7067, "Terra Elemental" }, { 7068, "Fogo Elemental" }, { 7069, "Ar Elemental" }, { 7070, "Água Elemental" },
    { 7077, "Coração de Fogo" }, { 7075, "Núcleo da Terra" }, { 7081, "Sopro do Vento" }, { 7079, "Globo de Água" },
    { 7078, "Essência do Fogo" }, { 7076, "Essência da Terra" }, { 7082, "Essência do Ar" }, { 7080, "Essência da Água" },
    { 12808, "Essência da Morte-vida" }, { 12803, "Essência Viva" },
})

-- Gemas e pérolas
add("Gema", { FER, ENG, COU, ALF }, "Gema: sai da Mineração (às vezes) ou de inimigos. Usada em receitas de várias profissões.", {
    { 774, "Malaquita" }, { 818, "Olho-de-tigre" }, { 1210, "Gema das Sombras" }, { 1705, "Pedra-da-lua Menor" },
    { 1206, "Ágata Musgo" }, { 1529, "Jade" }, { 3864, "Citrino" }, { 7909, "Água-marinha" },
    { 7910, "Rubi-estrela" }, { 12361, "Safira Azul" }, { 12799, "Opala Grande" },
    { 12800, "Diamante Azerothiano" }, { 12364, "Esmeralda Enorme" }, { 12363, "Cristal Arcano" },
    { 5498, "Pérola Lustrosa Pequena" }, { 5500, "Pérola Iridescente" },
})

-- Pedras e barras (Mineração)
add("Metal e Pedra", { FER, ENG }, "Pedra da Mineração: vira pedras de afiar e de amolar (Ferraria) e explosivos (Engenharia).", {
    { 2835, "Pedra Bruta" }, { 2836, "Pedra Grosseira" }, { 2838, "Pedra Pesada" },
    { 7912, "Pedra Sólida" }, { 12365, "Pedra Densa" },
})
add("Metal e Pedra", { FER, ENG, COU, ALF }, "Barra de metal: feita na Fundição a partir do minério.", {
    { 2840, "Barra de Cobre" }, { 3576, "Barra de Estanho" }, { 2841, "Barra de Bronze" }, { 2842, "Barra de Prata" },
    { 3575, "Barra de Ferro" }, { 3577, "Barra de Ouro" }, { 3859, "Barra de Aço" }, { 3860, "Barra de Mitrilo" },
    { 6037, "Barra de Veraprata" }, { 12359, "Barra de Tório" }, { 11371, "Barra de Ferro Negro" },
})

-- Alquimia
add("Alquimia", { ALQ }, "Frasco para poções: compre no vendedor de suprimentos de Alquimia.", {
    { 3371, "Frasco Vazio" }, { 3372, "Frasco com Chumbo" }, { 8925, "Frasco de Cristal" },
})

-- Culinária (peixes e ingredientes das rotas e da missão Clamlette Surprise)
add("Culinária", { CUL }, "Ingrediente de Culinária: vira comida que cura e dá bônus (no Forever, também +5% de XP em kills).", {
    { 6291, "Cavala Escamosa Crua" }, { 6289, "Pargo-da-lama Mandíbula-longa Cru" }, { 6308, "Bagre Bigode-eriçado Cru" },
    { 6362, "Bacalhau Escama-de-rocha Cru" }, { 8365, "Truta Cabeça-de-mitrilo Crua" }, { 4603, "Rabo-amarelo Pintado Cru" },
    { 5465, "Perna de Aranha Pequena" }, { 2678, "Especiarias Picantes" },
})
add("Culinária", { CUL }, "Item da missão Clamlette Surprise, que libera Culinária Artesão.", {
    { 12207, "Ovo Gigante" }, { 7974, "Carne de Molusco Picante" }, { 8932, "Queijo Alterac" },
})
add("Outros", { PS }, "Usado em Primeiros Socorros para fazer Antiveneno Forte.", {
    { 1475, "Bolsa de Veneno Grande" },
})

-- Ervas e minérios das rotas: quem coleta e quem usa
for _, item in ipairs({
    2447, 765, 2449, 785, 2450, 3820, 2453, 3355, 3369, 3356, 3357, 3818, 3821, 3358, 3819, 4625,
    8831, 8836, 8838, 8839, 8845, 8846, 13464, 13463, 13465, 13466, 13467,
}) do
    M[item] = M[item] or { usos = { ALQ }, nota = "Erva do Herborismo: a Alquimia transforma em poções e elixires.", cat = "Erva" }
end
for _, item in ipairs({ 2770, 2771, 2775, 2772, 2776, 3858, 7911, 11370, 10620 }) do
    M[item] = M[item] or { usos = { FER, ENG }, nota = "Minério da Mineração: precisa ser fundido em barra antes de usar.", cat = "Metal e Pedra" }
end

GPS.MATERIAIS = M
