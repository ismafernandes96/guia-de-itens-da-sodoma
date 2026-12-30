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
    { 3575, "Barra de Ferro" }, { 3577, "Barra de Ouro" }, { 3859, "Barra de Aço" }, { 3860, "Barra de Mitril" },
    { 6037, "Barra de Veraprata" }, { 12359, "Barra de Tório" }, { 11371, "Barra de Ferro Negro" },
})

-- Alquimia
add("Alquimia", { ALQ }, "Frasco para poções: compre no vendedor de suprimentos de Alquimia.", {
    { 3371, "Frasco Vazio" }, { 3372, "Frasco com Chumbo" }, { 8925, "Frasco de Cristal" },
})

-- Culinária (peixes e ingredientes das rotas e da missão Clamlette Surprise)
add("Culinária", { CUL }, "Ingrediente de Culinária: vira comida que cura e dá bônus (no Forever, também +5% de XP em kills).", {
    { 6303, "Cavala Escamosa Crua" }, { 6291, "Raw Brilliant Smallfish" }, { 6289, "Pargo-da-lama Mandíbula-longa Cru" }, { 6308, "Bagre Bigode-eriçado Cru" },
    { 6362, "Bacalhau Escama-de-rocha Cru" }, { 8365, "Truta Cabeça-de-mitril Crua" }, { 4603, "Rabo-amarelo Pintado Cru" },
    { 5465, "Perna de Aranha Pequena" }, { 2678, "Mild Spices" }, { 2692, "Especiarias Picantes" },
})
add("Culinária", { CUL }, "Item da missão Clamlette Surprise, que libera Culinária Artesão.", {
    { 12207, "Ovo Gigante" }, { 7974, "Carne de Molusco Picante" }, { 8932, "Queijo Alterac" },
})
add("Outros", { PS }, "Usado em Primeiros Socorros para fazer Antiveneno Forte.", {
    { 1288, "Bolsa de Veneno Grande" },
})
add("Outros", { PS }, "Usado em Primeiros Socorros para fazer Antiveneno.", {
    { 1475, "Small Venom Sac" },
})

-- Ervas e minérios das rotas: quem coleta e quem usa
for _, item in ipairs({
    2447, 765, 2449, 785, 2450, 3820, 2453, 3355, 3369, 3356, 3357, 3818, 3821, 3358, 3819, 4625,
    8831, 8836, 8838, 8839, 8845, 8846, 13464, 13463, 13465, 13466, 13467,
}) do
    M[item] = M[item] or { usos = { ALQ }, nota = "Erva do Herborismo: a Alquimia transforma em poções e elixires.", cat = "Erva" }
end
for _, item in ipairs({ 2770, 2771, 2775, 2772, 2776, 3858, 7911, 11370, 10620, 248815 }) do
    M[item] = M[item] or { usos = { FER, ENG }, nota = "Minério da Mineração: precisa ser fundido em barra antes de usar.", cat = "Metal e Pedra" }
end

-- Materiais que faltavam: os novos do Forever e os que as receitas de hoje usam (base de 24/12/2026).
-- Nome em inglês, como aparece no jogo. Sem categoria = o jogo diz qual é.
for _, i in ipairs({
    { 247786, "Mote of Magic", { ENC }, "Encantamento", "Material novo do Forever. Feito por Encantamento." },
    { 248819, "Fel Crystal", { ENC, ALQ }, nil, "Material novo do Forever. Sai às vezes ao coletar: Heavy Thorium Vein." },
    { 248820, "Torbernite", { ENC, FER }, nil, "Material novo do Forever. Sai às vezes ao coletar: Heavy Thorium Vein." },
    { 248821, "Demonsage", { ALQ }, "Erva", "Material novo do Forever. Coletada direto no mundo." },
    { 248822, "Death Lotus", { ALQ, ENC, ENG, FER }, "Erva", "Material novo do Forever. Sai às vezes ao coletar: Dreamfoil, Mountain Silversage, Demonsage, Marefoil." },
    { 248823, "Marefoil", { ALQ }, "Erva", "Material novo do Forever. Coletada direto no mundo." },
    { 248824, "Fel Hide", { COU }, "Couro e pele", "Material novo do Forever. Vem do Esfolamento." },
    { 248825, "Fel Leather", { COU }, "Couro e pele", "Material novo do Forever. Vem do Esfolamento." },
    { 249274, "Stranglevine", { ALQ, ENC }, "Erva", "Material novo do Forever. Sai às vezes ao coletar: Sungrass, Blindweed, Ghost Mushroom, Gromsblood." },
    { 249391, "Pyrite", { ALF, ENC, ALQ, ENG }, "Metal e Pedra", "Material novo do Forever. Sai às vezes ao coletar: Incendicite Mineral Vein, Copper Vein, Tin Vein, Silver Vein." },
    { 249399, "Frilled Lichen", { ALQ, ENC }, "Erva", "Material novo do Forever. Sai às vezes ao coletar: Earthroot, Briarthorn, Bruiseweed, Wild Steelbloom." },
    { 249409, "Cerulean Dye", { ALF, ENC, COU, ENG }, "Alquimia", "Material novo do Forever. Feito por Alquimia." },
    { 249410, "Sulfuric Acid", { FER, COU, ENC, ENG }, "Alquimia", "Material novo do Forever. Feito por Alquimia." },
    { 249424, "Rosecap", { ALQ, ENC }, "Erva", "Material novo do Forever. Sai às vezes ao coletar: Liferoot, Fadeleaf, Khadgar's Whisker, Wintersbite." },
    { 249425, "Bauxite", { ENC, ENG }, "Metal e Pedra", "Material novo do Forever. Sai às vezes ao coletar: Gold Vein, Mithril Deposit, Indurium Mineral Vein, Ooze Covered Gold Vein." },
    { 249426, "Pitchblende", { ENG }, "Metal e Pedra", "Material novo do Forever. Sai às vezes ao coletar: Small Thorium Vein, Truesilver Deposit, Ooze Covered Truesilver Deposit, Ooze Covered Thorium Vein." },
    { 249427, "Pristine Leather", { COU, FER, ALF }, "Couro e pele", "Material novo do Forever. Vem do Esfolamento." },
    { 249428, "Pristine Hide", { COU, ALF, ENG }, "Couro e pele", "Material novo do Forever. Vem do Esfolamento." },
    { 249429, "Pristine Scale", { COU, ENG, ALF }, "Couro e pele", "Material novo do Forever. Vem do Esfolamento." },
    { 249430, "Magenta Dye", { ALF, ENC, ENG }, "Alquimia", "Material novo do Forever. Feito por Alquimia." },
    { 249431, "Viridian Dye", { ALF, ENC, ENG }, "Alquimia", "Material novo do Forever. Feito por Alquimia." },
    { 249432, "Sandpaper", { FER, ENC, ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 249726, "Azerothium Bar", { FER, ENG, ENC }, "Metal e Pedra", "Material novo do Forever. Barra de metal, usada quase só pela Ferraria." },
    { 251290, "Legionite Bar", { FER, ENG }, "Metal e Pedra", "Material novo do Forever. Feito por Alquimia." },
    { 251291, "Heavy Thorium Bar", { FER, ENG, ALQ }, "Metal e Pedra", "Material novo do Forever. Barra de metal, usada quase só pela Ferraria." },
    { 251524, "Whimsyfin", { CUL }, nil, "Material novo do Forever. Vem da Pesca." },
    { 255007, "Golem Isospring", { ENG }, nil, "Material novo do Forever." },
    { 255645, "Swollen Venom Sac", { PS }, nil, "Material novo do Forever." },
    { 260784, "SAF-T Tabs", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260794, "EZ-Thro Wrap", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260796, "No Slip SAF-T Padding", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260799, "SAF-T Bell", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260801, "EZ-Thro Fireproof Fuse", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260804, "SAF-T Casing", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260808, "EZ-Thro Tru-Trigger", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260813, "SAF-T Tube", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 260815, "EZ-Thro Shell", { ENG }, nil, "Material novo do Forever. Feito por Engenharia." },
    { 272941, "Thick Logs", { CUL }, nil, "Material novo do Forever." },
    { 274030, "Malleable Essence of Nature", { COU, FER, ALF, ENC, ENG }, "Encantamento", "Material novo do Forever: vinha de desencantar itens de raide (o jogo mudou isso em 11/12)." },
    { 730, "Murloc Eye", { ALQ, CUL }, nil, nil },
    { 1468, "Murloc Fin", { CUL, PS }, nil, nil },
    { 2452, "Swiftthistle", { ALQ, CUL }, "Erva", "Sai às vezes ao coletar: Mageroyal, Briarthorn, Alterac Granite, Tattered Chest." },
    { 3174, "Spider Ichor", { CUL, PS }, nil, nil },
    { 3182, "Spider's Silk", { ALF, COU }, nil, nil },
    { 3470, "Rough Grinding Stone", { FER }, nil, "Feito por Ferraria." },
    { 3478, "Coarse Grinding Stone", { FER }, nil, "Feito por Ferraria." },
    { 3486, "Heavy Grinding Stone", { FER }, nil, "Feito por Ferraria." },
    { 3730, "Big Bear Meat", { CUL }, nil, nil },
    { 4231, "Cured Light Hide", { COU }, nil, "Feito por Couraria." },
    { 4233, "Cured Medium Hide", { COU }, nil, "Feito por Couraria." },
    { 4236, "Cured Heavy Hide", { COU }, nil, "Feito por Couraria." },
    { 4337, "Thick Spider's Silk", { ALF, ENG, COU }, nil, nil },
    { 4359, "Handful of Copper Bolts", { ENG }, nil, "Feito por Engenharia." },
    { 4375, "Whirring Bronze Gizmo", { ENG }, nil, "Feito por Engenharia." },
    { 4377, "Heavy Blasting Powder", { ENG }, nil, "Feito por Engenharia." },
    { 4387, "Iron Strut", { ENG }, nil, "Feito por Engenharia." },
    { 4402, "Small Flame Sac", { CUL, ALQ, ENG }, nil, nil },
    { 4461, "Raptor Hide", { COU }, nil, nil },
    { 5471, "Stag Meat", { CUL }, nil, nil },
    { 5635, "Sharp Claw", { FER, ALQ }, nil, nil },
    { 5637, "Large Fang", { FER, COU, ALQ, CUL, ENC }, nil, nil },
    { 5784, "Slimy Murloc Scale", { COU }, nil, nil },
    { 6370, "Blackmouth Oil", { ALQ, ENC }, nil, "Feito por Alquimia." },
    { 6371, "Fire Oil", { ALF, ALQ, ENC }, nil, "Feito por Alquimia." },
    { 6470, "Deviate Scale", { COU }, nil, nil },
    { 6889, "Small Egg", { CUL }, nil, nil },
    { 7071, "Iron Buckle", { COU, ALF, FER }, nil, "Feito por Ferraria." },
    { 7191, "Fused Wiring", { ENG }, nil, nil },
    { 7286, "Black Whelp Scale", { COU }, nil, nil },
    { 7392, "Green Whelp Scale", { COU, ENC }, nil, nil },
    { 7966, "Solid Grinding Stone", { FER }, nil, "Feito por Ferraria." },
    { 7971, "Black Pearl", { FER, ALF, COU, ENC }, nil, "Sai às vezes ao coletar: Solid Chest, Alliance Strongbox, Horde Chest, Alliance Chest." },
    { 7972, "Ichor of Undeath", { ALQ, FER, ENC, ENG, ALF }, nil, nil },
    { 8146, "Wicked Claw", { FER, CUL, COU }, nil, "Sai às vezes ao coletar: Solid Chest, Alliance Strongbox, Horde Chest, Alliance Chest." },
    { 8150, "Deeprock Salt", { CUL, ENG, COU }, nil, nil },
    { 8151, "Flask of Mojo", { ENG, COU }, nil, "Sai às vezes ao coletar: Witch Doctor's Chest." },
    { 8153, "Wildvine", { COU, ALF, ALQ, FER, ENC, ENG }, "Erva", "Sai às vezes ao coletar: Purple Lotus." },
    { 8154, "Scorpid Scale", { COU }, nil, nil },
    { 8167, "Turtle Scale", { COU }, nil, nil },
    { 8172, "Cured Thick Hide", { COU }, nil, "Feito por Couraria." },
    { 9060, "Inlaid Mithril Cylinder", { ENG }, nil, "Feito por Ferraria." },
    { 9061, "Goblin Rocket Fuel", { ENG, CUL }, nil, "Feito por Alquimia." },
    { 9210, "Ghost Dye", { ALF }, nil, "Feito por Alquimia." },
    { 10285, "Shadow Silk", { ALF, ENG }, nil, nil },
    { 10286, "Heart of the Wild", { ALF, ALQ, ENG }, nil, nil },
    { 10505, "Solid Blasting Powder", { ENG }, nil, "Feito por Engenharia." },
    { 10558, "Gold Power Core", { ENG }, nil, "Feito por Engenharia." },
    { 10559, "Mithril Tube", { ENG }, nil, "Feito por Engenharia." },
    { 10560, "Unstable Trigger", { ENG }, nil, "Feito por Engenharia." },
    { 10561, "Mithril Casing", { ENG }, nil, "Feito por Engenharia." },
    { 11382, "Blood of the Mountain", { FER, ENC }, nil, "Sai às vezes ao coletar: Dark Iron Deposit." },
    { 11754, "Black Diamond", { FER, ENC, COU }, nil, "Sai às vezes ao coletar: Dark Iron Deposit." },
    { 12037, "Mystery Meat", { CUL }, nil, nil },
    { 12184, "Raptor Flesh", { CUL }, nil, nil },
    { 12360, "Arcanite Bar", { FER, ENG, ALF }, nil, "Feito por Alquimia." },
    { 12644, "Dense Grinding Stone", { FER }, nil, "Feito por Ferraria." },
    { 12655, "Enchanted Thorium Bar", { FER, ENG }, nil, "Feito por Encantamento." },
    { 12804, "Powerful Mojo", { COU, FER, ENG, ALF, ALQ }, nil, nil },
    { 12809, "Guardian Stone", { COU, FER, ALF, ENC }, nil, nil },
    { 12810, "Enchanted Leather", { COU, FER, ALF, ENG }, nil, "Feito por Encantamento." },
    { 12811, "Righteous Orb", { FER, ENC, ALF }, nil, nil },
    { 13423, "Stonescale Oil", { ALQ, COU }, nil, "Feito por Alquimia." },
    { 13468, "Black Lotus", { ALQ, ENC, ALF }, "Erva", "Coletada direto no mundo." },
    { 13926, "Golden Pearl", { ALF, FER, ENC }, nil, nil },
    { 14227, "Ironweb Spider Silk", { ALF, COU, ENG }, nil, nil },
    { 14342, "Mooncloth", { ALF, COU }, nil, "Feito por Alfaiataria." },
    { 15407, "Cured Rugged Hide", { COU, ENC, ENG }, nil, "Feito por Couraria." },
    { 15408, "Heavy Scorpid Scale", { COU }, nil, nil },
    { 15410, "Scale of Onyxia", { COU, ALQ }, nil, nil },
    { 15412, "Green Dragonscale", { COU }, nil, nil },
    { 15414, "Red Dragonscale", { COU }, nil, nil },
    { 15415, "Blue Dragonscale", { COU }, nil, nil },
    { 15416, "Black Dragonscale", { COU }, nil, nil },
    { 15417, "Devilsaur Leather", { COU, FER }, nil, nil },
    { 15419, "Warbear Leather", { COU }, nil, nil },
    { 15420, "Ironfeather", { COU }, nil, nil },
    { 15422, "Frostsaber Leather", { COU }, "Couro e pele", "Vem do Esfolamento." },
    { 15423, "Chimera Leather", { COU }, "Couro e pele", "Vem do Esfolamento." },
    { 15992, "Dense Blasting Powder", { ENG }, nil, "Feito por Engenharia." },
    { 15994, "Thorium Widget", { ENG }, nil, "Feito por Engenharia." },
    { 16000, "Thorium Tube", { ENG }, nil, "Feito por Engenharia." },
    { 16006, "Delicate Arcanite Converter", { ENG }, nil, "Feito por Engenharia." },
    { 17010, "Fiery Core", { FER, COU, ALF, ENG }, nil, nil },
    { 17011, "Lava Core", { FER, COU, ALF, ENG }, nil, nil },
    { 17012, "Core Leather", { COU, FER, ALF }, nil, nil },
    { 18512, "Larval Acid", { COU, ENC }, nil, nil },
    { 18631, "Truesilver Transformer", { ENG }, nil, "Feito por Engenharia." },
    { 19726, "Bloodvine", { ALF, FER, COU, ENG }, nil, "Sai às vezes ao coletar: Sungrass, Purple Lotus, Mountain Silversage, Golden Sansam." },
    { 19767, "Primal Bat Leather", { COU }, nil, nil },
    { 19774, "Souldarite", { FER, ENG }, nil, "Sai às vezes ao coletar: Hakkari Thorium Vein." },
    { 20498, "Silithid Chitin", { COU }, "Couro e pele", "Vem do Esfolamento." },
    { 20500, "Light Silithid Carapace", { COU }, "Couro e pele", "Vem do Esfolamento." },
    { 20501, "Heavy Silithid Carapace", { COU }, "Couro e pele", "Vem do Esfolamento." },
    { 20725, "Nexus Crystal", { ENC, FER }, "Encantamento", nil },
    { 22202, "Small Obsidian Shard", { FER }, nil, "Sai às vezes ao coletar: Small Obsidian Chunk, Large Obsidian Chunk." },
    { 22203, "Large Obsidian Shard", { FER }, nil, "Sai às vezes ao coletar: Small Obsidian Chunk, Large Obsidian Chunk." },
    { 22682, "Frozen Rune", { COU, ALF, FER }, nil, "Coletada direto no mundo." },
}) do
    M[i[1]] = M[i[1]] or { nome = i[2], usos = i[3], cat = i[4], nota = i[5] }
end

GPS.MATERIAIS = M
