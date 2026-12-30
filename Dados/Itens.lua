-- Nomes de itens que dá para pedir (negociáveis: sem itens de missão nem vinculados ao pegar).
-- Usado no autocompletar dos Pedidos. Fontes: CMaNGOS classic-db (GPLv3), QuestieDB do Forever e WoWSims Forever
-- (conferido em 24/12/2026: saíram os que não existem no Forever, entraram os novos). Formato: id;qualidade;nome
-- Itens novos do Forever entram sozinhos quando o addon os vê (bolsa, receitas, leilão).
local ADDON, GPS = ...
GPS.ITENS_NOMES = [==[
250174;1;Recipe: Soaring Pamplona
6292;1;10 Pound Mud Snapper
13917;1;103 Pound Mightfish
13909;1;12 Pound Lobster
6294;1;12 Pound Mud Snapper
13910;1;15 Pound Lobster
6295;1;15 Pound Mud Snapper
13901;1;15 Pound Salmon
6309;1;17 Pound Catfish
13902;1;18 Pound Salmon
6310;1;19 Pound Catfish
13911;1;19 Pound Lobster
13912;1;21 Pound Lobster
6311;1;22 Pound Catfish
13913;1;22 Pound Lobster
13903;1;22 Pound Salmon
13904;1;25 Pound Salmon
6363;1;26 Pound Catfish
13905;1;29 Pound Salmon
6364;1;32 Pound Catfish
13906;1;32 Pound Salmon
13885;1;34 Pound Redgill
13886;1;37 Pound Redgill
13876;1;40 Pound Yellowtail
13882;1;42 Pound Redgill
13883;1;45 Pound Redgill
13877;1;47 Pound Yellowtail
13884;1;49 Pound Redgill
13887;1;52 Pound Redgill
13878;1;53 Pound Yellowtail
13879;1;59 Pound Yellowtail
13880;1;68 Pound Yellowtail
13907;1;7 Pound Lobster
13914;1;70 Pound Mightfish
13915;1;85 Pound Mightfish
13908;1;9 Pound Lobster
274048;1;9-60 Battery Pack
13916;1;92 Pound Mightfish
15793;0;A Chewed Bone
6150;0;A Frayed Knot
1175;0;A Gold Tooth
9358;0;A Head Rag
9357;0;A Parrot Skeleton
5429;0;A Pretty Rock
18226;0;A Sealed Pact
18365;0;A Thoroughly Read Copy of "Nat Pagle's Extreme' Anglin."
18664;1;A Treatise on Military Ranks
9356;0;A Wooden Leg
286986;3;Abandoned Leggings
9937;2;Abjurer's Bands
9936;2;Abjurer's Boots
9938;2;Abjurer's Cloak
9944;2;Abjurer's Crystal
9939;2;Abjurer's Gloves
9940;2;Abjurer's Hood
9941;2;Abjurer's Mantle
9942;2;Abjurer's Pants
9943;2;Abjurer's Robe
9945;2;Abjurer's Sash
9946;2;Abjurer's Tunic
14115;1;Aboriginal Bands
14116;1;Aboriginal Cape
14114;2;Aboriginal Footwraps
14117;2;Aboriginal Gloves
14119;2;Aboriginal Loincloth
14120;2;Aboriginal Robe
15971;2;Aboriginal Rod
14113;2;Aboriginal Sash
14169;1;Aboriginal Shoulder Pads
14121;2;Aboriginal Vest
20655;2;Abyssal Cloth Handwraps
20674;3;Abyssal Cloth Pants
20664;2;Abyssal Cloth Sash
20652;2;Abyssal Cloth Slippers
20513;2;Abyssal Crest
20667;2;Abyssal Leather Belt
20658;2;Abyssal Leather Boots
20661;2;Abyssal Leather Gloves
20665;3;Abyssal Leather Leggings
20670;2;Abyssal Mail Clutch
20659;2;Abyssal Mail Handguards
20668;3;Abyssal Mail Legguards
20656;2;Abyssal Mail Sabatons
20653;2;Abyssal Plate Gauntlets
20673;2;Abyssal Plate Girdle
20662;2;Abyssal Plate Greaves
20671;3;Abyssal Plate Legplates
20515;4;Abyssal Scepter
20514;3;Abyssal Signet
20695;3;Abyssal War Beads
4407;1;Accurate Scope
11284;1;Accurate Slugs
19227;3;Ace of Beasts
19268;3;Ace of Elementals
19276;3;Ace of Portals
19258;3;Ace of Warlords
6456;0;Acidic Slime
1396;0;Acolyte's Pants
57;0;Acolyte's Robe
6129;0;Acolyte's Robe
6097;1;Acolyte's Shirt
59;1;Acolyte's Shoes
3185;2;Acrobatic Staff
4768;2;Adept's Gloves
10030;2;Admiral's Hat
4392;1;Advanced Target Dummy
10261;2;Adventurer's Bandana
10259;2;Adventurer's Belt
10257;2;Adventurer's Boots
10256;2;Adventurer's Bracers
10258;2;Adventurer's Cape
10260;2;Adventurer's Gloves
10262;2;Adventurer's Legguards
9420;3;Adventurer's Pith Helmet
10263;2;Adventurer's Shoulders
10264;2;Adventurer's Tunic
1203;3;Aegis of Stormwind
4788;2;Agile Boots
8312;2;Alabaster Breastplate
8314;2;Alabaster Plate Gauntlets
8315;2;Alabaster Plate Girdle
8316;2;Alabaster Plate Greaves
8317;2;Alabaster Plate Helmet
8318;2;Alabaster Plate Leggings
8319;2;Alabaster Plate Pauldrons
8311;2;Alabaster Plate Vambraces
8320;2;Alabaster Shield
18645;1;Alarm-O-Bot
14555;4;Alcor's Sunrazor
22262;1;Alliance Gift Collection
8932;1;Alterac Swiss
11968;2;Amber Hoop
11971;2;Amethyst Band
13005;3;Amy's Blanket
24283;0;An Antique Gun
5428;0;An Exotic Cookbook
4672;1;Ancestral Belt
3289;1;Ancestral Boots
3642;1;Ancestral Bracers
4671;1;Ancestral Cloak
3290;1;Ancestral Gloves
15944;2;Ancestral Orb
6527;2;Ancestral Robe
3292;2;Ancestral Tunic
3291;2;Ancestral Woollies
21224;0;Ancient Armor Fragment
15606;2;Ancient Belt
15601;2;Ancient Chestpiece
286983;3;Ancient Cleaver
15603;2;Ancient Cloak
15602;2;Ancient Crown
15604;2;Ancient Defender
15605;2;Ancient Gauntlets
15599;2;Ancient Greaves
21227;0;Ancient Hero's Skull
15607;2;Ancient Legguards
287045;3;Ancient Mattock
15608;2;Ancient Pauldrons
9242;0;Ancient Tablet
15600;2;Ancient Vambraces
278991;4;Ancient Verdict
11023;1;Ancona Chicken
17030;1;Ankh
1713;3;Ankh of Life
284587;4;Ankle Slicers
9392;3;Annealed Blade
12798;3;Annihilator
21801;3;Antenna of Invigoration
6452;1;Anti-Venom
2879;3;Antipodean Rod
4799;2;Antiquated Cloak
55;1;Apprentice's Boots
1395;0;Apprentice's Pants
56;0;Apprentice's Robe
6116;0;Apprentice's Robe
6140;0;Apprentice's Robe
6096;1;Apprentice's Shirt
6533;1;Aquadynamic Fish Attractor
6811;1;Aquadynamic Fish Lens
7909;2;Aquamarine
11974;2;Aquamarine Ring
14288;2;Arachnidian Armor
14291;2;Arachnidian Bracelets
15985;2;Arachnidian Branch
14292;2;Arachnidian Cape
14293;2;Arachnidian Circlet
14290;2;Arachnidian Footpads
14289;2;Arachnidian Girdle
14294;2;Arachnidian Gloves
14295;2;Arachnidian Legguards
14296;2;Arachnidian Pauldrons
14297;2;Arachnidian Robes
8283;2;Arcane Armor
8285;2;Arcane Bands
16040;1;Arcane Bomb
8284;2;Arcane Boots
8286;2;Arcane Cloak
8292;2;Arcane Cover
12363;2;Arcane Crystal
17019;1;Arcane Dust
9155;1;Arcane Elixir
8287;2;Arcane Gloves
8289;2;Arcane Leggings
8288;2;Arcane Pads
17020;1;Arcane Powder
286990;3;Arcane Remnant Leggings
8290;2;Arcane Robe
8291;2;Arcane Sash
15931;2;Arcane Star
16802;4;Arcanist Belt
16799;4;Arcanist Bindings
12360;2;Arcanite Bar
12790;3;Arcanite Champion
16022;3;Arcanite Dragonling
12784;3;Arcanite Reaper
16206;1;Arcanite Rod
15872;2;Arcanite Skeleton Key
9385;3;Archaic Defender
9855;2;Archer's Belt
9856;2;Archer's Boots
9857;2;Archer's Bracers
9858;2;Archer's Buckler
9859;2;Archer's Cap
9860;2;Archer's Cloak
9861;2;Archer's Gloves
9854;2;Archer's Jerkin
15285;2;Archer's Longbow
9863;2;Archer's Shoulderpads
9862;2;Archer's Trousers
7759;3;Archon Chestpiece
15289;2;Archstrike Bow
6219;1;Arclight Spanner
12044;2;Arctic Pendant
12014;2;Arctic Ring
868;4;Ardent Custodian
18711;3;Arena Bands
18710;3;Arena Bracers
18712;3;Arena Vambraces
18709;3;Arena Wristguards
19056;3;Argent Boots
19059;3;Argent Shoulders
12546;3;Aristocratic Cuffs
21222;0;Armored Chitin
8836;1;Arthas' Tears
17036;1;Ashwood Seed
1935;3;Assassin's Blade
21135;3;Assassin's Throwing Axe
13036;3;Assassination Blade
13095;3;Assault Band
15987;2;Astral Orb
22589;5;Atiesh, Greatstaff of the Guardian
22737;5;Atiesh, Greatstaff of the Guardian
21140;1;Auction Stationery
2419;1;Augmented Chain Belt
2420;1;Augmented Chain Boots
2421;1;Augmented Chain Bracers
2422;1;Augmented Chain Gloves
3891;1;Augmented Chain Helm
2418;1;Augmented Chain Leggings
2417;1;Augmented Chain Vest
2620;2;Augural Shroud
7112;2;Aurora Armor
6416;2;Aurora Boots
4043;2;Aurora Bracers
6417;2;Aurora Cloak
4041;2;Aurora Cowl
4042;2;Aurora Gloves
4729;2;Aurora Mantle
4044;2;Aurora Pants
6415;2;Aurora Robe
6418;2;Aurora Sash
7610;2;Aurora Sphere
18228;0;Autographed Picture of Tigule
18673;3;Avalanchion's Stony Hide
1488;3;Avenger's Armor
13014;3;Axe of Rin'ji
811;4;Axe of the Deep Woods
1454;3;Axe of the Enforcer
12800;2;Azerothian Diamond
249726;1;Azerothium Bar
279265;4;Azerothium Legplates
4999;2;Azora's Will
277025;1;Azure Gustwoven Belt
277027;1;Azure Gustwoven Boots
277023;1;Azure Gustwoven Bracers
277024;1;Azure Gustwoven Gloves
277022;1;Azure Gustwoven Harness
277050;1;Azure Gustwoven Hood
277051;1;Azure Gustwoven Spaulders
277026;1;Azure Gustwoven Trousers
7060;2;Azure Shoulders
7052;2;Azure Silk Belt
7053;2;Azure Silk Cloak
4319;2;Azure Silk Gloves
7048;1;Azure Silk Hood
7046;2;Azure Silk Pants
4324;2;Azure Silk Vest
277019;1;Azure Skyforged Chain
277016;1;Azure Skyforged Chainmail
277018;1;Azure Skyforged Gauntlets
277021;1;Azure Skyforged Greaves
277048;1;Azure Skyforged Helm
277020;1;Azure Skyforged Legguards
277049;1;Azure Skyforged Pauldrons
277017;1;Azure Skyforged Wristguards
277037;1;Azure Stormsewn Cord
277054;1;Azure Stormsewn Cowl
277035;1;Azure Stormsewn Cuffs
277055;1;Azure Stormsewn Epaulets
277036;1;Azure Stormsewn Handwraps
277038;1;Azure Stormsewn Leggings
277039;1;Azure Stormsewn Shoes
277034;1;Azure Stormsewn Vest
277029;1;Azure Windraveled Armguards
277052;1;Azure Windraveled Cover
277053;1;Azure Windraveled Drapes
277033;1;Azure Windraveled Footwraps
277028;1;Azure Windraveled Jerkin
277030;1;Azure Windraveled Mitts
277032;1;Azure Windraveled Pants
277031;1;Azure Windraveled Strap
1706;0;Azuredeep Shards
15264;2;Backbreaker
9400;1;Baelog's Shortbow
250618;3;Bagh Nakh
13935;1;Baked Salmon
285284;2;Balanced Knives
4025;0;Balanced Long Bow
2946;1;Balanced Throwing Dagger
13819;0;Balanced War Axe
1990;2;Ballast Maul
12996;3;Band of Purification
288929;4;Band of Sulfuras
20721;3;Band of the Cultist
13096;3;Band of the Hierophant
7553;2;Band of the Unicorn
5007;2;Band of Thorns
9836;2;Banded Armor
10409;2;Banded Boots
9837;2;Banded Bracers
1193;1;Banded Buckler
17187;1;Banded Buckler
9838;2;Banded Cloak
9839;2;Banded Gauntlets
9840;2;Banded Girdle
10408;2;Banded Helm
9841;2;Banded Leggings
9842;2;Banded Pauldrons
9843;2;Banded Shield
9776;2;Bandit Boots
9777;2;Bandit Bracers
9778;2;Bandit Buckler
9775;2;Bandit Cinch
9779;2;Bandit Cloak
9780;2;Bandit Gloves
9782;2;Bandit Jerkin
9781;2;Bandit Pants
10405;1;Bandit Shoulders
3201;2;Barbarian War Axe
3195;2;Barbaric Battle Axe
4264;2;Barbaric Belt
18948;3;Barbaric Bracers
4687;1;Barbaric Cloth Belt
3307;2;Barbaric Cloth Boots
3644;1;Barbaric Cloth Bracers
4686;1;Barbaric Cloth Cloak
3308;2;Barbaric Cloth Gloves
6531;2;Barbaric Cloth Robe
3310;2;Barbaric Cloth Vest
4254;2;Barbaric Gloves
5739;1;Barbaric Harness
7916;2;Barbaric Iron Boots
7914;2;Barbaric Iron Breastplate
7917;2;Barbaric Iron Gloves
7915;2;Barbaric Iron Helm
7913;2;Barbaric Iron Shoulders
5963;2;Barbaric Leggings
2578;2;Barbaric Linen Vest
3309;2;Barbaric Loincloth
5964;2;Barbaric Shoulders
4457;1;Barbecued Buzzard Wing
15222;2;Barbed Club
18289;3;Barbed Thorn Necklace
6558;2;Bard's Belt
6557;2;Bard's Boots
6556;2;Bard's Bracers
6559;2;Bard's Buckler
6555;1;Bard's Cloak
6554;2;Bard's Gloves
6553;2;Bard's Trousers
6552;2;Bard's Tunic
18671;3;Baron Charr's Sceptre
12028;2;Basalt Necklace
11996;2;Basalt Ring
5319;1;Bashing Pauldrons
13030;3;Basilisk Bone
11387;0;Basilisk Heart
1718;3;Basilisk Hide Pants
11385;0;Basilisk Scale
11388;0;Basilisk Venom
22296;1;Basket of Flowers
1194;1;Bastard Sword
11395;0;Bat Ear
250067;1;Bat Hachee
11394;0;Bat Heart
2210;0;Battered Buckler
6356;1;Battered Chest
16882;1;Battered Junkbox
2371;1;Battered Leather Belt
2373;1;Battered Leather Boots
2374;1;Battered Leather Bracers
2375;1;Battered Leather Gloves
2370;1;Battered Leather Harness
2372;1;Battered Leather Pants
1814;0;Battered Mallet
9403;1;Battered Viking Shield
3198;2;Battering Hammer
926;1;Battle Axe
3279;1;Battle Chain Boots
3280;1;Battle Chain Bracers
4668;1;Battle Chain Cloak
4669;1;Battle Chain Girdle
3281;1;Battle Chain Gloves
3282;2;Battle Chain Pants
3283;2;Battle Chain Tunic
6526;1;Battle Harness
15241;2;Battle Knife
3650;1;Battle Shield
3199;2;Battle Slayer
2527;1;Battle Staff
13126;3;Battlecaller Gauntlets
12555;3;Battlechaser's Greaves
15220;2;Battlefell Sabre
8199;2;Battlefield Destroyer
6592;2;Battleforge Armor
6590;2;Battleforge Boots
6593;2;Battleforge Cloak
6595;2;Battleforge Gauntlets
6594;2;Battleforge Girdle
6596;2;Battleforge Legguards
6599;2;Battleforge Shield
6597;2;Battleforge Shoulderguards
6591;2;Battleforge Wristguards
15224;2;Battlesmasher
2361;1;Battleworn Hammer
249425;1;Bauxite
9393;3;Beacon of Hope
14090;2;Beaded Britches
14088;1;Beaded Cloak
14093;1;Beaded Cord
14087;1;Beaded Cuffs
14089;1;Beaded Gloves
15969;2;Beaded Orb
4463;2;Beaded Raptor Collar
14091;2;Beaded Robe
14086;1;Beaded Sandals
14094;2;Beaded Wraps
5506;0;Beady Eye Stalk
16166;1;Bean Soup
4795;2;Bear Bracers
250074;1;Bear Brisket
250070;1;Bear Bruscitti
4821;2;Bear Buckler
11409;0;Bear Flank
3702;0;Bear Gall Bladder
11408;0;Bear Jaw
3173;1;Bear Meat
2025;1;Bearded Axe
2878;3;Bearded Boneaxe
19228;4;Beasts Deck
16680;3;Beaststalker's Belt
16681;3;Beaststalker's Bindings
16676;3;Beaststalker's Gloves
4476;2;Beastwalker Robe
1417;0;Beaten Battle Axe
3190;1;Beatstick
3422;1;Beautiful Wildflowers
13024;3;Beazel's Basher
2888;1;Beer Basted Boar Ribs
7728;3;Beguiler Robes
15253;2;Beheading Blade
18635;1;Bellara's Nutterbar
16864;4;Belt of Might
18405;4;Belt of the Archmage
13134;3;Belt of the Gladiator
18702;3;Belt of the Ordained
16736;3;Belt of Valor
4882;1;Benedict's Key
2211;0;Bent Large Shield
5370;0;Bent Spoon
35;1;Bent Staff
284061;2;Berserker's Wraps
22249;2;Big Bag of Enchantment
286619;2;Big Basher's Belt
3730;1;Big Bear Meat
3726;1;Big Bear Steak
7945;2;Big Black Mace
4380;1;Big Bronze Bomb
3848;2;Big Bronze Knife
4394;1;Big Iron Bomb
6367;1;Big Iron Fishing Pole
12251;2;Big Stick
8216;2;Big Voodoo Cloak
8201;2;Big Voodoo Mask
8202;2;Big Voodoo Pants
8200;2;Big Voodoo Robe
7973;1;Big-mouth Clam
275612;3;Bileblister Boots
275610;3;Bileblister Claws
275611;3;Bileblister Girdle
4563;1;Billy Club
16671;3;Bindings of Elements
4570;2;Birchwood Maul
18283;3;Biznicks 247x128 Accurascope
3042;2;BKP "Sparrow" Smallbore
3024;1;BKP 2700 "Enforcer"
3025;1;BKP 42 "Ultra"
19166;4;Black Amnesty
2069;1;Black Bear Hide Vest
11754;2;Black Diamond
15416;1;Black Dragonscale
16984;4;Black Dragonscale Boots
15050;3;Black Dragonscale Breastplate
252605;4;Black Dragonscale Helm
15052;3;Black Dragonscale Leggings
15051;3;Black Dragonscale Shoulders
937;3;Black Duskwood Staff
2325;1;Black Dye
22194;4;Black Grasp of the Destroyer
4444;2;Black Husk Shield
10360;1;Black Kingsnake
13468;2;Black Lotus
10026;2;Black Mageweave Boots
10003;2;Black Mageweave Gloves
10024;2;Black Mageweave Headband
9999;2;Black Mageweave Leggings
10001;2;Black Mageweave Robe
10027;2;Black Mageweave Shoulders
9998;2;Black Mageweave Vest
3194;3;Black Malice
885;2;Black Metal Axe
2014;2;Black Metal Greatsword
886;2;Black Metal Shortsword
2015;2;Black Metal War Axe
1678;3;Black Ogre Kickers
7971;2;Black Pearl
6332;3;Black Pearl Ring
3420;1;Black Rose
5765;1;Black Silk Pack
21223;0;Black Stone
4336;1;Black Swashbuckler's Shirt
6834;1;Black Tuxedo
6835;1;Black Tuxedo Pants
2800;3;Black Velvet Robes
9262;1;Black Vitriol
7283;2;Black Whelp Cloak
7286;1;Black Whelp Scale
20575;2;Black Whelp Tunic
6199;2;Black Widow Band
5239;1;Blackbone Wand
10403;2;Blackened Defias Belt
10402;2;Blackened Defias Boots
10401;2;Blackened Defias Gloves
10400;2;Blackened Defias Leggings
2236;3;Blackfang
13109;3;Blackflame Cape
6426;2;Blackforge Bracers
4082;2;Blackforge Breastplate
4069;2;Blackforge Buckler
6424;2;Blackforge Cape
4080;2;Blackforge Cowl
4083;2;Blackforge Gauntlets
6425;2;Blackforge Girdle
6423;2;Blackforge Greaves
4084;2;Blackforge Leggings
4733;2;Blackforge Pauldrons
19167;4;Blackfury
19168;4;Blackguard
282094;2;Blackheart's Vest
287030;3;Blackmaw Bindings
9512;3;Blackmetal Cape
6370;1;Blackmouth Oil
1446;2;Blackrock Boots
1455;2;Blackrock Champion's Axe
1448;2;Blackrock Gauntlets
1296;2;Blackrock Mace
1445;1;Blackrock Pauldrons
1169;4;Blackskull Shield
5956;1;Blacksmith Hammer
4446;3;Blackvenom Blade
1951;2;Blackwater Cutlass
2801;4;Blade of Hanna
8223;3;Blade of the Basilisk
13043;3;Blade of the Titans
14550;4;Bladebane Armguards
13046;3;Blanchard's Stout
24071;3;Bland Dagger
10648;1;Blank Parchment
15288;2;Blasthorn Bow
2802;3;Blazing Emblem
12777;3;Blazing Rapier
5212;2;Blazing Wand
2324;1;Bleach
12769;3;Bleakwood Hew
17404;1;Blended Bean Brew
4817;2;Blessed Claymore
250592;2;Blessed Plate Belt
250587;2;Blessed Plate Boots
250590;2;Blessed Plate Bracers
250594;2;Blessed Plate Chest
250588;2;Blessed Plate Gauntlet
250593;2;Blessed Plate Helm
250591;2;Blessed Plate Leggings
250586;2;Blessed Plate Pauldrons
15229;2;Blesswind Hammer
7959;3;Blight
5530;1;Blinding Powder
8839;1;Blindweed
12552;3;Blisterbane Wrap
286568;2;Blisterpaw Bones
18154;1;Blizzard Stationery
6646;1;Bloated Albacore
6643;1;Bloated Brilliant Smallfish
6647;1;Bloated Bristle Whisker Catfish
21163;1;Bloated Firefin Snapper
21243;1;Bloated Glossy Mightfish
6644;1;Bloated Mackerel
8366;1;Bloated Mithril Head Trout
6645;1;Bloated Mud Snapper
21162;1;Bloated Oily Blackmouth
13881;1;Bloated Redgill
21164;1;Bloated Rockscale Cod
13891;1;Bloated Whitescale Salmon
1938;2;Block Mallet
3989;0;Blocking Targe
11382;2;Blood of the Mountain
4998;2;Blood Ring
18023;3;Blood Ruby Pendant
3220;1;Blood Sausage
5075;1;Blood Shard
19688;3;Blood Tiger Breastplate
19689;3;Blood Tiger Shoulders
13546;1;Bloodbelly Fish
14950;2;Bloodforged Belt
14956;2;Bloodforged Bindings
14948;2;Bloodforged Chestpiece
14949;2;Bloodforged Gauntlets
14952;2;Bloodforged Helmet
14953;2;Bloodforged Legplates
14951;2;Bloodforged Sabatons
14954;2;Bloodforged Shield
14955;2;Bloodforged Shoulder Pads
9511;3;Bloodletter Scalpel
14803;2;Bloodlust Belt
14799;2;Bloodlust Boots
14807;2;Bloodlust Bracelets
14798;2;Bloodlust Breastplate
14805;2;Bloodlust Britches
14800;2;Bloodlust Buckler
14801;2;Bloodlust Cape
14806;2;Bloodlust Epaulets
14802;2;Bloodlust Gauntlets
14804;2;Bloodlust Helm
13057;3;Bloodpike
809;4;Bloodrazor
22743;1;Bloodsail Sash
1998;2;Bloodscalp Channeling Staff
19690;3;Bloodsoul Breastplate
19692;3;Bloodsoul Gauntlets
19691;3;Bloodsoul Shoulders
15490;1;Bloodspattered Cloak
15491;2;Bloodspattered Gloves
15493;2;Bloodspattered Loincloth
15489;2;Bloodspattered Sabatons
15492;2;Bloodspattered Sash
15494;2;Bloodspattered Shield
15496;1;Bloodspattered Shoulder Pads
15488;2;Bloodspattered Surcoat
15495;2;Bloodspattered Wristbands
7753;3;Bloodspiller
3225;1;Bloodstained Knife
15247;2;Bloodstrike Dagger
19726;2;Bloodvine
19684;3;Bloodvine Boots
19999;3;Bloodvine Goggles
19683;3;Bloodvine Leggings
19998;3;Bloodvine Lens
19682;3;Bloodvine Vest
14259;2;Bloodwoven Boots
14260;2;Bloodwoven Bracers
14261;2;Bloodwoven Cloak
14258;2;Bloodwoven Cord
14267;2;Bloodwoven Jerkin
14263;2;Bloodwoven Mask
14262;2;Bloodwoven Mitts
14266;2;Bloodwoven Pads
14264;2;Bloodwoven Pants
15982;2;Bloodwoven Rod
14265;2;Bloodwoven Wraps
6298;0;Bloody Bat Fang
2940;0;Bloody Bear Paw
7683;1;Bloody Brass Knuckles
18612;1;Bloody Chain Boots
4876;0;Bloody Leather Boot
10627;3;Bludgeon of the Grinning Dog
1823;0;Bludgeoning Cudgel
13028;3;Bludstone Hammer
15415;1;Blue Dragonscale
15048;3;Blue Dragonscale Breastplate
252604;4;Blue Dragonscale Helm
20295;3;Blue Dragonscale Leggings
15049;3;Blue Dragonscale Shoulders
6260;1;Blue Dye
9312;1;Blue Firework
7942;2;Blue Glittering Axe
856;1;Blue Leather Bag
6242;2;Blue Linen Robe
2577;1;Blue Linen Shirt
6240;2;Blue Linen Vest
6263;2;Blue Overalls
4611;1;Blue Pearl
11184;1;Blue Power Crystal
5044;1;Blue Ribboned Gift
17302;1;Blue Ribboned Holiday Gift
5048;1;Blue Ribboned Wrapping Paper
17303;1;Blue Ribboned Wrapping Paper
21571;1;Blue Rocket Cluster
17962;2;Blue Sack of Gems
12361;2;Blue Sapphire
8626;1;Blue Sparkler
252480;2;Blue Suede Armor
252481;2;Blue Suede Belt
252559;2;Blue Suede Bracers
252546;2;Blue Suede Gloves
252482;2;Blue Suede Hat
252478;2;Blue Suede Pants
252467;2;Blue Suede Shoes
252554;2;Blue Suede Shoulders
3022;2;Bluegill Breeches
2046;2;Bluegill Kukri
1560;2;Bluegill Sandals
273112;1;Blueprint: Alchemy Laboratory
273117;1;Blueprint: Anarchist's Workbench
273086;1;Blueprint: Anvil
273116;1;Blueprint: Arcane Forge
273103;1;Blueprint: Arcane Salvager
273102;1;Blueprint: Cookie's Feast
273101;1;Blueprint: Expert Campfire
273085;1;Blueprint: Fermenter
273098;1;Blueprint: Field Guide
273119;1;Blueprint: Fishing Hut
273141;1;Blueprint: Fishing Rack
273106;1;Blueprint: Greenhouse
273115;1;Blueprint: Iron Oven
273087;1;Blueprint: Journeyman Campfire
273124;1;Blueprint: Loom
273113;1;Blueprint: Master Forge
273122;1;Blueprint: Molten Foundry
273118;1;Blueprint: Plague Doctor's Laboratory
273092;1;Blueprint: Repair Bot
273097;1;Blueprint: Rock Garden
273120;1;Blueprint: Seed Hybridizer
273121;1;Blueprint: Sewing Machine
273099;1;Blueprint: Spinning Wheel
273096;1;Blueprint: Tanning Rack
273105;1;Blueprint: Toxin Study
273109;1;Blueprint: Trapper's Workbench
22144;1;Bluffwatcher's Card
1811;0;Blunt Claymore
4021;0;Blunting Mace
4824;2;Blurred Axe
13093;3;Blush Ember Ring
5423;3;Boahn's Fang
3172;1;Boar Intestines
2677;1;Boar Ribs
7095;1;Bog Boots
5206;1;Bogling Root
5525;1;Boiled Clams
250616;2;Bold Dirk
3426;1;Bold Yellow Shirt
2996;1;Bolt of Linen Cloth
4339;1;Bolt of Mageweave
14048;1;Bolt of Runecloth
4305;1;Bolt of Silk Cloth
2997;1;Bolt of Woolen Cloth
22526;1;Bone Fragments
14536;3;Bonebrace Hauberk
14304;2;Bonecaster's Belt
14301;2;Bonecaster's Bindings
14299;2;Bonecaster's Boots
14300;2;Bonecaster's Cape
14307;2;Bonecaster's Crown
14302;2;Bonecaster's Gloves
14305;2;Bonecaster's Sarong
14303;2;Bonecaster's Shroud
14298;2;Bonecaster's Spaulders
15986;2;Bonecaster's Star
14306;2;Bonecaster's Vest
13055;3;Bonechewer
4465;2;Bonefist Gauntlets
15609;2;Bonelink Armor
15613;2;Bonelink Belt
15610;2;Bonelink Bracers
15611;2;Bonelink Cape
15617;2;Bonelink Epaulets
15612;2;Bonelink Gauntlets
15615;2;Bonelink Helmet
15616;2;Bonelink Legplates
15614;2;Bonelink Sabatons
15618;2;Bonelink Wall Shield
10573;3;Boneslasher
13027;3;Bonesnapper
24101;3;Book of Ferocious Bite V
21294;3;Book of Healing Touch XI
21296;3;Book of Rejuvenation XI
22298;1;Book of Romantic Poems
21295;3;Book of Starfire VII
17682;3;Book: Gift of the Wild
17683;3;Book: Gift of the Wild II
5379;0;Boot Knife
14549;4;Boots of Avoidance
273927;4;Boots of Conviction
7027;2;Boots of Darkness
4325;2;Boots of the Enchanter
2723;1;Bottle of Dalaran Noir
273131;1;Bottled Screams
19300;1;Bottled Winterspring Water
14156;3;Bottomless Bag
254139;1;Bottomless Reagent Bag
4810;2;Boulder Pads
3424;1;Bouquet of Black Roses
3423;1;Bouquet of White Roses
2825;4;Bow of Searing Arrows
22292;1;Box of Fresh Pies
9541;1;Box of Goodies
9539;1;Box of Rations
9540;1;Box of Spells
6827;1;Box of Supplies
22291;1;Box of Woodcrafts
2220;0;Box Shield
16861;4;Bracers of Might
23091;3;Bracers of Undead Cleansing
23090;3;Bracers of Undead Slaying
16735;3;Bracers of Valor
2235;2;Brackclaw
3302;2;Brackwater Boots
3303;1;Brackwater Bracers
4680;1;Brackwater Cloak
3304;1;Brackwater Gauntlets
4681;1;Brackwater Girdle
3305;2;Brackwater Leggings
3654;2;Brackwater Shield
3306;2;Brackwater Vest
282019;2;Braided Seer Stones
1263;4;Brain Hacker
12549;3;Braincage
6440;3;Brainlash
5422;2;Brambleweed Leggings
22761;3;Bramblewood Belt
22760;3;Bramblewood Boots
22759;3;Bramblewood Helm
2203;2;Brashclaw's Chopper
2204;2;Brashclaw's Skewer
250602;1;Brass Knuckles
720;3;Brawler Gloves
140;1;Brawler's Boots
6125;1;Brawler's Harness
139;0;Brawler's Pants
250080;1;Breakfast Omelette
250601;4;Breastplate of Salvation
7081;1;Breath of Wind
10582;3;Briar Tredders
2450;1;Briarthorn
9926;2;Brigade Boots
9927;2;Brigade Bracers
9928;2;Brigade Breastplate
9932;2;Brigade Circlet
9929;2;Brigade Cloak
9918;2;Brigade Defender
9930;2;Brigade Gauntlets
9931;2;Brigade Girdle
9933;2;Brigade Leggings
9934;2;Brigade Pauldrons
2424;1;Brigandine Belt
2426;1;Brigandine Boots
2427;1;Brigandine Bracers
2428;1;Brigandine Gloves
3894;1;Brigandine Helm
2425;1;Brigandine Leggings
2423;1;Brigandine Vest
6608;2;Bright Armor
6532;1;Bright Baubles
4708;2;Bright Belt
3065;2;Bright Boots
3647;2;Bright Bracers
6381;2;Bright Cloak
5137;0;Bright Eyeball
3066;2;Bright Gloves
4661;2;Bright Mantle
3067;2;Bright Pants
3069;2;Bright Robe
15927;2;Bright Sphere
4332;1;Bright Yellow Shirt
10499;2;Bright-Eye Goggles
14103;2;Brightcloth Cloak
14101;2;Brightcloth Gloves
14104;2;Brightcloth Pants
14100;2;Brightcloth Robe
12607;3;Brilliant Chromatic Scale
20748;1;Brilliant Mana Oil
12253;2;Brilliant Red Cloak
6826;0;Brilliant Scale
6290;1;Brilliant Smallfish
20749;1;Brilliant Wizard Oil
1402;1;Brimstone
4785;2;Brimstone Belt
274971;1;Briny Seafood Stew
4593;1;Bristle Whisker Catfish
14573;2;Bristlebark Amice
14567;2;Bristlebark Belt
14569;2;Bristlebark Bindings
14570;2;Bristlebark Blouse
14568;2;Bristlebark Boots
14574;2;Bristlebark Britches
15894;2;Bristlebark Buckler
14571;2;Bristlebark Cape
14572;2;Bristlebark Gloves
1686;0;Bristly Whisker
4459;0;Brittle Dragon Bone
6445;0;Brittle Molting
2479;1;Broad Axe
12247;2;Broad Bladed Knife
3781;0;Broad Claymore
2520;1;Broadsword
3378;0;Brocade Belt
3379;0;Brocade Bracers
1774;0;Brocade Cloak
1775;0;Brocade Gloves
1776;0;Brocade Pants
1772;0;Brocade Shoes
1777;0;Brocade Shoulderpads
1778;0;Brocade Vest
5566;0;Broken Antler
3673;0;Broken Arrow
11384;0;Broken Basilisk Teeth
11390;0;Broken Bat Fang
6439;0;Broken Binding Bracer
9719;3;Broken Blade of Heroes
4878;0;Broken Bloodstained Bow
3171;0;Broken Boar Tusk
813;0;Broken Cog
7135;0;Broken Dragonmaw Shinbone
1630;0;Broken Electro-lantern
7073;0;Broken Fang
18230;0;Broken I.W.I.N. Button
16747;0;Broken Lock
5376;0;Broken Mirror
9335;0;Broken Obsidian Club
4867;0;Broken Scorpid Leg
20499;0;Broken Silithid Chitin
4880;0;Broken Spear
3769;0;Broken Wand
20763;0;Broken Weapon
6651;1;Broken Wine Bottle
5115;0;Broken Wishbone
2849;1;Bronze Axe
2841;1;Bronze Bar
7958;1;Bronze Battle Axe
250603;1;Bronze Dory
4382;1;Bronze Framework
7957;1;Bronze Greatsword
2848;1;Bronze Mace
2850;1;Bronze Shortsword
4371;1;Bronze Tube
7956;1;Bronze Warhammer
3000;2;Brood Mother Carapace
275620;3;Broodwatcher's Belt
275619;3;Broodwatcher's Clenchers
275621;3;Broodwatcher's Treaders
4498;1;Brown Leather Satchel
4343;1;Brown Linen Pants
6238;2;Brown Linen Robe
4344;1;Brown Linen Shirt
2568;1;Brown Linen Vest
10361;1;Brown Snake
4439;2;Bruiser Club
2453;1;Bruiseweed
3210;2;Brutal War Axe
15267;2;Brutehammer
14910;2;Brutish Armguards
14906;2;Brutish Belt
14911;2;Brutish Boots
14904;2;Brutish Breastplate
14905;2;Brutish Gauntlets
14907;2;Brutish Helmet
14908;2;Brutish Legguards
826;2;Brutish Riverpaw Axe
14912;2;Brutish Shield
14909;2;Brutish Shoulders
20770;0;Bubbling Green Ichor
9451;1;Bubbling Water
14174;2;Buccaneer's Boots
14166;2;Buccaneer's Bracers
14167;2;Buccaneer's Cape
14173;2;Buccaneer's Cord
14168;2;Buccaneer's Gloves
14170;1;Buccaneer's Mantle
15912;2;Buccaneer's Orb
14171;2;Buccaneer's Pants
14172;2;Buccaneer's Robes
14175;2;Buccaneer's Vest
6523;1;Buckled Harness
1355;2;Buckskin Cape
7101;0;Bug Eye
1825;0;Bulky Bludgeon
13821;0;Bulky Maul
2523;1;Bullova
22284;1;Bundle of Cards
23247;1;Burning Blossom
4479;1;Burning Charm
4787;0;Burning Pitch
2617;1;Burning Robes
5210;1;Burning Wand
2299;3;Burning War Axe
2991;2;Burnished Boots
3211;2;Burnished Bracers
4695;2;Burnished Cloak
4697;2;Burnished Girdle
2992;2;Burnished Gloves
2990;2;Burnished Leggings
4694;1;Burnished Pauldrons
3655;2;Burnished Shield
2989;2;Burnished Tunic
15324;2;Burnside Rifle
15895;1;Burnt Buckler
4665;1;Burnt Cloak
4666;1;Burnt Leather Belt
2963;1;Burnt Leather Boots
3200;1;Burnt Leather Bracers
2962;2;Burnt Leather Breeches
2964;1;Burnt Leather Gloves
2961;2;Burnt Leather Vest
6205;2;Burrowing Shovel
556;0;Buzzard Beak
3882;0;Buzzard Feather
1464;0;Buzzard Talon
3404;1;Buzzard Wing
2169;1;Buzzer Blade
7535;2;Cabalist Belt
7531;2;Cabalist Boots
7534;2;Cabalist Bracers
7527;2;Cabalist Chestpiece
7533;2;Cabalist Cloak
7530;2;Cabalist Gloves
7529;2;Cabalist Helm
7528;2;Cabalist Leggings
7532;2;Cabalist Spaulders
21031;1;Cabbage Kimchi
11584;1;Cactus Apple Surprise
9758;1;Cadet Belt
9759;1;Cadet Boots
9760;1;Cadet Bracers
9761;1;Cadet Cloak
9762;1;Cadet Gauntlets
9763;2;Cadet Leggings
9764;2;Cadet Shield
9765;2;Cadet Vest
8179;1;Cadet's Bow
249874;1;Calcified Smoothie
3374;0;Calico Belt
3375;0;Calico Bracers
1497;0;Calico Cloak
1498;0;Calico Gloves
1499;0;Calico Pants
1495;0;Calico Shoes
1501;0;Calico Tunic
4825;2;Callous Axe
286597;2;Calm Air Band
7807;1;Candy Bar
17344;1;Candy Cane
3376;0;Canvas Belt
3377;0;Canvas Bracers
1766;0;Canvas Cloak
1767;0;Canvas Gloves
1768;0;Canvas Pants
1764;0;Canvas Shoes
1769;0;Canvas Shoulderpads
1770;0;Canvas Vest
7490;2;Captain's Boots
7493;2;Captain's Bracers
7486;2;Captain's Breastplate
7495;2;Captain's Buckler
7488;2;Captain's Circlet
7492;2;Captain's Cloak
7489;2;Captain's Gauntlets
9249;2;Captain's Key
7487;2;Captain's Leggings
7491;2;Captain's Shoulderguards
7494;2;Captain's Waistguard
11972;2;Carnelian Loop
1415;0;Carpenter's Mallet
12213;1;Carrion Surprise
24281;0;Carved Ivory Bone
2140;2;Carving Knife
22288;1;Case of Homebrew
13102;3;Cassandra's Grace
8491;1;Cat Carrier (Black Tabby)
8485;1;Cat Carrier (Bombay)
8486;1;Cat Carrier (Cornish Rex)
11903;1;Cat Carrier (Corrupted Kitten)
8487;1;Cat Carrier (Orange Tabby)
8490;1;Cat Carrier (Siamese)
8488;1;Cat Carrier (Silver Tabby)
8489;1;Cat Carrier (White Kitten)
5329;0;Cat Figurine
10592;1;Catseye Draught
10501;2;Catseye Ultra Goggles
250951;1;Caustic Smog Potion
288930;4;Cauterizing Band
3206;2;Cavalier Two-hander
9510;3;Caverndeep Trudgers
1822;0;Cedar Walking Stick
14309;2;Celestial Belt
14311;2;Celestial Bindings
14313;2;Celestial Cape
14312;2;Celestial Crown
14314;2;Celestial Handwraps
14315;2;Celestial Kilt
14316;2;Celestial Pauldrons
14317;2;Celestial Silk Robes
14310;2;Celestial Slippers
14308;2;Celestial Tunic
16828;4;Cenarion Belt
16830;4;Cenarion Bracers
22251;2;Cenarion Herb Bag
269900;1;Centaur Banner Deployment Device
274490;2;Centaur Hoofwarmers
3653;2;Ceremonial Buckler
4692;1;Ceremonial Cloak
3311;1;Ceremonial Leather Ankleguards
4693;1;Ceremonial Leather Belt
3312;1;Ceremonial Leather Bracers
3314;2;Ceremonial Leather Gloves
3313;2;Ceremonial Leather Harness
3315;2;Ceremonial Leather Loincloth
249409;1;Cerulean Dye
11985;2;Cerulean Ring
12019;2;Cerulean Talisman
847;1;Chainmail Armor
1845;1;Chainmail Belt
849;1;Chainmail Boots
1846;1;Chainmail Bracers
850;1;Chainmail Gloves
848;1;Chainmail Pants
7538;2;Champion's Armor
7545;2;Champion's Bracers
7544;2;Champion's Cape
7541;2;Champion's Gauntlets
7546;2;Champion's Girdle
7542;2;Champion's Greaves
7540;2;Champion's Helmet
7539;2;Champion's Leggings
250598;4;Champion's Legplates
7543;2;Champion's Pauldrons
7536;2;Champion's Wall Shield
17050;3;Chan's Imperial Robes
17055;3;Changuk Smasher
4437;2;Channeler's Staff
287017;3;Chaplain's Mitre
250612;2;Charged Mithril Battleaxe
5125;0;Charged Scale
17968;3;Charged Scale of Onyxia
252575;2;Charged Scorpid Belt
252602;2;Charged Scorpid Boots
252593;2;Charged Scorpid Bracers
252596;2;Charged Scorpid Gauntlets
252581;2;Charged Scorpid Helm
252600;2;Charged Scorpid Leggings
252583;2;Charged Scorpid Shoulders
252598;2;Charged Scorpid Vest
15479;2;Charger's Armor
15472;1;Charger's Belt
15474;1;Charger's Bindings
15473;1;Charger's Boots
15475;1;Charger's Cloak
15476;1;Charger's Handwraps
15477;2;Charger's Pants
15478;1;Charger's Shield
2679;1;Charred Wolf Meat
19222;1;Cheap Beer
2778;0;Cheap Blunderbuss
273636;1;Chef's Knife
4600;1;Cherry Grog
7729;3;Chesterfall Musket
5362;0;Chew Toy
6411;2;Chief Brigadier Armor
6412;2;Chief Brigadier Boots
6413;2;Chief Brigadier Bracers
4726;2;Chief Brigadier Cloak
4078;2;Chief Brigadier Coif
1988;2;Chief Brigadier Gauntlets
4727;2;Chief Brigadier Girdle
4079;2;Chief Brigadier Leggings
4725;2;Chief Brigadier Pauldrons
4068;2;Chief Brigadier Shield
9947;2;Chieftain's Belt
9948;2;Chieftain's Boots
9949;2;Chieftain's Bracers
9950;2;Chieftain's Breastplate
9951;2;Chieftain's Cloak
9952;2;Chieftain's Gloves
9953;2;Chieftain's Headdress
9954;2;Chieftain's Leggings
9955;2;Chieftain's Shoulders
284272;2;Chimaera Hide Legs
21024;1;Chimaerok Tenderloin
15423;1;Chimera Leather
15073;2;Chimeric Boots
15074;2;Chimeric Gloves
15072;2;Chimeric Leggings
15075;2;Chimeric Vest
3169;0;Chipped Bear Tooth
771;0;Chipped Boar Tusk
7074;0;Chipped Claw
4097;0;Chipped Gorilla Tooth
15798;0;Chipped Ogre Teeth
1813;0;Chipped Quarterstaff
7808;1;Chocolate Square
288926;4;Choker of the Fire Lord
18509;4;Chromatic Cloak
19157;4;Chromatic Gauntlets
2615;1;Chromatic Robe
1604;2;Chromatic Sword
11983;2;Chrome Ring
8142;2;Chromite Barbute
8137;2;Chromite Bracers
8138;2;Chromite Chestplate
8139;2;Chromite Gauntlets
8140;2;Chromite Girdle
8141;2;Chromite Greaves
8143;2;Chromite Legplates
8144;2;Chromite Pauldrons
8135;2;Chromite Shield
769;1;Chunk of Boar Meat
2085;0;Chunk of Flesh
10044;2;Cindercloth Boots
14044;2;Cindercloth Cloak
14043;2;Cindercloth Gloves
12256;2;Cindercloth Leggings
14045;2;Cindercloth Pants
10042;2;Cindercloth Robe
14042;2;Cindercloth Vest
5624;2;Circlet of the Order
3864;2;Citrine
286996;3;City Guard's Tarnished Blade
282023;2;Clack's Claw
5526;1;Clam Chowder
250081;1;Clam Linguine
5503;1;Clam Meat
16971;1;Clamlette Surprise
280308;1;Clanking Cord
2912;3;Claw of the Shadowmancer
11993;2;Clay Ring
1198;1;Claymore
4874;0;Clean Fishbones
1851;1;Cleansing Water
2029;1;Cleaver
250332;1;Cleric's Elixir
255717;1;Clever Poultice
284040;2;Cliff Jumpers
279270;4;Cloak of Earth and Sky
14134;3;Cloak of Fire
3475;4;Cloak of Flames
4447;2;Cloak of Night
4462;2;Cloak of Rot
18413;3;Cloak of Warding
1280;2;Cloaked Hood
14554;4;Cloudkeeper Legplates
277001;1;Cloudy Gustwoven Belt
277003;1;Cloudy Gustwoven Boots
276999;1;Cloudy Gustwoven Bracers
277000;1;Cloudy Gustwoven Gloves
276998;1;Cloudy Gustwoven Harness
277042;1;Cloudy Gustwoven Hood
277043;1;Cloudy Gustwoven Spaulders
277002;1;Cloudy Gustwoven Trousers
276995;1;Cloudy Skyforged Chain
276992;1;Cloudy Skyforged Chainmail
276994;1;Cloudy Skyforged Gauntlets
276997;1;Cloudy Skyforged Greaves
277040;1;Cloudy Skyforged Helm
276996;1;Cloudy Skyforged Legguards
277041;1;Cloudy Skyforged Pauldrons
276993;1;Cloudy Skyforged Wristguards
277013;1;Cloudy Stormsewn Cord
277046;1;Cloudy Stormsewn Cowl
277011;1;Cloudy Stormsewn Cuffs
277047;1;Cloudy Stormsewn Epaulets
277012;1;Cloudy Stormsewn Handwraps
277014;1;Cloudy Stormsewn Leggings
277015;1;Cloudy Stormsewn Shoes
277010;1;Cloudy Stormsewn Vest
277005;1;Cloudy Windraveled Armguards
277044;1;Cloudy Windraveled Cover
277045;1;Cloudy Windraveled Drapes
277009;1;Cloudy Windraveled Footwraps
277004;1;Cloudy Windraveled Jerkin
277006;1;Cloudy Windraveled Mitts
277008;1;Cloudy Windraveled Pants
277007;1;Cloudy Windraveled Strap
13820;0;Clout Mace
2130;1;Club
21570;1;Cluster Launcher
275625;3;Clutchlord's Grips
275627;3;Clutchlord's Stompers
275626;3;Clutchlord's Support
286618;2;Clutchmother's Guards
3857;1;Coal
4364;1;Coarse Blasting Powder
4365;1;Coarse Dynamite
4096;1;Coarse Gorilla Hair
3478;1;Coarse Grinding Stone
2863;1;Coarse Sharpening Stone
24231;0;Coarse Snuff
2836;1;Coarse Stone
2320;1;Coarse Thread
3240;1;Coarse Weightstone
7730;3;Cobalt Crusher
11984;2;Cobalt Ring
10393;1;Cockroach
18357;3;Codex of Defense
8964;1;Codex of Flash Heal
21284;3;Codex of Greater Heal V
21287;3;Codex of Prayer of Healing V
21285;3;Codex of Renew X
17413;3;Codex: Prayer of Fortitude
17414;3;Codex: Prayer of Fortitude II
22393;3;Codex: Prayer of Shadow Protection
21804;3;Coif of Elemental Fury
5079;2;Cold Basilisk Eye
1959;2;Cold Iron Pick
18697;3;Coldstone Slippers
21833;1;Cologne Bottle
10048;2;Colorful Kilt
15271;2;Colossal Great Axe
4716;2;Combat Cloak
4065;2;Combat Shield
282550;2;Combat Tuning Wrench
2877;3;Combatant Claymore
5236;1;Combustible Wand
8174;2;Comfortable Leather Hat
10378;2;Commander's Armor
10376;2;Commander's Boots
10380;2;Commander's Gauntlets
10381;2;Commander's Girdle
10379;2;Commander's Helm
10382;2;Commander's Leggings
10383;2;Commander's Pauldrons
10377;2;Commander's Vambraces
16059;1;Common Brown Shirt
3428;1;Common Gray Shirt
16060;1;Common White Shirt
1511;0;Commoner's Sword
268415;1;Commonplace Herb Seeds
260807;1;Compact Critter Carrier
4391;1;Compact Harvest Reaper Kit
4577;2;Compact Shotgun
5264;1;Complimentary Beer Token
287018;3;Compound Gloves
18286;0;Condensed Mana Fragment
1113;1;Conjured Bread
22895;1;Conjured Cinnamon Roll
8079;1;Conjured Crystal Water
2288;1;Conjured Fresh Water
8077;1;Conjured Mineral Water
5349;1;Conjured Muffin
1487;1;Conjured Pumpernickel
2136;1;Conjured Purified Water
1114;1;Conjured Rye
8075;1;Conjured Sourdough
8078;1;Conjured Sparkling Water
3772;1;Conjured Spring Water
8076;1;Conjured Sweet Roll
5350;1;Conjured Water
9846;2;Conjurer's Bracers
9851;2;Conjurer's Breeches
9853;2;Conjurer's Cinch
9847;2;Conjurer's Cloak
9848;2;Conjurer's Gloves
9849;2;Conjurer's Hood
9850;2;Conjurer's Mantle
9852;2;Conjurer's Robe
9845;2;Conjurer's Shoes
15918;2;Conjurer's Sphere
9844;2;Conjurer's Vest
3208;2;Conk Hammer
286992;3;Construct's Grips
2682;1;Cooked Crab Claw
13927;1;Cooked Glossy Mightfish
2845;1;Copper Axe
2840;1;Copper Bar
3488;2;Copper Battle Axe
2853;1;Copper Bracers
2851;1;Copper Chain Belt
3469;1;Copper Chain Boots
2852;1;Copper Chain Pants
3471;2;Copper Chain Vest
7955;1;Copper Claymore
7166;1;Copper Dagger
2844;1;Copper Mace
4363;1;Copper Modulator
2770;1;Copper Ore
6217;1;Copper Rod
2847;1;Copper Shortsword
4361;1;Copper Tube
4767;2;Coppercloth Gloves
11994;2;Coral Band
3188;2;Coral Claymore
16673;3;Cord of Elements
18251;3;Core Armor Kit
21342;4;Core Felcloth Bag
17012;1;Core Leather
18282;4;Core Marksman Rifle
7075;1;Core of Earth
22527;1;Core of Elements
19162;4;Corehound Belt
16982;4;Corehound Boots
15237;2;Corpse Harvester
10574;3;Corpseshroud
287003;3;Corroded Handguards
282012;2;Corsepickers
10095;2;Councillor's Boots
10097;2;Councillor's Circlet
10098;2;Councillor's Cloak
10096;2;Councillor's Cuffs
10099;2;Councillor's Gloves
10101;2;Councillor's Pants
10102;2;Councillor's Robes
10103;2;Councillor's Sash
15939;2;Councillor's Scepter
10100;2;Councillor's Shoulders
10104;2;Councillor's Tunic
13009;3;Cow King's Hide
2621;2;Cowl of Necromancy
2673;1;Coyote Meat
2684;1;Coyote Steak
2683;1;Crab Cake
4775;0;Cracked Bill
285279;1;Cracked Blacksmith Hammer
2212;0;Cracked Buckler
3179;0;Cracked Dragon Molting
4757;0;Cracked Egg Shells
2122;1;Cracked Leather Belt
2123;1;Cracked Leather Boots
2124;1;Cracked Leather Bracers
2125;1;Cracked Leather Gloves
2126;1;Cracked Leather Pants
2127;1;Cracked Leather Vest
9334;0;Cracked Pottery
2773;0;Cracked Shortbow
5268;0;Cracked Silithid Shell
1414;0;Cracked Sledge
8068;1;Crafted Heavy Shot
8067;1;Crafted Light Shot
8069;1;Crafted Solid Shot
4393;2;Craftsman's Monocle
22625;1;Craftsman's Writ - Baked Salmon
22609;1;Craftsman's Writ - Brightcloth Pants
22600;1;Craftsman's Writ - Dense Weightstone
22621;1;Craftsman's Writ - Flask of Petrification
22615;1;Craftsman's Writ - Gnomish Battle Chicken
22613;1;Craftsman's Writ - Goblin Sapper Charge
22620;1;Craftsman's Writ - Greater Arcane Protection Potion
22619;1;Craftsman's Writ - Greater Frost Protection Potion
22603;1;Craftsman's Writ - Huge Thorium Battleaxe
22601;1;Craftsman's Writ - Imperial Plate Chest
22624;1;Craftsman's Writ - Lightning Eel
22618;1;Craftsman's Writ - Major Healing Potion
22617;1;Craftsman's Writ - Major Mana Potion
22623;1;Craftsman's Writ - Plated Armorfish
22604;1;Craftsman's Writ - Radiant Circlet
22606;1;Craftsman's Writ - Rugged Armor Kit
22611;1;Craftsman's Writ - Runecloth Bag
22610;1;Craftsman's Writ - Runecloth Boots
22612;1;Craftsman's Writ - Runecloth Robe
22608;1;Craftsman's Writ - Runic Leather Pants
22626;1;Craftsman's Writ - Runn Tum Tuber Surprise
22622;1;Craftsman's Writ - Stonescale Eel
22614;1;Craftsman's Writ - Thorium Grenade
22616;1;Craftsman's Writ - Thorium Tube
22602;1;Craftsman's Writ - Volcanic Hammer
22607;1;Craftsman's Writ - Wicked Leather Belt
22605;1;Craftsman's Writ - Wicked Leather Headband
2886;1;Crag Boar Rib
4303;2;Cranial Thumper
2675;1;Crawler Claw
2674;1;Crawler Meat
2895;1;Creeping Pain
2522;1;Crescent Axe
15235;2;Crescent Edge
20416;1;Crest of Beckoning: Fire
20419;1;Crest of Beckoning: Stone
20418;1;Crest of Beckoning: Thunder
20420;1;Crest of Beckoning: Water
3990;0;Crested Buckler
2451;1;Crested Heater Shield
3414;3;Crested Scepter
4481;1;Cresting Charm
6986;0;Crimson Lotus
7055;2;Crimson Silk Belt
7056;2;Crimson Silk Cloak
7064;2;Crimson Silk Gloves
7062;1;Crimson Silk Pantaloons
7063;2;Crimson Silk Robe
7059;2;Crimson Silk Shoulders
7058;1;Crimson Silk Vest
10392;1;Crimson Snake
3775;1;Crippling Poison
3776;1;Crippling Poison II
1081;1;Crisp Spider Meat
12224;1;Crispy Bat Wing
5479;1;Crispy Lizard Tail
3936;0;Crochet Belt
3937;0;Crochet Boots
3938;0;Crochet Bracers
3939;0;Crochet Cloak
3940;0;Crochet Gloves
8749;0;Crochet Hat
3941;0;Crochet Pants
3942;0;Crochet Shoulderpads
3943;0;Crochet Vest
3664;1;Crocolisk Gumbo
2924;1;Crocolisk Meat
3662;1;Crocolisk Steak
1388;1;Crooked Staff
2819;2;Cross Dagger
3380;0;Cross-stitched Belt
3381;0;Cross-stitched Bracers
1782;0;Cross-stitched Cloak
1783;0;Cross-stitched Gloves
1784;0;Cross-stitched Pants
1780;0;Cross-stitched Sandals
1785;0;Cross-stitched Shoulderpads
1786;0;Cross-stitched Vest
284065;2;Crown of Maldazzar
1412;0;Crude Bastard Sword
1512;0;Crude Battle Axe
5427;0;Crude Pocket Watch
4405;1;Crude Scope
3111;1;Crude Throwing Axe
247883;1;Crude Wax Effigy
4100;0;Crumpled Note
19306;1;Crunchy Frog
15287;2;Crusader Bow
10191;2;Crusader's Armguards
10193;2;Crusader's Armor
10197;2;Crusader's Belt
10192;2;Crusader's Boots
10194;2;Crusader's Cloak
10196;2;Crusader's Gauntlets
10198;2;Crusader's Helm
10199;2;Crusader's Leggings
10200;2;Crusader's Pauldrons
10195;2;Crusader's Shield
13303;1;Crusaders' Square Postbox Key
4022;0;Crushing Maul
13199;3;Crushridge Bindings
9332;0;Crusted Bandages
22525;1;Crypt Fiend Parts
2013;2;Cryptbone Staff
1703;1;Crystal Basilisk Spine
20722;3;Crystal Slugthrower
20696;3;Crystal Spiked Maul
5003;2;Crystal Starfire Medallion
15218;2;Crystal Sword
8925;1;Crystal Vial
19960;1;Crystalized Honey
20697;3;Crystalline Threaded Cape
18285;0;Crystallized Mana Shard
10839;1;Crystallized Note
10840;1;Crystallized Note
13037;3;Crystalpine Stinger
7341;1;Cubic Zirconia Ring
2492;1;Cudgel
9360;1;Cuergo's Gold
9361;1;Cuergo's Gold with Worm
2142;1;Cuirboulli Belt
2143;1;Cuirboulli Boots
2144;1;Cuirboulli Bracers
2145;1;Cuirboulli Gloves
2146;1;Cuirboulli Pants
2141;1;Cuirboulli Vest
284104;2;Cultist's Cuffs
4599;1;Cured Ham Steak
4236;1;Cured Heavy Hide
236;1;Cured Leather Armor
1849;1;Cured Leather Belt
238;1;Cured Leather Boots
1850;1;Cured Leather Bracers
239;1;Cured Leather Gloves
237;1;Cured Leather Pants
4231;1;Cured Light Hide
4233;1;Cured Medium Hide
15407;1;Cured Rugged Hide
8172;1;Cured Thick Hide
3665;1;Curiously Tasty Omelet
23022;1;Curmudgeon's Payoff
2815;3;Curve-bladed Ripper
1701;0;Curved Basilisk Claw
2632;2;Curved Dagger
1696;0;Curved Raptor Talon
4590;0;Curved Yellow Bill
851;1;Cutlass
3231;2;Cutthroat Pauldrons
15132;2;Cutthroat's Armguards
15136;2;Cutthroat's Belt
15131;2;Cutthroat's Boots
15133;2;Cutthroat's Buckler
15135;2;Cutthroat's Cape
15134;2;Cutthroat's Hat
15140;2;Cutthroat's Mantle
15137;2;Cutthroat's Mitts
15139;2;Cutthroat's Pants
15130;2;Cutthroat's Vest
922;1;Dacian Falx
414;1;Dalaran Sharp
5110;1;Dalaran Wizard's Robe
13008;3;Dalewind Trousers
6304;0;Damp Diary Page (Day 4)
6306;0;Damp Diary Page (Day 512)
6305;0;Damp Diary Page (Day 87)
3330;2;Dargol's Hauberk
12248;2;Daring Dirk
12003;1;Dark Dwarven Lager
15254;2;Dark Espadon
13896;1;Dark Green Wedding Hanbok
5257;3;Dark Hooded Cape
11325;1;Dark Iron Ale Mug
11944;0;Dark Iron Baby Booties
11371;1;Dark Iron Bar
16005;1;Dark Iron Bomb
20039;4;Dark Iron Boots
17014;4;Dark Iron Bracers
17016;3;Dark Iron Destroyer
19164;4;Dark Iron Gauntlets
19148;4;Dark Iron Helm
5108;1;Dark Iron Leather
17013;4;Dark Iron Leggings
11606;2;Dark Iron Mail
11370;1;Dark Iron Ore
11608;3;Dark Iron Pulverizer
17015;3;Dark Iron Reaver
18945;1;Dark Iron Residue
16004;3;Dark Iron Rifle
22528;1;Dark Iron Scraps
11605;2;Dark Iron Shoulders
11607;3;Dark Iron Sunderer
11197;1;Dark Keeper Key
4249;2;Dark Leather Belt
2315;1;Dark Leather Boots
2316;1;Dark Leather Cloak
4248;2;Dark Leather Gloves
5961;2;Dark Leather Pants
4252;2;Dark Leather Shoulders
2317;2;Dark Leather Tunic
13122;3;Dark Phantom Cape
20520;2;Dark Rune
2232;2;Dark Runner Boots
4333;1;Dark Silk Shirt
10822;1;Dark Whelpling
20720;3;Dark Whisper Blade
13888;1;Darkclaw Lobster
14237;2;Darkmist Armor
14240;2;Darkmist Bands
14238;2;Darkmist Boots
14239;2;Darkmist Cape
285102;2;Darkmist Dirk
14245;2;Darkmist Girdle
14241;2;Darkmist Handguards
14243;2;Darkmist Mantle
15980;2;Darkmist Orb
14242;2;Darkmist Pants
14246;2;Darkmist Wizard Hat
14244;2;Darkmist Wraps
19223;1;Darkmoon Dog
19295;1;Darkmoon Flower
19221;1;Darkmoon Special Reserve
19291;1;Darkmoon Storage Box
20550;3;Darkrune Breastplate
20549;3;Darkrune Gauntlets
20551;3;Darkrune Helm
12238;1;Darkshore Grouper
19693;3;Darksoul Breastplate
19694;3;Darksoul Leggings
19695;3;Darksoul Shoulders
12802;3;Darkspear
2084;2;Darksteel Bastard Sword
12987;3;Darkweave Breeches
6366;1;Darkwood Fishing Pole
2070;1;Darnassian Bleu
22133;1;Darnassus Gift Collection
21030;1;Darnassus Kimchi Pie
22290;1;Darnassus Pledge Collection
252483;4;Dawn Armor
19052;3;Dawn Treaders
12774;3;Dawn's Edge
12625;3;Dawnbringer Shoulders
869;4;Dazzling Longsword
7944;2;Dazzling Mithril Rapier
4369;2;Deadly Blunderbuss
3490;2;Deadly Bronze Poniard
15243;2;Deadly Kris
2892;1;Deadly Poison
2893;1;Deadly Poison II
8984;1;Deadly Poison III
8985;1;Deadly Poison IV
20844;1;Deadly Poison V
10546;1;Deadly Scope
3137;1;Deadly Throwing Axe
3295;1;Deadman Blade
3293;1;Deadman Cleaver
3294;1;Deadman Club
3296;1;Deadman Dagger
1927;2;Deadmines Cleaver
13025;3;Deadwood Sledge
13049;3;Deanship Claymore
286981;3;Death Bindings
284199;2;Death Howl's Guise
248822;1;Death Lotus
15273;2;Death Striker
10581;3;Death's Head Vestment
10628;3;Deathblow
286999;3;Deathcrawler's Chest
282049;2;Deathmaw's Guise
5173;1;Deathweed
3740;2;Decapitating Sword
5107;1;Deckhand's Shirt
20405;1;Decoded Tablet Transcription
20541;1;Decoded Twilight Text
20545;1;Decoded Twilight Text
20552;1;Decoded Twilight Text
20676;1;Decoded Twilight Text
20677;1;Decoded Twilight Text
20678;1;Decoded Twilight Text
20679;1;Decoded Twilight Text
3674;0;Decomposed Boot
11943;0;Deed to Thandol Span
286998;3;Deep Flora Bindings
19225;1;Deep Fried Candybar
8953;1;Deep Fried Plantains
10506;2;Deepdive Helmet
13120;3;Deepfury Bracers
8150;1;Deeprock Salt
17119;1;Deeprun Rat Kabob
3204;2;Deepwood Bracers
9311;1;Default Stationery
6573;2;Defender Boots
6574;2;Defender Bracers
6575;2;Defender Cloak
6577;2;Defender Gauntlets
6576;2;Defender Girdle
6578;2;Defender Leggings
6572;2;Defender Shield
6579;1;Defender Spaulders
6580;2;Defender Tunic
287020;3;Defias Enforcer's Chest
287019;3;Defias Enforcer's Mask
287021;3;Defias Enforcer's Prowlers
1077;2;Defias Mage Ring
1928;2;Defias Mage Staff
1925;2;Defias Rapier
1076;2;Defias Renegade Ring
3987;0;Deflecting Tower
2766;0;Deft Stiletto
16006;1;Delicate Arcanite Converter
5636;0;Delicate Feather
6302;0;Delicate Insect Wing
11416;0;Delicate Ribcage
4607;1;Delicious Cave Mold
12054;2;Demon Band
15246;2;Demon Blade
12628;3;Demon Forged Breastplate
10366;2;Demon Guard
287035;3;Demon Worshipper's Necklace
15240;2;Demon's Claw
273943;4;Demonheart Boots
273941;4;Demonheart Gloves
273940;4;Demonheart Leggings
273942;4;Demonheart Spaulders
12058;2;Demonic Bone Ring
16583;1;Demonic Figurine
248821;1;Demonsage
13044;3;Demonslayer
284708;2;Demonstrike Emblem
287032;3;Den Champion's Binding
15992;1;Dense Blasting Powder
18641;1;Dense Dynamite
12644;1;Dense Grinding Stone
12404;1;Dense Sharpening Stone
11305;2;Dense Shortbow
12365;1;Dense Stone
3203;3;Dense Triangle Mace
12643;1;Dense Weightstone
1166;1;Dented Buckler
17183;1;Dented Buckler
6351;1;Dented Crate
279263;4;Depleted Thorium Sabatons
4095;1;Deprecate Snare Kit
286997;3;Depth-Risen Leggings
6600;2;Dervish Belt
6601;2;Dervish Boots
6602;2;Dervish Bracers
6598;2;Dervish Buckler
6604;2;Dervish Cape
6605;2;Dervish Gloves
6607;2;Dervish Leggings
7415;2;Dervish Spaulders
6603;2;Dervish Tunic
12043;2;Desert Choker
12013;2;Desert Ring
2241;2;Desperado Cape
647;4;Destiny
6522;1;Deviate Fish
6470;1;Deviate Scale
6468;3;Deviate Scale Belt
6466;2;Deviate Scale Cloak
6467;2;Deviate Scale Gloves
15063;3;Devilsaur Gauntlets
15417;1;Devilsaur Leather
15062;3;Devilsaur Leggings
16696;3;Devout Belt
16697;3;Devout Bracers
16692;3;Devout Gloves
2194;3;Diamond Hammer
284848;2;Diamond Studded Belt
15227;2;Diamond-Tip Bludgeon
23578;1;Diet McWeaksauce
5478;1;Dig Rat Stew
9465;3;Digmaster 5000
6182;1;Dim Torch
15219;2;Dimensional Blade
18984;2;Dimensional Ripper - Everlook
260823;1;Dimensional Transporter - Mt. Hyjal
287040;3;Dinosaur Hide Belt
8186;2;Dire Wand
893;0;Dire Wolf Fang
13075;3;Direwing Legguards
21023;1;Dirge's Kickin' Chimaerok Chops
2139;1;Dirk
2781;0;Dirty Blunderbuss
5121;0;Dirty Kodo Scale
1835;1;Dirty Leather Belt
210;1;Dirty Leather Boots
1836;1;Dirty Leather Bracers
714;1;Dirty Leather Gloves
209;1;Dirty Leather Pants
85;1;Dirty Leather Vest
2591;0;Dirty Trogg Cloth
7351;1;Disciple's Boots
7350;1;Disciple's Bracers
6514;1;Disciple's Cloak
6515;1;Disciple's Gloves
6267;2;Disciple's Pants
6512;2;Disciple's Robe
6513;1;Disciple's Sash
15932;2;Disciple's Stein
6266;2;Disciple's Vest
4814;0;Discolored Fang
4596;1;Discolored Healing Potion
247240;1;Discolored Healing Potion
3164;1;Discolored Worg Heart
4388;1;Discombobulator Ray
20769;1;Disgusting Oozeling
250952;1;Disorienting Smog Potion
284043;2;Dissolved Link Legguards
246948;1;Distilled Firewater
15258;2;Divine Warblade
15274;2;Diviner Long Staff
12778;1;Document Chest
18234;0;Document from Boomstick Imports
14579;2;Dokebi Boots
14580;2;Dokebi Bracers
14608;2;Dokebi Buckler
14582;2;Dokebi Cape
14581;2;Dokebi Chestguard
14578;2;Dokebi Cord
14583;2;Dokebi Gloves
14584;2;Dokebi Hat
14585;2;Dokebi Leggings
14587;2;Dokebi Mantle
13053;3;Doombringer
12535;3;Doomforged Straightedge
3413;3;Doomspike
927;1;Double Axe
1717;3;Double Link Tunic
3808;0;Double Mail Belt
3809;0;Double Mail Boots
3810;0;Double Mail Bracers
8748;0;Double Mail Coif
3812;0;Double Mail Gloves
3813;0;Double Mail Pants
3814;0;Double Mail Shoulderpads
3815;0;Double Mail Vest
2098;3;Double-barreled Shotgun
2499;1;Double-bladed Axe
3811;0;Double-Stitched Cloak
2613;1;Double-stitched Robes
4314;1;Double-stitched Woolen Shoulders
15282;2;Dragon Finger
12217;1;Dragonbreath Chili
250953;1;Dragonfire Potion
1955;2;Dragonmaw Chain Boots
753;2;Dragonmaw Shortsword
12057;2;Dragonscale Band
8367;3;Dragonscale Breastplate
8347;3;Dragonscale Gauntlets
1677;2;Drake-scale Vest
13133;3;Drakesfire Epaulets
12999;3;Drakewing Bands
9154;1;Draught of Detect Undead
9197;1;Draught of Dream Vision
4088;2;Dreadblade
16702;3;Dreadmist Belt
16703;3;Dreadmist Bracers
16705;3;Dreadmist Wraps
282021;2;Dreadscorn's Spaulders
284070;2;Dreadwhisper's Touch
11176;1;Dream Dust
279513;4;Dream's Divide
249234;2;Dreambough Wand
4829;2;Dreamer's Belt
13463;1;Dreamfoil
12190;1;Dreamless Sleep Potion
20381;2;Dreamscale
20380;4;Dreamscale Breastplate
13010;3;Dreamsinger Legguards
7752;3;Dreamslayer
13123;3;Dreamwalker Armor
10041;3;Dreamweave Circlet
10019;3;Dreamweave Gloves
10021;3;Dreamweave Vest
6836;1;Dress Shoes
6293;0;Dried Bat Blood
8948;1;Dried King Bolete
19936;0;Dried Scorpid Carapace
7094;1;Driftwood Branch
1394;2;Driftwood Club
4585;0;Dripping Spider Mandible
4873;0;Dry Hardened Barnacle
2687;1;Dry Pork Ribs
5364;0;Dry Salt Lick
4872;0;Dry Scorpid Eye
1384;1;Dull Blade
6438;0;Dull Elemental Bracer
537;0;Dull Frenzy Scale
1201;1;Dull Heater Shield
4779;0;Dull Kodo Tooth
10404;2;Durable Belt
9820;2;Durable Boots
9821;2;Durable Bracers
9822;2;Durable Cape
9823;2;Durable Gloves
10289;2;Durable Hat
9825;2;Durable Pants
9826;2;Durable Robe
15935;2;Durable Rod
9824;2;Durable Shoulders
9819;2;Durable Tunic
5211;1;Dusk Wand
2205;3;Duskbringer
10063;2;Duskwoven Amice
10059;2;Duskwoven Bracers
15936;2;Duskwoven Branch
10060;2;Duskwoven Cape
10062;2;Duskwoven Gloves
10064;2;Duskwoven Pants
10065;2;Duskwoven Robe
10058;2;Duskwoven Sandals
10066;2;Duskwoven Sash
10057;2;Duskwoven Tunic
10061;2;Duskwoven Turban
7387;2;Dusky Belt
7390;2;Dusky Boots
7378;2;Dusky Bracers
7374;2;Dusky Leather Armor
7373;2;Dusky Leather Leggings
4290;2;Dust Bowl
2928;1;Dust of Decay
8924;1;Dust of Deterioration
2099;4;Dwarven Hand Cannon
2073;2;Dwarven Hatchet
22173;1;Dwarven Homebrew
2072;2;Dwarven Magestaff
422;1;Dwarven Mild
269502;2;Dwarven Plate
4591;0;Eagle Eye
13023;3;Eaglehorn Long Bow
9402;3;Earthborn Kilt
7352;2;Earthen Leather Shoulders
253999;1;Earthen Leggings
9381;3;Earthen Rod
7061;2;Earthen Silk Belt
254019;2;Earthen Silk Cuffs
254017;1;Earthen Silk Gloves
254015;1;Earthen Silk Hood
254033;2;Earthen Silk Shoulders
254013;1;Earthen Silk Slippers
7051;2;Earthen Vest
254093;2;Earthenweave Boots
254077;2;Earthenweave Cord
254137;2;Earthenweave Crown
254131;2;Earthenweave Cuffs
254075;2;Earthenweave Gloves
254125;2;Earthenweave Leggings
254119;2;Earthenweave Mantle
254121;2;Earthenweave Vest
16838;4;Earthfury Belt
16840;4;Earthfury Bracers
2449;1;Earthroot
288900;4;Earthshaker
7809;1;Easter Dress
19170;4;Ebon Hand
8196;2;Ebon Scimitar
7947;2;Ebon Shiv
1994;2;Ebonclaw Reaver
8265;2;Ebonhold Armor
8269;2;Ebonhold Boots
8275;2;Ebonhold Buckler
8266;2;Ebonhold Cloak
8267;2;Ebonhold Gauntlets
8268;2;Ebonhold Girdle
8270;2;Ebonhold Helmet
8271;2;Ebonhold Leggings
8272;2;Ebonhold Shoulderpads
8264;2;Ebonhold Wristguards
10571;3;Ebony Boneclub
17704;2;Edge of Winter
3196;2;Edged Bastard Sword
14551;4;Edgemaster's Handguards
17198;1;Egg Nog
18339;2;Eidolon Cloak
18340;3;Eidolon Talisman
19236;3;Eight of Beasts
19275;3;Eight of Elementals
19284;3;Eight of Portals
19265;3;Eight of Warlords
20015;0;Elder Raptor Feathers
13013;3;Elder Wizard's Mantle
7609;2;Elder's Amber Stave
7354;2;Elder's Boots
7355;2;Elder's Bracers
7356;2;Elder's Cloak
7366;2;Elder's Gloves
7357;2;Elder's Hat
7367;2;Elder's Mantle
7353;2;Elder's Padded Armor
7368;2;Elder's Pants
7369;2;Elder's Robe
7370;2;Elder's Sash
13305;1;Elders' Square Postbox Key
279254;4;Elderwild Pants
279252;4;Elderwild Waistcord
10216;2;Elegant Belt
10211;2;Elegant Boots
10213;2;Elegant Bracers
10219;2;Elegant Circlet
10212;2;Elegant Cloak
19028;1;Elegant Dress
10214;2;Elegant Gloves
10217;2;Elegant Leggings
10210;2;Elegant Mantle
10215;2;Elegant Robes
15940;2;Elegant Scepter
10218;2;Elegant Tunic
11420;0;Elegant Writing Tool
7069;1;Elemental Air
20698;4;Elemental Attuned Blade
7067;1;Elemental Earth
18672;2;Elemental Ember
7068;1;Elemental Fire
18567;1;Elemental Flux
944;4;Elemental Mage Staff
9434;3;Elemental Raiment
18262;2;Elemental Sharpening Stone
7070;1;Elemental Water
19267;4;Elementals Deck
17771;5;Elementium Bar
18562;4;Elementium Ore
4835;2;Elite Shoulders
8949;1;Elixir of Agility
13453;1;Elixir of Brute Force
250328;1;Elixir of Cunning
3389;1;Elixir of Defense
8951;1;Elixir of Defense
9233;1;Elixir of Detect Demon
3828;1;Elixir of Detect Lesser Invisibility
250350;1;Elixir of Ferocity
6373;1;Elixir of Firepower
250334;1;Elixir of Fortitude
17708;1;Elixir of Frost Power
6662;1;Elixir of Giant Growth
9187;1;Elixir of Greater Agility
21546;1;Elixir of Greater Firepower
250335;1;Elixir of Greater Fortitude
9179;1;Elixir of Greater Intellect
250347;1;Elixir of Greater Spirit
9206;1;Elixir of Greater Strength
18294;1;Elixir of Greater Water Breathing
250354;1;Elixir of Intellect
3390;1;Elixir of Lesser Agility
3825;1;Elixir of Lesser Fortitude
250353;1;Elixir of Lesser Intellect
250345;1;Elixir of Lesser Spirit
2454;1;Elixir of Lion's Strength
2457;1;Elixir of Minor Agility
5997;1;Elixir of Minor Defense
247755;1;Elixir of Minor Force
2458;1;Elixir of Minor Fortitude
250344;1;Elixir of Minor Spirit
250343;1;Elixir of Nature Power
3391;1;Elixir of Ogre's Strength
3386;1;Elixir of Poison Resistance
250338;1;Elixir of Sages
9264;1;Elixir of Shadow Power
250346;1;Elixir of Spirit
250349;1;Elixir of Strength
13445;1;Elixir of Superior Defense
250351;1;Elixir of the Grizzly
13452;1;Elixir of the Mongoose
250337;1;Elixir of the Owl
250329;1;Elixir of the Phalanx
13447;1;Elixir of the Sages
250348;1;Elixir of the Whale
5996;1;Elixir of Water Breathing
8827;1;Elixir of Water Walking
250336;1;Elixir of Wicked Regeneration
3383;1;Elixir of Wisdom
14465;2;Elunarian Belt
14458;2;Elunarian Boots
14459;2;Elunarian Cloak
14457;2;Elunarian Cuffs
14460;2;Elunarian Diadem
14461;2;Elunarian Handgrips
14462;2;Elunarian Sarong
14464;2;Elunarian Silk Robes
14463;2;Elunarian Spaulders
15968;2;Elunarian Sphere
14456;2;Elunarian Vest
21536;1;Elune Stone
21713;1;Elune's Candle
13125;3;Elven Chain Boots
269501;2;Elven Chain Wristguards
2564;3;Elven Spirit Claws
5215;2;Ember Wand
14236;2;Embersilk Boots
14226;2;Embersilk Bracelets
14229;2;Embersilk Cloak
14235;2;Embersilk Cord
14228;2;Embersilk Coronet
14233;2;Embersilk Leggings
14232;2;Embersilk Mantle
14231;2;Embersilk Mitts
14234;2;Embersilk Robes
15979;2;Embersilk Stave
14230;2;Embersilk Tunic
5005;2;Emberspark Pendant
6398;2;Emblazoned Belt
4051;2;Emblazoned Boots
4049;2;Emblazoned Bracers
4064;2;Emblazoned Buckler
6396;2;Emblazoned Chestpiece
4715;2;Emblazoned Cloak
6397;2;Emblazoned Gloves
4048;2;Emblazoned Hat
4050;2;Emblazoned Leggings
6399;2;Emblazoned Shoulders
2309;2;Embossed Leather Boots
2310;1;Embossed Leather Cloak
4239;1;Embossed Leather Gloves
4242;2;Embossed Leather Pants
2300;2;Embossed Leather Vest
9966;2;Embossed Plate Armor
9973;2;Embossed Plate Boots
9972;2;Embossed Plate Bracers
9967;2;Embossed Plate Gauntlets
9968;2;Embossed Plate Girdle
9969;2;Embossed Plate Helmet
9970;2;Embossed Plate Leggings
9971;2;Embossed Plate Pauldrons
9935;2;Embossed Plate Shield
2435;1;Embroidered Armor
3587;1;Embroidered Belt
2438;1;Embroidered Boots
3588;1;Embroidered Bracers
2440;1;Embroidered Gloves
3892;1;Embroidered Hat
2437;1;Embroidered Pants
10275;2;Emerald Breastplate
10277;2;Emerald Gauntlets
10278;2;Emerald Girdle
10279;2;Emerald Helm
10280;2;Emerald Legplates
10281;2;Emerald Pauldrons
10276;2;Emerald Sabatons
10365;2;Emerald Shield
10282;2;Emerald Vambraces
260806;1;Emergency Field Cloak
4558;0;Empty Barrel
8430;0;Empty Dew Gland
21174;1;Empty Festive Mug
5431;0;Empty Hip Flask
5223;1;Empty Mana Gem
5227;1;Empty Mana Jewel
5406;1;Empty Minor Bloodstone
10457;0;Empty Sea Snail Shell
19935;0;Empty Venom Sac
3371;1;Empty Vial
5368;0;Empty Wallet
21830;1;Empty Wrapper
4765;2;Enamelled Broadsword
12776;3;Enchanted Battlehammer
13119;3;Enchanted Kodo Bracers
12810;1;Enchanted Leather
22246;2;Enchanted Mageweave Pouch
22248;2;Enchanted Runecloth Bag
12655;1;Enchanted Thorium Bar
12618;3;Enchanted Thorium Breastplate
12620;3;Enchanted Thorium Helm
12619;3;Enchanted Thorium Leggings
4791;1;Enchanted Water
4322;2;Enchanter's Cowl
287025;3;Enchantresses' Spire
14761;2;Enduring Belt
14762;2;Enduring Boots
14759;2;Enduring Bracers
14760;2;Enduring Breastplate
14766;2;Enduring Breeches
3020;3;Enduring Cap
14763;2;Enduring Cape
14765;2;Enduring Circlet
14764;2;Enduring Gauntlets
14767;2;Enduring Pauldrons
15990;2;Enduring Shield
9397;3;Energy Cloak
10647;1;Engineer's Ink
1659;2;Engineering Gloves
10234;2;Engraved Boots
10229;2;Engraved Bracers
10230;2;Engraved Breastplate
10231;2;Engraved Cape
10232;2;Engraved Gauntlets
10233;2;Engraved Girdle
10235;2;Engraved Helm
10236;2;Engraved Leggings
10237;2;Engraved Pauldrons
10363;2;Engraved Wall
13145;3;Enormous Ogre Belt
13724;1;Enriched Manna Biscuit
7551;2;Entwined Opaline Talisman
287026;3;Escape Plan
2024;1;Espadon
8923;1;Essence of Agony
7082;2;Essence of Air
273129;1;Essence of Anarchy
7076;2;Essence of Earth
7078;2;Essence of Fire
2930;1;Essence of Pain
12808;2;Essence of Undeath
7080;2;Essence of Water
14330;2;Eternal Bindings
14329;2;Eternal Boots
14328;2;Eternal Chestguard
14331;2;Eternal Cloak
14337;2;Eternal Cord
14332;2;Eternal Crown
14333;2;Eternal Gloves
15989;2;Eternal Rod
14334;2;Eternal Sarong
14335;2;Eternal Spaulders
14336;2;Eternal Wraps
279255;4;Eternity Pauldrons
5760;2;Eternium Lockbox
279262;4;Evergreen Shield
18287;1;Evermurky
11404;1;Evil Bat Eye
2567;3;Evocator's Blade
14983;2;Exalted Armsplints
14981;2;Exalted Epaulets
14976;2;Exalted Gauntlets
14977;2;Exalted Girdle
14975;2;Exalted Harness
14979;2;Exalted Helmet
14980;2;Exalted Legplates
14978;2;Exalted Sabatons
14982;2;Exalted Shield
287068;3;Excavated Dagger
9386;3;Excavator's Brand
13018;3;Executioner's Cleaver
8444;1;Executioner's Key
4818;2;Executioner's Sword
7066;1;Exotic Silk Dress
16072;1;Expert Cookbook
16084;1;Expert First Aid - Under Wraps
16083;1;Expert Fishing - The Bass and You
9375;3;Expert Goldminer's Helmet
3465;2;Exploding Shot
1178;1;Explosive Rocket
4384;1;Explosive Sheep
5105;1;Explosive Shell
8188;2;Explosive Shotgun
1625;2;Exquisite Flamberge
7296;0;Extinguished Torch
5266;3;Eye of Adaegus
3075;4;Eye of Flame
9480;3;Eyegouger
260821;2;EZ and SAF Field Transporter: Mt. Hyjal
260802;1;EZ-Thro Bronze Mortar
260795;1;EZ-Thro Copper Bomb XL
260817;1;EZ-Thro Dark Bomb
6714;1;Ez-Thro Dynamite
18588;1;Ez-Thro Dynamite II
260819;2;EZ-Thro Field Transporter: Gadgetzan
260801;1;EZ-Thro Fireproof Fuse
260803;1;EZ-Thro Grenade
260829;2;EZ-Thro Magnetic Displacer
260818;1;EZ-Thro Mana Bomb
260815;1;EZ-Thro Shell
260816;1;EZ-Thro Thorium Grenade
260808;1;EZ-Thro Tru-Trigger
260794;1;EZ-Thro Wrap
13364;0;Ezra Grimm's Advertisement
13307;1;Ezra Grimm's Postbox Key
1483;3;Face Smasher
3818;1;Fadeleaf
7549;2;Fairy's Embrace
17195;1;Fake Mistletoe
2528;1;Falchion
7552;2;Falcon's Hook
11941;0;False Documents
3724;0;Familiar Claw
3723;0;Familiar Fang
3722;0;Familiar Hide
3725;0;Familiar Horn
3335;1;Farmer's Broom
3334;1;Farmer's Shovel
11937;1;Fat Sack of Coins
284285;2;Feardred's Gauntlets
3464;2;Feathered Arrow
8349;3;Feathered Breastplate
5971;2;Feathered Cape
3011;2;Feathered Headdress
13113;3;Feathermoon Headdress
11417;0;Feathery Wing
2777;0;Feeble Shortbow
1413;0;Feeble Sword
1121;3;Feet of the Lynx
279269;4;Fel Cape
248819;1;Fel Crystal
21939;1;Fel Elemental Rod
248824;1;Fel Hide
248825;1;Fel Leather
932;1;Fel Steed Saddlebags
279271;1;Felblood Soul Bag
14256;1;Felcloth
21341;3;Felcloth Bag
14108;2;Felcloth Boots
18407;3;Felcloth Gloves
14111;2;Felcloth Hood
14107;2;Felcloth Pants
14106;2;Felcloth Robe
14112;2;Felcloth Shoulders
16806;4;Felheart Belt
16804;4;Felheart Bracers
15239;2;Felstone Reaver
12010;2;Fen Ring
15306;2;Feral Bindings
4766;2;Feral Blade
15307;2;Feral Buckler
15309;2;Feral Cloak
15308;2;Feral Cord
15310;2;Feral Gloves
15311;2;Feral Harness
15312;2;Feral Leggings
15305;2;Feral Shoes
15313;1;Feral Shoulder Pads
5013;1;Fertile Bulb
21154;1;Festival Dress
21747;1;Festival Firecracker
13304;1;Festival Lane Postbox Key
20908;1;Festival of Nian Firework
21542;1;Festival Suit
9286;2;Field Plate Armor
9289;2;Field Plate Boots
9287;2;Field Plate Gauntlets
9288;2;Field Plate Girdle
9290;2;Field Plate Helmet
9291;2;Field Plate Leggings
9292;2;Field Plate Pauldrons
7496;2;Field Plate Shield
9285;2;Field Plate Vambraces
18232;1;Field Repair Bot 74A
15266;2;Fierce Mauler
16989;4;Fiery Chain Girdle
16988;4;Fiery Chain Shoulders
4797;2;Fiery Cloak
17010;3;Fiery Core
4557;0;Fiery Gland
12631;3;Fiery Plate Gauntlets
870;4;Fiery War Axe
7736;3;Fight Club
15212;2;Fighter Broadsword
13930;1;Filet of Redgill
21171;1;Filled Festive Mug
5476;1;Fillet of Frenzy
3927;1;Fine Aged Cheddar
4246;1;Fine Leather Belt
2307;1;Fine Leather Boots
2308;2;Fine Leather Cloak
2312;2;Fine Leather Gloves
5958;2;Fine Leather Pants
4243;2;Fine Leather Tunic
15808;1;Fine Light Crossbow
11304;2;Fine Longbow
13816;0;Fine Longsword
5119;0;Fine Loose Hair
3767;0;Fine Parchment
4023;0;Fine Pointed Dagger
3010;0;Fine Sand
4560;1;Fine Scimitar
11303;2;Fine Shortbow
2321;1;Fine Thread
1351;2;Fingerbone Bracers
6202;1;Fingerless Gloves
10500;2;Fire Goggles
6371;1;Fire Oil
6049;1;Fire Protection Potion
5069;2;Fire Wand
12979;3;Firebane Cloak
286569;2;Firebird Leggings
4625;1;Firebloom
6359;1;Firefin Snapper
282568;2;Fireflare Handwraps
13129;3;Firemane Leggings
4836;2;Fireproof Orb
8184;2;Firestarter
21569;1;Firework Launcher
2955;2;First Mate Hat
17058;1;Fish Oil
6987;1;Fish Scale
5361;0;Fishbone Toothpick
2763;0;Fisherman Knife
6256;1;Fishing Pole
19978;1;Fishing Tournament!
281891;2;Fishscale Hauberk
5066;1;Fissure Plant
878;0;Fist-sized Spinneret
19233;3;Five of Beasts
19272;3;Five of Elementals
19281;3;Five of Portals
19262;3;Five of Warlords
19299;1;Fizzy Faire Drink
2594;1;Flagon of Dwarven Honeymead
925;1;Flail
2521;1;Flamberge
4376;1;Flame Deflector
282080;2;Flame Seared Signet
284667;3;Flame Seared Sword
9483;3;Flaming Incinerator
766;1;Flanged Mace
250069;1;Flank au Poivre
16979;4;Flarecore Gloves
19165;4;Flarecore Leggings
16980;4;Flarecore Mantle
19156;4;Flarecore Robe
18263;4;Flarecore Wraps
4852;1;Flash Bomb
4960;1;Flash Pellet
5140;1;Flash Powder
8152;1;Flask of Big Mojo
13513;1;Flask of Chromatic Resistance
13511;1;Flask of Distilled Wisdom
8151;1;Flask of Mojo
274273;1;Flask of Natural Accuracy
274274;1;Flask of Natural Aggression
274275;1;Flask of Natural Precision
274276;1;Flask of Natural Swiftness
814;1;Flask of Oil
13506;1;Flask of Petrification
2593;1;Flask of Stormwind Tawny
13512;1;Flask of Supreme Power
13510;1;Flask of the Titans
16007;3;Flawless Arcanite Rifle
7340;1;Flawless Diamond Solitaire
3180;0;Flecked Raptor Scale
4445;2;Flesh Carver
7307;1;Flesh Eating Worm
3336;2;Flesh Piercer
282004;2;Flesheater's Scales
7348;2;Fletcher's Gloves
2649;0;Flimsy Chain Belt
2650;0;Flimsy Chain Boots
2651;0;Flimsy Chain Bracers
2652;0;Flimsy Chain Cloak
2653;0;Flimsy Chain Gloves
2654;0;Flimsy Chain Pants
2656;0;Flimsy Chain Vest
4471;1;Flint and Tinder
7755;3;Flintrock Shoulders
871;4;Flurry Axe
4368;2;Flying Tiger Goggles
1405;2;Foamspittle Staff
5363;0;Folded Handkerchief
48;0;Footpad's Pants
49;1;Footpad's Shirt
47;1;Footpad's Shoes
20009;1;For the Light!
18168;4;Force Reactive Disk
252453;1;Forceful Heavy Armor Kit
252437;1;Forceful Medium Armor Kit
252488;1;Forceful Rugged Armor Kit
252463;1;Forceful Thick Armor Kit
10554;2;Foreman Pants
10553;2;Foreman Vest
2168;2;Foreman's Boots
2167;2;Foreman's Gloves
2166;2;Foreman's Leggings
6383;2;Forest Buckler
4710;2;Forest Cloak
279260;4;Forest Defender's Axe
12011;2;Forest Hoop
6382;2;Forest Leather Belt
3057;2;Forest Leather Boots
3202;2;Forest Leather Bracers
3055;2;Forest Leather Chestpiece
3058;2;Forest Leather Gloves
4709;2;Forest Leather Mantle
3056;2;Forest Leather Pants
4604;1;Forest Mushroom Cap
12040;2;Forest Pendant
2590;0;Forest Spider Webbing
2278;3;Forest Tracker Epaulets
790;2;Forester's Axe
9433;3;Forgotten Wraps
6444;0;Forked Tongue
13895;1;Formal Dangui
4334;1;Formal White Shirt
15636;2;Formidable Belt
15629;2;Formidable Bracers
15632;2;Formidable Cape
15631;2;Formidable Chestpiece
15634;2;Formidable Circlet
15633;2;Formidable Crest
15635;2;Formidable Gauntlets
15637;2;Formidable Legguards
15630;2;Formidable Sabatons
15638;2;Formidable Shoulder Pads
249537;1;Formula: Brilliant Wand
249521;1;Formula: Dormant Heart of the Mountain
249512;1;Formula: Dreambough Wand
249507;1;Formula: Dreamstaff
249511;1;Formula: Enchant 2H Weapon - Lesser Agility
6349;1;Formula: Enchant 2H Weapon - Lesser Intellect
11038;2;Formula: Enchant 2H Weapon - Lesser Spirit
249513;1;Formula: Enchant 2H Weapon - Lesser Strength
16249;2;Formula: Enchant 2H Weapon - Major Intellect
16255;2;Formula: Enchant 2H Weapon - Major Spirit
249526;1;Formula: Enchant 2H Weapon - Mighty Healing Power
249525;1;Formula: Enchant 2H Weapon - Mighty Spell Power
274394;1;Formula: Enchant 2H Weapon - Spellblasting
249523;1;Formula: Enchant 2H Weapon - Strength
16247;2;Formula: Enchant 2H Weapon - Superior Impact
16245;2;Formula: Enchant Boots - Greater Agility
16215;2;Formula: Enchant Boots - Greater Stamina
11167;2;Formula: Enchant Boots - Lesser Spirit
6377;2;Formula: Enchant Boots - Minor Agility
16220;2;Formula: Enchant Boots - Spirit
249488;1;Formula: Enchant Bracer - Agility
11223;2;Formula: Enchant Bracer - Deflection
249514;1;Formula: Enchant Bracer - Greater Agility
16214;2;Formula: Enchant Bracer - Greater Intellect
274401;1;Formula: Enchant Bracer - Greater Spellpower
11204;2;Formula: Enchant Bracer - Greater Spirit
11225;2;Formula: Enchant Bracer - Greater Stamina
249486;1;Formula: Enchant Bracer - Lesser Agility
11163;2;Formula: Enchant Bracer - Lesser Deflection
249489;1;Formula: Enchant Bracer - Lesser Healing Power
6375;2;Formula: Enchant Bracer - Lesser Spirit
11101;2;Formula: Enchant Bracer - Lesser Strength
249475;1;Formula: Enchant Bracer - Minor Healing Power
249474;1;Formula: Enchant Bracer - Minor Intellect
6344;2;Formula: Enchant Bracer - Minor Spirit
6347;2;Formula: Enchant Bracer - Minor Strength
249524;1;Formula: Enchant Bracer - Superior Agility
249539;1;Formula: Enchant Bracer - Superior Deflection
249538;1;Formula: Enchant Bracer - Superior Intellect
16218;2;Formula: Enchant Bracer - Superior Spirit
16251;2;Formula: Enchant Bracer - Superior Stamina
16246;2;Formula: Enchant Bracer - Superior Strength
249510;1;Formula: Enchant Chest - Absorption
16253;2;Formula: Enchant Chest - Greater Stats
6346;2;Formula: Enchant Chest - Lesser Intellect
16242;2;Formula: Enchant Chest - Major Intellect
16221;1;Formula: Enchant Chest - Major Stamina
6342;2;Formula: Enchant Chest - Minor Mana
274399;1;Formula: Enchant Cloak - Agility
16216;2;Formula: Enchant Cloak - Greater Resistance
11206;2;Formula: Enchant Cloak - Lesser Agility
11098;2;Formula: Enchant Cloak - Lesser Shadow Resistance
11039;2;Formula: Enchant Cloak - Minor Agility
16224;1;Formula: Enchant Cloak - Superior Defense
11205;2;Formula: Enchant Gloves - Advanced Herbalism
11203;2;Formula: Enchant Gloves - Advanced Mining
249516;1;Formula: Enchant Gloves - Advanced Skinning
249534;1;Formula: Enchant Gloves - Arcane Power
11152;2;Formula: Enchant Gloves - Fishing
16219;2;Formula: Enchant Gloves - Greater Agility
16244;2;Formula: Enchant Gloves - Greater Strength
11151;2;Formula: Enchant Gloves - Herbalism
249536;1;Formula: Enchant Gloves - Holy Power
11150;2;Formula: Enchant Gloves - Mining
249535;1;Formula: Enchant Gloves - Natural Power
11226;2;Formula: Enchant Gloves - Riding Skill
11166;2;Formula: Enchant Gloves - Skinning
274398;1;Formula: Enchant Gloves - Superior Strength
249504;1;Formula: Enchant Necklace - Agility
249505;1;Formula: Enchant Necklace - Deflection
249503;1;Formula: Enchant Necklace - Healing Power
249502;1;Formula: Enchant Necklace - Spell Power
249496;1;Formula: Enchant Necklace - Strength
274393;1;Formula: Enchant Off-Hand - Wisdom
11224;2;Formula: Enchant Shield - Frost Resistance
11168;2;Formula: Enchant Shield - Lesser Block
11081;2;Formula: Enchant Shield - Lesser Protection
11202;2;Formula: Enchant Shield - Stamina
16222;2;Formula: Enchant Shield - Superior Spirit
16252;2;Formula: Enchant Weapon - Crusader
11208;2;Formula: Enchant Weapon - Demonslaying
11207;2;Formula: Enchant Weapon - Fiery Weapon
16223;2;Formula: Enchant Weapon - Icy Chill
249479;1;Formula: Enchant Weapon - Insight
11164;2;Formula: Enchant Weapon - Lesser Beastslayer
11165;2;Formula: Enchant Weapon - Lesser Elemental Slayer
16254;3;Formula: Enchant Weapon - Lifestealing
6348;2;Formula: Enchant Weapon - Minor Beastslayer
249480;1;Formula: Enchant Weapon - Recovery
249481;1;Formula: Enchant Weapon - Revelation
16250;2;Formula: Enchant Weapon - Superior Striking
16248;2;Formula: Enchant Weapon - Unholy Weapon
17725;2;Formula: Enchant Weapon - Winter's Might
249519;1;Formula: Frozen Heart of the Mountain
249482;1;Formula: Glimmering Staff
249522;1;Formula: Greater Eternal Wand
279299;1;Formula: Idol of Swiftness
249529;1;Formula: Idol of the Dream
279300;1;Formula: Idol of the Ursine Twins
6222;2;Formula: Imbue Chest - Minor Spirit
6343;2;Formula: Imbue Chest - Spirit
249515;1;Formula: Lesser Eternal Wand
20754;1;Formula: Lesser Mana Oil
20753;1;Formula: Lesser Wizard Oil
249530;1;Formula: Libram of Holy Alacrity
279297;1;Formula: Libram of Infusion
249494;1;Formula: Libram of Invocation
20752;1;Formula: Minor Mana Oil
20758;1;Formula: Minor Wizard Oil
249520;1;Formula: Molten Heart of the Mountain
249476;1;Formula: Mystic Mushroom
249484;1;Formula: Orb of Mystic Insight
249485;1;Formula: Orb of Souls
249478;1;Formula: Polished Driftwood Icon
249506;1;Formula: Radiant Staff
16243;1;Formula: Runed Arcanite Rod
11813;2;Formula: Smoking Heart of the Mountain
249483;1;Formula: Soulstaff
279296;1;Formula: Steadfast Libram
249493;1;Formula: Talons of Wrath
249477;1;Formula: Tenets of the Silver Hand
279295;1;Formula: Torch of Light
249495;1;Formula: Totem of Ancestral Protection
249532;1;Formula: Totem of Thunder
279298;1;Formula: Totem of Urgency
249508;1;Formula: Truesilver Conduit
249487;1;Formula: Twisted Nether Wand
249509;1;Formula: Twisting Essence Jar
20755;1;Formula: Wizard Oil
9814;2;Fortified Belt
9810;2;Fortified Boots
9811;2;Fortified Bracers
9818;2;Fortified Chain
9812;2;Fortified Cloak
9813;2;Fortified Gauntlets
9815;2;Fortified Leggings
9816;2;Fortified Shield
9817;2;Fortified Spaulders
19232;3;Four of Beasts
19271;3;Four of Elementals
19280;3;Four of Portals
19261;3;Four of Warlords
3299;0;Fractured Canine
2530;1;Francisca
3363;0;Frayed Belt
3365;0;Frayed Bracers
1376;0;Frayed Cloak
1377;0;Frayed Gloves
1378;0;Frayed Pants
1380;0;Frayed Robe
1374;0;Frayed Shoes
5634;1;Free Action Potion
942;4;Freezing Band
10572;3;Freezing Shard
13056;3;Frenzied Striker
250940;1;Frenzy Potion
4541;1;Freshly Baked Bread
22175;1;Freshly Baked Pie
22177;1;Freshly Picked Flowers
18679;2;Frigid Ring
249399;1;Frilled Lichen
6807;1;Frog Leg Stew
21142;1;From the Desk of Lord Victor Nefarius
7377;2;Frost Leather Cloak
3829;1;Frost Oil
6050;1;Frost Protection Potion
18363;3;Frost Shock and You
3854;2;Frost Tiger Blade
2067;1;Frostbit Staff
12797;3;Frostguard
2109;1;Frostmane Chain Vest
2259;1;Frostmane Club
2260;1;Frostmane Hand Axe
2108;1;Frostmane Leather Vest
3223;2;Frostmane Scepter
2258;1;Frostmane Shortsword
2257;1;Frostmane Staff
13127;3;Frostreaver Crown
15071;2;Frostsaber Boots
15070;2;Frostsaber Gloves
15422;1;Frostsaber Leather
15069;2;Frostsaber Leggings
15068;2;Frostsaber Tunic
13870;2;Frostweave Gloves
13871;2;Frostweave Pants
13868;2;Frostweave Robe
13869;2;Frostweave Tunic
22682;3;Frozen Rune
12542;3;Funeral Pyre Vestment
287033;3;Furbolg Berserker's Boots
284268;2;Furbolg Shaman's Girdle
13100;3;Furen's Boots
15215;2;Furious Falchion
7191;1;Fused Wiring
14273;2;Gaea's Amice
14276;2;Gaea's Belt
14271;2;Gaea's Circlet
14270;2;Gaea's Cloak
14268;2;Gaea's Cuffs
22660;3;Gaea's Embrace
14272;2;Gaea's Handwraps
14274;2;Gaea's Leggings
14275;2;Gaea's Raiment
15983;2;Gaea's Scepter
14269;2;Gaea's Slippers
14277;2;Gaea's Tunic
15255;2;Gallant Flamberge
12989;3;Gargoyle's Bite
6200;2;Garneg's War Belt
18356;3;Garona: A Study on Stealth and Treachery
13083;3;Garrett Family Crest
16672;3;Gauntlets of Elements
273945;4;Gauntlets of Glory
3341;2;Gauntlets of Ogre Strength
8346;3;Gauntlets of the Sea
16737;3;Gauntlets of Valor
13088;3;Gazlowe's Charm
3669;0;Gelatinous Goo
4262;3;Gem-studded Leather Belt
3474;2;Gemmed Copper Gauntlets
14218;2;Geomancer's Boots
14221;2;Geomancer's Bracers
14220;2;Geomancer's Cap
14219;2;Geomancer's Cloak
14217;2;Geomancer's Cord
14222;2;Geomancer's Gloves
14216;2;Geomancer's Jerkin
15978;2;Geomancer's Rod
14223;2;Geomancer's Spaulders
14224;2;Geomancer's Trousers
14225;2;Geomancer's Wraps
6244;1;ggggfg
9210;1;Ghost Dye
8845;1;Ghost Mushroom
3323;1;Ghostly Bracers
15148;2;Ghostwalker Belt
15143;2;Ghostwalker Bindings
15142;2;Ghostwalker Boots
15145;2;Ghostwalker Buckler
15147;2;Ghostwalker Cloak
15146;2;Ghostwalker Crown
15149;2;Ghostwalker Gloves
15151;2;Ghostwalker Legguards
15150;2;Ghostwalker Pads
15144;2;Ghostwalker Rags
14143;2;Ghostweave Belt
254129;2;Ghostweave Boots
254073;2;Ghostweave Cord
14142;2;Ghostweave Gloves
254135;2;Ghostweave Hood
254127;2;Ghostweave Mantle
14144;2;Ghostweave Pants
14141;2;Ghostweave Vest
1314;2;Ghoul Fingers
1387;2;Ghoulfang
4655;1;Giant Clam Meat
6038;1;Giant Clam Scorcho
15226;2;Giant Club
12207;1;Giant Egg
1197;1;Giant Mace
250078;1;Giant Scrambled Eggs
1287;2;Giant Tarantula Fang
13076;3;Giantslayer Bracers
16851;4;Giantstalker's Belt
16850;4;Giantstalker's Bracers
21979;1;Gift of Adoration: Darnassus
21980;1;Gift of Adoration: Ironforge
22164;1;Gift of Adoration: Orgrimmar
21981;1;Gift of Adoration: Stormwind
22165;1;Gift of Adoration: Thunder Bluff
22166;1;Gift of Adoration: Undercity
9088;1;Gift of Arthas
22167;1;Gift of Friendship: Darnassus
22168;1;Gift of Friendship: Ironforge
22169;1;Gift of Friendship: Orgrimmar
22170;1;Gift of Friendship: Stormwind
22171;1;Gift of Friendship: Thunder Bluff
22172;1;Gift of Friendship: Undercity
15270;2;Gigantic War Axe
254021;3;Gilded Handwraps
17197;1;Gingerbread Cookie
9424;3;Ginn-su Sword
9405;3;Girdle of Golem Strength
18504;3;Girdle of Insight
5967;2;Girdle of Nobility
16817;4;Girdle of Prophecy
19051;3;Girdle of the Dawn
13077;3;Girdle of Uther
280307;1;Gizmo Girdle
9490;3;Gizmotron Megachopper
22658;4;Glacial Cloak
22654;4;Glacial Gloves
22652;4;Glacial Vest
22655;4;Glacial Wrists
2488;1;Gladius
15248;2;Gleaming Claymore
15326;1;Gleaming Throwing Axe
4711;2;Glimmering Cloak
15250;2;Glimmering Flamberge
6387;2;Glimmering Mail Bracers
4071;2;Glimmering Mail Breastplate
6389;2;Glimmering Mail Coif
4072;2;Glimmering Mail Gauntlets
4712;2;Glimmering Mail Girdle
4073;2;Glimmering Mail Greaves
6386;2;Glimmering Mail Legguards
6388;2;Glimmering Mail Pauldrons
6400;2;Glimmering Shield
12259;2;Glinting Steel Dagger
4860;0;Glistening Frenzy Scale
7079;1;Globe of Water
863;2;Gloom Reaper
5209;1;Gloom Wand
1489;3;Gloomshroud Armor
14968;2;Glorious Belt
14974;2;Glorious Bindings
14966;2;Glorious Breastplate
14967;2;Glorious Gauntlets
14969;2;Glorious Headdress
14970;2;Glorious Legplates
14972;2;Glorious Sabatons
14973;2;Glorious Shield
14971;2;Glorious Shoulder Pads
4833;2;Glorious Shoulders
273921;4;Gloves of Conviction
867;4;Gloves of Holy Might
4318;2;Gloves of Meditation
14146;4;Gloves of Spell Mastery
19057;3;Gloves of the Dawn
10413;2;Gloves of the Fang
17721;2;Gloves of the Greatfather
20694;2;Glowing Black Orb
812;4;Glowing Brightwood Staff
5002;2;Glowing Green Talisman
2017;2;Glowing Leather Bracers
13106;3;Glowing Magical Bracelets
19933;1;Glowing Scorpid Blood
15281;2;Glowstar Rod
6421;2;Glyphed Belt
6420;2;Glyphed Boots
4059;2;Glyphed Bracers
4058;2;Glyphed Breastplate
4067;2;Glyphed Buckler
4732;2;Glyphed Cloak
4731;2;Glyphed Epaulets
6422;2;Glyphed Helm
4060;2;Glyphed Leggings
6419;2;Glyphed Mitts
791;3;Gnarled Ash Staff
1539;2;Gnarled Hermit's Staff
2030;1;Gnarled Staff
18611;1;Gnarlpine Leggings
5369;0;Gnawed Bone
892;2;Gnoll Casting Gloves
3233;1;Gnoll Hide Sack
1213;1;Gnoll Kindred Bracers
1214;2;Gnoll Punisher
1440;2;Gnoll Skull Basher
1212;0;Gnoll Spittle
1211;2;Gnoll War Harness
5916;1;Gnome Camera Key
20337;1;Gnome Head on a Stick
260811;1;Gnomish Army Knife
4397;1;Gnomish Cloaking Device
10721;2;Gnomish Harm Prevention Belt
10726;2;Gnomish Mind Control Cap
10720;1;Gnomish Net-o-Matic Projector
10724;2;Gnomish Rocket Boots
10716;1;Gnomish Shrink Ray
7506;2;Gnomish Universal Remote
5937;1;Goblin Camera Key
5527;1;Goblin Deviled Clams
7148;1;Goblin Jumper Cables
18587;1;Goblin Jumper Cables XL
4395;1;Goblin Land Mine
1943;2;Goblin Mail Leggings
10577;1;Goblin Mortar
8194;2;Goblin Nutcracker
1991;2;Goblin Power Shovel
7189;2;Goblin Rocket Boots
9061;1;Goblin Rocket Fuel
10588;2;Goblin Rocket Helmet
10646;1;Goblin Sapper Charge
1936;2;Goblin Screwdriver
3577;2;Gold Bar
2776;2;Gold Ore
10558;1;Gold Power Core
9336;0;Gold-capped Troll Tusk
3852;2;Golden Iron Destroyer
19058;3;Golden Mantle of the Dawn
13926;2;Golden Pearl
11128;1;Golden Rod
13464;1;Golden Sansam
3847;2;Golden Scale Boots
6040;1;Golden Scale Bracers
3837;2;Golden Scale Coif
3845;2;Golden Scale Cuirass
9366;2;Golden Scale Gauntlets
3843;2;Golden Scale Leggings
3841;2;Golden Scale Shoulders
15870;2;Golden Skeleton Key
4539;1;Goldenbark Apple
3821;1;Goldthorn
10841;1;Goldthorn Tea
273127;1;Golem Heart
255007;1;Golem Isospring
13074;3;Golem Shard Leggings
3666;1;Gooey Spider Cake
2251;1;Gooey Spider Leg
18236;0;Gordok Chew Toy
18258;2;Gordok Ogre Suit
275622;3;Goregasher Grips
275624;3;Goregasher Stompers
275623;3;Goregasher Support
723;1;Goretusk Liver
724;1;Goretusk Liver Pie
731;1;Goretusk Snout
7526;2;Gossamer Belt
7522;2;Gossamer Boots
7525;2;Gossamer Bracers
7524;2;Gossamer Cape
7521;2;Gossamer Gloves
7520;2;Gossamer Headpiece
7519;2;Gossamer Pants
7518;2;Gossamer Robe
7557;2;Gossamer Rod
7523;2;Gossamer Shoulderpads
7517;2;Gossamer Tunic
10086;2;Gothic Plate Armor
10087;2;Gothic Plate Gauntlets
10088;2;Gothic Plate Girdle
10090;2;Gothic Plate Helmet
10091;2;Gothic Plate Leggings
10092;2;Gothic Plate Spaulders
10094;2;Gothic Plate Vambraces
10089;2;Gothic Sabatons
7537;2;Gothic Shield
1819;0;Gouging Pick
17407;1;Graccu's Homemade Meat Pie
18743;3;Gracious Cape
15188;2;Grand Armguards
15191;2;Grand Belt
15189;2;Grand Boots
15195;2;Grand Breastplate
15190;2;Grand Cloak
15193;2;Grand Crown
15192;2;Grand Gauntlets
15194;2;Grand Legguards
15693;2;Grand Shoulders
12036;2;Granite Necklace
12005;2;Granite Ring
3369;1;Grave Moss
4340;1;Gray Dye
3321;1;Gray Fur Booties
17964;2;Gray Sack of Gems
2585;2;Gray Woolen Robe
2587;1;Gray Woolen Shirt
2531;1;Great Axe
2296;1;Great Goretusk Snout
8500;1;Great Horned Owl
5633;1;Great Rage Potion
6264;2;Greater Adept's Robe
13454;1;Greater Arcane Elixir
13461;1;Greater Arcane Protection Potion
11082;2;Greater Astral Essence
250333;1;Greater Cleric's Elixir
19296;2;Greater Darkmoon Prize
247241;1;Greater Discolored Healing Potion
20002;1;Greater Dreamless Sleep Potion
16203;2;Greater Eternal Essence
249237;2;Greater Eternal Wand
13457;1;Greater Fire Protection Potion
250941;1;Greater Frenzy Potion
13456;1;Greater Frost Protection Potion
1710;1;Greater Healing Potion
5510;1;Greater Healthstone
19010;1;Greater Healthstone
19011;1;Greater Healthstone
250341;1;Greater Mageblood Elixir
10939;2;Greater Magic Essence
11288;2;Greater Magic Wand
6149;1;Greater Mana Potion
15262;2;Greater Maul
250947;1;Greater Mender's Potion
11135;2;Greater Mystic Essence
11290;2;Greater Mystic Wand
217287;1;Greater Mystic Wand
13458;1;Greater Nature Protection Potion
11175;2;Greater Nether Essence
21762;1;Greater Scarab Coffer Key
15234;2;Greater Scythe
13459;1;Greater Shadow Protection Potion
250935;1;Greater Spellblasting Potion
13455;1;Greater Stoneshield Potion
17402;1;Greatfather's Winter Ale
273947;4;Greaves of Glory
2021;2;Green Carapace Shield
15412;1;Green Dragonscale
15045;3;Green Dragonscale Breastplate
20296;3;Green Dragonscale Gauntlets
15046;3;Green Dragonscale Leggings
2605;1;Green Dye
9313;1;Green Firework
17405;1;Green Garden Tea
21301;1;Green Helper Box
2725;1;Green Hills of Stranglethorn - Page 1
2734;1;Green Hills of Stranglethorn - Page 10
2735;1;Green Hills of Stranglethorn - Page 11
2738;1;Green Hills of Stranglethorn - Page 14
2740;1;Green Hills of Stranglethorn - Page 16
2742;1;Green Hills of Stranglethorn - Page 18
2744;1;Green Hills of Stranglethorn - Page 20
2745;1;Green Hills of Stranglethorn - Page 21
2748;1;Green Hills of Stranglethorn - Page 24
2749;1;Green Hills of Stranglethorn - Page 25
2750;1;Green Hills of Stranglethorn - Page 26
2751;1;Green Hills of Stranglethorn - Page 27
2728;1;Green Hills of Stranglethorn - Page 4
2730;1;Green Hills of Stranglethorn - Page 6
2732;1;Green Hills of Stranglethorn - Page 8
17723;1;Green Holiday Shirt
3484;2;Green Iron Boots
3835;1;Green Iron Bracers
3485;2;Green Iron Gauntlets
3844;3;Green Iron Hauberk
3836;2;Green Iron Helm
3842;2;Green Iron Leggings
3840;2;Green Iron Shoulders
4255;2;Green Leather Armor
5573;1;Green Leather Bag
4257;2;Green Leather Belt
4259;2;Green Leather Bracers
10504;3;Green Lens
4308;1;Green Linen Bracers
2579;1;Green Linen Shirt
11185;1;Green Power Crystal
17305;1;Green Ribboned Holiday Gift
17304;1;Green Ribboned Wrapping Paper
21574;1;Green Rocket Cluster
17963;2;Green Sack of Gems
7065;2;Green Silk Armor
5764;1;Green Silk Pack
7057;2;Green Silken Shoulders
1401;1;Green Tea Leaf
4385;2;Green Tinted Goggles
13900;1;Green Wedding Hanbok
7375;2;Green Whelp Armor
7386;2;Green Whelp Bracers
7392;1;Green Whelp Scale
4241;1;Green Woolen Bag
2582;1;Green Woolen Vest
279261;4;Greenhammer
11997;2;Greenstone Circle
12029;2;Greenstone Talisman
9768;2;Greenweave Bracers
9769;2;Greenweave Branch
9770;2;Greenweave Cloak
9771;2;Greenweave Gloves
9772;2;Greenweave Leggings
10287;2;Greenweave Mantle
9773;2;Greenweave Robe
9767;2;Greenweave Sandals
9766;2;Greenweave Sash
9774;2;Greenweave Vest
9681;1;Grilled King Crawler Legs
13928;1;Grilled Squid
11444;1;Grim Guzzler Boar
11602;1;Grim Guzzler Key
13054;3;Grim Reaper
1481;3;Grimclaw
21283;3;Grimoire of Corruption VII
21282;3;Grimoire of Immolate VIII
21281;3;Grimoire of Shadow Bolt X
22891;3;Grimoire of Shadow Ward IV
273931;4;Grimstitch Boots
273929;4;Grimstitch Gloves
273928;4;Grimstitch Pants
273930;4;Grimstitch Spaulders
1639;2;Grinning Axe
11414;0;Grizzled Mane
15302;1;Grizzly Belt
15297;1;Grizzly Bracers
15298;2;Grizzly Buckler
15299;1;Grizzly Cape
15300;1;Grizzly Gloves
15304;2;Grizzly Jerkin
15303;2;Grizzly Pants
15301;1;Grizzly Slippers
8846;1;Gromsblood
282556;2;Groundshaker's Bindings
287034;3;Grove Subjugator's Blade
273895;4;Grovekeeper Boots
273897;4;Grovekeeper Gauntlets
273885;4;Grovekeeper Grips
273893;4;Grovekeeper Handguards
273888;4;Grovekeeper Kilt
273896;4;Grovekeeper Leggings
273892;4;Grovekeeper Legguards
273890;4;Grovekeeper Mantle
273889;4;Grovekeeper Mitts
273894;4;Grovekeeper Pauldrons
273891;4;Grovekeeper Sandals
273886;4;Grovekeeper Shoulderpads
273898;4;Grovekeeper Spaulders
273887;4;Grovekeeper Stompers
273899;4;Grovekeeper Treads
273884;4;Grovekeeper Trousers
282070;2;Gruklash's Basher
4568;2;Grunt Axe
15506;2;Grunt's AnkleWraps
15510;2;Grunt's Belt
15507;2;Grunt's Bracers
15508;2;Grunt's Cape
22142;1;Grunt's Card
15514;2;Grunt's Chestpiece
15509;2;Grunt's Handwraps
6525;1;Grunt's Harness
15511;2;Grunt's Legguards
15513;2;Grunt's Pauldrons
15512;2;Grunt's Shield
15624;2;Gryphon Cloak
3766;0;Gryphon Feather Quill
15619;2;Gryphon Mail Belt
15620;2;Gryphon Mail Bracelets
15622;2;Gryphon Mail Breastplate
15621;2;Gryphon Mail Buckler
15623;2;Gryphon Mail Crown
15625;2;Gryphon Mail Gauntlets
15626;2;Gryphon Mail Greaves
15627;2;Gryphon Mail Legguards
15628;2;Gryphon Mail Pauldrons
13022;3;Gryphonwing Long Bow
4256;2;Guardian Armor
4258;2;Guardian Belt
13041;3;Guardian Blade
4820;2;Guardian Buckler
5965;2;Guardian Cloak
5966;1;Guardian Gloves
4260;2;Guardian Leather Bracers
5962;2;Guardian Pants
12809;2;Guardian Stone
286995;3;Guardian's Emblem
22145;1;Guardian's Moldy Card
3429;2;Guardsman Belt
21307;3;Guide: Aspect of the Hawk VII
21304;3;Guide: Multi-Shot V
21306;3;Guide: Serpent Sting IX
5976;1;Guild Tabard
2807;3;Guillotine Axe
287011;3;Guise of Battle
20263;3;Gurubashi Helm
2164;4;Gut Ripper
1986;2;Gutrender
13139;3;Guttbuster
5616;3;Gutwrencher
4389;1;Gyrochronatom
18634;3;Gyrofreeze Ice Reflector
10498;1;Gyromatic Micro-Adjustor
15232;2;Hacking Cleaver
10460;1;Hakkari Blood
2028;1;Hammer
810;4;Hammer of the Northern Wind
12796;3;Hammer of the Titans
2134;1;Hand Axe
2243;4;Hand of Edward the Odd
21300;3;Handbook of Backstab IX
21302;3;Handbook of Deadly Poison V
21303;3;Handbook of Feint V
3661;1;Handcrafted Staff
4359;1;Handful of Copper Bolts
22218;1;Handful of Rose Petals
273925;4;Handguards of Conviction
273949;4;Handguards of Glory
21960;1;Handmade Woodcraft
7047;2;Hands of Darkness
4237;1;Handstitched Leather Belt
2302;1;Handstitched Leather Boots
5229;1;Handstitched Leather Bracers
7277;1;Handstitched Leather Bracers
7276;1;Handstitched Leather Cloak
2303;1;Handstitched Leather Pants
5957;1;Handstitched Leather Vest
4309;2;Handstitched Linen Britches
8190;3;Hanzo Sword
18640;1;Happy Fun Rock
7754;3;Harbinger Boots
2087;2;Hard Crawler Carapace
250534;1;Hard Gold Boots
250535;1;Hard Gold Bracers
250537;2;Hard Gold Coif
250533;1;Hard Gold Cuirass
250538;2;Hard Gold Gauntlet
250536;1;Hard Gold Leggings
250539;2;Hard Gold Pauldrons
1074;0;Hard Spider Leg Tip
3803;0;Hardened Cloak
3849;2;Hardened Iron Shortsword
3800;0;Hardened Leather Belt
3801;0;Hardened Leather Boots
3802;0;Hardened Leather Bracers
3804;0;Hardened Leather Gloves
8747;0;Hardened Leather Helm
3805;0;Hardened Leather Pants
3806;0;Hardened Leather Shoulderpads
3807;0;Hardened Leather Tunic
18674;2;Hardened Stone Band
21038;1;Hardpacked Snowball
18360;3;Harnessing Shadows
15291;2;Harpy Needler
13019;3;Harpyclaw Short Bow
4771;2;Harvest Cloak
277132;1;Harvester Override Signalcaster
5601;0;Hatched Egg Sac
853;1;Hatchet
2287;1;Haunch of Meat
8501;1;Hawk Owl
15296;2;Hawkeye Bow
14590;2;Hawkeye's Bracers
14595;2;Hawkeye's Breeches
14607;2;Hawkeye's Buckler
14593;2;Hawkeye's Cloak
14588;2;Hawkeye's Cord
14596;2;Hawkeye's Epaulets
14594;2;Hawkeye's Gloves
14591;2;Hawkeye's Helm
14589;2;Hawkeye's Shoes
14592;2;Hawkeye's Tunic
1680;2;Headchopper
15356;2;Headhunter's Armor
15351;2;Headhunter's Bands
15349;2;Headhunter's Belt
15352;2;Headhunter's Buckler
15354;2;Headhunter's Cloak
15353;2;Headhunter's Headdress
15355;2;Headhunter's Mitts
15350;2;Headhunter's Slippers
15357;2;Headhunter's Spaulders
15358;2;Headhunter's Woolies
1522;2;Headhunting Spear
7786;3;Headsplitter
15251;2;Headstriker Sword
961;1;Healing Herb
929;1;Healing Potion
5509;1;Healthstone
19008;1;Healthstone
19009;1;Healthstone
21816;1;Heart Candy
21817;1;Heart Candy
21818;1;Heart Candy
21819;1;Heart Candy
21820;1;Heart Candy
21821;1;Heart Candy
21822;1;Heart Candy
21823;1;Heart Candy
7077;1;Heart of Fire
282088;2;Heart of Smoldar
10286;1;Heart of the Wild
5001;2;Heart Ring
12783;3;Heartseeker
13040;3;Heartseeking Crossbow
16168;1;Heaven Peach
13026;3;Heaven's Light
4265;1;Heavy Armor Kit
4377;1;Heavy Blasting Powder
4633;2;Heavy Bronze Lockbox
3491;2;Heavy Bronze Mace
4497;1;Heavy Brown Bag
3487;2;Heavy Copper Broadsword
6214;1;Heavy Copper Maul
13874;1;Heavy Crate
20074;1;Heavy Crocolisk Stew
15809;1;Heavy Crossbow
288928;4;Heavy Dark Iron Ring
4378;1;Heavy Dynamite
7359;2;Heavy Earthen Gloves
4019;0;Heavy Flint Axe
1218;2;Heavy Gnoll War Club
3486;1;Heavy Grinding Stone
1510;0;Heavy Hammer
4235;1;Heavy Hide
16885;1;Heavy Junkbox
12204;1;Heavy Kodo Meat
12215;1;Heavy Kodo Stew
10238;2;Heavy Lamellar Boots
10240;2;Heavy Lamellar Chestpiece
10242;2;Heavy Lamellar Gauntlets
10243;2;Heavy Lamellar Girdle
10241;2;Heavy Lamellar Helm
10244;2;Heavy Lamellar Leggings
10245;2;Heavy Lamellar Pauldrons
10204;2;Heavy Lamellar Shield
10239;2;Heavy Lamellar Vambraces
4234;1;Heavy Leather
7372;2;Heavy Leather Ammo Pouch
18662;1;Heavy Leather Ball
2581;1;Heavy Linen Bandage
4307;1;Heavy Linen Gloves
8545;1;Heavy Mageweave Bandage
1493;3;Heavy Marauder Scimitar
7941;2;Heavy Mithril Axe
7933;2;Heavy Mithril Boots
7930;2;Heavy Mithril Breastplate
7919;2;Heavy Mithril Gauntlet
7934;2;Heavy Mithril Helm
7921;2;Heavy Mithril Pants
7918;2;Heavy Mithril Shoulder
12257;2;Heavy Notched Belt
22197;3;Heavy Obsidian Belt
2227;2;Heavy Ogre War Axe
2448;1;Heavy Pavise
7371;2;Heavy Quiver
3027;1;Heavy Recurve Bow
14530;1;Heavy Runecloth Bandage
4798;2;Heavy Runed Cloak
15082;2;Heavy Scorpid Belt
252594;2;Heavy Scorpid Boots
15077;2;Heavy Scorpid Bracers
15078;2;Heavy Scorpid Gauntlet
15080;2;Heavy Scorpid Helm
19938;0;Heavy Scorpid Leg
15079;2;Heavy Scorpid Leggings
15408;1;Heavy Scorpid Scale
15081;2;Heavy Scorpid Shoulders
15076;2;Heavy Scorpid Vest
2871;1;Heavy Sharpening Stone
3036;2;Heavy Shortbow
2519;1;Heavy Shot
20501;1;Heavy Silithid Carapace
21225;0;Heavy Silithid Husk
6451;1;Heavy Silk Bandage
8343;1;Heavy Silken Thread
15811;1;Heavy Spear
4778;2;Heavy Spiked Mace
4400;1;Heavy Stock
2838;1;Heavy Stone
251291;1;Heavy Thorium Bar
279264;4;Heavy Thorium Gauntlets
248815;1;Heavy Thorium Ore
3108;1;Heavy Throwing Dagger
19043;3;Heavy Timbermaw Belt
19048;3;Heavy Timbermaw Boots
4024;0;Heavy War Staff
837;1;Heavy Weave Armor
3589;1;Heavy Weave Belt
3590;1;Heavy Weave Bracers
839;1;Heavy Weave Gloves
838;1;Heavy Weave Pants
840;1;Heavy Weave Shoes
3241;1;Heavy Weightstone
3531;1;Heavy Wool Bandage
4311;2;Heavy Woolen Cloak
4310;2;Heavy Woolen Gloves
4316;2;Heavy Woolen Pants
15259;2;Hefty Battlehammer
3779;0;Hefty War Axe
13017;3;Hellslayer Battle Axe
8348;3;Helm of Fire
2245;4;Helm of Narv
12636;3;Helm of the Great Chief
21803;3;Helm of the Holy Avenger
11973;2;Hematite Link
8116;2;Heraldic Belt
8117;2;Heraldic Boots
8118;2;Heraldic Bracers
8119;2;Heraldic Breastplate
8120;2;Heraldic Cloak
8121;2;Heraldic Gloves
8122;2;Heraldic Headpiece
8123;2;Heraldic Leggings
8124;2;Heraldic Spaulders
6888;1;Herb Baked Egg
22250;2;Herb Pouch
7349;2;Herbalist's Gloves
8308;2;Hero's Band
8306;2;Hero's Belt
8307;2;Hero's Boots
8302;2;Hero's Bracers
8303;2;Hero's Breastplate
8313;2;Hero's Buckler
8304;2;Hero's Cape
8305;2;Hero's Gauntlets
8309;2;Hero's Leggings
8310;2;Hero's Pauldrons
14931;2;Heroic Armor
14938;2;Heroic Bracers
14933;2;Heroic Gauntlets
14934;2;Heroic Girdle
14932;2;Heroic Greaves
15887;2;Heroic Guard
14936;2;Heroic Legplates
14937;2;Heroic Pauldrons
14935;2;Heroic Skullcap
275724;1;Hexed Pendant
10562;1;Hi-Explosive Bomb
10512;2;Hi-Impact Mithril Slugs
9487;3;Hi-Tech Supergun
8106;2;Hibernal Armor
8107;2;Hibernal Boots
8108;2;Hibernal Bracers
8109;2;Hibernal Cloak
8115;2;Hibernal Cowl
8110;2;Hibernal Gloves
8111;2;Hibernal Mantle
8112;2;Hibernal Pants
8113;2;Hibernal Robe
8114;2;Hibernal Sash
15937;2;Hibernal Sphere
5432;0;Hickory Pipe
3018;2;Hide of Lupos
284197;2;Hide of Mongress
18510;4;Hide of the Wild
13128;3;High Bergg Helm
14958;2;High Chief's Armor
14960;2;High Chief's Belt
14965;2;High Chief's Bindings
14961;2;High Chief's Crown
14959;2;High Chief's Gauntlets
14962;2;High Chief's Legguards
14963;2;High Chief's Pauldrons
14957;2;High Chief's Sabatons
14964;2;High Chief's Shield
10137;2;High Councillor's Boots
10136;2;High Councillor's Bracers
10139;2;High Councillor's Circlet
10138;2;High Councillor's Cloak
10140;2;High Councillor's Gloves
10142;2;High Councillor's Mantle
10141;2;High Councillor's Pants
10143;2;High Councillor's Robe
10144;2;High Councillor's Sash
15941;2;High Councillor's Scepter
10135;2;High Councillor's Tunic
284050;2;High Elf's Recurve
14448;2;Highborne Bracelets
14450;2;Highborne Cloak
14454;2;Highborne Cord
14449;2;Highborne Crown
14447;2;Highborne Footpads
14451;2;Highborne Gloves
14455;2;Highborne Padded Armor
15119;2;Highborne Pants
14452;2;Highborne Pauldrons
14453;2;Highborne Robes
15967;2;Highborne Star
2080;2;Hillborne Axe
4250;2;Hillman's Belt
3719;1;Hillman's Cloak
252449;1;Hillman's Leather Boots
4247;2;Hillman's Leather Gloves
4244;2;Hillman's Leather Vest
4251;2;Hillman's Shoulders
284847;2;Hippogryph Down Leggings
275615;3;Hivethrasher's Boots
275613;3;Hivethrasher's Claws
275614;3;Hivethrasher's Girdle
17406;1;Holiday Cheesewheel
17194;1;Holiday Spices
17196;1;Holiday Spirits
11418;0;Hollow Wing Bone
2020;2;Hollowfang Blade
18362;3;Holy Bologna: What the Light Won't Tell You
17028;1;Holy Candle
2623;2;Holy Diadem
6051;1;Holy Protection Potion
2721;3;Holy Shroud
15221;2;Holy War Sword
22176;1;Homemade Bread
8950;1;Homemade Cherry Pie
15242;2;Honed Stiletto
269902;1;Hoof-Shaped Foot Pedal
3184;2;Hook Dagger
9355;0;Hoop Earring
1274;1;Hops
22263;1;Horde Gift Collection
13085;3;Horizon Choker
284283;2;Horn of Antilos
17037;1;Hornbeam Seed
2506;1;Hornwood Recurve Bow
3727;1;Hot Lion Chops
13929;1;Hot Smoked Bass
2692;1;Hot Spices
13851;1;Hot Wolf Ribs
9491;3;Hotshot Pilot's Gloves
19183;1;Hourglass Sand
6331;3;Howling Blade
284262;2;Howling Hide
4499;1;Huge Brown Sack
12364;2;Huge Emerald
1523;2;Huge Stone Club
12775;2;Huge Thorium Battleaxe
19441;1;Huge Venom Sac
14743;2;Hulking Bands
14746;2;Hulking Belt
14742;2;Hulking Boots
14744;2;Hulking Chestguard
14745;2;Hulking Cloak
14747;2;Hulking Gauntlets
14748;2;Hulking Leggings
15891;2;Hulking Shield
14749;2;Hulking Spaulders
3053;2;Humbert's Chestpiece
4724;2;Humbert's Helm
4723;2;Humbert's Pants
2511;1;Hunter's Boomstick
3040;2;Hunter's Muzzle Loader
4690;1;Hunting Belt
2975;1;Hunting Boots
8180;2;Hunting Bow
3207;1;Hunting Bracers
3652;2;Hunting Buckler
4689;1;Hunting Cloak
2976;2;Hunting Gloves
2765;0;Hunting Knife
2974;2;Hunting Pants
8181;1;Hunting Rifle
2973;2;Hunting Tunic
9887;2;Huntsman's Armor
9886;2;Huntsman's Bands
9891;2;Huntsman's Belt
9885;2;Huntsman's Boots
9889;2;Huntsman's Cap
9890;2;Huntsman's Cape
9892;2;Huntsman's Gloves
9893;2;Huntsman's Leggings
9894;2;Huntsman's Shoulders
2824;4;Hurricane
6300;0;Husk Fragment
4448;2;Husk of Naraxis
284066;2;Husk of the Husk
13067;3;Hydralick Armor
249796;1;Hyjal Berries
18300;1;Hyjal Nectar
279273;4;Hyper Deluxe Sniper Rifle Mk XVII
18638;3;Hyper-Radiant Flame Reflector
10384;2;Hyperion Armor
10386;2;Hyperion Gauntlets
10387;2;Hyperion Girdle
10385;2;Hyperion Greaves
10388;2;Hyperion Helm
10389;2;Hyperion Legplates
10390;2;Hyperion Pauldrons
10367;2;Hyperion Shield
10391;2;Hyperion Vambraces
1179;1;Ice Cold Milk
4386;1;Ice Deflector
763;1;Ice-covered Bracers
22671;4;Icebane Bracers
22669;4;Icebane Breastplate
22670;4;Icebane Gauntlets
13467;1;Icecap
1981;4;Icemail Jerkin
2254;2;Icepane Warhammer
7972;1;Ichor of Undeath
4327;3;Icy Cloak
22665;4;Icy Scale Bracers
22664;4;Icy Scale Breastplate
22666;4;Icy Scale Gauntlets
18699;3;Icy Tomb Spaulders
279250;4;Idol of Swiftness
23197;3;Idol of the Moon
279251;4;Idol of the Ursine Twins
16204;1;Illusion Dust
10368;2;Imbued Plate Armor
10369;2;Imbued Plate Gauntlets
10370;2;Imbued Plate Girdle
10371;2;Imbued Plate Greaves
10372;2;Imbued Plate Helmet
10373;2;Imbued Plate Leggings
10374;2;Imbued Plate Pauldrons
10375;2;Imbued Plate Vambraces
15943;2;Imbued Shield
18256;1;Imbued Vial
12586;1;Immature Venom Sac
15663;2;Impenetrable Belt
15659;2;Impenetrable Bindings
15660;2;Impenetrable Breastplate
15661;2;Impenetrable Cloak
15662;2;Impenetrable Gauntlets
15664;2;Impenetrable Helmet
15665;2;Impenetrable Legguards
15666;2;Impenetrable Pauldrons
15658;2;Impenetrable Sabatons
15667;2;Impenetrable Wall
6432;2;Imperial Cloak
4738;2;Imperial Leather Belt
6431;2;Imperial Leather Boots
4061;2;Imperial Leather Bracers
6430;2;Imperial Leather Breastplate
4063;2;Imperial Leather Gloves
6433;2;Imperial Leather Helm
4062;2;Imperial Leather Pants
4737;2;Imperial Leather Spaulders
12424;2;Imperial Plate Belt
12426;2;Imperial Plate Boots
12425;2;Imperial Plate Bracers
12422;2;Imperial Plate Chest
250589;2;Imperial Plate Gauntlets
12427;2;Imperial Plate Helm
12429;2;Imperial Plate Leggings
12428;2;Imperial Plate Shoulders
8246;2;Imperial Red Boots
8247;2;Imperial Red Bracers
8254;2;Imperial Red Circlet
8248;2;Imperial Red Cloak
8249;2;Imperial Red Gloves
8250;2;Imperial Red Mantle
8251;2;Imperial Red Pants
8252;2;Imperial Red Robe
8253;2;Imperial Red Sash
15930;2;Imperial Red Scepter
8245;2;Imperial Red Tunic
15167;2;Imposing Bandana
15161;2;Imposing Belt
15162;2;Imposing Boots
15163;2;Imposing Bracers
15165;2;Imposing Cape
15166;2;Imposing Gloves
15168;2;Imposing Pants
15169;2;Imposing Shoulders
15164;2;Imposing Vest
3340;1;Incendicite Ore
14682;2;Indomitable Armguards
14684;2;Indomitable Belt
14681;2;Indomitable Boots
14683;2;Indomitable Cloak
14688;2;Indomitable Epaulets
14685;2;Indomitable Gauntlets
14686;2;Indomitable Headdress
14687;2;Indomitable Leggings
14680;2;Indomitable Vest
5833;1;Indurium Ore
6509;1;Infantry Belt
6506;1;Infantry Boots
6507;1;Infantry Bracers
6508;1;Infantry Cloak
6510;1;Infantry Gauntlets
6337;2;Infantry Leggings
7108;2;Infantry Shield
6336;2;Infantry Tunic
5565;1;Infernal Stone
4790;2;Inferno Cloak
18408;3;Inferno Gloves
7407;2;Infiltrator Armor
7409;2;Infiltrator Boots
7410;2;Infiltrator Bracers
7330;2;Infiltrator Buckler
7413;2;Infiltrator Cap
7411;2;Infiltrator Cloak
7406;2;Infiltrator Cord
7412;2;Infiltrator Gloves
7414;2;Infiltrator Pants
7408;2;Infiltrator Shoulders
13366;0;Ingenious Toy
9060;1;Inlaid Mithril Cylinder
12772;2;Inlaid Thorium Hammer
18701;3;Innervating Band
6380;2;Inscribed Buckler
4701;2;Inscribed Cloak
6379;2;Inscribed Leather Belt
2987;2;Inscribed Leather Boots
3205;2;Inscribed Leather Bracers
2985;2;Inscribed Leather Breastplate
2988;2;Inscribed Leather Gloves
2986;2;Inscribed Leather Pants
4700;1;Inscribed Leather Spaulders
6409;2;Insignia Belt
4055;2;Insignia Boots
6410;2;Insignia Bracers
4066;2;Insignia Buckler
4052;2;Insignia Cap
4057;2;Insignia Chestguard
4722;2;Insignia Cloak
6408;2;Insignia Gloves
4054;2;Insignia Leggings
4721;2;Insignia Mantle
6947;1;Instant Poison
6949;1;Instant Poison II
6950;1;Instant Poison III
8926;1;Instant Poison IV
8927;1;Instant Poison V
8928;1;Instant Poison VI
5654;1;Instant Toxin
1702;0;Intact Basilisk Spine
3792;0;Interlaced Belt
3793;0;Interlaced Boots
3794;0;Interlaced Bracers
3795;0;Interlaced Cloak
8746;0;Interlaced Cowl
3796;0;Interlaced Gloves
3797;0;Interlaced Pants
3798;0;Interlaced Shoulderpads
3799;0;Interlaced Vest
5430;0;Intricate Bauble
9172;1;Invisibility Potion
12641;4;Invulnerable Mail
5541;2;Iridescent Hammer
5500;2;Iridescent Pearl
4478;2;Iridescent Scale Leggings
12022;2;Iridium Chain
11987;2;Iridium Circle
3575;1;Iron Bar
21150;1;Iron Bound Trunk
7071;1;Iron Buckle
6043;1;Iron Counterweight
250604;1;Iron Fists
4390;1;Iron Grenade
4634;2;Iron Lockbox
250606;1;Iron Morningstar
2772;1;Iron Ore
6042;1;Iron Shield Spike
4387;1;Iron Strut
287023;3;Iron-Wrought Cuffs
284041;2;Ironback Signet
13875;1;Ironbound Locked Chest
15420;1;Ironfeather
15066;3;Ironfeather Breastplate
252486;4;Ironfeather Leggings
15067;3;Ironfeather Shoulders
6731;2;Ironforge Breastplate
22132;1;Ironforge Gift Collection
22141;1;Ironforge Guard's Card
22286;1;Ironforge Pledge Collection
15641;2;Ironhide Belt
15639;2;Ironhide Bracers
15640;2;Ironhide Breastplate
15643;2;Ironhide Cloak
15644;2;Ironhide Gauntlets
15642;2;Ironhide Greaves
15645;2;Ironhide Helmet
15646;2;Ironhide Legguards
15647;2;Ironhide Pauldrons
15648;2;Ironhide Shield
12976;3;Ironpatch Blade
22764;3;Ironvine Belt
22762;3;Ironvine Breastplate
22763;3;Ironvine Gloves
13137;3;Ironweaver
14227;1;Ironweb Spider Silk
279259;4;Ironwood Blade
4777;2;Ironwood Maul
17038;1;Ironwood Seed
911;2;Ironwood Treebranch
11995;2;Ivory Band
3403;0;Ivory Boar Tusk
15279;2;Ivory Wand
9800;2;Ivy Orb
9792;2;Ivycloth Boots
9793;2;Ivycloth Bracelets
9794;2;Ivycloth Cloak
9795;2;Ivycloth Gloves
9796;2;Ivycloth Mantle
9797;2;Ivycloth Pants
9798;2;Ivycloth Robe
9799;2;Ivycloth Sash
9791;2;Ivycloth Tunic
11969;2;Jacinth Circle
1529;2;Jade
14918;2;Jade Belt
14914;2;Jade Bracers
14915;2;Jade Breastplate
14919;2;Jade Circlet
14916;2;Jade Deflector
14921;2;Jade Epaulets
14917;2;Jade Gauntlets
14913;2;Jade Greaves
14920;2;Jade Legplates
3850;2;Jade Serpentblade
15388;2;Jadefire Belt
15387;2;Jadefire Bracelets
15391;2;Jadefire Cap
15390;2;Jadefire Chestguard
15392;2;Jadefire Cloak
15395;2;Jadefire Epaulets
15393;2;Jadefire Gloves
15394;2;Jadefire Pants
15389;2;Jadefire Sabatons
11285;1;Jagged Arrow
13818;0;Jagged Axe
22198;4;Jagged Obsidian Shield
4553;0;Jagged Piece of Stone
15223;2;Jagged Star
13064;3;Jaina's Firestarter
2207;1;Jambiya
17262;1;James' Key
11978;2;Jasper Link
9901;2;Jazeraint Belt
9895;2;Jazeraint Boots
9896;2;Jazeraint Bracers
9897;2;Jazeraint Chestguard
9898;2;Jazeraint Cloak
9900;2;Jazeraint Gauntlets
9902;2;Jazeraint Helm
9903;2;Jazeraint Leggings
9904;2;Jazeraint Pauldrons
9899;2;Jazeraint Shield
8168;1;Jet Black Feather
12030;2;Jet Chain
11998;2;Jet Loop
4436;2;Jewel-encrusted Sash
1443;4;Jeweled Amulet of Cainwyn
1917;2;Jeweled Dagger
21308;1;Jingling Bell
17054;3;Joonho's Mercy
5839;0;Journal Page
3914;1;Journeyman's Backpack
4663;1;Journeyman's Belt
2959;1;Journeyman's Boots
3641;1;Journeyman's Bracers
4662;1;Journeyman's Cloak
2960;1;Journeyman's Gloves
2958;2;Journeyman's Pants
6511;2;Journeyman's Robe
15925;2;Journeyman's Stave
2957;2;Journeyman's Vest
8157;2;Jouster's Chestplate
4070;2;Jouster's Crest
8158;2;Jouster's Gauntlets
8159;2;Jouster's Girdle
8160;2;Jouster's Greaves
8162;2;Jouster's Legplates
8163;2;Jouster's Pauldrons
8161;2;Jouster's Visor
8156;2;Jouster's Wristguards
2595;1;Jug of Badlands Bourbon
6660;3;Julie's Dagger
12046;2;Jungle Necklace
2633;1;Jungle Remedy
12016;2;Jungle Ring
12212;1;Jungle Stew
4595;1;Junglevine Wine
17061;3;Juno's Shadow
6198;2;Jurassic Wristguards
273914;4;Justice Epaulets
273909;4;Justice Gauntlets
273913;4;Justice Gloves
273911;4;Justice Greaves
273917;4;Justice Handguards
273908;4;Justice Leggings
273916;4;Justice Legguards
273912;4;Justice Legplates
273918;4;Justice Pauldrons
273919;4;Justice Sabatons
273910;4;Justice Spaulders
273915;4;Justice Treads
5472;1;Kaldorei Spider Kabob
13084;3;Kaleidoscope Chain
2280;2;Kam's Walking Stick
2291;4;Kang the Decapitator
2058;2;Kazon's Maul
3785;0;Keen Axe
18610;1;Keen Machete
1697;0;Keen Raptor Tooth
3107;1;Keen Throwing Knife
14664;2;Keeper's Armor
14663;2;Keeper's Bindings
14665;2;Keeper's Cloak
14661;2;Keeper's Cord
14666;2;Keeper's Gloves
14662;2;Keeper's Hooves
14669;2;Keeper's Mantle
14668;2;Keeper's Woolies
14667;2;Keeper's Wreath
2911;3;Keller's Girdle
17242;1;Key to Salem's Chest
3358;1;Khadgar's Whisker
14783;2;Khan's Belt
14778;2;Khan's Bindings
14780;2;Khan's Buckler
14779;2;Khan's Chestpiece
14781;2;Khan's Cloak
14782;2;Khan's Gloves
14784;2;Khan's Greaves
14785;2;Khan's Helmet
14786;2;Khan's Legguards
14787;2;Khan's Mantle
13058;3;Khoo's Point
13016;3;Killmaim
13306;1;King's Square Postbox Key
3356;1;Kingsblood
2446;1;Kite Shield
7458;2;Knight's Boots
7461;2;Knight's Bracers
7454;2;Knight's Breastplate
7460;2;Knight's Cloak
7465;2;Knight's Crest
7457;2;Knight's Gauntlets
7462;2;Knight's Girdle
7456;2;Knight's Headguard
7455;2;Knight's Legguards
7459;2;Knight's Pauldrons
864;2;Knightly Longsword
3602;1;Knitted Belt
3603;1;Knitted Bracers
793;1;Knitted Gloves
794;1;Knitted Pants
792;1;Knitted Sandals
795;1;Knitted Tunic
778;1;Kobold Excavation Pick
1389;1;Kobold Mining Mallet
1195;1;Kobold Mining Shovel
5081;1;Kodo Hide Bag
4780;0;Kodo Horn Fragment
5467;1;Kodo Meat
5020;1;Kolkar Booty Key
1679;2;Korg Bat
5256;2;Kovork's Rattle
286609;2;Krellack's Carapace
2209;1;Kris
2244;4;Krol Blade
287012;3;Krol'dok Warplate Gauntlets
287013;3;Krol'dok Warplate Legplates
287014;3;Krol'dok Warplate Pauldrons
1741;0;Laced Cloak
1738;0;Laced Mail Belt
1739;0;Laced Mail Boots
1740;0;Laced Mail Bracers
1742;0;Laced Mail Gloves
1743;0;Laced Mail Pants
1744;0;Laced Mail Shoulderpads
1745;0;Laced Mail Vest
13002;3;Lady Alizabeth's Pendant
14558;4;Lady Maye's Pendant
3045;2;Lambent Scale Boots
3212;2;Lambent Scale Bracers
3049;2;Lambent Scale Breastplate
4706;2;Lambent Scale Cloak
4707;2;Lambent Scale Girdle
3047;2;Lambent Scale Gloves
3048;2;Lambent Scale Legguards
4705;2;Lambent Scale Pauldrons
3656;2;Lambent Scale Shield
2507;1;Laminated Recurve Bow
3999;0;Laminated Scale Armor
3992;0;Laminated Scale Belt
3993;0;Laminated Scale Boots
3994;0;Laminated Scale Bracers
8752;0;Laminated Scale Circlet
3995;0;Laminated Scale Cloak
3996;0;Laminated Scale Gloves
3997;0;Laminated Scale Pants
3998;0;Laminated Scale Shoulderpads
4696;3;Lapidis Tankard of Tidesippe
2491;1;Large Axe
4093;0;Large Basilisk Tail
11403;0;Large Bat Fang
11411;0;Large Bear Bone
3170;0;Large Bear Tooth
21589;1;Large Blue Rocket
21714;1;Large Blue Rocket Cluster
804;1;Large Blue Sack
2295;0;Large Boar Tusk
3023;1;Large Bore Blunderbuss
14344;3;Large Brilliant Shard
5576;1;Large Brown Sack
2480;1;Large Club
4370;1;Large Copper Bomb
5637;1;Large Fang
8508;0;Large Fin
5118;0;Large Flat Tooth
11084;3;Large Glimmering Shard
11139;3;Large Glowing Shard
21590;1;Large Green Rocket
21716;1;Large Green Rocket Cluster
5575;1;Large Green Sack
5871;0;Large Hoof
1725;1;Large Knapsack
2445;1;Large Metal Shield
22203;1;Large Obsidian Shard
914;2;Large Ogre Chain Armor
12799;2;Large Opal
21591;1;Large Purple Rocket
21717;1;Large Purple Rocket Cluster
11178;3;Large Radiant Shard
13893;1;Large Raw Mightfish
21592;1;Large Red Rocket
21718;1;Large Red Rocket Cluster
857;1;Large Red Sack
2129;1;Large Round Shield
933;1;Large Rucksack
8426;1;Large Ruffled Feather
19934;0;Large Scorpid Claw
4398;1;Large Seaforium Charge
3670;0;Large Slimy Bone
4584;0;Large Trophy Paw
1288;1;Large Venom Sac
3782;0;Large War Club
21593;1;Large White Rocket
21719;1;Large White Rocket Cluster
1200;1;Large Wooden Shield
21595;1;Large Yellow Rocket
21720;1;Large Yellow Rocket Cluster
18512;1;Larval Acid
18224;0;Lasher Root
19292;1;Last Month's Mutton
19293;1;Last Year's Mutton
19149;4;Lava Belt
17011;3;Lava Core
10054;1;Lavender Mageweave Shirt
16858;4;Lawbringer Belt
16857;4;Lawbringer Bracers
11981;2;Lead Band
9261;0;Lead Ore
3372;1;Leaded Vial
865;2;Leaden Mace
5480;1;Lean Venison
1015;1;Lean Wolf Flank
12209;1;Lean Wolf Steak
255721;1;Leather Tourniquet
15909;1;Left-Handed Blades
15906;1;Left-Handed Brass Knuckles
15907;1;Left-Handed Claw
7097;1;Leg Meat
11942;0;Legal Documents
3899;0;Legends of the Gurubashi, Volume 3
273924;4;Leggings of Conviction
273948;4;Legguards of Glory
9396;3;Legguards of the Vault
251290;1;Legionite Bar
4816;2;Legionnaire's Leggings
273944;4;Legplates of Glory
1315;4;Lei of Lilies
250342;1;Lesser Arcane Elixir
10998;2;Lesser Astral Essence
1299;2;Lesser Belt of the Spire
250331;1;Lesser Cleric's Elixir
19297;2;Lesser Darkmoon Prize
247239;1;Lesser Discolored Healing Potion
16202;2;Lesser Eternal Essence
249232;2;Lesser Eternal Wand
250939;1;Lesser Frenzy Potion
858;1;Lesser Healing Potion
5511;1;Lesser Healthstone
19006;1;Lesser Healthstone
19007;1;Lesser Healthstone
3823;1;Lesser Invisibility Potion
250340;1;Lesser Mageblood Elixir
10938;2;Lesser Magic Essence
11287;2;Lesser Magic Wand
20747;1;Lesser Mana Oil
3385;1;Lesser Mana Potion
250945;1;Lesser Mender's Potion
1705;2;Lesser Moonstone
11134;2;Lesser Mystic Essence
11289;2;Lesser Mystic Wand
11174;2;Lesser Nether Essence
250933;1;Lesser Spellblasting Potion
1300;2;Lesser Staff of the Spire
4623;1;Lesser Stoneshield Potion
20746;1;Lesser Wizard Oil
5766;2;Lesser Wizard's Robe
3777;1;Lethargy Root
13362;0;Letter from the Front
282712;1;Libram of Binding
11733;2;Libram of Constitution
23203;3;Libram of Fervor
18333;2;Libram of Focus
279248;4;Libram of Infusion
18334;2;Libram of Protection
18332;2;Libram of Rapidity
11736;2;Libram of Resilience
11732;2;Libram of Rumination
11734;2;Libram of Tenacity
11737;2;Libram of Voracity
21289;3;Libram: Blessing of Might VII
21288;3;Libram: Blessing of Wisdom VI
21290;3;Libram: Holy Light IX
273125;1;Lich's Index Finger
3671;0;Lifeless Skull
4784;0;Lifeless Stone
15996;1;Lifelike Mechanical Toad
3357;1;Liferoot
833;4;Lifestone
2304;1;Light Armor Kit
4576;2;Light Bow
2398;1;Light Chain Armor
2399;1;Light Chain Belt
2401;1;Light Chain Boots
2402;1;Light Chain Bracers
2403;1;Light Chain Gloves
2400;1;Light Chain Leggings
15807;1;Light Crossbow
17056;1;Light Feather
783;1;Light Hide
2780;0;Light Hunting Bow
2318;1;Light Leather
7281;1;Light Leather Bracers
7282;2;Light Leather Pants
7278;1;Light Leather Quiver
277715;1;Light Leather Reagent Bag
2110;1;Light Magesmith Robe
2392;1;Light Mail Armor
2393;1;Light Mail Belt
2395;1;Light Mail Boots
2396;1;Light Mail Bracers
2397;1;Light Mail Gloves
2394;1;Light Mail Leggings
22195;3;Light Obsidian Belt
8081;0;Light Plate Belt
8082;0;Light Plate Boots
8083;0;Light Plate Bracers
8080;0;Light Plate Chestpiece
8084;0;Light Plate Gloves
8755;0;Light Plate Helmet
8085;0;Light Plate Pants
8086;0;Light Plate Shoulderpads
2101;1;Light Quiver
3783;0;Light Scimitar
2516;1;Light Shot
20500;1;Light Silithid Carapace
16723;3;Lightforge Belt
16722;3;Lightforge Bracers
16724;3;Lightforge Gauntlets
13757;1;Lightning Eel
13136;3;Lil Timmy's Peashooter
3387;1;Limited Invulnerability Potion
4238;1;Linen Bag
1251;1;Linen Bandage
7026;1;Linen Belt
2569;1;Linen Boots
2570;1;Linen Cloak
2589;1;Linen Cloth
253664;1;Linen Reagent Bag
1746;0;Linked Chain Belt
1747;0;Linked Chain Boots
1748;0;Linked Chain Bracers
1749;0;Linked Chain Cloak
1750;0;Linked Chain Gloves
1751;0;Linked Chain Pants
1752;0;Linked Chain Shoulderpads
1753;0;Linked Chain Vest
3731;1;Lion Meat
17922;2;Lionfur Armor
12640;4;Lionheart Helm
6201;1;Lithe Boots
20008;1;Living Action Potion
15059;3;Living Breastplate
5608;2;Living Cowl
252561;4;Living Crown
12803;2;Living Essence
15060;3;Living Leggings
15061;3;Living Shoulders
13933;1;Lobster Stew
6197;2;Loch Croc Hide Vest
6316;1;Loch Frenzy Delight
5046;1;Locked Gift
11999;2;Lodestone Hoop
12031;2;Lodestone Necklace
14923;2;Lofty Armguards
14927;2;Lofty Belt
14924;2;Lofty Breastplate
14926;2;Lofty Gauntlets
14925;2;Lofty Helm
14928;2;Lofty Legguards
14922;2;Lofty Sabatons
14930;2;Lofty Shield
14929;2;Lofty Shoulder Pads
7806;1;Lollipop
1830;0;Long Bastard Sword
15284;2;Long Battle Bow
767;1;Long Bo Staff
2088;2;Long Crawler Limb
4589;1;Long Elegant Feather
15286;2;Long Redwood Bow
4326;2;Long Silken Cloak
1688;0;Long Soft Tail
928;1;Long Staff
5116;1;Long Tail Feather
5120;0;Long Tail Hair
3780;0;Long-barreled Musket
4592;1;Longjaw Mud Snapper
923;1;Longsword
13048;3;Looming Gavel
2635;0;Loose Chain Belt
2642;0;Loose Chain Boots
2643;0;Loose Chain Bracers
2644;0;Loose Chain Cloak
2645;0;Loose Chain Gloves
2646;0;Loose Chain Pants
2648;0;Loose Chain Vest
260812;1;Loot-A-Rang
13003;3;Lord Alexander's Battle Axe
5028;2;Lord Sakrasis' Scepter
10076;2;Lord's Armguards
10082;2;Lord's Boots
10077;2;Lord's Breastplate
10079;2;Lord's Cape
10078;2;Lord's Crest
10083;2;Lord's Crown
10080;2;Lord's Gauntlets
10081;2;Lord's Girdle
10084;2;Lord's Legguards
10085;2;Lord's Pauldrons
13135;3;Lordly Armguards
282003;2;Lost Chieftain's Greatsword
22261;1;Love Fool
22279;1;Lovely Black Dress
4372;2;Lovingly Crafted Boomstick
5373;1;Lucky Charm
7996;1;Lucky Fishing Hat
1521;2;Lumbering Ogre Axe
768;1;Lumberjack Axe
2112;1;Lumberjack Jerkin
14255;2;Lunar Belt
14248;2;Lunar Bindings
14251;2;Lunar Cloak
14252;2;Lunar Coronet
14253;2;Lunar Handwraps
14257;2;Lunar Leggings
14247;2;Lunar Mantle
14254;2;Lunar Raiment
14250;2;Lunar Slippers
15981;2;Lunar Sphere
14249;2;Lunar Vest
15283;2;Lunar Wand
1220;2;Lupine Axe
15014;2;Lupine Buckler
15015;1;Lupine Cloak
15011;2;Lupine Cord
15013;1;Lupine Cuffs
15016;2;Lupine Handwraps
15017;2;Lupine Leggings
15019;1;Lupine Mantle
15012;2;Lupine Slippers
15018;2;Lupine Vest
852;1;Mace
897;2;Madwolf Bracers
3041;2;"Mage-Eye" Blunderbuss
20007;1;Mageblood Potion
12977;3;Magefist Gloves
13007;3;Mageflame Cloak
249430;1;Magenta Dye
785;1;Mageroyal
10050;1;Mageweave Bag
8544;1;Mageweave Bandage
4338;1;Mageweave Cloth
254035;1;Mageweave Reagent Bag
1399;1;Magic Candle
2091;1;Magic Dust
9036;1;Magic Resistance Potion
2077;2;Magician Staff
12998;3;Magician's Mantle
13107;3;Magiskull Cuffs
16685;3;Magister's Belt
16683;3;Magister's Bindings
16684;3;Magister's Gloves
15673;2;Magnificent Belt
15668;2;Magnificent Bracers
15669;2;Magnificent Breastplate
15671;2;Magnificent Cloak
15672;2;Magnificent Gauntlets
15674;2;Magnificent Greaves
15675;2;Magnificent Guard
15670;2;Magnificent Helmet
15676;2;Magnificent Leggings
15677;2;Magnificent Shoulders
15276;2;Magus Long Staff
2931;1;Maiden's Anguish
13001;3;Maiden's Circle
6403;2;Mail Combat Armguards
4074;2;Mail Combat Armor
4717;2;Mail Combat Belt
4076;2;Mail Combat Boots
4075;2;Mail Combat Gauntlets
4077;2;Mail Combat Headguard
6402;2;Mail Combat Leggings
6404;2;Mail Combat Spaulders
2526;1;Main Gauche
241650;1;Major Discolored Healing Potion
250943;1;Major Frenzy Potion
13446;1;Major Healing Potion
9421;1;Major Healthstone
19012;1;Major Healthstone
19013;1;Major Healthstone
13444;1;Major Mana Potion
250949;1;Major Mender's Potion
18637;2;Major Recombobulator
18253;1;Major Rejuvenation Potion
250937;1;Major Spellblasting Potion
20004;1;Major Troll's Blood Potion
273128;1;Maker's Spark
774;2;Malachite
18700;3;Malefic Bracers
274030;1;Malleable Essence of Nature
3827;1;Mana Potion
279267;4;Mana-infused Cord
273907;4;Manaflare Boots
273905;4;Manaflare Gloves
273906;4;Manaflare Mantle
273904;4;Manaflare Pants
10570;3;Manslayer
273922;4;Mantle of Conviction
19050;3;Mantle of the Timbermaw
2264;3;Mantle of Thieves
21298;3;Manual of Battle Shout VII
24102;3;Manual of Eviscerate IX
21297;3;Manual of Heroic Strike IX
21299;3;Manual of Revenge VI
255724;1;Manual: Clever Poultice
255723;1;Manual: Greater Healing Potion
16112;1;Manual: Heavy Silk Bandage
255726;1;Manual: Leather Tourniquet
16113;1;Manual: Mageweave Bandage
255729;1;Manual: Major Healing Potion
255728;1;Manual: Potent Anti-Venom
6454;2;Manual: Strong Anti-Venom
255725;1;Manual: Superior Healing Potion
255727;1;Manual: Superior Poultice
255730;1;Manual: Surgical Tourniquet
17034;1;Maple Seed
12547;3;Mar Alom's Grip
4826;2;Marauder Axe
15571;2;Marauder's Belt
15565;2;Marauder's Boots
15566;2;Marauder's Bracers
15572;2;Marauder's Circlet
15568;2;Marauder's Cloak
15569;2;Marauder's Crest
15570;2;Marauder's Gauntlets
15573;2;Marauder's Leggings
15574;2;Marauder's Shoulder Pads
15567;2;Marauder's Tunic
12002;2;Marble Circle
12034;2;Marble Necklace
248823;1;Marefoil
287024;3;Mark of Captivity
2262;3;Mark of Kern
286984;3;Mark of the Marsh
5113;0;Mark of the Syndicate
13302;1;Market Row Postbox Key
18296;3;Marksman Bands
12042;2;Marsh Chain
12012;2;Marsh Ring
285103;2;Marsh Serpent's Scales
3416;3;Martyr's Chain
250600;4;Martyr's Legplates
13006;3;Mass of McGowan
15256;2;Massacre Sword
15269;2;Massive Battle Axe
3855;2;Massive Iron Axe
11307;2;Massive Longbow
19943;1;Massive Mojo
16008;2;Master Engineer's Goggles
10255;2;Master's Belt
10247;2;Master's Boots
10248;2;Master's Bracers
10249;2;Master's Cloak
10251;2;Master's Gloves
10250;2;Master's Hat
10252;2;Master's Leggings
10253;2;Master's Mantle
10254;2;Master's Robe
15942;2;Master's Rod
10246;2;Master's Vest
10270;2;Masterwork Boots
10265;2;Masterwork Bracers
10266;2;Masterwork Breastplate
10267;2;Masterwork Cape
10272;2;Masterwork Circlet
10268;2;Masterwork Gauntlets
10269;2;Masterwork Girdle
10273;2;Masterwork Legplates
10274;2;Masterwork Pauldrons
10271;2;Masterwork Shield
12794;3;Masterwork Stormhammer
16023;1;Masterwork Target Dummy
18237;0;Mastiff Jawbone
286616;2;Matriarch's Prowlers
924;1;Maul
12006;2;Meadow Ring
1827;0;Meat Cleaver
12223;1;Meaty Bat Wing
10398;1;Mechanical Chicken
4396;1;Mechanical Dragonling
11590;1;Mechanical Repair Kit
4401;1;Mechanical Squirrel Box
9508;3;Mechbuilder's Overalls
13091;3;Medallion of Grand Marshal Morris
4575;2;Medicine Staff
2313;1;Medium Armor Kit
4232;1;Medium Hide
2319;1;Medium Leather
11362;1;Medium Quiver
11363;1;Medium Shot Pouch
1205;1;Melon Juice
3331;1;Melrache's Cape
755;0;Melted Candle
250946;1;Mender's Potion
4567;2;Merc Sword
15213;2;Mercenary Blade
12249;2;Merciless Axe
15654;2;Merciless Belt
15649;2;Merciless Bracers
15652;2;Merciless Cloak
15651;2;Merciless Crown
15656;2;Merciless Epaulets
15653;2;Merciless Gauntlets
15694;2;Merciless Greaves
15655;2;Merciless Legguards
15657;2;Merciless Shield
15650;2;Merciless Surcoat
10156;2;Mercurial Bracers
10157;2;Mercurial Breastplate
10160;2;Mercurial Circlet
10159;2;Mercurial Cloak
10161;2;Mercurial Gauntlets
10154;2;Mercurial Girdle
10155;2;Mercurial Greaves
10158;2;Mercurial Guard
10162;2;Mercurial Legguards
10163;2;Mercurial Pauldrons
6307;1;Message in a Bottle
2443;1;Metal Buckler
17189;1;Metal Buckler
3784;0;Metal Stave
1944;2;Metalworking Gloves
12250;2;Midnight Axe
936;3;Midnight Mace
19044;3;Might of the Timbermaw
13934;1;Mightfish Steak
10147;2;Mighty Armsplints
10146;2;Mighty Boots
4800;2;Mighty Chain Pants
10148;2;Mighty Cloak
10149;2;Mighty Gauntlets
10145;2;Mighty Girdle
10150;2;Mighty Helmet
3492;2;Mighty Iron Hammer
10152;2;Mighty Leggings
13442;1;Mighty Rage Potion
10153;2;Mighty Spaulders
3826;1;Mighty Troll's Blood Potion
10151;2;Mighty Tunic
2678;1;Mild Spices
22765;1;Mildewed Letter
15211;2;Militant Shortsword
18675;1;Military Ranks of the Horde & Alliance
5237;1;Mind-numbing Poison
6951;1;Mind-numbing Poison II
9186;1;Mind-numbing Poison III
5009;2;Mindbender Loop
10634;3;Mindseye Circle
1974;3;Mindthrust Bracers
9429;3;Miner's Hat of the Deep
2901;1;Mining Pick
7339;1;Miniscule Diamond Ring
247754;1;Minor Arcane Elixir
250330;1;Minor Cleric's Elixir
19298;2;Minor Darkmoon Prize
250938;1;Minor Frenzy Potion
118;1;Minor Healing Potion
5512;1;Minor Healthstone
19004;1;Minor Healthstone
19005;1;Minor Healthstone
250339;1;Minor Mageblood Elixir
3384;1;Minor Magic Resistance Potion
20745;1;Minor Mana Oil
2455;1;Minor Mana Potion
250944;1;Minor Mender's Potion
4381;2;Minor Recombobulator
2456;1;Minor Rejuvenation Potion
250932;1;Minor Spellblasting Potion
20744;1;Minor Wizard Oil
2782;0;Mishandled Recurve Bow
7113;2;Mistscape Armor
4047;2;Mistscape Boots
4045;2;Mistscape Bracers
4735;2;Mistscape Cloak
6428;2;Mistscape Gloves
4734;2;Mistscape Mantle
4046;2;Mistscape Pants
6427;2;Mistscape Robe
4736;2;Mistscape Sash
7611;2;Mistscape Stave
6429;2;Mistscape Wizard Hat
10629;3;Mistwalker Boots
3860;1;Mithril Bar
285280;1;Mithril Blacksmith Hammer
10508;2;Mithril Blunderbuss
21228;1;Mithril Bound Trunk
10561;1;Mithril Casing
250609;2;Mithril Claws
250610;2;Mithril Claymore
7931;2;Mithril Coif
10514;1;Mithril Frag Bomb
10513;2;Mithril Gyro-Shot
8364;1;Mithril Head Trout
10510;2;Mithril Heavy-bore Rifle
5758;2;Mithril Lockbox
10576;1;Mithril Mechanical Dragonling
3858;1;Mithril Ore
7924;2;Mithril Plate Bracers
7925;2;Mithril Plate Gloves
7920;2;Mithril Plate Pants
7932;2;Mithril Plate Shoulders
7967;2;Mithril Shield Spike
250607;2;Mithril Shortsword
7969;2;Mithril Spurs
250611;2;Mithril Stiletto
10559;1;Mithril Tube
250608;2;Mithril Warhammer
11415;1;Mixed Berries
2823;2;Mo'grosh Can Opener
2821;2;Mo'grosh Masher
2822;2;Mo'grosh Toothpick
10719;1;Mobile Alarm
13099;3;Moccasins of the White Hare
4542;1;Moist Cornbread
18288;1;Molasses Firewater
282702;2;Molok's Masher
19163;4;Molten Belt
16983;4;Molten Helm
18506;3;Mongoose Boots
866;2;Monk's Staff
9426;3;Monolithic Bow
12218;1;Monster Omelet
1640;2;Monstrous War Axe
7338;1;Mood Ring
15236;2;Moon Cleaver
4602;1;Moon Harvest Pumpkin
1645;1;Moonberry Juice
18632;1;Moonbrook Riot Taffy
283545;2;Moonchaser's Headdress
14342;1;Mooncloth
14155;2;Mooncloth Bag
15802;3;Mooncloth Boots
14140;3;Mooncloth Circlet
18409;3;Mooncloth Gloves
14137;3;Mooncloth Leggings
254133;1;Mooncloth Reagent Bag
18486;3;Mooncloth Robe
14139;3;Mooncloth Shoulders
14138;3;Mooncloth Vest
21721;1;Moonglow
6709;2;Moonglow Vest
4383;2;Moonsight Rifle
3853;2;Moonsteel Broadsword
18741;3;Morlune's Bracer
8766;1;Morning Glory Dew
2532;1;Morning Star
11040;1;Morrowgrain
1206;2;Moss Agate
284158;2;Mossflayer Warlord's Girdle
284162;2;Mossflayer Witchdoctor's Robe
247786;1;Mote of Magic
13465;1;Mountain Silversage
2898;1;Mountaineer Chestpiece
13082;3;Mountainside Buckler
279257;4;Mourning Handguards
249873;1;Mrrggl Smrrthle
4090;3;Mug O' Hurt
3087;1;Mug of Shimmer Stout
13073;3;Mugthol's Helm
4544;1;Mulgore Spice Bread
20692;2;Multicolored Band
13363;0;Municipal Proclamation
10631;3;Murkwater Gauntlets
730;1;Murloc Eye
1468;1;Murloc Fin
3663;1;Murloc Fin Soup
5780;2;Murloc Scale Belt
5783;2;Murloc Scale Bracers
5781;2;Murloc Scale Breastplate
1470;1;Murloc Skin Bag
1207;2;Murphstar
8427;0;Mutilated Rat Carcass
3770;1;Mutton Chop
8125;2;Myrmidon's Bracers
8126;2;Myrmidon's Breastplate
8127;2;Myrmidon's Cape
8134;2;Myrmidon's Defender
8128;2;Myrmidon's Gauntlets
8129;2;Myrmidon's Girdle
8130;2;Myrmidon's Greaves
8131;2;Myrmidon's Helm
8132;2;Myrmidon's Leggings
8133;2;Myrmidon's Pauldrons
2246;4;Myrmidon's Signet
11419;0;Mysterious Unhatched Egg
12037;1;Mystery Meat
12214;1;Mystery Stew
252452;1;Mystic Heavy Armor Kit
252436;1;Mystic Medium Armor Kit
252487;1;Mystic Rugged Armor Kit
4832;2;Mystic Sarong
252462;1;Mystic Thick Armor Kit
14025;2;Mystic's Belt
14366;2;Mystic's Bracelets
14365;2;Mystic's Cape
14367;2;Mystic's Gloves
14371;2;Mystic's Robe
14368;1;Mystic's Shoulder Pads
14364;2;Mystic's Slippers
15946;2;Mystic's Sphere
14370;2;Mystic's Woolies
14369;2;Mystic's Wrap
10181;2;Mystical Armor
10180;2;Mystical Belt
10179;2;Mystical Boots
10173;2;Mystical Bracers
10174;2;Mystical Cape
10176;2;Mystical Gloves
10175;2;Mystical Headwrap
10177;2;Mystical Leggings
10172;2;Mystical Mantle
15938;2;Mystical Orb
10178;2;Mystical Robe
284850;2;Naga Caster's Staff
7072;1;Naga Scale
4449;2;Naraxis' Fang
18229;0;Nat Pagle's Guide to Extreme Anglin'
14095;1;Native Bands
15970;2;Native Branch
14098;1;Native Cloak
14102;1;Native Handwraps
14097;2;Native Pants
14109;2;Native Robe
14110;1;Native Sandals
14099;1;Native Sash
14096;2;Native Vest
287029;3;Nature Guardian's Legguards
6052;1;Nature Protection Potion
287038;3;Naturopathy Footpads
1714;3;Necklace of Calisea
5180;2;Necklace of Harmony
2292;3;Necrology Robes
2277;3;Necromancer Leggings
13021;3;Needle Threader
282703;2;Needletooth's Needletooth
4477;2;Nefarious Buckler
51;1;Neophyte's Boots
52;0;Neophyte's Pants
6098;0;Neophyte's Robe
6119;0;Neophyte's Robe
6144;0;Neophyte's Robe
53;1;Neophyte's Shirt
20725;4;Nexus Crystal
1318;3;Night Reaver
935;3;Night Watch Shortsword
3227;2;Nightbane Staff
1982;4;Nightblade
6530;1;Nightcrawlers
19169;4;Nightfall
13931;1;Nightfin Soup
8197;2;Nightscape Boots
8195;2;Nightscape Cloak
8176;2;Nightscape Headband
8193;2;Nightscape Pants
8192;2;Nightscape Shoulders
8175;2;Nightscape Tunic
10223;2;Nightshade Armguards
10222;2;Nightshade Boots
10224;2;Nightshade Cloak
10221;2;Nightshade Girdle
10225;2;Nightshade Gloves
10226;2;Nightshade Helmet
10227;2;Nightshade Leggings
10228;2;Nightshade Spaulders
10220;2;Nightshade Tunic
7111;2;Nightsky Armor
6406;2;Nightsky Boots
4719;2;Nightsky Cloak
4039;2;Nightsky Cowl
4040;2;Nightsky Gloves
4718;2;Nightsky Mantle
15929;2;Nightsky Orb
4038;2;Nightsky Robe
4720;2;Nightsky Sash
6405;2;Nightsky Trousers
6407;2;Nightsky Wristbands
16827;4;Nightslayer Belt
16825;4;Nightslayer Bracelets
2234;2;Nightwalker Armor
4828;2;Nightwind Belt
2622;2;Nimar's Tribal Headdress
7285;2;Nimble Leather Gloves
260796;1;No Slip SAF-T Padding
3019;2;Noble's Robe
15214;2;Nobles Brand
15156;2;Nocturnal Cap
15153;2;Nocturnal Cloak
15155;2;Nocturnal Gloves
15157;2;Nocturnal Leggings
15154;2;Nocturnal Sash
15152;2;Nocturnal Shoes
15158;2;Nocturnal Shoulder Pads
15159;2;Nocturnal Tunic
15160;2;Nocturnal Wristbands
9752;1;Nomad Bands
9753;2;Nomad Buckler
9754;1;Nomad Cloak
9755;1;Nomad Gloves
9751;1;Nomad Sandals
9750;1;Nomad Sash
9756;2;Nomad Trousers
9757;2;Nomad Tunic
2078;2;Northern Shortsword
18401;4;Nostro's Compendium of Dragon Slaying
727;2;Notched Shortsword
6124;0;Novice's Pants
247789;1;Novice's Practice Wand
6123;0;Novice's Robe
6139;0;Novice's Robe
18227;0;Nubless Pacifier
3193;2;Oak Mallet
1831;0;Oaken War Staff
12004;2;Obsidian Band
9383;3;Obsidian Cleaver
13068;3;Obsidian Greaves
22191;4;Obsidian Mail Tunic
12035;2;Obsidian Pendant
286572;2;Ogre Casting Cloak
287008;3;Ogre Magi's Mantle
282074;2;Ogre Sorcerer Belt
18240;1;Ogre Tannin
2226;2;Ogremage Staff
1993;2;Ogremind Ring
13117;3;Ogron's Sash
6458;1;Oil Covered Fish
8956;1;Oil of Immolation
1177;1;Oil of Olaf
2786;0;Oiled Blunderbuss
6358;1;Oily Blackmouth
732;1;Okra
12032;2;Onyx Choker
3417;3;Onyx Claymore
12001;2;Onyx Ring
5755;2;Onyx Shredder Plate
15141;4;Onyxia Scale Breastplate
15138;3;Onyxia Scale Cloak
285088;2;Ooze Dripping Robes
20768;1;Oozing Bag
11980;2;Opal Ring
5207;2;Opaque Wand
14286;2;Opulent Belt
14285;2;Opulent Boots
14279;2;Opulent Bracers
14280;2;Opulent Cape
14281;2;Opulent Crown
14282;2;Opulent Gloves
14283;2;Opulent Leggings
14278;2;Opulent Mantle
14284;2;Opulent Robes
15984;2;Opulent Scepter
14287;2;Opulent Tunic
6261;1;Orange Dye
10056;1;Orange Mageweave Shirt
10052;1;Orange Martial Shirt
1973;3;Orb of Deception
13031;3;Orb of Mistmantle
4838;2;Orb of Power
4949;2;Orcish Cleaver
7929;2;Orcish War Leggings
22136;1;Orgrimmar Gift Collection
22294;1;Orgrimmar Pledge Collection
1815;0;Ornamental Mace
2509;1;Ornate Blunderbuss
10126;2;Ornate Bracers
10118;2;Ornate Breastplate
4632;2;Ornate Bronze Lockbox
2444;1;Ornate Buckler
17190;1;Ornate Buckler
10123;2;Ornate Circlet
10120;2;Ornate Cloak
10121;2;Ornate Gauntlets
10122;2;Ornate Girdle
10119;2;Ornate Greaves
10124;2;Ornate Legguards
7936;2;Ornate Mithril Boots
7935;2;Ornate Mithril Breastplate
7927;2;Ornate Mithril Gloves
7937;2;Ornate Mithril Helm
7926;2;Ornate Mithril Pants
7928;2;Ornate Mithril Shoulders
10125;2;Ornate Pauldrons
10362;2;Ornate Shield
5507;1;Ornate Spyglass
18337;2;Orphic Bracers
9488;3;Oscillating Power Hammer
279253;4;Outlaw's Collar
287010;3;Outrider's Gloves
15500;2;Outrunner's Chestguard
15501;2;Outrunner's Cloak
15497;2;Outrunner's Cord
15499;2;Outrunner's Cuffs
15502;2;Outrunner's Gloves
15503;2;Outrunner's Legguards
15505;1;Outrunner's Pauldrons
15504;2;Outrunner's Shield
15498;2;Outrunner's Slippers
4007;0;Overlinked Chain Armor
4000;0;Overlinked Chain Belt
4001;0;Overlinked Chain Boots
4002;0;Overlinked Chain Bracers
4003;0;Overlinked Chain Cloak
4004;0;Overlinked Chain Gloves
4005;0;Overlinked Chain Pants
4006;0;Overlinked Chain Shoulderpads
8751;0;Overlinked Coif
10203;2;Overlord's Chestplate
10207;2;Overlord's Crown
10205;2;Overlord's Gauntlets
10206;2;Overlord's Girdle
10201;2;Overlord's Greaves
10208;2;Overlord's Legplates
9974;2;Overlord's Shield
10209;2;Overlord's Spaulders
10202;2;Overlord's Vambraces
1190;2;Overseer's Cloak
1189;2;Overseer's Ring
4796;2;Owl Bracers
4822;2;Owl's Disk
22293;1;Package of Cards
2160;1;Padded Armor
3591;1;Padded Belt
2156;1;Padded Boots
3592;1;Padded Bracers
2158;1;Padded Gloves
16748;0;Padded Lining
2159;1;Padded Pants
13103;3;Pads of the Venom Spider
14160;2;Pagan Bands
14164;2;Pagan Belt
14165;2;Pagan Britches
14161;2;Pagan Cape
14157;1;Pagan Mantle
14162;2;Pagan Mitts
15974;2;Pagan Rod
14159;2;Pagan Shoes
14158;2;Pagan Vest
14163;2;Pagan Wraps
15265;2;Painbringer
12255;2;Pale Leggings
5744;2;Pale Skinner
273920;4;Pants of Conviction
9431;3;Papal Fez
10518;2;Parachute Cloak
22287;1;Parcel of Cards
8496;1;Parrot Cage (Cockatiel)
8492;1;Parrot Cage (Green Wing Macaw)
8494;1;Parrot Cage (Hyacinth Macaw)
8495;1;Parrot Cage (Senegal)
8425;0;Parrot Droppings
3181;0;Partially Digested Meat
5859;1;Party Grenade
6296;0;Patch of Bat Hair
4581;0;Patch of Fine Fur
1790;0;Patched Cloak
1787;0;Patched Leather Belt
1788;0;Patched Leather Boots
1789;0;Patched Leather Bracers
1791;0;Patched Leather Gloves
1794;0;Patched Leather Jerkin
1792;0;Patched Leather Pants
1793;0;Patched Leather Shoulderpads
1433;0;Patchwork Armor
3370;0;Patchwork Belt
3373;0;Patchwork Bracers
1429;0;Patchwork Cloak
1430;0;Patchwork Gloves
1431;0;Patchwork Pants
1427;0;Patchwork Shoes
15347;2;Pathfinder Belt
15348;2;Pathfinder Bracers
15340;2;Pathfinder Cloak
15341;2;Pathfinder Footpads
15343;2;Pathfinder Gloves
15342;2;Pathfinder Guard
15339;2;Pathfinder Hat
15344;2;Pathfinder Pants
15345;2;Pathfinder Shoulder Pads
15346;2;Pathfinder Vest
10318;1;Pattern: Admiral's Hat
276986;1;Pattern: Azure Gustwoven Hood
276987;1;Pattern: Azure Gustwoven Spaulders
7085;2;Pattern: Azure Shoulders
7089;1;Pattern: Azure Silk Cloak
7114;1;Pattern: Azure Silk Gloves
276990;1;Pattern: Azure Stormsewn Cowl
276991;1;Pattern: Azure Stormsewn Epaulets
276988;1;Pattern: Azure Windraveled Cover
276989;1;Pattern: Azure Windraveled Drapes
4301;3;Pattern: Barbaric Belt
18949;1;Pattern: Barbaric Bracers
4297;2;Pattern: Barbaric Gloves
5973;1;Pattern: Barbaric Leggings
18414;4;Pattern: Belt of the Archmage
22309;2;Pattern: Big Bag of Enchantment
8390;2;Pattern: Big Voodoo Cloak
8387;2;Pattern: Big Voodoo Mask
8389;2;Pattern: Big Voodoo Pants
8386;2;Pattern: Big Voodoo Robe
254044;1;Pattern: Black Cord
15759;1;Pattern: Black Dragonscale Breastplate
252939;1;Pattern: Black Dragonscale Helm
15781;3;Pattern: Black Dragonscale Leggings
15770;3;Pattern: Black Dragonscale Shoulders
254102;1;Pattern: Black Gloves
254028;1;Pattern: Black Handwraps
254114;1;Pattern: Black Sandals
5775;2;Pattern: Black Silk Pack
10728;1;Pattern: Black Swashbuckler's Shirt
254088;1;Pattern: Black Waistcord
7289;1;Pattern: Black Whelp Cloak
252761;1;Pattern: Black Whelp Slippers
20576;1;Pattern: Black Whelp Tunic
15751;1;Pattern: Blue Dragonscale Breastplate
252938;1;Pattern: Blue Dragonscale Helm
15763;3;Pattern: Blue Dragonscale Shoulders
6272;1;Pattern: Blue Linen Robe
6270;1;Pattern: Blue Linen Vest
6274;1;Pattern: Blue Overalls
252883;1;Pattern: Blue Suede Armor
252886;1;Pattern: Blue Suede Belt
252888;1;Pattern: Blue Suede Bracers
252866;1;Pattern: Blue Suede Gloves
252890;1;Pattern: Blue Suede Hat
252878;1;Pattern: Blue Suede Pants
252859;1;Pattern: Blue Suede Shoes
252881;1;Pattern: Blue Suede Shoulders
273995;1;Pattern: Boots of Conviction
4352;2;Pattern: Boots of the Enchanter
14510;3;Pattern: Bottomless Bag
254140;1;Pattern: Bottomless Reagent Bag
252771;1;Pattern: Brawler's Leather Armor
252765;1;Pattern: Brawler's Leather Belt
252786;1;Pattern: Brawler's Leather Boots
252777;1;Pattern: Brawler's Leather Gloves
252814;1;Pattern: Brawler's Leather Helm
252798;1;Pattern: Brawler's Leather Hood
252820;1;Pattern: Brawler's Leather Legguards
252792;1;Pattern: Brawler's Leather Pants
252805;1;Pattern: Brawler's Leather Tunic
14627;1;Pattern: Bright Yellow Shirt
14484;2;Pattern: Brightcloth Cloak
14479;2;Pattern: Brightcloth Gloves
14494;2;Pattern: Brightcloth Pants
14478;2;Pattern: Brightcloth Robe
274491;1;Pattern: Centaur Hoofwarmers
252909;1;Pattern: Charged Scorpid Belt
252936;1;Pattern: Charged Scorpid Boots
252927;1;Pattern: Charged Scorpid Bracers
252930;1;Pattern: Charged Scorpid Gauntlets
252915;1;Pattern: Charged Scorpid Helm
252934;1;Pattern: Charged Scorpid Leggings
252917;1;Pattern: Charged Scorpid Shoulders
252932;1;Pattern: Charged Scorpid Vest
15737;2;Pattern: Chimeric Boots
15729;1;Pattern: Chimeric Gloves
15746;2;Pattern: Chimeric Leggings
15755;2;Pattern: Chimeric Vest
18517;4;Pattern: Chromatic Cloak
14482;2;Pattern: Cindercloth Cloak
14476;2;Pattern: Cindercloth Gloves
14490;2;Pattern: Cindercloth Pants
14471;2;Pattern: Cindercloth Vest
279319;1;Pattern: Cloak of Earth and Sky
276978;1;Pattern: Cloudy Gustwoven Hood
276979;1;Pattern: Cloudy Gustwoven Spaulders
276982;1;Pattern: Cloudy Stormsewn Cowl
276983;1;Pattern: Cloudy Stormsewn Epaulets
276980;1;Pattern: Cloudy Windraveled Cover
276981;1;Pattern: Cloudy Windraveled Drapes
10316;2;Pattern: Colorful Kilt
8384;3;Pattern: Comfortable Leather Hat
21371;3;Pattern: Core Felcloth Bag
7087;1;Pattern: Crimson Silk Cloak
7088;1;Pattern: Crimson Silk Robe
7084;2;Pattern: Crimson Silk Shoulders
252762;1;Pattern: Dark Leather Boots
7360;2;Pattern: Dark Leather Gloves
4296;2;Pattern: Dark Leather Shoulders
2409;2;Pattern: Dark Leather Tunic
6401;1;Pattern: Dark Silk Shirt
252892;1;Pattern: Dawn Armor
252773;1;Pattern: Defender's Leather Armor
252767;1;Pattern: Defender's Leather Belt
252788;1;Pattern: Defender's Leather Boots
252779;1;Pattern: Defender's Leather Gloves
252816;1;Pattern: Defender's Leather Helm
252800;1;Pattern: Defender's Leather Hood
252822;1;Pattern: Defender's Leather Kilt
252794;1;Pattern: Defender's Leather Pants
252807;1;Pattern: Defender's Leather Tunic
274011;1;Pattern: Demonheart Boots
274009;1;Pattern: Demonheart Gloves
274008;1;Pattern: Demonheart Leggings
274010;1;Pattern: Demonheart Spaulders
6476;2;Pattern: Deviate Scale Belt
6474;1;Pattern: Deviate Scale Cloak
6475;1;Pattern: Deviate Scale Gloves
15758;1;Pattern: Devilsaur Gauntlets
15772;3;Pattern: Devilsaur Leggings
7452;3;Pattern: Dusky Boots
7449;2;Pattern: Dusky Leather Leggings
7362;1;Pattern: Earthen Leather Shoulders
254000;1;Pattern: Earthen Leggings
7086;2;Pattern: Earthen Silk Belt
254020;1;Pattern: Earthen Silk Cuffs
254018;1;Pattern: Earthen Silk Gloves
254016;1;Pattern: Earthen Silk Hood
254034;1;Pattern: Earthen Silk Shoulders
254014;1;Pattern: Earthen Silk Slippers
254094;1;Pattern: Earthenweave Boots
254078;1;Pattern: Earthenweave Cord
254138;1;Pattern: Earthenweave Crown
254132;1;Pattern: Earthenweave Cuffs
254076;1;Pattern: Earthenweave Gloves
254126;1;Pattern: Earthenweave Leggings
254120;1;Pattern: Earthenweave Mantle
254122;1;Pattern: Earthenweave Vest
279303;1;Pattern: Elderwild Pants
279301;1;Pattern: Elderwild Waistcord
22307;1;Pattern: Enchanted Mageweave Pouch
22308;1;Pattern: Enchanted Runecloth Bag
14630;1;Pattern: Enchanter's Cowl
279304;1;Pattern: Eternity Pauldrons
279318;1;Pattern: Fel Cape
279320;1;Pattern: Felblood Soul Bag
14492;2;Pattern: Felcloth Boots
14496;2;Pattern: Felcloth Hood
14483;1;Pattern: Felcloth Pants
14506;2;Pattern: Felcloth Robe
14508;2;Pattern: Felcloth Shoulders
21722;2;Pattern: Festival Dress
21723;2;Pattern: Festive Red Pant Suit
254042;1;Pattern: Fiery Cord
254100;1;Pattern: Fiery Gloves
254026;1;Pattern: Fiery Handwraps
254112;1;Pattern: Fiery Sandals
254086;1;Pattern: Fiery Waistcord
253980;1;Pattern: Filigreed Flame Circlet
253906;1;Pattern: Filigreed Flame Gown
253942;1;Pattern: Filigreed Flame Leggings
253984;1;Pattern: Filigreed Pearly Circlet
253910;1;Pattern: Filigreed Pearly Gown
253946;1;Pattern: Filigreed Pearly Leggings
253976;1;Pattern: Filigreed Pristine Circlet
253902;1;Pattern: Filigreed Pristine Gown
253938;1;Pattern: Filigreed Pristine Leggings
253982;1;Pattern: Filigreed Shadow Circlet
253908;1;Pattern: Filigreed Shadow Gown
253944;1;Pattern: Filigreed Shadow Leggings
253986;1;Pattern: Filigreed Shining Circlet
253912;1;Pattern: Filigreed Shining Gown
253948;1;Pattern: Filigreed Shining Leggings
253978;1;Pattern: Filigreed Silky Circlet
253904;1;Pattern: Filigreed Silky Gown
253940;1;Pattern: Filigreed Silky Leggings
2406;2;Pattern: Fine Leather Boots
2408;2;Pattern: Fine Leather Gloves
5972;2;Pattern: Fine Leather Pants
253894;1;Pattern: Flame Boots
253954;1;Pattern: Flame Circlet
253918;1;Pattern: Flame Gloves
253966;1;Pattern: Flame Gown
253992;1;Pattern: Flame Leggings
253930;1;Pattern: Flame Sash
18265;3;Pattern: Flarecore Wraps
252812;1;Pattern: Forceful Heavy Armor Kit
252784;1;Pattern: Forceful Medium Armor Kit
252942;1;Pattern: Forceful Rugged Armor Kit
252834;1;Pattern: Forceful Thick Armor Kit
15740;1;Pattern: Frostsaber Boots
15761;2;Pattern: Frostsaber Gloves
15747;2;Pattern: Frostsaber Leggings
15779;2;Pattern: Frostsaber Tunic
14474;2;Pattern: Frostweave Gloves
14489;2;Pattern: Frostweave Pants
14467;2;Pattern: Frostweave Robe
14466;2;Pattern: Frostweave Tunic
254040;1;Pattern: Frothing Cord
254098;1;Pattern: Frothing Gloves
254024;1;Pattern: Frothing Handwraps
254110;1;Pattern: Frothing Sandals
254084;1;Pattern: Frothing Waistcord
14635;1;Pattern: Gem-studded Leather Belt
14473;2;Pattern: Ghostweave Belt
254130;1;Pattern: Ghostweave Boots
254074;1;Pattern: Ghostweave Cord
14477;2;Pattern: Ghostweave Gloves
254136;1;Pattern: Ghostweave Hood
254128;1;Pattern: Ghostweave Mantle
14495;2;Pattern: Ghostweave Pants
14480;2;Pattern: Ghostweave Vest
254038;1;Pattern: Gilded Cord
254096;1;Pattern: Gilded Gloves
254022;1;Pattern: Gilded Handwraps
254108;1;Pattern: Gilded Sandals
254082;1;Pattern: Gilded Waistcord
273989;1;Pattern: Gloves of Conviction
14511;4;Pattern: Gloves of Spell Mastery
17722;2;Pattern: Gloves of the Greatfather
254046;1;Pattern: Golden Cord
254104;1;Pattern: Golden Gloves
254030;1;Pattern: Golden Handwraps
254116;1;Pattern: Golden Sandals
254090;1;Pattern: Golden Waistcord
2601;2;Pattern: Gray Woolen Robe
6275;1;Pattern: Greater Adept's Robe
15726;1;Pattern: Green Dragonscale Breastplate
15733;3;Pattern: Green Dragonscale Leggings
17724;1;Pattern: Green Holiday Shirt
7613;1;Pattern: Green Leather Armor
7090;2;Pattern: Green Silk Armor
5774;2;Pattern: Green Silk Pack
7450;2;Pattern: Green Whelp Armor
7451;2;Pattern: Green Whelp Bracers
4292;2;Pattern: Green Woolen Bag
273999;1;Pattern: Grimstitch Boots
273997;1;Pattern: Grimstitch Gloves
273996;1;Pattern: Grimstitch Pants
273998;1;Pattern: Grimstitch Spaulders
273963;1;Pattern: Grovekeeper Boots
273965;1;Pattern: Grovekeeper Gauntlets
273953;1;Pattern: Grovekeeper Grips
273961;1;Pattern: Grovekeeper Handguards
273956;1;Pattern: Grovekeeper Kilt
273964;1;Pattern: Grovekeeper Leggings
273960;1;Pattern: Grovekeeper Legguards
273958;1;Pattern: Grovekeeper Mantle
273957;1;Pattern: Grovekeeper Mitts
273962;1;Pattern: Grovekeeper Pauldrons
273959;1;Pattern: Grovekeeper Sandals
273954;1;Pattern: Grovekeeper Shoulderpads
273966;1;Pattern: Grovekeeper Spaulders
273955;1;Pattern: Grovekeeper Stompers
273967;1;Pattern: Grovekeeper Treads
273952;1;Pattern: Grovekeeper Trousers
4299;2;Pattern: Guardian Armor
4298;3;Pattern: Guardian Belt
5974;2;Pattern: Guardian Cloak
4300;2;Pattern: Guardian Leather Bracers
273993;1;Pattern: Handguards of Conviction
7092;2;Pattern: Hands of Darkness
7364;2;Pattern: Heavy Earthen Gloves
18731;1;Pattern: Heavy Leather Ball
15743;2;Pattern: Heavy Scorpid Belt
252928;1;Pattern: Heavy Scorpid Boots
15724;1;Pattern: Heavy Scorpid Bracers
15738;2;Pattern: Heavy Scorpid Gauntlets
15762;1;Pattern: Heavy Scorpid Helm
15748;2;Pattern: Heavy Scorpid Leggings
15774;2;Pattern: Heavy Scorpid Shoulders
15727;2;Pattern: Heavy Scorpid Vest
4346;2;Pattern: Heavy Woolen Cloak
12716;3;Pattern: Helm of the Great Chief
7361;2;Pattern: Herbalist's Gloves
18518;4;Pattern: Hide of the Wild
4294;2;Pattern: Hillman's Belt
252804;1;Pattern: Hillman's Leather Boots
4293;2;Pattern: Hillman's Leather Vest
4355;1;Pattern: Icy Cloak
12728;4;Pattern: Invulnerable Mail
15760;3;Pattern: Ironfeather Breastplate
252895;1;Pattern: Ironfeather Leggings
15735;1;Pattern: Ironfeather Shoulders
5083;2;Pattern: Kodo Hide Bag
10314;1;Pattern: Lavender Mageweave Shirt
273992;1;Pattern: Leggings of Conviction
277716;1;Pattern: Light Leather Reagent Bag
253665;1;Pattern: Linen Reagent Bag
15771;3;Pattern: Living Breastplate
252891;1;Pattern: Living Crown
15752;3;Pattern: Living Leggings
15734;1;Pattern: Living Shoulders
254036;1;Pattern: Mageweave Reagent Bag
279316;1;Pattern: Mana-infused Cord
273975;1;Pattern: Manaflare Boots
273973;1;Pattern: Manaflare Gloves
273974;1;Pattern: Manaflare Mantle
273972;1;Pattern: Manaflare Pants
273990;1;Pattern: Mantle of Conviction
252832;1;Pattern: Mender's Leather Belt
252864;1;Pattern: Mender's Leather Boots
252857;1;Pattern: Mender's Leather Bracers
252871;1;Pattern: Mender's Leather Gauntlets
252842;1;Pattern: Mender's Leather Gloves
252847;1;Pattern: Mender's Leather Shoes
252852;1;Pattern: Mender's Leather Shoulders
252876;1;Pattern: Mender's Leather Waistguard
252925;1;Pattern: Mender's Mail Belt
252899;1;Pattern: Mender's Mail Boots
252907;1;Pattern: Mender's Mail Bracers
252921;1;Pattern: Mender's Mail Gauntlets
252913;1;Pattern: Mender's Mail Sabatons
252903;1;Pattern: Mender's Mail Shoulders
14526;1;Pattern: Mooncloth
14499;2;Pattern: Mooncloth Bag
14509;3;Pattern: Mooncloth Circlet
14497;3;Pattern: Mooncloth Leggings
18487;1;Pattern: Mooncloth Robe
14507;3;Pattern: Mooncloth Shoulders
14501;3;Pattern: Mooncloth Vest
252764;1;Pattern: Moonglow Boots
6710;2;Pattern: Moonglow Vest
279306;1;Pattern: Mourning Handguards
5786;1;Pattern: Murloc Scale Belt
5789;2;Pattern: Murloc Scale Bracers
5787;1;Pattern: Murloc Scale Breastplate
252763;1;Pattern: Murloc Scale Shoes
252811;1;Pattern: Mystic Heavy Armor Kit
252783;1;Pattern: Mystic Medium Armor Kit
252941;1;Pattern: Mystic Rugged Armor Kit
252833;1;Pattern: Mystic Thick Armor Kit
254066;1;Pattern: Netherflame Cuffs
254054;1;Pattern: Netherflame Shoulders
254064;1;Pattern: Netherfroth Cuffs
254052;1;Pattern: Netherfroth Shoulders
254062;1;Pattern: Nethergeld Cuffs
254050;1;Pattern: Nethergeld Shoulders
254072;1;Pattern: Netherlight Cuffs
254060;1;Pattern: Netherlight Shoulders
254068;1;Pattern: Netherpearl Cuffs
254056;1;Pattern: Netherpearl Shoulders
254070;1;Pattern: Nethershine Cuffs
254058;1;Pattern: Nethershine Shoulders
8388;2;Pattern: Nightscape Cloak
8409;2;Pattern: Nightscape Shoulders
10311;1;Pattern: Orange Martial Shirt
279302;1;Pattern: Outlaw's Collar
273988;1;Pattern: Pants of Conviction
273994;1;Pattern: Pauldrons of Conviction
253898;1;Pattern: Pearly Boots
253958;1;Pattern: Pearly Circlet
253922;1;Pattern: Pearly Gloves
253970;1;Pattern: Pearly Gown
253996;1;Pattern: Pearly Leggings
253934;1;Pattern: Pearly Sash
4348;2;Pattern: Phoenix Gloves
4349;2;Pattern: Phoenix Pants
7363;2;Pattern: Pilferer's Gloves
10317;1;Pattern: Pink Mageweave Shirt
253890;1;Pattern: Pristine Boots
253950;1;Pattern: Pristine Circlet
253914;1;Pattern: Pristine Gloves
253962;1;Pattern: Pristine Gown
253988;1;Pattern: Pristine Leggings
253926;1;Pattern: Pristine Sash
252940;1;Pattern: Pristine Scorpid Leggings
252826;1;Pattern: Prowler's Leather Belt
252860;1;Pattern: Prowler's Leather Boots
252853;1;Pattern: Prowler's Leather Bracers
252867;1;Pattern: Prowler's Leather Gauntlets
252836;1;Pattern: Prowler's Leather Gloves
252843;1;Pattern: Prowler's Leather Shoes
252848;1;Pattern: Prowler's Leather Shoulders
252872;1;Pattern: Prowler's Leather Waistguard
254048;1;Pattern: Radiant Cord
254106;1;Pattern: Radiant Gloves
254032;1;Pattern: Radiant Handwraps
254118;1;Pattern: Radiant Sandals
254092;1;Pattern: Radiant Waistcord
13288;2;Pattern: Raptor Hide Belt
13287;2;Pattern: Raptor Hide Harness
252937;1;Pattern: Red Dragonscale Leggings
5771;1;Pattern: Red Linen Bag
2598;2;Pattern: Red Linen Robe
6271;2;Pattern: Red Linen Vest
10312;2;Pattern: Red Mageweave Gloves
10320;2;Pattern: Red Mageweave Headband
10302;2;Pattern: Red Mageweave Pants
10315;2;Pattern: Red Mageweave Shoulders
10300;2;Pattern: Red Mageweave Vest
7290;1;Pattern: Red Whelp Gloves
5772;1;Pattern: Red Woolen Bag
4345;2;Pattern: Red Woolen Boots
4347;2;Pattern: Reinforced Woolen Shoulders
4354;3;Pattern: Rich Purple Silk Shirt
279317;1;Pattern: Rime-encrusted Boots
14513;4;Pattern: Robe of the Archmage
14514;4;Pattern: Robe of the Void
5773;2;Pattern: Robes of Arcana
279315;1;Pattern: Robes of Fiery Devastation
7288;2;Pattern: Rugged Leather Pants
14468;1;Pattern: Runecloth Bag
14488;1;Pattern: Runecloth Boots
254124;1;Pattern: Runecloth Cuffs
14481;1;Pattern: Runecloth Gloves
14498;2;Pattern: Runecloth Headband
14491;2;Pattern: Runecloth Pants
254080;1;Pattern: Runecloth Reagent Bag
14469;1;Pattern: Runecloth Robe
14504;2;Pattern: Runecloth Shoulders
14470;2;Pattern: Runecloth Tunic
20548;3;Pattern: Runed Stygian Belt
20547;3;Pattern: Runed Stygian Boots
20546;3;Pattern: Runed Stygian Leggings
15776;2;Pattern: Runic Leather Armor
15745;2;Pattern: Runic Leather Belt
15739;2;Pattern: Runic Leather Bracers
15731;2;Pattern: Runic Leather Gauntlets
15756;1;Pattern: Runic Leather Headband
15765;2;Pattern: Runic Leather Pants
15777;2;Pattern: Runic Leather Shoulders
253896;1;Pattern: Shadow Boots
253956;1;Pattern: Shadow Circlet
253920;1;Pattern: Shadow Gloves
253968;1;Pattern: Shadow Gown
4351;2;Pattern: Shadow Hood
253994;1;Pattern: Shadow Leggings
253932;1;Pattern: Shadow Sash
10463;2;Pattern: Shadoweave Mask
18239;1;Pattern: Shadowskin Gloves
18519;4;Pattern: Shifting Cloak
253900;1;Pattern: Shining Boots
253960;1;Pattern: Shining Circlet
253924;1;Pattern: Shining Gloves
253972;1;Pattern: Shining Gown
253998;1;Pattern: Shining Leggings
253936;1;Pattern: Shining Sash
253974;1;Pattern: Silk Reagent Bag
253892;1;Pattern: Silky Boots
253952;1;Pattern: Silky Circlet
253916;1;Pattern: Silky Gloves
253964;1;Pattern: Silky Gown
253990;1;Pattern: Silky Leggings
253928;1;Pattern: Silky Sash
252830;1;Pattern: Skirmisher's Leather Belt
252840;1;Pattern: Skirmisher's Leather Gloves
252924;1;Pattern: Skirmisher's Mail Belt
252898;1;Pattern: Skirmisher's Mail Boots
252906;1;Pattern: Skirmisher's Mail Bracers
252920;1;Pattern: Skirmisher's Mail Gauntlets
252912;1;Pattern: Skirmisher's Mail Sabatons
252902;1;Pattern: Skirmisher's Mail Shoulders
252827;1;Pattern: Skulker's Leather Belt
252861;1;Pattern: Skulker's Leather Boots
252854;1;Pattern: Skulker's Leather Bracers
252868;1;Pattern: Skulker's Leather Gauntlets
252837;1;Pattern: Skulker's Leather Gloves
252844;1;Pattern: Skulker's Leather Shoes
252849;1;Pattern: Skulker's Leather Shoulder
252873;1;Pattern: Skulker's Leather Waistguard
252831;1;Pattern: Skycaller's Leather Belt
252863;1;Pattern: Skycaller's Leather Boots
252856;1;Pattern: Skycaller's Leather Bracers
252870;1;Pattern: Skycaller's Leather Gauntlets
252841;1;Pattern: Skycaller's Leather Gloves
252846;1;Pattern: Skycaller's Leather Shoes
252851;1;Pattern: Skycaller's Leather Shoulders
252875;1;Pattern: Skycaller's Leather Waistguard
252923;1;Pattern: Skycaller's Mail Belt
252897;1;Pattern: Skycaller's Mail Boots
252905;1;Pattern: Skycaller's Mail Bracers
252919;1;Pattern: Skycaller's Mail Gauntlets
252911;1;Pattern: Skycaller's Mail Sabatons
252901;1;Pattern: Skycaller's Mail Shoulders
21358;1;Pattern: Soul Pouch
4353;2;Pattern: Spider Belt
4350;2;Pattern: Spider Silk Slippers
276545;1;Pattern: Spiritcaller Boots
274006;1;Pattern: Spiritcaller Epaulets
274005;1;Pattern: Spiritcaller Gauntlets
276543;1;Pattern: Spiritcaller Gloves
274007;1;Pattern: Spiritcaller Greaves
274001;1;Pattern: Spiritcaller Grips
276542;1;Pattern: Spiritcaller Kilt
274000;1;Pattern: Spiritcaller Leggings
276544;1;Pattern: Spiritcaller Mantle
274004;1;Pattern: Spiritcaller Pants
274002;1;Pattern: Spiritcaller Spaulders
274003;1;Pattern: Spiritcaller Treads
252828;1;Pattern: Stalker's Leather Belt
252838;1;Pattern: Stalker's Leather Gloves
252922;1;Pattern: Stalker's Mail Belt
252896;1;Pattern: Stalker's Mail Boots
252904;1;Pattern: Stalker's Mail Bracers
252918;1;Pattern: Stalker's Mail Gauntlets
252910;1;Pattern: Stalker's Mail Sabatons
252900;1;Pattern: Stalker's Mail Shoulders
4356;2;Pattern: Star Belt
12703;3;Pattern: Storm Gauntlets
254686;1;Pattern: Stormcloth Boots
254682;1;Pattern: Stormcloth Gloves
254684;1;Pattern: Stormcloth Headband
254681;1;Pattern: Stormcloth Pants
254685;1;Pattern: Stormcloth Shoulders
252775;1;Pattern: Stormrider's Leather Armor
252769;1;Pattern: Stormrider's Leather Belt
252790;1;Pattern: Stormrider's Leather Boots
252781;1;Pattern: Stormrider's Leather Gloves
252818;1;Pattern: Stormrider's Leather Helm
252802;1;Pattern: Stormrider's Leather Hood
252824;1;Pattern: Stormrider's Leather Kilt
252796;1;Pattern: Stormrider's Leather Pants
252809;1;Pattern: Stormrider's Leather Tunic
15753;3;Pattern: Stormshroud Armor
21548;3;Pattern: Stormshroud Gloves
15741;1;Pattern: Stormshroud Pants
15764;3;Pattern: Stormshroud Shoulders
6390;2;Pattern: Stylish Blue Shirt
6391;2;Pattern: Stylish Green Shirt
252929;1;Pattern: Supple Scorpid Belt
252908;1;Pattern: Supple Scorpid Boots
252916;1;Pattern: Supple Scorpid Bracers
252931;1;Pattern: Supple Scorpid Helm
252914;1;Pattern: Supple Scorpid Leggings
252935;1;Pattern: Supple Scorpid Sabatons
252926;1;Pattern: Supple Scorpid Shoulders
252933;1;Pattern: Supple Scorpid Vest
275584;1;Pattern: Swarmtender's Cord
275585;1;Pattern: Swarmtender's Footpads
275583;1;Pattern: Swarmtender's Gloves
7453;2;Pattern: Swift Boots
5788;2;Pattern: Thick Murloc Armor
252893;1;Pattern: Timbermaw Tunic
252877;1;Pattern: Tooled Leather Armor
252858;1;Pattern: Tooled Leather Belt
252865;1;Pattern: Tooled Leather Boots
252885;1;Pattern: Tooled Leather Bracers
252882;1;Pattern: Tooled Leather Crown
252887;1;Pattern: Tooled Leather Epaulets
252880;1;Pattern: Tooled Leather Gauntlets
252889;1;Pattern: Tooled Leather Pants
252774;1;Pattern: Totemic Leather Armor
252768;1;Pattern: Totemic Leather Belt
252789;1;Pattern: Totemic Leather Boots
252780;1;Pattern: Totemic Leather Gloves
252817;1;Pattern: Totemic Leather Helm
252801;1;Pattern: Totemic Leather Hood
252823;1;Pattern: Totemic Leather Leggings
252795;1;Pattern: Totemic Leather Pants
252808;1;Pattern: Totemic Leather Tunic
8399;2;Pattern: Tough Scorpid Boots
8397;2;Pattern: Tough Scorpid Bracers
8395;2;Pattern: Tough Scorpid Breastplate
8398;2;Pattern: Tough Scorpid Gloves
8402;2;Pattern: Tough Scorpid Helm
8401;2;Pattern: Tough Scorpid Leggings
8400;2;Pattern: Tough Scorpid Shoulders
279305;1;Pattern: Tranquil Wristguards
252772;1;Pattern: Trapper's Leather Armor
252766;1;Pattern: Trapper's Leather Belt
252787;1;Pattern: Trapper's Leather Boots
252778;1;Pattern: Trapper's Leather Gloves
252815;1;Pattern: Trapper's Leather Helm
252799;1;Pattern: Trapper's Leather Hood
252821;1;Pattern: Trapper's Leather Legguards
252793;1;Pattern: Trapper's Leather Pants
252806;1;Pattern: Trapper's Leather Tunic
273991;1;Pattern: Treads of Conviction
7091;2;Pattern: Truefaith Gloves
14512;4;Pattern: Truefaith Vestments
8385;1;Pattern: Turtle Scale Gloves
10326;1;Pattern: Tuxedo Jacket
10323;1;Pattern: Tuxedo Pants
10321;1;Pattern: Tuxedo Shirt
275581;1;Pattern: Venomspew Cord
275582;1;Pattern: Venomspew Footpads
275580;1;Pattern: Venomspew Gloves
15749;2;Pattern: Volcanic Breastplate
15732;2;Pattern: Volcanic Leggings
15775;2;Pattern: Volcanic Shoulders
15742;1;Pattern: Warbear Harness
252894;1;Pattern: Warbear Helm
15754;1;Pattern: Warbear Woolies
252829;1;Pattern: Warden's Leather Belt
252862;1;Pattern: Warden's Leather Boots
252855;1;Pattern: Warden's Leather Bracers
252869;1;Pattern: Warden's Leather Gauntlets
252839;1;Pattern: Warden's Leather Gloves
252845;1;Pattern: Warden's Leather Shoes
252850;1;Pattern: Warden's Leather Shoulders
252874;1;Pattern: Warden's Leather Waistguard
10301;2;Pattern: White Bandit Mask
2407;2;Pattern: White Leather Jerkin
10325;1;Pattern: White Wedding Dress
15773;2;Pattern: Wicked Leather Armor
15768;2;Pattern: Wicked Leather Belt
252879;1;Pattern: Wicked Leather Boots
15728;2;Pattern: Wicked Leather Bracers
15725;1;Pattern: Wicked Leather Gauntlets
15744;2;Pattern: Wicked Leather Headband
15757;2;Pattern: Wicked Leather Pants
252884;1;Pattern: Wicked Leather Shoulders
279307;1;Pattern: Wild Leather Armor Kit
273969;1;Pattern: Wildstalker's Gauntlets
273971;1;Pattern: Wildstalker's Greaves
273968;1;Pattern: Wildstalker's Legguards
273970;1;Pattern: Wildstalker's Spaulders
12691;2;Pattern: Wildthorn Mail
252776;1;Pattern: Wisdom's Leather Armor
252770;1;Pattern: Wisdom's Leather Belt
252791;1;Pattern: Wisdom's Leather Boots
252782;1;Pattern: Wisdom's Leather Gloves
252819;1;Pattern: Wisdom's Leather Helm
252803;1;Pattern: Wisdom's Leather Hood
252825;1;Pattern: Wisdom's Leather Leggings
252797;1;Pattern: Wisdom's Leather Pants
252810;1;Pattern: Wisdom's Leather Tunic
14485;2;Pattern: Wizardweave Leggings
14500;2;Pattern: Wizardweave Robe
14505;2;Pattern: Wizardweave Turban
253668;1;Pattern: Woolen Reagent Bag
2868;2;Patterned Bronze Bracers
273926;4;Pauldrons of Conviction
273950;4;Pauldrons of Glory
287042;3;Pauldrons of the Stone Guardian
249865;1;Peace Tea
2447;1;Peacebloom
5542;2;Pearl-clasped Cloak
1406;2;Pearl-encrusted Spear
5540;2;Pearl-handled Dagger
19483;1;Peeling the Onion
15433;2;Peerless Armor
15428;2;Peerless Belt
15426;2;Peerless Boots
15425;2;Peerless Bracers
15427;2;Peerless Cloak
15429;2;Peerless Gloves
15430;2;Peerless Headband
15431;2;Peerless Leggings
15432;2;Peerless Shoulders
8182;1;Pellet Rifle
9425;3;Pendulum of Doom
15323;2;Percussion Shotgun
6471;1;Perfect Deviate Scale
21829;1;Perfume Bottle
11979;2;Peridot Circle
3332;1;Perrine's Boots
22384;4;Persuader
5347;1;Pestilent Wand
13342;1;Pet Fish
20030;0;Pet Rock
18343;2;Petrified Band
1958;2;Petrified Shinbone
9509;3;Petrolspill Leggings
7417;2;Phalanx Boots
7416;2;Phalanx Bracers
7418;2;Phalanx Breastplate
7419;2;Phalanx Cloak
7421;2;Phalanx Gauntlets
7422;2;Phalanx Girdle
7420;2;Phalanx Headguard
7423;2;Phalanx Leggings
7331;2;Phalanx Shield
7424;2;Phalanx Spaulders
7961;3;Phantom Blade
18295;3;Phasing Boots
4331;2;Phoenix Gloves
4317;2;Phoenix Pants
19305;1;Pickled Kodo Foot
5371;0;Piece of Coral
7358;2;Pilferer's Gloves
15555;2;Pillager's Boots
15556;2;Pillager's Bracers
15557;2;Pillager's Chestguard
15559;2;Pillager's Cloak
15558;2;Pillager's Crown
15554;2;Pillager's Girdle
15560;2;Pillager's Gloves
15561;2;Pillager's Leggings
15562;2;Pillager's Pauldrons
15563;2;Pillager's Shield
263512;1;Pincer Bites
10290;1;Pink Dye
10055;1;Pink Mageweave Shirt
6517;1;Pioneer Belt
6518;1;Pioneer Boots
6519;1;Pioneer Bracers
7109;1;Pioneer Buckler
6520;1;Pioneer Cloak
6521;1;Pioneer Gloves
6269;2;Pioneer Trousers
6268;2;Pioneer Tunic
9276;1;Pirate's Footlocker
249426;1;Pitchblende
1485;0;Pitchfork
5238;1;Pitchwood Wand
2057;1;Pitted Defias Shortsword
18744;3;Plaguebat Fur Gloves
13466;1;Plaguebloom
18736;3;Plaguehound Leggings
8383;1;Plain Letter
274976;1;Plain Ol' Paletusk
2612;1;Plain Robe
2039;3;Plains Ring
251358;1;Plans: Acolyte's Boots
251368;1;Plans: Acolyte's Chain Belt
251353;1;Plans: Acolyte's Chain Helm
251348;1;Plans: Acolyte's Chain Leggings
251343;1;Plans: Acolyte's Chain Shirt
251363;1;Plans: Acolyte's Gloves
251383;1;Plans: Acolyte's Silvered Chain Helm
251378;1;Plans: Acolyte's Silvered Chain Leggings
251373;1;Plans: Acolyte's Silvered Chain Shirt
12835;3;Plans: Annihilator
12834;3;Plans: Arcanite Champion
12838;3;Plans: Arcanite Reaper
279314;1;Plans: Azerothium Legplates
276984;1;Plans: Azure Skyforged Helm
276985;1;Plans: Azure Skyforged Pauldrons
7981;2;Plans: Barbaric Iron Boots
7979;2;Plans: Barbaric Iron Breastplate
7982;2;Plans: Barbaric Iron Gloves
7980;2;Plans: Barbaric Iron Helm
7978;2;Plans: Barbaric Iron Shoulders
22220;3;Plans: Black Grasp of the Destroyer
12825;2;Plans: Blazing Rapier
251444;1;Plans: Blessed Plate Belt
251439;1;Plans: Blessed Plate Boots
251442;1;Plans: Blessed Plate Bracers
251446;1;Plans: Blessed Plate Chest
251440;1;Plans: Blessed Plate Gauntlet
251445;1;Plans: Blessed Plate Helm
251443;1;Plans: Blessed Plate Leggings
251438;1;Plans: Blessed Plate Pauldrons
7992;2;Plans: Blue Glittering Axe
251468;1;Plans: Bold Dirk
251454;1;Plans: Brass Knuckles
251453;1;Plans: Breastplate of Salvation
251455;1;Plans: Bronze Dory
251464;1;Plans: Charged Mithril Battleaxe
276976;1;Plans: Cloudy Skyforged Helm
276977;1;Plans: Cloudy Skyforged Pauldrons
275601;1;Plans: Clutchlord's Grips
275603;1;Plans: Clutchlord's Stompers
275602;1;Plans: Clutchlord's Support
3609;2;Plans: Copper Chain Vest
12830;1;Plans: Corruption
285289;1;Plans: Cracked Blacksmith Hammer
251359;1;Plans: Crusader's Boots
251369;1;Plans: Crusader's Chain Belt
251354;1;Plans: Crusader's Chain Helm
251349;1;Plans: Crusader's Chain Leggings
251344;1;Plans: Crusader's Chain Shirt
251364;1;Plans: Crusader's Gloves
251384;1;Plans: Crusader's Silvered Chain Helm
251379;1;Plans: Crusader's Silvered Chain Leggings
251374;1;Plans: Crusader's Silvered Chain Shirt
11612;3;Plans: Dark Iron Plate
11610;3;Plans: Dark Iron Pulverizer
11611;3;Plans: Dark Iron Sunderer
20554;3;Plans: Darkrune Breastplate
20553;3;Plans: Darkrune Gauntlets
20555;3;Plans: Darkrune Helm
12821;3;Plans: Dawn's Edge
12698;3;Plans: Dawnbringer Shoulders
7993;2;Plans: Dazzling Mithril Rapier
2883;2;Plans: Deadly Bronze Poniard
279312;1;Plans: Depleted Thorium Sabatons
17706;2;Plans: Edge of Winter
12824;2;Plans: Enchanted Battlehammer
251447;1;Plans: Enriched Thorium Breastplate
251449;1;Plans: Enriched Thorium Helm
251448;1;Plans: Enriched Thorium Leggings
279311;1;Plans: Evergreen Shield
279309;1;Plans: Forest Defender's Axe
3868;2;Plans: Frost Tiger Blade
12836;3;Plans: Frostguard
274013;1;Plans: Gauntlets of Glory
3610;2;Plans: Gemmed Copper Gauntlets
3867;2;Plans: Golden Iron Destroyer
3875;3;Plans: Golden Scale Boots
6047;1;Plans: Golden Scale Coif
3873;2;Plans: Golden Scale Cuirass
9367;2;Plans: Golden Scale Gauntlets
3872;2;Plans: Golden Scale Leggings
3871;3;Plans: Golden Scale Shoulders
275598;1;Plans: Goregasher Grips
275600;1;Plans: Goregasher Stompers
275599;1;Plans: Goregasher Support
274015;1;Plans: Greaves of Glory
3611;2;Plans: Green Iron Boots
3612;2;Plans: Green Iron Gauntlets
3870;2;Plans: Green Iron Shoulders
279310;1;Plans: Greenhammer
251356;1;Plans: Guard's Boots
251366;1;Plans: Guard's Chain Belt
251351;1;Plans: Guard's Chain Helm
251346;1;Plans: Guard's Chain Leggings
251341;1;Plans: Guard's Chain Shirt
251361;1;Plans: Guard's Gloves
251381;1;Plans: Guard's Silvered Chain Helm
251376;1;Plans: Guard's Silvered Chain Leggings
251371;1;Plans: Guard's Silvered Chain Shirt
12833;3;Plans: Hammer of the Titans
274017;1;Plans: Handguards of Glory
251386;1;Plans: Hard Gold Boots
251387;1;Plans: Hard Gold Bracers
251389;1;Plans: Hard Gold Coif
251385;1;Plans: Hard Gold Cuirass
251390;1;Plans: Hard Gold Gauntlet
251388;1;Plans: Hard Gold Leggings
251391;1;Plans: Hard Gold Pauldrons
12162;1;Plans: Hardened Iron Shortsword
12839;3;Plans: Heartseeker
7990;2;Plans: Heavy Mithril Helm
7975;2;Plans: Heavy Mithril Pants
279313;1;Plans: Heavy Thorium Gauntlets
251441;1;Plans: Imperial Plate Gauntlets
10713;1;Plans: Inlaid Mithril Cylinder
5543;2;Plans: Iridescent Hammer
6045;2;Plans: Iron Counterweight
251456;1;Plans: Iron Fists
251458;1;Plans: Iron Morningstar
6044;2;Plans: Iron Shield Spike
6735;2;Plans: Ironforge Breastplate
279308;1;Plans: Ironwood Blade
3866;2;Plans: Jade Serpentblade
251402;1;Plans: Justicar's Boots
251422;1;Plans: Justicar's Gauntlet
251407;1;Plans: Justicar's Gloves
251432;1;Plans: Justicar's Pauldrons
251417;1;Plans: Justicar's Sabatons
251427;1;Plans: Justicar's Waistguard
251437;1;Plans: Justicar's Wristguards
273982;1;Plans: Justice Epaulets
273977;1;Plans: Justice Gauntlets
273981;1;Plans: Justice Gloves
273979;1;Plans: Justice Greaves
273985;1;Plans: Justice Handguards
273976;1;Plans: Justice Leggings
273984;1;Plans: Justice Legguards
273980;1;Plans: Justice Legplates
273986;1;Plans: Justice Pauldrons
273987;1;Plans: Justice Sabatons
273978;1;Plans: Justice Spaulders
273983;1;Plans: Justice Treads
274016;1;Plans: Legguards of Glory
251471;1;Plans: Legionite Glaive
274012;1;Plans: Legplates of Glory
12717;4;Plans: Lionheart Helm
251452;1;Plans: Martyr's Legplates
12164;1;Plans: Massive Iron Axe
12837;3;Plans: Masterwork Stormhammer
3608;2;Plans: Mighty Iron Hammer
251461;1;Plans: Mithril Claws
251462;1;Plans: Mithril Claymore
7991;3;Plans: Mithril Plate Shoulders
7995;1;Plans: Mithril Scale Bracers
7976;3;Plans: Mithril Shield Spike
251459;1;Plans: Mithril Shortsword
7989;2;Plans: Mithril Spurs
251463;1;Plans: Mithril Stiletto
251460;1;Plans: Mithril Warhammer
12163;1;Plans: Moonsteel Broadsword
251398;1;Plans: Officer's Boots
251418;1;Plans: Officer's Gauntlet
251403;1;Plans: Officer's Gloves
251428;1;Plans: Officer's Pauldrons
251413;1;Plans: Officer's Sabatons
251423;1;Plans: Officer's Waistguard
251433;1;Plans: Officer's Wristguard
274018;1;Plans: Pauldrons of Glory
22390;4;Plans: Persuader
3874;2;Plans: Polished Steel Boots
251401;1;Plans: Prefect's Boots
251421;1;Plans: Prefect's Gauntlet
251406;1;Plans: Prefect's Gloves
251431;1;Plans: Prefect's Pauldrons
251416;1;Plans: Prefect's Sabatons
251426;1;Plans: Prefect's Waistguard
251436;1;Plans: Prefect's Wristguard
251357;1;Plans: Protector's Boots
251367;1;Plans: Protector's Chain Belt
251352;1;Plans: Protector's Chain Helm
251347;1;Plans: Protector's Chain Leggings
251342;1;Plans: Protector's Chain Shirt
251362;1;Plans: Protector's Gloves
251382;1;Plans: Protector's Silvered Chain Helm
251377;1;Plans: Protector's Silvered Chain Leggings
251372;1;Plans: Protector's Silvered Chain Shirt
12685;2;Plans: Radiant Belt
12697;2;Plans: Radiant Boots
12689;2;Plans: Radiant Breastplate
12702;2;Plans: Radiant Circlet
12695;2;Plans: Radiant Gloves
12713;2;Plans: Radiant Leggings
2881;2;Plans: Runed Copper Breastplate
8028;3;Plans: Runed Mithril Hammer
274019;1;Plans: Sabatons of Glory
22389;4;Plans: Sageblade
12261;2;Plans: Searing Golden Blade
251399;1;Plans: Sentinel's Boots
251419;1;Plans: Sentinel's Gauntlet
251404;1;Plans: Sentinel's Gloves
251429;1;Plans: Sentinel's Pauldrons
251414;1;Plans: Sentinel's Sabatons
251424;1;Plans: Sentinel's Waistguard
251434;1;Plans: Sentinel's Wristguard
12827;2;Plans: Serenity
3869;2;Plans: Shadow Crescent Axe
251394;1;Plans: Shining Mithril Boots
251392;1;Plans: Shining Mithril Breastplate
251397;1;Plans: Shining Mithril Gauntlet
251395;1;Plans: Shining Mithril Helm
251396;1;Plans: Shining Mithril Pants
251393;1;Plans: Shining Mithril Pauldrons
274014;1;Plans: Shoulders of Glory
5578;2;Plans: Silvered Bronze Breastplate
10424;2;Plans: Silvered Bronze Leggings
2882;2;Plans: Silvered Bronze Shoulders
10858;1;Plans: Solid Iron Maul
251451;1;Plans: Stalwart Helm
251457;1;Plans: Steel Spear
6046;2;Plans: Steel Weapon Chain
251335;1;Plans: Sterling Silver Boots
251339;1;Plans: Sterling Silver Breastplate
251337;1;Plans: Sterling Silver Gauntlet
251336;1;Plans: Sterling Silver Leggings
251338;1;Plans: Sterling Silver Shoulders
12720;4;Plans: Stronghold Gauntlets
18592;4;Plans: Sulfuron Hammer
22222;3;Plans: Thick Obsidian Breastplate
12682;2;Plans: Thorium Armor
12683;2;Plans: Thorium Belt
12693;2;Plans: Thorium Boots
12684;2;Plans: Thorium Bracers
251466;1;Plans: Thorium Cestus
251465;1;Plans: Thorium Greatmace
12694;2;Plans: Thorium Helm
12704;2;Plans: Thorium Leggings
251467;1;Plans: Thorium Poleaxe
12692;2;Plans: Thorium Shield Spike
22388;4;Plans: Titanic Leggings
251355;1;Plans: Veteran's Boots
251365;1;Plans: Veteran's Chain Belt
251350;1;Plans: Veteran's Chain Helm
251345;1;Plans: Veteran's Chain Leggings
251340;1;Plans: Veteran's Chain Shirt
251360;1;Plans: Veteran's Gloves
251380;1;Plans: Veteran's Silvered Chain Helm
251375;1;Plans: Veteran's Silvered Chain Leggings
251370;1;Plans: Veteran's Silvered Chain Shirt
12828;2;Plans: Volcanic Hammer
251400;1;Plans: Warder's Boots
251420;1;Plans: Warder's Gauntlet
251405;1;Plans: Warder's Gloves
251430;1;Plans: Warder's Pauldrons
251415;1;Plans: Warder's Sabatons
251425;1;Plans: Warder's Waistguard
251435;1;Plans: Warder's Wristguard
12711;3;Plans: Whitesoul Helm
286152;1;Plated Armorfish
13071;3;Plated Fist of Hakoo
8094;1;Platemail Armor
8088;1;Platemail Belt
8089;1;Platemail Boots
8090;1;Platemail Bracers
8091;1;Platemail Gloves
8092;1;Platemail Helm
8093;1;Platemail Leggings
22155;1;Pledge of Adoration: Darnassus
22154;1;Pledge of Adoration: Ironforge
22156;1;Pledge of Adoration: Orgrimmar
21975;1;Pledge of Adoration: Stormwind
22158;1;Pledge of Adoration: Thunder Bluff
22157;1;Pledge of Adoration: Undercity
22159;1;Pledge of Friendship: Darnassus
22160;1;Pledge of Friendship: Ironforge
22161;1;Pledge of Friendship: Orgrimmar
22178;1;Pledge of Friendship: Stormwind
22162;1;Pledge of Friendship: Thunder Bluff
22163;1;Pledge of Friendship: Undercity
22120;1;Pledge of Loyalty: Darnassus
22119;1;Pledge of Loyalty: Ironforge
22123;1;Pledge of Loyalty: Orgrimmar
22117;1;Pledge of Loyalty: Stormwind
22122;1;Pledge of Loyalty: Thunder Bluff
22121;1;Pledge of Loyalty: Undercity
7096;0;Plucked Feather
13932;1;Poached Sunscale Salmon
269503;2;Poacher Boots
5263;0;Pocket Lint
770;0;Pointy Crocolisk Tooth
1726;3;Poison-tipped Bone Spear
3931;0;Poisoned Spider Fang
5823;1;Poisonous Mushroom
22663;4;Polar Bracers
22662;4;Polar Gloves
22661;4;Polar Tunic
1715;3;Polished Jazeraint Armor
21805;3;Polished Obsidian Pauldrons
2148;1;Polished Scale Belt
2149;1;Polished Scale Boots
2150;1;Polished Scale Bracers
2151;1;Polished Scale Gloves
2152;1;Polished Scale Leggings
2153;1;Polished Scale Vest
2505;1;Polished Shortbow
3846;2;Polished Steel Boots
15249;2;Polished Zweihander
2208;1;Poniard
4403;1;Portable Bronze Mortar
19277;4;Portals Deck
255715;1;Potent Anti-Venom
15170;2;Potent Armor
15172;2;Potent Bands
15178;2;Potent Belt
15171;2;Potent Boots
15173;2;Potent Cape
15174;2;Potent Gloves
15175;2;Potent Helmet
15176;2;Potent Pants
15177;2;Potent Shoulders
250955;1;Potion of Beast Slaying
9224;1;Potion of Demon Slaying
250954;1;Potion of Elemental Purging
250327;1;Potion of Predatory Senses
250950;1;Potion of Venomous Blood
887;0;Pound of Flesh
19440;1;Powerful Anti-Venom
12804;1;Powerful Mojo
255719;1;Powerful Poultice
18594;1;Powerful Seaforium Charge
8546;1;Powerful Smelling Salts
6712;1;Practice Lock
8177;1;Practice Sword
15181;2;Praetorian Boots
15183;2;Praetorian Cloak
15185;2;Praetorian Coif
15180;2;Praetorian Girdle
15184;2;Praetorian Gloves
15186;2;Praetorian Leggings
15179;2;Praetorian Padded Armor
15187;2;Praetorian Pauldrons
15182;2;Praetorian Wristbands
10394;1;Prairie Dog Whistle
12007;2;Prairie Ring
2100;4;Precisely Calibrated Boomstick
9399;2;Precision Arrow
8183;2;Precision Bow
287043;3;Predaceous Band
287044;3;Predator's Shroud
250075;1;Prehistoric Pulled Raptor
21213;2;Preserved Holly
1997;2;Pressed Felt Robe
14670;2;Pridelord Armor
14672;2;Pridelord Bands
14671;2;Pridelord Boots
14673;2;Pridelord Cape
14674;2;Pridelord Girdle
14675;2;Pridelord Gloves
14676;2;Pridelord Halo
14677;2;Pridelord Pants
14678;2;Pridelord Pauldrons
2075;2;Priest's Mace
15005;1;Primal Bands
19767;1;Primal Bat Leather
19687;3;Primal Batskin Bracers
19686;3;Primal Batskin Gloves
19685;3;Primal Batskin Jerkin
15003;1;Primal Belt
15004;1;Primal Boots
15006;1;Primal Buckler
15007;1;Primal Cape
15009;2;Primal Leggings
15008;1;Primal Mitts
19768;1;Primal Tiger Leather
15010;2;Primal Wraps
13825;0;Primed Musket
153;0;Primitive Kilt
6135;0;Primitive Kilt
154;1;Primitive Mantle
6134;1;Primitive Mantle
5367;0;Primitive Rock Tool
12017;2;Prismatic Band
4092;0;Prismatic Basilisk Scale
12048;2;Prismatic Pendant
5743;2;Prismstone Ring
18335;3;Pristine Black Diamond
249428;1;Pristine Hide
12731;4;Pristine Hide of the Beast
249427;1;Pristine Leather
4588;0;Pristine Raptor Skull
249429;1;Pristine Scale
252606;4;Pristine Scorpid Leggings
6179;2;Privateer's Cape
12975;3;Prospector Axe
14560;2;Prospector's Boots
15893;2;Prospector's Buckler
14562;2;Prospector's Chestpiece
14563;2;Prospector's Cloak
14561;2;Prospector's Cuffs
14564;2;Prospector's Mitts
14566;2;Prospector's Pads
14559;2;Prospector's Sash
14565;2;Prospector's Woolies
3986;0;Protective Pavise
14794;2;Protector Ankleguards
14788;2;Protector Armguards
14789;2;Protector Breastplate
14790;2;Protector Buckler
14791;2;Protector Cape
14792;2;Protector Gauntlets
14795;2;Protector Helm
14796;2;Protector Legguards
14797;2;Protector Pads
14793;2;Protector Waistband
777;0;Prowler Teeth
4438;3;Pugilist Bracers
5183;3;Pulsating Hydra Heart
8429;0;Punctured Dew Gland
19813;2;Punctured Voodoo Doll
19814;2;Punctured Voodoo Doll
19815;2;Punctured Voodoo Doll
19816;2;Punctured Voodoo Doll
19817;2;Punctured Voodoo Doll
19818;2;Punctured Voodoo Doll
19819;2;Punctured Voodoo Doll
19820;2;Punctured Voodoo Doll
19821;2;Punctured Voodoo Doll
13462;1;Purification Potion
4342;1;Purple Dye
8831;1;Purple Lotus
17308;1;Purple Ribboned Holiday Gift
17307;1;Purple Ribboned Wrapping Paper
21575;1;Purple Rocket Cluster
3262;1;Putrid Wooden Hammer
6210;1;PVP - Alliance Mine Deed
6208;1;PVP - Alliance Tower Plans
6209;1;PVP - Horde Mine Deed
6207;1;PVP - Horde Tower Plans
287046;3;Pylon Poker
249391;1;Pyrite
854;1;Quarter Staff
11965;2;Quartz Ring
284282;3;Queen Guard's Royal Seal
288927;4;Quick Strike Ring
8217;2;Quickdraw Quiver
12026;2;Quicksilver Pendant
11991;2;Quicksilver Ring
15295;2;Quillfire Bow
10567;3;Quillshooter
10583;3;Quillward Harness
8497;1;Rabbit Crate (Snowshoe)
3300;0;Rabbit's Foot
12416;2;Radiant Belt
12419;2;Radiant Boots
12415;2;Radiant Breastplate
12417;2;Radiant Circlet
12418;2;Radiant Gloves
12420;2;Radiant Leggings
21033;1;Radish Kimchi
5433;0;Rag Doll
284230;2;Rage Paw
5631;1;Rage Potion
15378;2;Rageclaw Belt
15379;2;Rageclaw Boots
15380;2;Rageclaw Bracers
15381;2;Rageclaw Chestguard
15382;2;Rageclaw Cloak
15383;2;Rageclaw Gloves
15384;2;Rageclaw Helm
15385;2;Rageclaw Leggings
15386;2;Rageclaw Shoulder Pads
10626;3;Ragehammer
1372;0;Ragged Cloak
281599;2;Ragged Colors
282048;2;Ragged Dark Iron Cuffs
1369;0;Ragged Leather Belt
1367;0;Ragged Leather Boots
1370;0;Ragged Leather Bracers
1368;0;Ragged Leather Gloves
1366;0;Ragged Leather Pants
1364;0;Ragged Leather Vest
250073;1;Raging Raptor Ribs
15210;2;Raider Shortsword
9788;2;Raider's Belt
9784;2;Raider's Boots
9785;2;Raider's Bracers
9783;2;Raider's Chestpiece
9786;2;Raider's Cloak
9787;2;Raider's Gauntlets
9789;2;Raider's Legguards
9790;2;Raider's Shield
10407;1;Raider's Shoulderpads
5095;1;Rainbow Fin Albacore
14195;2;Raincaller Boots
14189;2;Raincaller Cap
14188;2;Raincaller Cloak
14194;2;Raincaller Cord
14187;2;Raincaller Cuffs
14186;2;Raincaller Mantle
14191;2;Raincaller Mitts
14193;2;Raincaller Pants
14192;2;Raincaller Robes
15975;2;Raincaller Scepter
14190;2;Raincaller Vest
12983;3;Rakzur Club
7481;2;Ranger Boots
3021;3;Ranger Bow
7483;2;Ranger Cloak
7485;2;Ranger Cord
7480;2;Ranger Gloves
7479;2;Ranger Helm
7478;2;Ranger Leggings
284157;2;Ranger Lord's Longsword
7482;2;Ranger Shoulders
7477;2;Ranger Tunic
7484;2;Ranger Wristguards
3685;1;Raptor Egg
12184;1;Raptor Flesh
4461;1;Raptor Hide
4456;2;Raptor Hide Belt
4455;2;Raptor Hide Harness
5342;1;Raptor Punch
250076;1;Raptor Rouladen
2283;2;Rat Cloth Belt
2284;2;Rat Cloth Cloak
5111;2;Rathorian's Cape
282009;2;Ravaged Leather Leggings
14770;2;Ravager's Armguards
14768;2;Ravager's Armor
14771;2;Ravager's Cloak
14773;2;Ravager's Cord
14774;2;Ravager's Crown
14772;2;Ravager's Handwraps
14776;2;Ravager's Mantle
14769;2;Ravager's Sandals
14777;2;Ravager's Shield
14775;2;Ravager's Woolies
13124;3;Ravasaur Scale Boots
6628;2;Raven's Claws
4474;2;Ravenwood Bow
4608;1;Raw Black Truffle
6291;1;Raw Brilliant Smallfish
6308;1;Raw Bristle Whisker Catfish
13754;1;Raw Glossy Mightfish
21153;1;Raw Greater Sagefish
6317;1;Raw Loch Frenzy
6289;1;Raw Longjaw Mud Snapper
8365;1;Raw Mithril Head Trout
13759;1;Raw Nightfin Snapper
13890;1;Raw Plated Armorfish
6361;1;Raw Rainbow Fin Albacore
13758;1;Raw Redgill
6362;1;Raw Rockscale Cod
21071;1;Raw Sagefish
6303;1;Raw Slitherskin Mackerel
8959;1;Raw Spinefin Halibut
4603;1;Raw Spotted Yellowtail
13756;1;Raw Summer Bass
13760;1;Raw Sunscale Salmon
13889;1;Raw Whitescale Salmon
13755;1;Raw Winter Squid
1795;0;Rawhide Belt
1796;0;Rawhide Boots
1797;0;Rawhide Bracers
1798;0;Rawhide Cloak
1799;0;Rawhide Gloves
1800;0;Rawhide Pants
1801;0;Rawhide Shoulderpads
1802;0;Rawhide Tunic
3030;1;Razor Arrow
15272;2;Razor Axe
15244;2;Razor Blade
12990;3;Razor's Edge
5829;0;Razor-sharp Beak
17747;1;Razorlash Root
282029;2;Reaver's Repeater
13949;1;Recipe: Baked Salmon
4609;1;Recipe: Barbecued Buzzard Wing
250175;1;Recipe: Bat Hachee
250182;1;Recipe: Bear Brisket
250178;1;Recipe: Bear Bruscitti
2889;1;Recipe: Beer Basted Boar Ribs
3734;1;Recipe: Big Bear Steak
3679;1;Recipe: Blood Sausage
250188;1;Recipe: Breakfast Omelette
6325;1;Recipe: Brilliant Smallfish
274972;1;Recipe: Briny Seafood Stew
6330;1;Recipe: Bristle Whisker Catfish
249888;1;Recipe: Calcified Smoothie
12232;1;Recipe: Carrion Surprise
250995;1;Recipe: Caustic Smog Potion
5528;1;Recipe: Clam Chowder
250189;1;Recipe: Clam Linguine
250368;1;Recipe: Cleric's Elixir
2698;1;Recipe: Cooked Crab Claw
13940;1;Recipe: Cooked Glossy Mightfish
12226;1;Recipe: Crispy Bat Wing
5488;1;Recipe: Crispy Lizard Tail
3681;1;Recipe: Crocolisk Gumbo
3678;1;Recipe: Crocolisk Steak
3682;1;Recipe: Curiously Tasty Omelet
5487;1;Recipe: Dig Rat Stew
21025;4;Recipe: Dirge's Kickin' Chimaerok Chops
4597;2;Recipe: Discolored Healing Potion
250996;1;Recipe: Disorienting Smog Potion
12239;1;Recipe: Dragonbreath Chili
250997;1;Recipe: Dragonfire Potion
9297;2;Recipe: Draught of Dream Vision
17201;1;Recipe: Egg Nog
13481;2;Recipe: Elixir of Brute Force
250364;1;Recipe: Elixir of Cunning
9300;1;Recipe: Elixir of Demonslaying
3832;2;Recipe: Elixir of Detect Lesser Invisibility
250386;1;Recipe: Elixir of Ferocity
250370;1;Recipe: Elixir of Fortitude
17709;1;Recipe: Elixir of Frost Power
6663;2;Recipe: Elixir of Giant Growth
9298;2;Recipe: Elixir of Giants
250371;1;Recipe: Elixir of Greater Fortitude
250383;1;Recipe: Elixir of Greater Spirit
21547;2;Recipe: Elixir of Holy Power
250389;1;Recipe: Elixir of Intellect
3396;1;Recipe: Elixir of Lesser Agility
3830;1;Recipe: Elixir of Lesser Fortitude
250388;1;Recipe: Elixir of Lesser Intellect
250381;1;Recipe: Elixir of Lesser Spirit
2553;2;Recipe: Elixir of Minor Agility
250380;1;Recipe: Elixir of Minor Spirit
250379;1;Recipe: Elixir of Nature Power
6211;1;Recipe: Elixir of Ogre's Strength
3394;1;Recipe: Elixir of Poison Resistance
250374;1;Recipe: Elixir of Sages
9301;2;Recipe: Elixir of Shadow Power
250382;1;Recipe: Elixir of Spirit
250385;1;Recipe: Elixir of Strength
13478;1;Recipe: Elixir of Superior Defense
250387;1;Recipe: Elixir of the Grizzly
13491;2;Recipe: Elixir of the Mongoose
250373;1;Recipe: Elixir of the Owl
250365;1;Recipe: Elixir of the Phalanx
13479;2;Recipe: Elixir of the Sages
250384;1;Recipe: Elixir of the Whale
250372;1;Recipe: Elixir of Wicked Regeneration
13941;1;Recipe: Filet of Redgill
5485;1;Recipe: Fillet of Frenzy
6055;1;Recipe: Fire Protection Potion
250177;1;Recipe: Flank au Poivre
13522;2;Recipe: Flask of Chromatic Resistance
13520;2;Recipe: Flask of Distilled Wisdom
13518;2;Recipe: Flask of Petrification
13521;2;Recipe: Flask of Supreme Power
13519;2;Recipe: Flask of the Titans
5642;1;Recipe: Free Action Potion
250984;1;Recipe: Frenzy Potion
14634;2;Recipe: Frost Oil
6056;1;Recipe: Frost Protection Potion
9302;1;Recipe: Ghost Dye
6039;1;Recipe: Giant Clam Scorcho
250186;1;Recipe: Giant Scrambled Eggs
9296;2;Recipe: Gift of Arthas
17200;1;Recipe: Gingerbread Cookie
10644;1;Recipe: Goblin Rocket Fuel
3683;1;Recipe: Gooey Spider Cake
2697;1;Recipe: Goretusk Liver Pie
5643;1;Recipe: Great Rage Potion
13493;2;Recipe: Greater Arcane Elixir
13497;2;Recipe: Greater Arcane Protection Potion
250369;1;Recipe: Greater Cleric's Elixir
13494;2;Recipe: Greater Fire Protection Potion
250985;1;Recipe: Greater Frenzy Potion
13495;2;Recipe: Greater Frost Protection Potion
250377;1;Recipe: Greater Mageblood Elixir
13496;2;Recipe: Greater Nature Protection Potion
13499;2;Recipe: Greater Shadow Protection Potion
250979;1;Recipe: Greater Spellblasting Potion
13490;2;Recipe: Greater Stoneshield Potion
13942;1;Recipe: Grilled Squid
20075;1;Recipe: Heavy Crocolisk Stew
12240;1;Recipe: Heavy Kodo Stew
6053;1;Recipe: Holy Protection Potion
3735;1;Recipe: Hot Lion Chops
13943;1;Recipe: Hot Smoked Bass
12229;1;Recipe: Hot Wolf Ribs
9295;2;Recipe: Invisibility Potion
12231;1;Recipe: Jungle Stew
5482;1;Recipe: Kaldorei Spider Kabob
5489;1;Recipe: Lean Venison
12227;1;Recipe: Lean Wolf Steak
250378;1;Recipe: Lesser Arcane Elixir
250367;1;Recipe: Lesser Cleric's Elixir
250983;1;Recipe: Lesser Frenzy Potion
250376;1;Recipe: Lesser Mageblood Elixir
250989;1;Recipe: Lesser Mender's Potion
250977;1;Recipe: Lesser Spellblasting Potion
4624;1;Recipe: Lesser Stoneshield Potion
3395;2;Recipe: Limited Invulnerability Potion
13947;1;Recipe: Lobster Stew
6329;1;Recipe: Loch Frenzy Delight
6328;1;Recipe: Longjaw Mud Snapper
9293;2;Recipe: Magic Resistance Potion
250987;1;Recipe: Major Frenzy Potion
13480;1;Recipe: Major Healing Potion
250993;1;Recipe: Major Mender's Potion
18257;3;Recipe: Major Rejuvenation Potion
250981;1;Recipe: Major Spellblasting Potion
250990;1;Recipe: Mender's Potion
13948;1;Recipe: Mightfish Steak
13476;2;Recipe: Mighty Rage Potion
250366;1;Recipe: Minor Cleric's Elixir
250982;1;Recipe: Minor Frenzy Potion
250375;1;Recipe: Minor Mageblood Elixir
3393;1;Recipe: Minor Magic Resistance Potion
250988;1;Recipe: Minor Mender's Potion
250976;1;Recipe: Minor Spellblasting Potion
17062;1;Recipe: Mithril Head Trout
16110;1;Recipe: Monster Omelet
249887;1;Recipe: Mrrggl Smrrthle
3680;1;Recipe: Murloc Fin Soup
12233;1;Recipe: Mystery Stew
6057;1;Recipe: Nature Protection Potion
13945;1;Recipe: Nightfin Soup
249879;1;Recipe: Peace Tea
9303;1;Recipe: Philosopher's Stone
274977;1;Recipe: Plain Ol' Paletusk
286153;1;Recipe: Plated Armorfish
13946;1;Recipe: Poached Sunscale Salmon
250998;1;Recipe: Potion of Elemental Purging
250363;1;Recipe: Potion of Predatory Senses
250994;1;Recipe: Potion of Venomous Blood
250183;1;Recipe: Prehistoric Pulled Raptor
13492;2;Recipe: Purification Potion
5640;1;Recipe: Rage Potion
250181;1;Recipe: Raging Raptor Ribs
6368;1;Recipe: Rainbow Fin Albacore
250184;1;Recipe: Raptor Rouladen
2699;1;Recipe: Redridge Goulash
12228;1;Recipe: Roast Raptor
5484;1;Recipe: Roasted Kodo Meat
6369;1;Recipe: Rockscale Cod
249881;1;Recipe: Root Tea
249880;1;Recipe: Royal Tea
249884;1;Recipe: Sage's Tea
21219;1;Recipe: Sagefish Delight
6661;2;Recipe: Savory Deviate Delight
250176;1;Recipe: Savory Turtle Stew
251526;1;Recipe: Savory Whimsyfin Delight
5483;1;Recipe: Scorpid Surprise
2701;1;Recipe: Seasoned Wolf Kabob
6068;1;Recipe: Shadow Oil
6054;1;Recipe: Shadow Protection Potion
249886;1;Recipe: Slimy Smoothie
6326;1;Recipe: Slitherskin Mackerel
6892;1;Recipe: Smoked Bear Meat
21099;1;Recipe: Smoked Sagefish
3737;1;Recipe: Soothing Turtle Bisque
250978;1;Recipe: Spellblasting Potion
16111;1;Recipe: Spiced Chili Crab
249889;1;Recipe: Spicy Smoothie
13939;1;Recipe: Spotted Yellowtail
5486;1;Recipe: Strider Stew
2700;1;Recipe: Succulent Pork Ribs
249883;1;Recipe: Sunny Tea
250986;1;Recipe: Superior Frenzy Potion
13477;1;Recipe: Superior Mana Potion
250992;1;Recipe: Superior Mender's Potion
250980;1;Recipe: Superior Spellblasting Potion
2555;2;Recipe: Swiftness Potion
250180;1;Recipe: Swiftstrike Steak
3736;1;Recipe: Tasty Lion Steak
250187;1;Recipe: Tasty Raptor Bites
18046;1;Recipe: Tender Wolf Steak
7678;1;Recipe: Thistle Tea
12958;1;Recipe: Transmute Arcanite
13489;2;Recipe: Transmute Earth to Life
9304;1;Recipe: Transmute Iron to Gold
284871;1;Recipe: Transmute Legionite
13488;2;Recipe: Transmute Life to Earth
9305;1;Recipe: Transmute Mithril to Truesilver
13486;2;Recipe: Transmute Undeath to Water
13487;2;Recipe: Transmute Water to Undeath
249882;1;Recipe: Triage Tea
3831;1;Recipe: Troll's Blood Elixir
250185;1;Recipe: Twice-Spiced Raptor Slice
16767;1;Recipe: Undermine Clam Chowder
249885;1;Recipe: Venomous Smoothie
728;1;Recipe: Westfall Stew
249890;1;Recipe: Wicked Smoothie
9294;2;Recipe: Wildvine Potion
40;1;Recruit's Boots
6122;1;Recruit's Boots
39;0;Recruit's Pants
6121;0;Recruit's Pants
38;1;Recruit's Shirt
6120;1;Recruit's Shirt
2217;0;Rectangular Shield
13824;0;Recurve Long Bow
15414;1;Red Dragonscale
15047;3;Red Dragonscale Breastplate
252603;4;Red Dragonscale Leggings
2604;1;Red Dye
9318;1;Red Firework
5740;1;Red Fireworks Rocket
21305;1;Red Helper Box
19224;1;Red Hot Wings
2657;1;Red Leather Bag
5762;1;Red Linen Bag
2572;2;Red Linen Robe
2575;1;Red Linen Shirt
6239;2;Red Linen Vest
10051;1;Red Mageweave Bag
10018;2;Red Mageweave Gloves
10033;2;Red Mageweave Headband
10009;2;Red Mageweave Pants
10029;2;Red Mageweave Shoulders
10007;2;Red Mageweave Vest
11186;1;Red Power Crystal
5043;1;Red Ribboned Gift
5042;1;Red Ribboned Wrapping Paper
21576;1;Red Rocket Cluster
3419;1;Red Rose
17969;2;Red Sack of Gems
8624;1;Red Sparkler
9314;1;Red Streaks Firework
6796;1;Red Swashbuckler's Shirt
13899;1;Red Traditional Hanbok
7284;2;Red Whelp Gloves
7287;1;Red Whelp Scale
12203;1;Red Wolf Meat
5763;1;Red Woolen Bag
4313;2;Red Woolen Boots
9317;1;Red, White and Blue Firework
4605;1;Red-speckled Mushroom
12997;3;Redbeard Crest
1082;1;Redridge Goulash
1219;2;Redridge Machete
15409;1;Refined Deeprock Salt
3816;0;Reflective Heater
9718;3;Reforged Blade of Heroes
159;1;Refreshing Spring Water
18005;1;Refreshing Spring Water
7332;2;Regal Armor
7472;2;Regal Boots
7474;2;Regal Cloak
7475;2;Regal Cuffs
7471;2;Regal Gloves
7469;2;Regal Leggings
7473;2;Regal Mantle
7468;2;Regal Robe
7476;2;Regal Sash
7555;2;Regal Star
7470;2;Regal Wizard Hat
5969;2;Regent's Cloak
3026;1;Reinforced Bow
3817;0;Reinforced Buckler
1754;0;Reinforced Chain Belt
1755;0;Reinforced Chain Boots
1756;0;Reinforced Chain Bracers
1757;0;Reinforced Chain Cloak
1758;0;Reinforced Chain Gloves
1759;0;Reinforced Chain Pants
1760;0;Reinforced Chain Shoulderpads
1761;0;Reinforced Chain Vest
2471;1;Reinforced Leather Belt
2473;1;Reinforced Leather Boots
2474;1;Reinforced Leather Bracers
3893;1;Reinforced Leather Cap
2475;1;Reinforced Leather Gloves
2472;1;Reinforced Leather Pants
2470;1;Reinforced Leather Vest
2580;1;Reinforced Linen Cape
13918;1;Reinforced Locked Chest
4638;2;Reinforced Steel Lockbox
2442;1;Reinforced Targe
17192;1;Reinforced Targe
4315;1;Reinforced Woolen Shoulders
11078;1;Relic Coffer Key
9869;2;Renegade Belt
9864;2;Renegade Boots
9865;2;Renegade Bracers
9866;2;Renegade Chestguard
9870;2;Renegade Circlet
9867;2;Renegade Cloak
9868;2;Renegade Gauntlets
9871;2;Renegade Leggings
9872;2;Renegade Pauldrons
9873;2;Renegade Shield
14402;2;Resilient Bands
14399;2;Resilient Boots
14401;2;Resilient Cap
14400;2;Resilient Cape
14406;2;Resilient Cord
14403;2;Resilient Handgrips
14404;2;Resilient Leggings
14397;2;Resilient Mantle
14405;2;Resilient Robe
14398;2;Resilient Tunic
14327;2;Resplendent Belt
14319;2;Resplendent Boots
14320;2;Resplendent Bracelets
14322;2;Resplendent Circlet
14321;2;Resplendent Cloak
14325;2;Resplendent Epaulets
14323;2;Resplendent Gauntlets
7787;3;Resplendent Guardian
15988;2;Resplendent Orb
14326;2;Resplendent Robes
14324;2;Resplendent Sarong
14318;2;Resplendent Tunic
9030;1;Restorative Potion
287006;3;Resurged Axe
2798;1;Rethban Ore
9435;3;Reticulated Bone Gauntlets
1687;0;Retractable Claw
10131;2;Revenant Boots
10127;2;Revenant Bracers
10128;2;Revenant Chestplate
10093;2;Revenant Deflector
10129;2;Revenant Gauntlets
10130;2;Revenant Girdle
10132;2;Revenant Helmet
10133;2;Revenant Leggings
10134;2;Revenant Shoulders
5187;1;Rhahk'Zor's Hammer
2894;1;Rhapsody Malt
12527;3;Ribsplitter
4335;1;Rich Purple Silk Shirt
4089;2;Ricochet Blunderbuss
15230;2;Ridge Cleaver
15904;1;Right-Handed Blades
15905;1;Right-Handed Brass Knuckles
15903;1;Right-Handed Claw
10070;2;Righteous Armor
10068;2;Righteous Boots
10069;2;Righteous Bracers
10071;2;Righteous Cloak
10072;2;Righteous Gloves
10073;2;Righteous Helmet
10074;2;Righteous Leggings
12811;2;Righteous Orb
10075;2;Righteous Spaulders
10067;2;Righteous Waistguard
15110;2;Rigid Belt
15112;2;Rigid Bracelets
15113;2;Rigid Buckler
15114;2;Rigid Cape
15115;2;Rigid Gloves
15117;2;Rigid Leggings
15111;2;Rigid Moccasins
15116;2;Rigid Shoulders
15118;2;Rigid Tunic
279268;4;Rime-encrusted Boots
12985;3;Ring of Defense
1491;3;Ring of Precision
1447;4;Ring of Saviors
288931;4;Ring of Spell Power
12056;2;Ring of the Heavens
12052;2;Ring of the Moon
1462;2;Ring of the Shadow
2951;3;Ring of the Underwood
2441;1;Ringed Buckler
17188;1;Ringed Buckler
3392;2;Ringed Helm
5057;1;Ripe Watermelon
4101;0;Ripped Note
15794;0;Ripped Ogre Loincloth
4460;0;Ripped Wing Webbing
285093;2;Ripscaled Cuffs
287002;3;Risen Sentry's Links
14126;1;Ritual Amice
14122;2;Ritual Bands
14131;2;Ritual Belt
5112;2;Ritual Blade
14123;2;Ritual Cape
14124;2;Ritual Gloves
14125;2;Ritual Leggings
14129;2;Ritual Sandals
14127;2;Ritual Shroud
15972;2;Ritual Stein
14133;2;Ritual Tunic
13087;3;River Pride Choker
821;2;Riverpaw Leather Vest
1391;2;Riverpaw Mystic Staff
1473;2;Riverside Staff
12210;1;Roast Raptor
2681;1;Roasted Boar Meat
5474;1;Roasted Kodo Meat
8952;1;Roasted Quail
2614;1;Robe of Apprenticeship
1716;3;Robe of the Magi
14136;3;Robe of Winter Night
5770;2;Robes of Arcana
279266;4;Robes of Fiery Devastation
940;4;Robes of Insight
281666;2;Robes of the Blind Cultist
1297;2;Robes of the Shadowcaster
15121;2;Robust Boots
15122;2;Robust Bracers
15123;2;Robust Buckler
15124;2;Robust Cloak
15120;2;Robust Girdle
15125;2;Robust Gloves
15129;2;Robust Helm
15126;2;Robust Leggings
15127;2;Robust Shoulders
15128;2;Robust Tunic
5741;0;Rock Chip
6206;1;Rock Chipper
2026;1;Rock Hammer
1826;0;Rock Maul
19808;2;Rockhide Strongfish
2065;1;Rockjaw Blade
4594;1;Rockscale Cod
11630;3;Rockshard Pellets
2565;3;Rod of Molten Fire
2281;2;Rodentia Flint Axe
2282;1;Rodentia Shortsword
281676;2;Rog'mar Trainee Shoulderpads
24282;0;Rogue's Diary
22174;1;Romantic Poem
2534;1;Rondel
249867;1;Root Tea
10503;2;Rose Colored Goggles
249424;1;Rosecap
285101;2;Rot-Fused Greaves
286978;3;Rotmender's Garb
286979;3;Rotmender's Gloves
286980;3;Rotmender's Sash
11406;0;Rotting Bear Carcass
2512;1;Rough Arrow
4357;1;Rough Blasting Powder
4362;2;Rough Boomstick
6350;1;Rough Bronze Boots
2866;1;Rough Bronze Cuirass
2865;2;Rough Bronze Leggings
3480;1;Rough Bronze Shoulders
4360;1;Rough Copper Bomb
277672;1;Rough Copper Chain Boots
10421;1;Rough Copper Vest
3401;0;Rough Crocolisk Scale
4358;1;Rough Dynamite
3470;1;Rough Grinding Stone
1839;1;Rough Leather Belt
796;1;Rough Leather Boots
1840;1;Rough Leather Bracers
797;1;Rough Leather Gloves
798;1;Rough Leather Pants
799;1;Rough Leather Vest
2862;1;Rough Sharpening Stone
2835;1;Rough Stone
555;0;Rough Vulture Feathers
3239;1;Rough Weightstone
1515;0;Rough Wooden Staff
2377;1;Round Buckler
17185;1;Round Buckler
286991;3;Roused Nature Footwraps
9912;2;Royal Amice
9909;2;Royal Bands
9905;2;Royal Blouse
9907;2;Royal Boots
9908;2;Royal Cape
13898;1;Royal Dangui
2546;1;Royal Frostmane Girdle
9910;2;Royal Gloves
9913;2;Royal Gown
9915;2;Royal Headband
15263;2;Royal Mallet
9906;2;Royal Sash
9914;2;Royal Scepter
16999;3;Royal Seal of Alexis
249866;1;Royal Tea
9911;2;Royal Trousers
5975;2;Ruffian Belt
5753;2;Ruffled Chaplet
4776;0;Ruffled Feather
15564;1;Rugged Armor Kit
8171;1;Rugged Hide
8170;1;Rugged Leather
7280;2;Rugged Leather Pants
5254;1;Rugged Spaulders
129;1;Rugged Trapper's Boots
147;0;Rugged Trapper's Pants
148;1;Rugged Trapper's Shirt
3175;0;Ruined Dragonhide
6715;1;Ruined Jumper Cables
18636;1;Ruined Jumper Cables XL
2934;1;Ruined Leather Scraps
4865;0;Ruined Pelt
21151;1;Rumsey Rum Black Label
21114;1;Rumsey Rum Dark
20709;1;Rumsey Rum Light
17032;1;Rune of Portals
17031;1;Rune of Teleportation
15216;2;Rune Sword
14341;1;Rune Thread
14047;1;Runecloth
14046;1;Runecloth Bag
14529;1;Runecloth Bandage
13856;2;Runecloth Belt
13864;2;Runecloth Boots
13860;2;Runecloth Cloak
254123;2;Runecloth Cuffs
13863;2;Runecloth Gloves
13866;2;Runecloth Headband
13865;2;Runecloth Pants
254079;1;Runecloth Reagent Bag
13858;2;Runecloth Robe
13867;2;Runecloth Shoulders
13857;2;Runecloth Tunic
2857;1;Runed Copper Belt
2854;1;Runed Copper Bracers
2864;2;Runed Copper Breastplate
3472;1;Runed Copper Gauntlets
3473;2;Runed Copper Pants
12550;3;Runed Golem Shackles
7946;2;Runed Mithril Hammer
862;3;Runed Ring
20539;3;Runed Stygian Belt
20537;3;Runed Stygian Boots
20538;3;Runed Stygian Leggings
5425;2;Runescale Girdle
12613;2;Runic Breastplate
7559;2;Runic Cane
15090;2;Runic Leather Armor
15093;2;Runic Leather Belt
15092;2;Runic Leather Bracers
15091;2;Runic Leather Gauntlets
15094;2;Runic Leather Headband
15095;2;Runic Leather Pants
15096;2;Runic Leather Shoulders
12611;2;Runic Plate Boots
12612;2;Runic Plate Helm
12614;2;Runic Plate Leggings
12610;2;Runic Plate Shoulders
15945;2;Runic Stave
21226;0;Runic Stone
18255;1;Runn Tum Tuber
18254;1;Runn Tum Tuber Surprise
3593;1;Russet Belt
2432;1;Russet Boots
3594;1;Russet Bracers
2434;1;Russet Gloves
3889;1;Russet Hat
2431;1;Russet Pants
2429;1;Russet Vest
2774;0;Rust-covered Blunderbuss
2387;1;Rusted Chain Belt
2389;1;Rusted Chain Boots
2390;1;Rusted Chain Bracers
2391;1;Rusted Chain Gloves
2388;1;Rusted Chain Leggings
2386;1;Rusted Chain Vest
6457;0;Rusted Engineering Parts
284067;2;Rusted Family Memento
281598;2;Rusthowl's Worn Collar
1416;0;Rusty Hatchet
1514;0;Rusty Warhammer
7758;3;Ruthless Shiv
273951;4;Sabatons of Glory
4830;2;Saber Leggings
4580;0;Sabertooth Fang
11938;1;Sack of Gems
22283;1;Sack of Homemade Bread
17029;1;Sacred Candle
18745;3;Sacred Cloth Leggings
3187;2;Sacrificial Kris
2566;2;Sacrificial Robes
260799;1;SAF-T Bell
260805;1;SAF-T Bomb
260797;1;SAF-T Bronze Bomb
260804;1;SAF-T Casing
260814;1;SAF-T Clever Dynamite
260793;1;SAF-T Copper Bomb
260810;1;SAF-T Disposable Parachute
260792;1;SAF-T Dynamite
260820;2;SAF-T Emergency Ripper: Everlook
260798;1;SAF-T Jumbo Dynamite
260828;2;SAF-T Nitro Boosts
260784;1;SAF-T Tabs
260830;1;SAF-T Teleport
260813;1;SAF-T Tube
279272;1;SAF-T Ultra Precision Scope
6612;2;Sage's Boots
6613;2;Sage's Bracers
10288;2;Sage's Circlet
6614;2;Sage's Cloak
6609;2;Sage's Cloth
6615;2;Sage's Gloves
6617;2;Sage's Mantle
6616;2;Sage's Pants
6610;2;Sage's Robe
6611;2;Sage's Sash
15934;2;Sage's Stave
249870;1;Sage's Tea
22383;4;Sageblade
21217;1;Sagefish Delight
4289;1;Salt
15846;1;Salt Shaker
14903;2;Saltstone Armsplints
14897;2;Saltstone Gauntlets
14898;2;Saltstone Girdle
14899;2;Saltstone Helm
14900;2;Saltstone Legplates
14896;2;Saltstone Sabatons
14902;2;Saltstone Shield
14901;2;Saltstone Shoulder Pads
14895;2;Saltstone Surcoat
282005;2;Saltwater Shawl
286612;2;Sand-Covered Silk Sash
13111;3;Sandals of the Insurgent
249432;1;Sandpaper
20476;3;Sandstalker Bracers
20478;3;Sandstalker Breastplate
20477;3;Sandstalker Gauntlets
20424;1;Sandworm Meat
14372;2;Sanguine Armor
14373;2;Sanguine Belt
14376;2;Sanguine Cape
14375;2;Sanguine Cuffs
14377;2;Sanguine Handwraps
14378;2;Sanguine Mantle
14380;2;Sanguine Robe
14374;2;Sanguine Sandals
15947;2;Sanguine Star
14379;2;Sanguine Trousers
2274;2;Sapper's Gloves
13070;3;Sapphiron's Scale Boots
11976;2;Sardonyx Knuckle
14553;4;Sash of Mercy
18676;3;Sash of the Windreaver
285276;1;Satchel of Bronze Bombs
22295;1;Satchel of Cards
22252;2;Satchel of Cenarius
285275;1;Satchel of Copper Bombs
15962;2;Satyr's Rod
287036;3;Satyr's Touch
1326;1;Sauteed Sunfish
15233;2;Savage Axe
11410;0;Savage Bear Claw
22529;1;Savage Frond
12616;2;Savage Mail Boots
12617;2;Savage Mail Shoulders
12615;2;Savage Mail Tunic
12008;2;Savannah Ring
6657;1;Savory Deviate Delight
250065;1;Savory Stag Sliders
250068;1;Savory Turtle Stew
251525;1;Savory Whimsyfin Delight
282632;2;Scalding Staff
15410;3;Scale of Onyxia
9831;2;Scaled Cloak
9827;2;Scaled Leather Belt
9828;2;Scaled Leather Boots
9829;2;Scaled Leather Bracers
9832;2;Scaled Leather Gloves
10406;2;Scaled Leather Headband
9833;2;Scaled Leather Leggings
9834;2;Scaled Leather Shoulders
9835;2;Scaled Leather Tunic
9830;2;Scaled Shield
275617;3;Scalegut Belt
275616;3;Scalegut Clenchers
275618;3;Scalegut Treaders
1853;1;Scalemail Belt
287;1;Scalemail Boots
1852;1;Scalemail Bracers
718;1;Scalemail Gloves
286;1;Scalemail Pants
285;1;Scalemail Vest
5377;0;Scallop Shell
4561;2;Scalping Tomahawk
21761;1;Scarab Coffer Key
268418;1;Scarce Herb Seeds
4434;2;Scarecrow Trousers
10329;2;Scarlet Belt
10332;3;Scarlet Boots
12973;1;Scarlet Cannonball
10328;3;Scarlet Chestpiece
10331;2;Scarlet Gauntlets
3260;1;Scarlet Initiate Robes
5267;3;Scarlet Kris
10333;2;Scarlet Wristguards
20447;1;Scepter of Beckoning: Fire
20449;1;Scepter of Beckoning: Stone
20448;1;Scepter of Beckoning: Thunder
20450;1;Scepter of Beckoning: Water
274049;1;Schematic: 9-60 Battery Pack
13310;1;Schematic: Accurate Scope
16055;2;Schematic: Arcane Bomb
16054;2;Schematic: Arcanite Dragonling
280326;1;Schematic: Bent Goggles
18649;1;Schematic: Blue Firework
10601;2;Schematic: Bright-Eye Goggles
10603;2;Schematic: Catseye Ultra Goggles
269901;1;Schematic: Centaur Banner Deployment Device
280323;1;Schematic: Clanking Cord
21737;2;Schematic: Cluster Launcher
264217;1;Schematic: Compact Critter Carrier
4415;3;Schematic: Craftsman's Monocle
16049;2;Schematic: Dark Iron Bomb
16048;2;Schematic: Dark Iron Rifle
10602;1;Schematic: Deadly Scope
10607;1;Schematic: Deepdive Helmet
16050;1;Schematic: Delicate Arcanite Converter
280328;1;Schematic: Dented Goggles
264233;1;Schematic: Dimensional Transporter: Mt. Hyjal
4413;2;Schematic: Discombobulator Ray
264216;1;Schematic: Emergency Field Cloak
264231;1;Schematic: EZ and SAF Field Transporter: Mt. Hyjal
264212;1;Schematic: EZ-Thro Bronze Mortar
264205;1;Schematic: EZ-Thro Copper Bomb XL
264227;1;Schematic: EZ-Thro Dark Bomb
6716;2;Schematic: EZ-Thro Dynamite
18650;1;Schematic: EZ-Thro Dynamite II
264229;1;Schematic: EZ-Thro Field Transporter: Gadgetzan
264211;1;Schematic: EZ-Thro Fireproof Fuse
264213;1;Schematic: EZ-Thro Grenade
264228;1;Schematic: EZ-Thro Mana Bomb
264225;1;Schematic: EZ-Thro Shell
264226;1;Schematic: EZ-Thro Thorium Grenade
264218;1;Schematic: EZ-Thro Tru-Trigger
264204;1;Schematic: EZ-Thro Wrap
21738;2;Schematic: Firework Launcher
4411;2;Schematic: Flame Deflector
6672;2;Schematic: Flash Bomb
16056;2;Schematic: Flawless Arcanite Rifle
280325;1;Schematic: Floppy Goggles
280322;1;Schematic: Gizmo Girdle
18654;2;Schematic: Gnomish Alarm-O-Bot
264221;1;Schematic: Gnomish Army Knife
7742;1;Schematic: Gnomish Cloaking Device
264234;1;Schematic: Gnomish Poultryizer
7560;1;Schematic: Gnomish Universal Remote
7561;1;Schematic: Goblin Jumper Cables
18653;2;Schematic: Goblin Jumper Cables XL
4416;2;Schematic: Goblin Land Mine
7192;2;Schematic: Goblin Rocket Boots
18648;1;Schematic: Green Firework
18652;1;Schematic: Gyrofreeze Ice Reflector
277470;1;Schematic: Harvester Override Signalcaster
269903;1;Schematic: Hoof-Shaped Foot Pedal
279322;1;Schematic: Hyper Deluxe Sniper Rifle Mk XVII
18657;2;Schematic: Hyper-Radiant Flame Reflector
13308;1;Schematic: Ice Deflector
4417;2;Schematic: Large Seaforium Charge
16044;2;Schematic: Lifelike Mechanical Toad
264222;1;Schematic: Loot-A-Rang
13309;1;Schematic: Lovingly Crafted Boomstick
18655;2;Schematic: Major Recombobulator
16053;2;Schematic: Master Engineer's Goggles
16046;1;Schematic: Masterwork Target Dummy
13311;1;Schematic: Mechanical Dragonling
4408;2;Schematic: Mechanical Squirrel
14639;1;Schematic: Minor Recombobulator
10604;2;Schematic: Mithril Heavy-bore Rifle
10609;1;Schematic: Mithril Mechanical Dragonling
4412;2;Schematic: Moonsight Rifle
264206;1;Schematic: No Slip SAF-T Padding
10606;2;Schematic: Parachute Cloak
4414;2;Schematic: Portable Bronze Mortar
18656;1;Schematic: Powerful Seaforium Charge
18647;1;Schematic: Red Firework
264209;1;Schematic: SAF-T Bell
264215;1;Schematic: SAF-T Bomb
264207;1;Schematic: SAF-T Bronze Bomb
264214;1;Schematic: SAF-T Casing
264224;1;Schematic: SAF-T Clever Dynamite
264203;1;Schematic: SAF-T Copper Bomb
264220;1;Schematic: SAF-T Disposable Parachute
264202;1;Schematic: SAF-T Dynamite
264230;1;Schematic: SAF-T Emergency Ripper: Everlook
264208;1;Schematic: SAF-T Jumbo Dynamite
264201;1;Schematic: SAF-T Tabs
264223;1;Schematic: SAF-T Tube
279321;1;Schematic: SAF-T Ultra Precision Scope
285286;1;Schematic: Satchel of Bronze Bombs
285285;1;Schematic: Satchel of Copper Bombs
285288;1;Schematic: Satchel of Dark Iron Bombs
285287;1;Schematic: Satchel of Iron Bombs
4410;2;Schematic: Shadow Goggles
264210;1;Schematic: Shafety Sheep
4409;2;Schematic: Small Seaforium Charge
10608;3;Schematic: Sniper Scope
17720;2;Schematic: Snowmaster 9000
10605;3;Schematic: Spellpower Goggles Xtreme
16045;2;Schematic: Spellpower Goggles Xtreme Plus
264237;1;Schematic: Stealthman 52
280327;1;Schematic: Stuckbutton Goggles
16041;1;Schematic: Thorium Grenade
16043;2;Schematic: Thorium Rifle
16051;2;Schematic: Thorium Shells
16047;1;Schematic: Thorium Tube
16042;1;Schematic: Thorium Widget
264219;1;Schematic: Tru-Trigger Frag Bomb
18651;1;Schematic: Truesilver Transformer
18658;2;Schematic: Ultra-Flash Shadow Reflector
264235;1;Schematic: Ultralight Goblin Glider
264232;1;Schematic: Ultrasafe Rechargeable Battery
284870;1;Schematic: Unsanctified Grenade
16052;2;Schematic: Voice Amplification Modulator
280321;1;Schematic: Whimsical Waistwrap
18661;2;Schematic: World Enlarger
2034;2;Scholarly Robes
2027;1;Scimitar
1469;2;Scimitar of Atun
7190;0;Scorched Rocket Boots
5213;2;Scorching Wand
14655;2;Scorpashi Breastplate
14656;2;Scorpashi Cape
14657;2;Scorpashi Gloves
14659;2;Scorpashi Leggings
14652;2;Scorpashi Sash
14660;2;Scorpashi Shoulder Pads
14658;2;Scorpashi Skullcap
14653;2;Scorpashi Slippers
14654;2;Scorpashi Wristbands
8154;1;Scorpid Scale
5466;1;Scorpid Stinger
5473;1;Scorpid Surprise
1265;3;Scorpion Sting
6581;2;Scouting Belt
6582;2;Scouting Boots
6583;2;Scouting Bracers
6571;2;Scouting Buckler
6585;2;Scouting Cloak
6586;2;Scouting Gloves
6588;1;Scouting Spaulders
6587;2;Scouting Trousers
6584;2;Scouting Tunic
5375;0;Scratching Stick
3012;1;Scroll of Agility
1477;1;Scroll of Agility II
4425;1;Scroll of Agility III
10309;1;Scroll of Agility IV
955;1;Scroll of Intellect
2290;1;Scroll of Intellect II
4419;1;Scroll of Intellect III
10308;1;Scroll of Intellect IV
3013;1;Scroll of Protection
1478;1;Scroll of Protection II
4421;1;Scroll of Protection III
10305;1;Scroll of Protection IV
1181;1;Scroll of Spirit
1712;1;Scroll of Spirit II
4424;1;Scroll of Spirit III
10306;1;Scroll of Spirit IV
1180;1;Scroll of Stamina
1711;1;Scroll of Stamina II
4422;1;Scroll of Stamina III
10307;1;Scroll of Stamina IV
954;1;Scroll of Strength
2289;1;Scroll of Strength II
4426;1;Scroll of Strength III
10310;1;Scroll of Strength IV
20518;1;Scroll: Create Crest of Beckoning
20526;1;Scroll: Create Crest of Beckoning
20527;1;Scroll: Create Crest of Beckoning
20528;1;Scroll: Create Crest of Beckoning
20540;1;Scroll: Create Scepter of Beckoning
20542;1;Scroll: Create Scepter of Beckoning
20543;1;Scroll: Create Scepter of Beckoning
20544;1;Scroll: Create Scepter of Beckoning
20531;1;Scroll: Create Signet of Beckoning
20532;1;Scroll: Create Signet of Beckoning
20533;1;Scroll: Create Signet of Beckoning
20535;1;Scroll: Create Signet of Beckoning
20767;1;Scum Covered Bag
5749;2;Scythe Axe
3563;2;Seafarer's Pantaloons
6357;1;Sealed Crate
12992;3;Searing Blade
12260;2;Searing Golden Blade
12531;3;Searing Needle
1017;1;Seasoned Wolf Kabob
5569;0;Seaweed
12762;1;Secrecy of Plans
11115;1;Secret Safe Key
9327;2;Security DELTA Data Access Card
5133;0;Seeping Gizzard
4699;2;Seer's Belt
2983;2;Seer's Boots
6378;2;Seer's Cape
3645;2;Seer's Cuffs
7608;2;Seer's Fine Stein
2984;2;Seer's Gloves
4698;1;Seer's Mantle
6561;2;Seer's Padded Armor
2982;2;Seer's Pants
2981;2;Seer's Robe
12025;2;Selenium Chain
11990;2;Selenium Loop
5049;1;Self-locking Ironpaper
3448;1;Senggin Root
7444;2;Sentinel Boots
7447;2;Sentinel Bracers
7439;2;Sentinel Breastplate
7463;2;Sentinel Buckler
7441;2;Sentinel Cap
7446;2;Sentinel Cloak
7448;2;Sentinel Girdle
7443;2;Sentinel Gloves
4026;0;Sentinel Musket
7445;2;Sentinel Shoulders
7440;2;Sentinel Trousers
22140;1;Sentinel's Card
2059;3;Sentry Cloak
15532;2;Sentry's Armsplints
15526;2;Sentry's Cape
15527;2;Sentry's Gloves
15533;2;Sentry's Headdress
15529;2;Sentry's Leggings
15528;2;Sentry's Sash
15530;2;Sentry's Shield
15531;2;Sentry's Shoulderguards
15525;2;Sentry's Slippers
15524;2;Sentry's Surcoat
15261;2;Sequoia Branch
15225;2;Sequoia Hammer
13015;3;Serathil
12781;3;Serenity
13144;3;Serenity Belt
2079;2;Sergeant's Warhammer
12258;2;Serpent Clasp Belt
13035;3;Serpent Slicer
5426;3;Serpent's Kiss
5404;1;Serpent's Shoulders
11977;2;Serpentine Loop
13118;3;Serpentine Sash
8258;2;Serpentskin Armor
8256;2;Serpentskin Boots
8257;2;Serpentskin Bracers
8259;2;Serpentskin Cloak
8255;2;Serpentskin Girdle
8260;2;Serpentskin Gloves
8261;2;Serpentskin Helm
8262;2;Serpentskin Leggings
8263;2;Serpentskin Spaulders
18223;0;Serrated Petal
285100;2;Serrated Raptor Teeth
19235;3;Seven of Beasts
19274;3;Seven of Elementals
19283;3;Seven of Portals
19264;3;Seven of Warlords
11392;0;Severed Bat Claw
7099;0;Severed Pincer
5114;0;Severed Talon
4562;2;Severing Axe
24232;0;Shabby Knot
3856;2;Shadow Crescent Axe
4373;2;Shadow Goggles
4323;2;Shadow Hood
3824;1;Shadow Oil
20261;3;Shadow Panther Hide Belt
20259;3;Shadow Panther Hide Gloves
6048;1;Shadow Protection Potion
282700;2;Shadow Scalper
10285;1;Shadow Silk
5071;2;Shadow Wand
2233;2;Shadow Weaver Leggings
287016;3;Shadow-Seer Orb
2163;4;Shadowblade
7428;1;Shadowcat Hide
16713;3;Shadowcraft Belt
16710;3;Shadowcraft Bracers
16712;3;Shadowcraft Gloves
10031;2;Shadoweave Boots
10023;2;Shadoweave Gloves
10025;2;Shadoweave Mask
10002;2;Shadoweave Pants
10004;2;Shadoweave Robe
10028;2;Shadoweave Shoulders
1482;3;Shadowfang
9422;3;Shadowforge Bushmaster
282555;2;Shadowforge Shield
11885;1;Shadowforge Torch
1210;2;Shadowgem
2175;2;Shadowhide Battle Axe
1457;2;Shadowhide Mace
1458;2;Shadowhide Maul
1459;2;Shadowhide Scalper
1460;2;Shadowhide Two-handed Sword
18238;3;Shadowskin Gloves
260800;1;Shafety Sheep
287037;3;Shaper's Robe
2515;1;Sharp Arrow
3301;0;Sharp Canine
5635;1;Sharp Claw
4017;0;Sharp Shortsword
3135;1;Sharp Throwing Axe
2138;0;Sharpened Letter Opener
15325;2;Sharpshooter Harquebus
286644;1;Shattered Atal'ai Spear
22299;1;Sheaf of Cards
5128;0;Shed Lizard Skin
13115;3;Sheepshear Mantle
13146;3;Shell Launcher Shotgun
13545;1;Shellfish
13079;3;Shield of Thorsen
18511;4;Shifting Cloak
6566;1;Shimmering Amice
6567;2;Shimmering Armor
11389;0;Shimmering Basilisk Skin
6562;2;Shimmering Boots
6563;2;Shimmering Bracers
6564;2;Shimmering Cloak
6565;2;Shimmering Gloves
6569;2;Shimmering Robe
6570;2;Shimmering Sash
2616;1;Shimmering Silk Robes
7558;2;Shimmering Stave
6568;2;Shimmering Trousers
15257;2;Shin Blade
282071;2;Shin Slicers
250542;2;Shining Mithril Boots
250540;2;Shining Mithril Breastplate
250545;2;Shining Mithril Gauntlet
250543;2;Shining Mithril Helm
250544;2;Shining Mithril Pants
250541;2;Shining Mithril Pauldrons
2870;3;Shining Silver Breastplate
16171;1;Shinsollo
6529;1;Shiny Bauble
11939;0;Shiny Bracelet
5435;0;Shiny Dinglehopper
3786;0;Shiny Dirk
17057;1;Shiny Fish Scales
4554;0;Shiny Polished Stone
4536;1;Shiny Red Apple
779;0;Shiny Seashell
1824;0;Shiny War Axe
5182;2;Shiver Blade
2783;0;Shoddy Blunderbuss
3039;2;Short Ash Bow
3192;2;Short Bastard Sword
1829;0;Short Cutlass
3319;1;Short Sabre
15810;1;Short Spear
2132;1;Short Staff
1812;0;Short-handled Battle Axe
2131;1;Shortsword
754;3;Shortsword of Vengeance
273946;4;Shoulders of Glory
9378;3;Shovelphlange's Mining Axe
16645;1;Shredder Operating Manual - Page 1
16654;1;Shredder Operating Manual - Page 10
16655;1;Shredder Operating Manual - Page 11
16656;1;Shredder Operating Manual - Page 12
16646;1;Shredder Operating Manual - Page 2
16647;1;Shredder Operating Manual - Page 3
16648;1;Shredder Operating Manual - Page 4
16649;1;Shredder Operating Manual - Page 5
16650;1;Shredder Operating Manual - Page 6
16651;1;Shredder Operating Manual - Page 7
16652;1;Shredder Operating Manual - Page 8
16653;1;Shredder Operating Manual - Page 9
1602;3;Sickle Axe
6299;1;Sickly Looking Fish
15294;2;Siege Bow
20432;1;Signet of Beckoning: Fire
20435;1;Signet of Beckoning: Stone
20433;1;Signet of Beckoning: Thunder
20436;1;Signet of Beckoning: Water
20498;1;Silithid Chitin
286570;2;Silithid Flesh Bindings
286571;2;Silithid Hauberk
21800;3;Silithid Husked Launcher
5269;0;Silithid Ichor
8224;2;Silithid Ripper
284859;2;Silithid Sinew Crossbow
6450;1;Silk Bandage
4306;1;Silk Cloth
7050;1;Silk Headband
253973;1;Silk Reagent Bag
3345;2;Silk Wizard Hat
1929;2;Silk-threaded Trousers
4291;1;Silken Thread
14418;2;Silksand Boots
14419;2;Silksand Bracers
14420;2;Silksand Cape
14421;2;Silksand Circlet
14426;2;Silksand Girdle
14422;2;Silksand Gloves
14424;2;Silksand Legwraps
14423;2;Silksand Shoulder Pads
15964;2;Silksand Star
14417;2;Silksand Tunic
14425;2;Silksand Wraps
2842;2;Silver Bar
4404;1;Silver Contact
832;2;Silver Defias Belt
2618;1;Silver Dress Robes
5567;0;Silver Hook
2775;2;Silver Ore
7342;1;Silver Piffeny Band
6338;1;Silver Rod
15869;2;Silver Skeleton Key
13011;3;Silver-lined Belt
3224;1;Silver-lined Bracers
12982;3;Silver-linked Footguards
4379;2;Silver-plated Shotgun
6395;2;Silver-thread Amice
7110;2;Silver-thread Armor
6394;2;Silver-thread Boots
4713;2;Silver-thread Cloak
4036;2;Silver-thread Cuffs
6393;2;Silver-thread Gloves
4037;2;Silver-thread Pants
4035;2;Silver-thread Robe
15928;2;Silver-thread Rod
4714;2;Silver-thread Sash
3482;2;Silvered Bronze Boots
2869;2;Silvered Bronze Breastplate
3483;2;Silvered Bronze Gauntlets
10423;2;Silvered Bronze Leggings
3481;2;Silvered Bronze Shoulders
765;1;Silverleaf
10633;3;Silvershell Leggings
9744;1;Simple Bands
10053;1;Simple Black Dress
9749;2;Simple Blouse
15933;2;Simple Branch
9747;2;Simple Britches
2216;0;Simple Buckler
9745;1;Simple Cape
9742;1;Simple Cord
4565;1;Simple Dagger
6786;1;Simple Dress
10284;1;Simple Flour
9746;1;Simple Gloves
10047;1;Simple Kilt
10046;1;Simple Linen Boots
10045;1;Simple Linen Pants
255716;1;Simple Poultice
9748;2;Simple Robe
9743;1;Simple Shoes
3421;1;Simple Wildflowers
4470;1;Simple Wood
7734;3;Six Demon Bag
19234;3;Six of Beasts
19273;3;Six of Elementals
19282;3;Six of Portals
19263;3;Six of Warlords
2256;3;Skeletal Club
4676;2;Skeletal Gauntlets
2018;2;Skeletal Longsword
13132;3;Skeletal Shoulders
13089;3;Skibi's Pendant
2596;1;Skin of Dwarven Stout
287000;3;Skin-Flayed Footguards
7005;1;Skinning Knife
5045;1;Skull Gift
2066;1;Skull Hatchet
13039;3;Skull Splitting Crossbow
5047;1;Skull Wrapping Paper
13081;3;Skullance Shield
1608;2;Skullcrusher Mace
1168;4;Skullflame Shield
9432;3;Skullplate Bracers
1624;2;Skullsplitter Helm
12984;3;Skycaller
20133;4;Skyfury Gauntlets
287070;3;Skypierce Javelin
13020;3;Skystriker Bow
263509;1;Skywall Souffle
1976;3;Slaghammer
6180;2;Slarkskin
1461;2;Slayer's Battle Axe
14752;2;Slayer's Cape
14750;2;Slayer's Cuffs
14754;2;Slayer's Gloves
14757;2;Slayer's Pants
14755;2;Slayer's Sash
15892;2;Slayer's Shield
14758;2;Slayer's Shoulder Pads
14753;2;Slayer's Skullcap
14756;2;Slayer's Slippers
14751;2;Slayer's Surcoat
11402;0;Sleek Bat Pelt
4861;2;Sleek Feathered Tunic
18231;0;Sleeveless T-Shirt
820;2;Slicer Blade
284218;2;Slime-Coated Gloves
10632;3;Slimescale Bracers
20766;1;Slimy Bag
4875;0;Slimy Bone
3676;0;Slimy Ichor
5784;1;Slimy Murloc Scale
249872;1;Slimy Smoothie
787;1;Slitherskin Mackerel
5756;3;Sliverblade
2102;1;Small Ammo Pouch
5523;1;Small Barnacled Clam
11393;0;Small Bat Skull
5571;1;Small Black Pouch
828;1;Small Blue Pouch
21558;1;Small Blue Rocket
14343;3;Small Brilliant Shard
4374;1;Small Bronze Bomb
4496;1;Small Brown Pouch
6353;1;Small Chest
3176;0;Small Claw
2764;0;Small Dagger
6889;1;Small Egg
4402;1;Small Flame Sac
5134;1;Small Furry Paw
10978;3;Small Glimmering Shard
11138;3;Small Glowing Shard
4302;1;Small Green Dagger
5572;1;Small Green Pouch
21559;1;Small Green Rocket
816;2;Small Hand Blade
7279;1;Small Leather Ammo Pouch
4813;0;Small Leather Collar
6354;1;Small Locked Chest
5498;2;Small Lustrous Pearl
22202;1;Small Obsidian Shard
5374;0;Small Pocket Watch
4656;1;Small Pumpkin
21560;1;Small Purple Rocket
5439;1;Small Quiver
11177;3;Small Radiant Shard
5124;0;Small Raptor Tooth
805;1;Small Red Pouch
21557;1;Small Red Rocket
2219;0;Small Round Shield
11966;1;Small Sack of Coins
19937;0;Small Scorpid Claw
4367;1;Small Seaforium Charge
2133;1;Small Shield
17184;1;Small Shield
5441;1;Small Shot Pouch
4245;1;Small Silk Pack
5465;1;Small Spider Leg
1167;1;Small Targe
17186;1;Small Targe
2947;1;Small Throwing Knife
1475;1;Small Venom Sac
21561;1;Small White Rocket
2055;1;Small Wooden Hammer
21562;1;Small Yellow Rocket
15228;2;Smashing Star
6890;1;Smoked Bear Meat
20452;1;Smoked Desert Dumplings
21072;1;Smoked Sagefish
3076;2;Smoldering Boots
3074;2;Smoldering Gloves
3073;2;Smoldering Pants
3072;2;Smoldering Robe
5208;1;Smoldering Wand
3972;0;Smooth Cloak
3976;0;Smooth Leather Armor
3969;0;Smooth Leather Belt
3970;0;Smooth Leather Boots
3971;0;Smooth Leather Bracers
3973;0;Smooth Leather Gloves
8753;0;Smooth Leather Helmet
3974;0;Smooth Leather Pants
3975;0;Smooth Leather Shoulderpads
5568;1;Smooth Pebble
4586;0;Smooth Raptor Skin
4552;0;Smooth Stone Chip
15322;2;Smoothbore Gun
19026;1;Snake Burst Firework
6446;1;Snakeskin Bag
1476;0;Snapped Spider Limb
4538;1;Snapvine Watermelon
285043;2;Snarling Fang
3430;2;Sniper Rifle
10548;1;Sniper Scope
17202;1;Snowball
21309;1;Snowman Kit
17716;1;SnowMaster 9000
2114;1;Snowy Robe
250066;1;Soaring Pamplona
4601;1;Soft Banana Bread
4582;1;Soft Bushy Tail
5468;1;Soft Frenzy Flesh
3402;0;Soft Patch of Fur
4312;2;Soft-soled Linen Boots
6545;2;Soldier's Armor
6551;2;Soldier's Boots
6549;1;Soldier's Cloak
6547;2;Soldier's Gauntlets
6548;2;Soldier's Girdle
6546;2;Soldier's Leggings
6560;2;Soldier's Shield
6550;2;Soldier's Wristguards
10505;1;Solid Blasting Powder
2510;1;Solid Blunderbuss
10507;1;Solid Dynamite
7966;1;Solid Grinding Stone
3851;2;Solid Iron Maul
7964;1;Solid Sharpening Stone
3033;1;Solid Shot
7912;1;Solid Stone
7965;1;Solid Weightstone
4261;1;Solliden's Trousers
4782;2;Solstice Robe
15278;2;Solstice Staff
3713;1;Soothing Spices
3729;1;Soothing Turtle Bisque
9879;2;Sorcerer Bracelets
9877;2;Sorcerer Cloak
9874;2;Sorcerer Drape
9880;2;Sorcerer Gloves
9878;2;Sorcerer Hat
9881;2;Sorcerer Mantle
9883;2;Sorcerer Pants
9884;2;Sorcerer Robe
9875;2;Sorcerer Sash
9876;2;Sorcerer Slippers
9882;2;Sorcerer Sphere
11083;1;Soul Dust
21340;2;Soul Pouch
10630;3;Soulcatcher Halo
19774;2;Souldarite
1607;3;Soulkeeper
9359;3;Southsea Lamp
3703;1;Southshore Stout
15575;2;Sparkleshell Belt
15577;2;Sparkleshell Bracers
15578;2;Sparkleshell Breastplate
15579;2;Sparkleshell Cloak
15581;2;Sparkleshell Gauntlets
15580;2;Sparkleshell Headwrap
15582;2;Sparkleshell Legguards
13131;3;Sparkleshell Mantle
15576;2;Sparkleshell Sabatons
15584;2;Sparkleshell Shield
15583;2;Sparkleshell Shoulder Pads
11940;0;Sparkly Necklace
9430;3;Spaulders of a Lost Age
287022;3;Spaulders of Containment
13116;3;Spaulders of the Unseen
287031;3;Spearfisher's Waders
11109;1;Special Chicken Feed
4556;0;Speckled Shell Fragment
12047;2;Spectral Necklace
13034;3;Speedsteel Rapier
4684;1;Spellbinder Belt
2971;1;Spellbinder Boots
3643;1;Spellbinder Bracers
4683;1;Spellbinder Cloak
2972;1;Spellbinder Gloves
15926;2;Spellbinder Orb
2970;2;Spellbinder Pants
6528;2;Spellbinder Robe
2969;2;Spellbinder Vest
250934;1;Spellblasting Potion
1664;2;Spellforce Rod
10502;2;Spellpower Goggles Xtreme
15999;2;Spellpower Goggles Xtreme Plus
9484;3;Spellshock Leggings
19304;1;Spiced Beef Jerky
12216;1;Spiced Chili Crab
2680;1;Spiced Wolf Meat
17408;1;Spicy Beefstick
249875;1;Spicy Smoothie
4328;2;Spider Belt
3174;1;Spider Ichor
4428;0;Spider Palp
17222;1;Spider Sausage
4321;2;Spider Silk Slippers
3328;1;Spider Web Robe
3182;1;Spider's Silk
4320;3;Spidersilk Boots
15515;2;Spiked Chain Belt
15518;2;Spiked Chain Breastplate
15519;2;Spiked Chain Cloak
15520;2;Spiked Chain Gauntlets
15521;2;Spiked Chain Leggings
15522;2;Spiked Chain Shield
15523;2;Spiked Chain Shoulder Pads
15516;2;Spiked Chain Slippers
15517;2;Spiked Chain Wristbands
4564;2;Spiked Club
13822;0;Spiked Dagger
3329;1;Spiked Wooden Plank
6333;2;Spikelash Dagger
11391;0;Spined Bat Wing
8957;1;Spinefin Halibut
11970;2;Spinel Ring
12532;3;Spire of the Stoneshaper
9406;3;Spirewind Fetter
4792;2;Spirit Cloak
276541;4;Spiritcaller Boots
273938;4;Spiritcaller Epaulets
273937;4;Spiritcaller Gauntlets
276539;4;Spiritcaller Gloves
273939;4;Spiritcaller Greaves
273933;4;Spiritcaller Grips
276538;4;Spiritcaller Kilt
273932;4;Spiritcaller Leggings
276540;4;Spiritcaller Mantle
273936;4;Spiritcaller Pants
273934;4;Spiritcaller Spaulders
273935;4;Spiritcaller Treads
1613;2;Spiritchaser Staff
20481;3;Spitfire Bracers
20479;3;Spitfire Breastplate
20480;3;Spitfire Gauntlets
7098;0;Splintered Tusk
4020;0;Splintering Battle Axe
15231;2;Splitting Hatchet
4606;1;Spongy Morel
6887;1;Spotted Yellowtail
5205;1;Sprouted Frond
4879;0;Squashed Rabbit Carcass
4951;1;Squealer's Belt
43;1;Squire's Boots
44;0;Squire's Pants
6118;0;Squire's Pants
45;1;Squire's Shirt
6117;1;Squire's Shirt
2688;1;Squirrel Nut
11386;0;Squishy Basilisk Eye
4789;2;Stable Boots
22289;1;Stack of Cards
1933;2;Staff of Conjuring
13000;3;Staff of Hale Magefire
880;2;Staff of Horrors
873;4;Staff of Jordan
3902;2;Staff of Nobles
12252;2;Staff of Protection
2271;3;Staff of the Blessed Seer
3415;3;Staff of the Friar
2549;3;Staff of the Shade
5471;1;Stag Meat
4831;2;Stalking Pants
934;3;Stalvan's Reaper
250599;4;Stalwart Helm
1818;0;Standard Claymore
4263;1;Standard Issue Shield
4406;1;Standard Scope
4329;2;Star Belt
7910;2;Star Ruby
11291;1;Star Wood
12055;2;Stardust Band
13063;3;Starfaller
12988;3;Starsight Tunic
4569;2;Staunch Hammer
15590;2;Steadfast Bracelets
15591;2;Steadfast Breastplate
15592;2;Steadfast Buckler
15594;2;Steadfast Cloak
15593;2;Steadfast Coronet
15598;2;Steadfast Girdle
15595;2;Steadfast Gloves
15596;2;Steadfast Legplates
279247;4;Steadfast Libram
15597;2;Steadfast Shoulders
15589;2;Steadfast Stompers
10625;3;Stealthblade
260827;1;Stealthman 52
22728;1;Steam Tonk Controller
16170;1;Steamed Mandu
250071;1;Steaming Stag Steak
17403;1;Steamwheedle Fizzy Spirits
5123;0;Steel Arrowhead
3859;1;Steel Bar
7963;2;Steel Breastplate
4637;2;Steel Lockbox
7922;1;Steel Plate Helm
250605;1;Steel Spear
6041;1;Steel Weapon Chain
6315;2;Steelarrow Crossbow
7761;3;Steelclaw Reaver
6360;2;Steelscale Crushfish
250483;1;Sterling Silver Boots
250487;1;Sterling Silver Breastplate
250485;1;Sterling Silver Gauntlet
250484;1;Sterling Silver Leggings
250486;1;Sterling Silver Shoulders
7100;0;Sticky Ichor
5602;0;Sticky Spider Webbing
2785;0;Stiff Recurve Bow
2494;1;Stiletto
10624;3;Stinging Bow
1817;0;Stock Shortsword
14552;4;Stockade Pauldrons
4877;0;Stone Arrowhead
3787;0;Stone Club
781;1;Stone Gnoll Hammer
15260;2;Stone Hammer
1828;0;Stone War Axe
18344;3;Stonebark Gauntlets
14414;2;Stonecloth Belt
14416;2;Stonecloth Bindings
14408;2;Stonecloth Boots
15963;2;Stonecloth Branch
14415;2;Stonecloth Britches
14409;2;Stonecloth Cape
14410;2;Stonecloth Circlet
14412;2;Stonecloth Epaulets
14411;2;Stonecloth Gloves
14413;2;Stonecloth Robe
14407;2;Stonecloth Vest
3197;2;Stonecutter Claymore
282020;2;Stonegaze Wand
13072;3;Stonegrip Gauntlets
1930;2;Stonemason Cloak
1934;2;Stonemason Trousers
13059;3;Stoneraven
17007;4;Stonerender Gauntlets
13422;1;Stonescale Eel
13423;1;Stonescale Oil
12551;3;Stoneshield Cloak
2265;2;Stonesplinter Axe
2268;1;Stonesplinter Blade
2266;2;Stonesplinter Dagger
2267;2;Stonesplinter Mace
5109;1;Stonesplinter Rags
9427;3;Stonevault Bonebreaker
9384;3;Stonevault Shiv
12632;3;Storm Gauntlets
12978;3;Stormbringer Belt
250617;3;Stormcarver
10039;2;Stormcloth Boots
10011;2;Stormcloth Gloves
10032;2;Stormcloth Headband
10010;2;Stormcloth Pants
10038;2;Stormcloth Shoulders
10020;2;Stormcloth Vest
10584;3;Stormgale Fists
15056;3;Stormshroud Armor
21278;3;Stormshroud Gloves
15057;3;Stormshroud Pants
15058;3;Stormshroud Shoulders
1707;1;Stormwind Brie
22131;1;Stormwind Gift Collection
22143;1;Stormwind Guard's Card
22285;1;Stormwind Pledge Collection
2665;1;Stormwind Seasoning Herbs
789;2;Stout Battlehammer
13823;0;Stout War Staff
10940;1;Strange Dust
3820;1;Stranglekelp
17035;1;Stranglethorn Seed
249274;1;Stranglevine
18742;3;Stratholme Militia Shoulderguard
4837;2;Strength of Will
287007;3;Stretched Footpads
5469;1;Strider Meat
5477;1;Strider Stew
729;1;Stringy Vulture Meat
2672;1;Stringy Wolf Meat
21552;1;Striped Yellowtail
6453;1;Strong Anti-Venom
6365;1;Strong Fishing Pole
3466;1;Strong Flux
4636;2;Strong Iron Lockbox
3388;1;Strong Troll's Blood Potion
12639;4;Stronghold Gauntlets
2464;1;Studded Belt
1913;1;Studded Blackjack
2467;1;Studded Boots
2468;1;Studded Bracers
2463;1;Studded Doublet
2469;1;Studded Gloves
3890;1;Studded Hat
6524;1;Studded Leather Harness
2465;1;Studded Pants
284843;2;Sturdy Bearhide Legguards
20583;2;Sturdy Female Dwarf Mask
20584;2;Sturdy Female Gnome Mask
20585;2;Sturdy Female Human Mask
20586;2;Sturdy Female Night Elf Mask
20587;2;Sturdy Female Orc Mask
20588;2;Sturdy Female Tauren Mask
20589;2;Sturdy Female Troll Mask
20590;2;Sturdy Female Undead Mask
16884;1;Sturdy Junkbox
2327;1;Sturdy Leather Bracers
6355;1;Sturdy Locked Chest
1652;1;Sturdy Lunchbox
20591;2;Sturdy Male Dwarf Mask
20592;2;Sturdy Male Gnome Mask
20593;2;Sturdy Male Human Mask
20594;2;Sturdy Male Night Elf Mask
20595;2;Sturdy Male Orc Mask
20596;2;Sturdy Male Tauren Mask
20597;2;Sturdy Male Troll Mask
20598;2;Sturdy Male Undead Mask
4566;2;Sturdy Quarterstaff
11306;2;Sturdy Recurve
18633;1;Styleen's Sour Suckerpop
3427;1;Stylish Black Shirt
6384;1;Stylish Blue Shirt
6385;1;Stylish Green Shirt
4330;1;Stylish Red Shirt
2685;1;Succulent Pork Ribs
286993;3;Suffused Bindings
249410;1;Sulfuric Acid
17193;4;Sulfuron Hammer
17203;4;Sulfuron Ingot
23224;1;Summer Gift Package
5245;2;Summoner's Wand
5819;3;Sunblaze Coif
8838;1;Sungrass
249869;1;Sunny Tea
14847;2;Sunscale Belt
14844;2;Sunscale Chestguard
14846;2;Sunscale Gauntlets
14849;2;Sunscale Helmet
14850;2;Sunscale Legplates
14848;2;Sunscale Sabatons
14852;2;Sunscale Shield
14851;2;Sunscale Spaulders
14853;2;Sunscale Wristguards
5878;1;Super Snuff
9486;3;Supercharger Battle Axe
9801;2;Superior Belt
9802;2;Superior Boots
9803;2;Superior Bracers
9804;2;Superior Buckler
9805;2;Superior Cloak
247242;1;Superior Discolored Healing Potion
250942;1;Superior Frenzy Potion
9806;2;Superior Gloves
3928;1;Superior Healing Potion
9808;2;Superior Leggings
13443;1;Superior Mana Potion
250948;1;Superior Mender's Potion
255718;1;Superior Poultice
9807;2;Superior Shoulders
250936;1;Superior Spellblasting Potion
9809;2;Superior Tunic
252595;2;Supple Scorpid Belt
252574;2;Supple Scorpid Boots
252582;2;Supple Scorpid Bracers
252597;2;Supple Scorpid Helm
252580;2;Supple Scorpid Leggings
252601;2;Supple Scorpid Sabatons
252592;2;Supple Scorpid Shoulders
252599;2;Supple Scorpid Vest
1215;2;Support Girdle
15436;2;Supreme Bracers
15442;2;Supreme Breastplate
15437;2;Supreme Cape
15439;2;Supreme Crown
15438;2;Supreme Gloves
15440;2;Supreme Leggings
15434;2;Supreme Sash
15435;2;Supreme Shoes
15441;2;Supreme Shoulders
287015;3;Supreme Smasher
255722;1;Surgical Tourniquet
281896;2;Surveyor's Gloves
13105;3;Sutarn's Ring
12045;2;Swamp Pendant
12015;2;Swamp Ring
1992;3;Swampchill Fetish
2276;3;Swampwalker Boots
275608;3;Swarmtender's Cord
275609;3;Swarmtender's Footpads
275607;3;Swarmtender's Gloves
10190;2;Swashbuckler's Belt
10183;2;Swashbuckler's Boots
10184;2;Swashbuckler's Bracers
10182;2;Swashbuckler's Breastplate
10185;2;Swashbuckler's Cape
10187;2;Swashbuckler's Eyepatch
10186;2;Swashbuckler's Gloves
10188;2;Swashbuckler's Leggings
10189;2;Swashbuckler's Shoulderpads
1708;1;Sweet Nectar
267341;1;Sweetpaw Jam
7391;2;Swift Boots
18508;3;Swift Flight Bracers
274387;1;Swiftfeather Arrow
1400;1;Swiftfeather Token
2459;1;Swiftness Potion
274388;1;Swiftstrike Shot
250072;1;Swiftstrike Steak
2452;1;Swiftthistle
13038;3;Swiftwind
6372;1;Swim Speed Potion
255645;1;Swollen Venom Sac
13032;3;Sword of Corruption
1727;3;Sword of Decay
287005;3;Sword of Dismemberment
286977;3;Sword of the Fallen
13042;3;Sword of the Magistrate
2035;2;Sword of the Night Sky
6622;3;Sword of Zeal
4793;2;Sylvan Cloak
22757;3;Sylvan Crown
11308;2;Sylvan Shortbow
22758;3;Sylvan Shoulders
22756;3;Sylvan Vest
17033;1;Symbol of Divinity
21177;1;Symbol of Kings
14827;2;Symbolic Belt
14821;2;Symbolic Breastplate
14825;2;Symbolic Crest
14831;2;Symbolic Crown
14826;2;Symbolic Gauntlets
14828;2;Symbolic Greaves
14829;2;Symbolic Legplates
14830;2;Symbolic Pauldrons
14832;2;Symbolic Vambraces
16039;3;Ta'Kierthan Songblade
1196;1;Tabar
23320;3;Tablet of Flame Shock VI
21293;3;Tablet of Grace of Air Totem III
21291;3;Tablet of Healing Wave X
21292;3;Tablet of Strength of Earth Totem V
8225;3;Tainted Pierce
5029;2;Talisman of the Naga Lord
4454;3;Talon of Vultros
1720;3;Tanglewood Staff
5504;1;Tangy Clam Meat
1843;1;Tanned Leather Belt
843;1;Tanned Leather Boots
1844;1;Tanned Leather Bracers
844;1;Tanned Leather Gloves
846;1;Tanned Leather Jerkin
845;1;Tanned Leather Pants
13817;0;Tapered Greatsword
2915;4;Taran Icebreaker
3229;2;Tarantula Silk Sash
2221;0;Targe Shield
4366;1;Target Dummy
2754;1;Tarnished Bastard Sword
2380;1;Tarnished Chain Belt
2383;1;Tarnished Chain Boots
2384;1;Tarnished Chain Bracers
2385;1;Tarnished Chain Gloves
2381;1;Tarnished Chain Leggings
2379;1;Tarnished Chain Vest
9333;0;Tarnished Silver Necklace
3728;1;Tasty Lion Steak
250079;1;Tasty Raptor Bites
3595;1;Tattered Cloth Belt
195;1;Tattered Cloth Boots
3596;1;Tattered Cloth Bracers
711;1;Tattered Cloth Gloves
194;1;Tattered Cloth Pants
193;1;Tattered Cloth Vest
287039;3;Tattered Explorer's Cuffs
286994;3;Tattered Kirin Tor Cloak
18698;3;Tattered Leather Hood
3778;0;Taut Compound Bow
18233;0;Tear Stained Handkerchief
9444;1;Techbot CPU Shell
1728;4;Teebu's Blazing Longsword
4537;1;Tel'Abim Banana
11988;2;Tellurium Band
12023;2;Tellurium Necklace
18678;3;Tempestria's Frozen Necklace
10167;2;Templar Boots
10171;2;Templar Bracers
10164;2;Templar Chestplate
10168;2;Templar Crown
10165;2;Templar Gauntlets
10166;2;Templar Girdle
10169;2;Templar Legplates
10170;2;Templar Pauldrons
10364;2;Templar Shield
12206;1;Tender Crab Meat
3667;1;Tender Crocolisk Meat
12208;1;Tender Wolf Meat
18045;1;Tender Wolf Steak
12020;2;Thallium Choker
11986;2;Thallium Hoop
15275;2;Thaumaturgist Staff
12033;1;Thaurissan Family Jewels
8350;2;The 1 Ring
18358;3;The Arcanist's Cookbook
10586;1;The Big One
12974;3;The Black Knight
8226;3;The Butcher
18364;3;The Emerald Dream
18665;4;The Eye of Shadow
19484;1;The Frostwolf Artichoke
18361;3;The Greatest Race of Hunters
1204;4;The Green Tower
20010;1;The Horde's Hellscream
9423;3;The Jackhammer
12400;3;The Judge's Gavel
12528;3;The Judge's Gavel
18359;3;The Light and How to Swing It
14557;4;The Lion Horn of Stormwind
21802;3;The Lost Kris of Zedd
23579;1;The McWeaksauce Classic
9481;3;The Minotaur
13060;3;The Needler
6327;3;The Pacifier
13094;3;The Queen's Jewel
7337;1;The Rock
24222;3;The Shadowfoot Stabber
7954;3;The Shatterer
9391;3;The Shoveler
13138;3;The Silencer
286540;3;The Skyblade
8006;3;The Ziggler
8173;1;Thick Armor Kit
3964;0;Thick Cloak
3597;1;Thick Cloth Belt
3598;1;Thick Cloth Bracers
203;1;Thick Cloth Gloves
201;1;Thick Cloth Pants
202;1;Thick Cloth Shoes
200;1;Thick Cloth Vest
4583;0;Thick Furry Mane
8169;1;Thick Hide
5122;0;Thick Kodo Hair
4304;1;Thick Leather
8218;2;Thick Leather Ammo Pouch
3961;0;Thick Leather Belt
3962;0;Thick Leather Boots
3963;0;Thick Leather Bracers
3965;0;Thick Leather Gloves
8750;0;Thick Leather Hat
3966;0;Thick Leather Pants
3967;0;Thick Leather Shoulderpads
3968;0;Thick Leather Tunic
272941;1;Thick Logs
5782;2;Thick Murloc Armor
5785;1;Thick Murloc Scale
22196;4;Thick Obsidian Breastplate
15549;2;Thick Scale Belt
15545;2;Thick Scale Bracelets
15546;2;Thick Scale Breastplate
15547;2;Thick Scale Cloak
15550;2;Thick Scale Crown
15548;2;Thick Scale Gauntlets
15551;2;Thick Scale Legguards
15544;2;Thick Scale Sabatons
15552;2;Thick Scale Shield
15553;2;Thick Scale Shoulder Pads
4555;0;Thick Scaly Tail
3167;0;Thick Spider Hair
4337;1;Thick Spider's Silk
3489;2;Thick War Axe
8368;1;Thick Wolfhide
5524;1;Thick-shelled Clam
286985;3;Thicket Bindings
5135;0;Thin Black Claw
2121;1;Thin Cloth Armor
3599;1;Thin Cloth Belt
3600;1;Thin Cloth Bracers
2119;1;Thin Cloth Gloves
2120;1;Thin Cloth Pants
2117;1;Thin Cloth Shoes
5082;1;Thin Kodo Leather
2624;2;Thinking Cap
7676;1;Thistle Tea
14197;2;Thistlefur Bands
14205;2;Thistlefur Belt
15976;2;Thistlefur Branch
14200;2;Thistlefur Cap
14198;2;Thistlefur Cloak
14199;2;Thistlefur Gloves
14202;2;Thistlefur Jerkin
14201;2;Thistlefur Mantle
14203;2;Thistlefur Pants
14204;2;Thistlefur Robe
14196;2;Thistlefur Sandals
12994;3;Thorbia's Gauntlets
12405;2;Thorium Armor
12359;1;Thorium Bar
12406;2;Thorium Belt
12409;2;Thorium Boots
12408;2;Thorium Bracers
12764;2;Thorium Greatsword
15993;1;Thorium Grenade
18042;2;Thorium Headed Arrow
12410;2;Thorium Helm
12414;2;Thorium Leggings
5759;2;Thorium Lockbox
10620;1;Thorium Ore
250615;3;Thorium Poleaxe
15995;2;Thorium Rifle
15997;2;Thorium Shells
12645;2;Thorium Shield Spike
16000;1;Thorium Tube
15994;1;Thorium Widget
6681;1;Thornspike
1722;3;Thornstone Sledgehammer
18222;0;Thorny Vine
10578;3;Thoughtcast Boots
19231;3;Three of Beasts
19270;3;Three of Elementals
19279;3;Three of Portals
19260;3;Three of Warlords
2608;0;Threshadon Ambergris
5516;0;Threshadon Fang
121;1;Thug Boots
6138;1;Thug Boots
120;0;Thug Pants
6137;0;Thug Pants
2105;1;Thug Shirt
6136;1;Thug Shirt
6203;1;Thuggish Shield
2686;1;Thunder Ale
22135;1;Thunder Bluff Gift Collection
22297;1;Thunder Bluff Pledge Collection
5470;1;Thunder Lizard Tail
13097;3;Thunderbrow Ring
4480;1;Thundering Charm
13062;3;Thunderwood
12202;1;Tiger Meat
1465;2;Tigerbane
818;2;Tigerseye
13108;3;Tigerstrike Mantle
20708;1;Tightly Sealed Trunk
7228;1;Tigule's Strawberry Ice Cream
19049;3;Timbermaw Brawlers
252484;4;Timbermaw Tunic
287041;3;Time-Forgotten Bindings
3576;1;Tin Bar
2771;1;Tin Ore
5517;1;Tiny Bronze Key
8147;1;Tiny Copper Key
8499;1;Tiny Crimson Whelpling
8498;1;Tiny Emerald Whelpling
3177;0;Tiny Fang
5518;1;Tiny Iron Key
8148;1;Tiny Silver Key
22385;4;Titanic Leggings
21267;1;Toasting Goblet
2490;1;Tomahawk
5529;0;Tomb Dust
18600;3;Tome of Arcane Brilliance
21280;3;Tome of Arcane Missiles VIII
22897;1;Tome of Conjure Food VII
21279;3;Tome of Fireball XII
22890;3;Tome of Frost Ward V
21214;3;Tome of Frostbolt XI
22739;3;Tome of Polymorph: Turtle
252552;2;Tooled Leather Armor
252544;2;Tooled Leather Belt
252545;2;Tooled Leather Boots
252557;2;Tooled Leather Bracers
252555;2;Tooled Leather Crown
252558;2;Tooled Leather Epaulets
252553;2;Tooled Leather Gauntlets
252560;2;Tooled Leather Pants
11975;2;Topaz Ring
248820;1;Torbernite
13004;3;Torch of Austen
279246;4;Torch of Light
287028;3;Tormented Cuffs
11407;0;Torn Bear Pelt
5136;0;Torn Furry Ear
4102;0;Torn Note
23199;3;Totem of the Maelstrom
279249;4;Totem of Urgency
287004;3;Touch of the Depths
1806;0;Tough Cloak
1080;1;Tough Condor Meat
4540;1;Tough Hunk of Bread
18001;1;Tough Hunk of Bread
117;1;Tough Jerky
18000;1;Tough Jerky
1810;0;Tough Leather Armor
1803;0;Tough Leather Belt
1804;0;Tough Leather Boots
1805;0;Tough Leather Bracers
1807;0;Tough Leather Gloves
1808;0;Tough Leather Pants
1809;0;Tough Leather Shoulderpads
8209;2;Tough Scorpid Boots
8205;2;Tough Scorpid Bracers
8203;2;Tough Scorpid Breastplate
8204;2;Tough Scorpid Gloves
8208;2;Tough Scorpid Helm
8206;2;Tough Scorpid Leggings
8207;2;Tough Scorpid Shoulders
2314;1;Toughened Leather Armor
4253;3;Toughened Leather Gloves
2222;0;Tower Shield
13365;0;Town Meeting Notice
9916;2;Tracker's Belt
9917;2;Tracker's Boots
9919;2;Tracker's Cloak
9920;2;Tracker's Gloves
9921;2;Tracker's Headband
9922;2;Tracker's Leggings
9923;2;Tracker's Shoulderpads
9924;2;Tracker's Tunic
9925;2;Tracker's Wristguards
8178;2;Training Sword
21277;1;Tranquil Mechanical Yeti
279256;4;Tranquil Wristguards
6127;1;Trapper's Boots
6126;0;Trapper's Pants
127;1;Trapper's Shirt
4500;2;Traveler's Backpack
8293;2;Traveler's Belt
8294;2;Traveler's Boots
8295;2;Traveler's Bracers
8297;2;Traveler's Cloak
8298;2;Traveler's Gloves
8299;2;Traveler's Helm
8296;2;Traveler's Jerkin
8300;2;Traveler's Leggings
8301;2;Traveler's Spaulders
273923;4;Treads of Conviction
284161;2;Treads of Rotting Flesh
1486;3;Tree Bark Jacket
11026;1;Tree Frog Box
249868;1;Triage Tea
4675;1;Tribal Belt
3284;1;Tribal Boots
3285;1;Tribal Bracers
3649;1;Tribal Buckler
4674;1;Tribal Cloak
3286;1;Tribal Gloves
3287;2;Tribal Pants
4587;0;Tribal Raptor Feathers
3288;2;Tribal Vest
6204;2;Tribal Worg Helm
15360;2;Trickster's Bindings
15362;2;Trickster's Boots
15364;2;Trickster's Cloak
15365;2;Trickster's Handwraps
15363;2;Trickster's Headdress
15366;2;Trickster's Leggings
15368;2;Trickster's Pauldrons
15367;2;Trickster's Protector
15361;2;Trickster's Sash
15359;2;Trickster's Vest
15679;2;Triumphant Bracers
15680;2;Triumphant Chestpiece
15681;2;Triumphant Cloak
15682;2;Triumphant Gauntlets
15683;2;Triumphant Girdle
15685;2;Triumphant Legplates
15678;2;Triumphant Sabatons
15687;2;Triumphant Shield
15686;2;Triumphant Shoulder Pads
15684;2;Triumphant Skullcap
3571;2;Trogg Beater
2064;1;Trogg Club
2787;1;Trogg Dagger
2054;1;Trogg Hand Axe
2040;3;Troll Protector
1520;0;Troll Sweat
9259;1;Troll Tribal Necklace
13114;3;Troll's Bane Leggings
1685;1;Troll-hide Bag
9382;2;Tromping Miner's Boots
20016;0;Trophy Raptor Skull
4464;2;Trouncing Boots
260809;1;Tru-Trigger Frag Bomb
7049;2;Truefaith Gloves
4087;2;Trueshot Bow
6037;2;Truesilver Bar
7939;3;Truesilver Breastplate
7960;3;Truesilver Champion
7938;3;Truesilver Gauntlets
7911;2;Truesilver Ore
11144;1;Truesilver Rod
15871;2;Truesilver Skeleton Key
18631;1;Truesilver Transformer
2524;1;Truncheon
4099;0;Tuft of Gorilla Hair
12039;2;Tundra Necklace
12009;2;Tundra Ring
756;2;Tunnel Pick
3712;1;Turtle Meat
8167;1;Turtle Scale
8198;2;Turtle Scale Bracers
8189;2;Turtle Scale Breastplate
8187;2;Turtle Scale Gloves
8191;2;Turtle Scale Helm
8185;2;Turtle Scale Leggings
282010;2;Tusk of Grunter
15252;2;Tusker Sword
10036;1;Tuxedo Jacket
10035;1;Tuxedo Pants
10034;1;Tuxedo Shirt
250077;1;Twice-Spiced Raptor Slice
13047;3;Twig of the World Tree
7429;2;Twilight Armor
7438;2;Twilight Belt
7434;2;Twilight Boots
7436;2;Twilight Cape
7432;2;Twilight Cowl
7437;2;Twilight Cuffs
20408;2;Twilight Cultist Cowl
20406;2;Twilight Cultist Mantle
20422;1;Twilight Cultist Medallion of Station
20451;1;Twilight Cultist Ring of Lordship
20407;2;Twilight Cultist Robe
287009;3;Twilight Enforcer's Legs
7433;2;Twilight Gloves
7435;2;Twilight Mantle
7556;2;Twilight Orb
7431;2;Twilight Pants
7430;2;Twilight Robe
3944;0;Twill Belt
3945;0;Twill Boots
3946;0;Twill Bracers
3947;0;Twill Cloak
8754;0;Twill Cover
3948;0;Twill Gloves
3949;0;Twill Pants
3950;0;Twill Shoulderpads
3951;0;Twill Vest
15268;2;Twin-bladed Axe
890;3;Twisted Chanter's Staff
249144;2;Twisted Nether Wand
2011;3;Twisted Sabre
282014;2;Twisted Shadow Staff
285095;2;Twitching Eye
19230;3;Two of Beasts
19269;3;Two of Elementals
19278;3;Two of Portals
19259;3;Two of Warlords
2489;1;Two-handed Sword
14834;2;Tyrant's Armguards
14838;2;Tyrant's Belt
14835;2;Tyrant's Chestpiece
14841;2;Tyrant's Epaulets
14833;2;Tyrant's Gauntlets
14839;2;Tyrant's Greaves
14843;2;Tyrant's Helm
14840;2;Tyrant's Legplates
14842;2;Tyrant's Shield
18639;3;Ultra-Flash Shadow Reflector
260825;1;Ultralight Goblin Glider
260822;1;Ultrasafe Rechargeable Battery
18986;2;Ultrasafe Transporter: Gadgetzan
13029;3;Umbral Crystal
5216;2;Umbral Wand
11018;1;Un'Goro Soil
1816;0;Unbalanced Axe
282097;2;Unbreakable Golem Grips
18298;3;Unbridled Leggings
268416;1;Uncommon Herb Seeds
5052;1;Unconscious Dig Rat
273130;1;Undeath Engine
22134;1;Undercity Gift Collection
22300;1;Undercity Pledge Collection
16766;1;Undermine Clam Chowder
1980;4;Underworld Band
9428;3;Unearthed Bands
286982;3;Unearthed Barrier
274517;2;Unerring Purpose
6183;1;Unlit Poor Torch
284154;2;Unmovable Sabatons
284869;1;Unsanctified Grenade
10560;1;Unstable Trigger
268417;1;Unusual Herb Seeds
282026;2;Unyielding Battle Signet
9443;1;Used Monster Sample
11302;3;Uther's Strength
22059;1;Valentine's Day Card
22058;1;Valentine's Day Stationery
8274;2;Valorous Chestguard
8276;2;Valorous Gauntlets
8277;2;Valorous Girdle
8278;2;Valorous Greaves
8279;2;Valorous Helm
8280;2;Valorous Legguards
8281;2;Valorous Pauldrons
8282;2;Valorous Shield
8273;2;Valorous Wristguards
16819;4;Vambraces of Prophecy
11989;2;Vanadium Loop
12024;2;Vanadium Talisman
14854;2;Vanguard Breastplate
14855;2;Vanguard Gauntlets
14856;2;Vanguard Girdle
14858;2;Vanguard Headdress
14859;2;Vanguard Legplates
14860;2;Vanguard Pauldrons
14857;2;Vanguard Sabatons
15890;2;Vanguard Shield
14861;2;Vanguard Vambraces
776;3;Vendetta
899;2;Venom Web Fang
249871;1;Venomous Smoothie
14439;2;Venomshroud Armguards
14446;2;Venomshroud Belt
14438;2;Venomshroud Boots
14440;2;Venomshroud Cape
14444;2;Venomshroud Leggings
14443;2;Venomshroud Mantle
14441;2;Venomshroud Mask
14442;2;Venomshroud Mitts
15966;2;Venomshroud Orb
14445;2;Venomshroud Silk Robes
14437;2;Venomshroud Vest
275605;3;Venomspew Cord
275606;3;Venomspew Footpads
275604;3;Venomspew Gloves
11992;2;Vermilion Band
12027;2;Vermilion Necklace
16167;1;Versicolor Treat
2977;2;Veteran Armor
2979;1;Veteran Boots
3213;1;Veteran Bracers
4677;1;Veteran Cloak
4678;1;Veteran Girdle
2980;2;Veteran Gloves
2978;2;Veteran Leggings
3651;2;Veteran Shield
284228;2;Vial of Vile Liquid
5117;1;Vibrant Plume
5181;2;Vibrant Silk Cape
9485;3;Vibroblade
3569;2;Vicar's Robe
3186;2;Viking Sword
1721;3;Viking Warhammer
3325;1;Vile Fin Battle Axe
3327;1;Vile Fin Oracle Staff
11603;3;Vilerend Slicer
5767;1;Violet Robes
286988;3;Violet Sorcerer's Leggings
286987;3;Violet Sorcerer's Sandals
286989;3;Violet Sorcerer's Wraps
11982;2;Viridian Band
249431;1;Viridian Dye
13045;3;Viscous Hammer
11137;1;Vision Dust
14214;2;Vital Boots
14206;2;Vital Bracelets
14210;2;Vital Cape
14211;2;Vital Handwraps
14208;2;Vital Headband
14207;2;Vital Leggings
15977;2;Vital Orb
14213;2;Vital Raiment
14209;2;Vital Sash
14212;2;Vital Shoulders
14215;2;Vital Tunic
16009;2;Voice Amplification Modulator
9260;1;Volatile Rum
15053;2;Volcanic Breastplate
12792;2;Volcanic Hammer
15054;2;Volcanic Leggings
12053;2;Volcanic Rock Ring
15055;2;Volcanic Shoulders
1996;2;Voodoo Band
15245;2;Vorpal Dagger
3399;0;Vulture Talon
281600;2;Wail of Death
4660;2;Walking Boots
2495;1;Walking Stick
1979;4;Wall of the Dead
1202;1;Wall Shield
13065;3;Wand of Allistarj
18338;3;Wand of Arcane Potency
5214;2;Wand of Eventide
10105;2;Wanderer's Armor
10109;2;Wanderer's Belt
10106;2;Wanderer's Boots
10107;2;Wanderer's Bracers
10108;2;Wanderer's Cloak
10110;2;Wanderer's Gloves
10111;2;Wanderer's Hat
10112;2;Wanderer's Leggings
10113;2;Wanderer's Shoulders
2525;1;War Hammer
4571;2;War Knife
2533;1;War Maul
14722;2;War Paint Anklewraps
14723;2;War Paint Bindings
14730;2;War Paint Chestpiece
14724;2;War Paint Cloak
14726;2;War Paint Gloves
14727;2;War Paint Legguards
14729;2;War Paint Shield
14728;1;War Paint Shoulder Pads
14725;2;War Paint Waistband
2535;1;War Staff
15482;1;War Torn Bands
15483;1;War Torn Cape
15480;1;War Torn Girdle
15481;1;War Torn Greaves
15484;1;War Torn Handgrips
15485;2;War Torn Pants
15486;2;War Torn Shield
15487;2;War Torn Tunic
15064;3;Warbear Harness
252485;4;Warbear Helm
15419;1;Warbear Leather
15065;3;Warbear Woolies
14941;2;Warbringer's Armsplints
14943;2;Warbringer's Belt
14939;2;Warbringer's Chestguard
14944;2;Warbringer's Crown
14942;2;Warbringer's Gauntlets
14945;2;Warbringer's Legguards
14940;2;Warbringer's Sabatons
14947;2;Warbringer's Shield
14946;2;Warbringer's Spaulders
7760;3;Warchief Kilt
5750;2;Warchief's Girdle
943;4;Warden Staff
14602;2;Warden's Cloak
14599;2;Warden's Footpads
14606;2;Warden's Gloves
14603;2;Warden's Mantle
14598;2;Warden's Waistband
14604;2;Warden's Wizard Hat
14605;2;Warden's Woolies
14601;2;Warden's Wraps
14600;2;Warden's Wristbands
14864;2;Warleader's Belt
14869;2;Warleader's Bracers
14862;2;Warleader's Breastplate
14866;2;Warleader's Crown
14863;2;Warleader's Gauntlets
14865;2;Warleader's Greaves
14867;2;Warleader's Leggings
15991;2;Warleader's Shield
14868;2;Warleader's Shoulders
15238;2;Warlord's Axe
19257;4;Warlords Deck
4772;1;Warm Cloak
13052;3;Warmonger
9961;2;Warmonger's Belt
9956;2;Warmonger's Bracers
9958;2;Warmonger's Buckler
9957;2;Warmonger's Chestpiece
9963;2;Warmonger's Circlet
9959;2;Warmonger's Cloak
9960;2;Warmonger's Gauntlets
9962;2;Warmonger's Greaves
9964;2;Warmonger's Leggings
9965;2;Warmonger's Pauldrons
1821;0;Warped Blade
1505;0;Warped Cloak
1502;0;Warped Leather Belt
1503;0;Warped Leather Boots
1504;0;Warped Leather Bracers
1506;0;Warped Leather Gloves
1507;0;Warped Leather Pants
1509;0;Warped Leather Vest
2967;1;Warrior's Boots
3214;1;Warrior's Bracers
4658;1;Warrior's Cloak
4659;1;Warrior's Girdle
2968;1;Warrior's Gloves
2966;2;Warrior's Pants
1438;1;Warrior's Shield
2965;2;Warrior's Tunic
14810;2;Warstrike Armsplints
14808;2;Warstrike Belt
14812;2;Warstrike Buckler
14813;2;Warstrike Cape
14811;2;Warstrike Chestguard
14815;2;Warstrike Gauntlets
14814;2;Warstrike Helmet
14816;2;Warstrike Legguards
14809;2;Warstrike Sabatons
14817;2;Warstrike Shoulder Pads
22374;3;Wartorn Chain Scrap
22376;3;Wartorn Cloth Scrap
22373;3;Wartorn Leather Scrap
22375;3;Wartorn Plate Scrap
8483;1;Wastewander Water Pouch
14176;2;Watcher's Boots
14178;2;Watcher's Cap
14179;2;Watcher's Cape
14185;2;Watcher's Cinch
14177;2;Watcher's Cuffs
14181;2;Watcher's Handwraps
14180;2;Watcher's Jerkin
14183;2;Watcher's Leggings
14182;2;Watcher's Mantle
14184;2;Watcher's Robes
15973;2;Watcher's Star
7727;3;Watchman Pauldrons
6352;1;Waterlogged Crate
287001;3;Waterlogged Shoulderpads
21113;1;Watertight Trunk
6195;2;Wax-polished Armor
248549;1;Waylaid Crate
248685;1;Waylaid Crate: Apprentice Curiosities
248702;1;Waylaid Crate: Apprentice Fabrics
248682;1;Waylaid Crate: Apprentice Herbs
248703;1;Waylaid Crate: Apprentice Ingots
248683;1;Waylaid Crate: Apprentice Ore
248704;1;Waylaid Crate: Apprentice Parts
248684;1;Waylaid Crate: Apprentice Textiles
248699;1;Waylaid Crate: Artisan Curiosities
248711;1;Waylaid Crate: Artisan Fabrics
248712;1;Waylaid Crate: Artisan Ingots
248697;1;Waylaid Crate: Artisan Ore
248713;1;Waylaid Crate: Artisan Parts
248698;1;Waylaid Crate: Artisan Textiles
248695;1;Waylaid Crate: Earthly Artisan Herbs
248690;1;Waylaid Crate: Earthly Expert Herbs
248694;1;Waylaid Crate: Expert Curiosities
248708;1;Waylaid Crate: Expert Fabrics
248709;1;Waylaid Crate: Expert Ingots
248692;1;Waylaid Crate: Expert Ore
248710;1;Waylaid Crate: Expert Parts
248693;1;Waylaid Crate: Expert Textiles
248696;1;Waylaid Crate: Flowering Artisan Herbs
248691;1;Waylaid Crate: Flowering Expert Herbs
248689;1;Waylaid Crate: Journeyman Curiosities
248705;1;Waylaid Crate: Journeyman Fabrics
248686;1;Waylaid Crate: Journeyman Herbs
248706;1;Waylaid Crate: Journeyman Ingots
248687;1;Waylaid Crate: Journeyman Ore
248707;1;Waylaid Crate: Journeyman Parts
248688;1;Waylaid Crate: Journeyman Textiles
2880;1;Weak Flux
3382;1;Weak Troll's Blood Potion
6148;1;Web-covered Boots
3261;1;Webbed Cloak
3263;1;Webbed Pants
5751;2;Webwing Cloak
8493;1;Weegli's Barrel
20693;2;Weighted Cloak
1926;2;Weighted Sap
3131;1;Weighted Throwing Axe
5011;2;Welken Ring
12254;2;Well Oiled Cloak
2899;2;Wendigo Collar
3008;1;Wendigo Fur Cloak
733;1;Westfall Stew
4018;0;Whetted Claymore
280306;1;Whimsical Waistwrap
251524;1;Whimsyfin
3037;2;Whipwood Recurve Bow
4375;1;Whirring Bronze Gizmo
4781;2;Whispering Vest
10008;2;White Bandit Mask
5574;1;White Leather Bag
2311;1;White Leather Jerkin
6241;2;White Linen Robe
2576;1;White Linen Shirt
21577;1;White Rocket Cluster
8625;1;White Sparkler
12205;1;White Spider Meat
6795;1;White Swashbuckler's Shirt
13897;1;White Traditional Hanbok
6833;1;White Tuxedo Shirt
10040;1;White Wedding Dress
1965;1;White Wolf Gloves
6787;1;White Woolen Dress
12633;3;Whitesoul Helm
827;2;Wicked Blackjack
15534;2;Wicked Chain Boots
15535;2;Wicked Chain Bracers
15536;2;Wicked Chain Chestpiece
15537;2;Wicked Chain Cloak
15538;2;Wicked Chain Gauntlets
15540;2;Wicked Chain Helmet
15541;2;Wicked Chain Legguards
15543;2;Wicked Chain Shield
15542;2;Wicked Chain Shoulder Pads
15539;2;Wicked Chain Waistband
8146;1;Wicked Claw
15085;2;Wicked Leather Armor
15088;2;Wicked Leather Belt
252479;2;Wicked Leather Boots
15084;2;Wicked Leather Bracers
15083;2;Wicked Leather Gauntlets
15086;2;Wicked Leather Headband
15087;2;Wicked Leather Pants
252556;2;Wicked Leather Shoulders
7943;2;Wicked Mithril Blade
249876;1;Wicked Smoothie
920;2;Wicked Spiked Mace
15327;1;Wicked Throwing Dagger
15217;2;Widow Blade
4091;3;Widowmaker
17021;1;Wild Berries
3771;1;Wild Hog Shank
279258;1;Wild Leather Armor Kit
8213;2;Wild Leather Boots
8215;2;Wild Leather Cloak
8214;2;Wild Leather Helmet
8212;2;Wild Leather Leggings
8210;2;Wild Leather Shoulders
8211;2;Wild Leather Vest
16169;1;Wild Ricecake
3355;1;Wild Steelbloom
17026;1;Wild Thornroot
284105;2;Wildhammer Soldier's Spaulders
16716;3;Wildheart Belt
16714;3;Wildheart Bracers
16717;3;Wildheart Gloves
273901;4;Wildstalker's Gauntlets
273903;4;Wildstalker's Greaves
273900;4;Wildstalker's Legguards
273902;4;Wildstalker's Spaulders
12624;3;Wildthorn Mail
8153;1;Wildvine
9144;1;Wildvine Potion
6539;2;Willow Belt
6537;2;Willow Boots
6543;2;Willow Bracers
7554;2;Willow Branch
6542;2;Willow Cape
6541;2;Willow Gloves
6540;2;Willow Pants
6538;2;Willow Robe
6536;2;Willow Vest
13260;3;Wind Dancer Boots
14432;2;Windchaser Amice
14435;2;Windchaser Cinch
14430;2;Windchaser Cloak
14436;2;Windchaser Coronet
14429;2;Windchaser Cuffs
14428;2;Windchaser Footpads
14431;2;Windchaser Handguards
15965;2;Windchaser Orb
14434;2;Windchaser Robes
14433;2;Windchaser Woolies
14427;2;Windchaser Wraps
13130;3;Windrunner Legguards
284866;2;Windserpent Scaled Cloak
7757;3;Windweaver Staff
13121;3;Wing of the Whelpling
13112;3;Winged Helm
22324;1;Winter Kimchi
10623;3;Winter's Bite
12820;1;Winterfall Firewater
284266;2;Wintersaber Hide Lined Gloves
3819;1;Wintersbite
19047;3;Wisdom of the Timbermaw
4786;2;Wise Man's Belt
3322;1;Wispy Cloak
9482;3;Witch Doctor's Cane
13051;3;Witchfury
1484;3;Witching Stave
284063;2;Witherbark Hatecleaver
1411;0;Withered Staff
284046;2;Witherheart's Stabber
20750;1;Wizard Oil
4827;2;Wizard's Belt
15280;2;Wizard's Hand
14132;2;Wizardweave Leggings
14128;2;Wizardweave Robe
14130;2;Wizardweave Turban
11846;1;Wizbang's Special Brew
4794;2;Wolf Bracers
15369;2;Wolf Rider's Belt
15370;2;Wolf Rider's Boots
15371;2;Wolf Rider's Cloak
15372;2;Wolf Rider's Gloves
15373;2;Wolf Rider's Headgear
15374;2;Wolf Rider's Leggings
15376;2;Wolf Rider's Padded Armor
15375;2;Wolf Rider's Shoulder Pads
15377;2;Wolf Rider's Wristbands
1978;3;Wolfclaw Gloves
13110;3;Wolffear Harness
5754;2;Wolfpack Medallion
13101;3;Wolfrunner Shoes
8345;3;Wolfshead Helm
3189;1;Wood Chopper
11027;1;Wood Frog Box
2214;0;Wooden Buckler
2493;1;Wooden Mallet
1820;0;Wooden Maul
2215;0;Wooden Shield
4399;1;Wooden Stock
1945;2;Woodworking Gloves
3530;1;Wool Bandage
2592;1;Wool Cloth
4240;1;Woolen Bag
2583;2;Woolen Boots
2584;1;Woolen Cape
253667;1;Woolen Reagent Bag
255720;1;Woolen Tourniquet
23055;1;Word of Thawing
3148;0;Work Shirt
18660;2;World Enlarger
37;1;Worn Axe
12282;1;Worn Battleaxe
1733;0;Worn Cloak
2092;1;Worn Dagger
8165;1;Worn Dragonscale
1516;0;Worn Hatchet
2376;1;Worn Heater Shield
1421;0;Worn Hide Cloak
16883;1;Worn Junkbox
2213;0;Worn Large Shield
1418;0;Worn Leather Belt
1419;0;Worn Leather Boots
1420;0;Worn Leather Bracers
1422;0;Worn Leather Gloves
1423;0;Worn Leather Pants
1425;0;Worn Leather Vest
36;1;Worn Mace
1730;0;Worn Mail Belt
1731;0;Worn Mail Boots
1732;0;Worn Mail Bracers
1734;0;Worn Mail Gloves
1735;0;Worn Mail Pants
1737;0;Worn Mail Vest
9398;2;Worn Running Boots
18225;0;Worn Running Shoes
2504;1;Worn Shortbow
25;1;Worn Shortsword
6447;1;Worn Turtle Shell Shield
2362;0;Worn Wooden Shield
10918;1;Wound Poison
10920;1;Wound Poison II
10921;1;Wound Poison III
10922;1;Wound Poison IV
3606;1;Woven Belt
2367;1;Woven Boots
3607;1;Woven Bracers
2369;1;Woven Gloves
2366;1;Woven Pants
2364;1;Woven Vest
15329;2;Wrangler's Belt
15330;2;Wrangler's Boots
15332;2;Wrangler's Buckler
15333;2;Wrangler's Cloak
15334;2;Wrangler's Gloves
15336;2;Wrangler's Leggings
15338;2;Wrangler's Mantle
15337;2;Wrangler's Wraps
15331;2;Wrangler's Wristbands
13367;0;Wrapped Gift
5015;1;Wrapped Item (PT)
21831;1;Wrappered Gift
5014;1;Wrapping Paper (PT)
23092;3;Wristguards of Undead Slaying
23093;3;Wristwraps of Undead Slaying
13066;3;Wyrmslayer Spaulders
5752;2;Wyvern Tailspike
282631;2;Xorothian Footwraps
4341;1;Yellow Dye
11188;1;Yellow Power Crystal
21578;1;Yellow Rocket Cluster
9315;1;Yellow Rose Firework
17965;2;Yellow Sack of Gems
285047;2;Yeti Hide Stompers
13012;3;Yorgen Bracers
13033;3;Zealot Blade
18677;2;Zephyr Cloak
7974;1;Zesty Clam Meat
11967;2;Zircon Band
20258;3;Zulian Ceremonial Staff
19921;3;Zulian Hacker
2529;1;Zweihander
]==]

-- Itens que viraram "vinculados ao pegar" nos hotfixes do Forever (nov-dez/2026):
-- não dá para trocar nem pedir, então ficam fora das sugestões dos Pedidos.
GPS.ITENS_PRESOS = {
    [15741] = true, -- Pattern: Stormshroud Pants (8/dez)
    [18652] = true, -- Schematic: Gyrofreeze Ice Reflector (8/dez)
    [5530] = true,  -- Blinding Powder (25/nov, temporário)
    -- venenos de Rogue (25/nov, temporário)
    [3775] = true, [3776] = true,
    [2892] = true, [2893] = true, [8984] = true, [8985] = true, [20844] = true,
    [6947] = true, [6949] = true, [6950] = true, [8926] = true, [8927] = true, [8928] = true,
    [5237] = true, [6951] = true, [9186] = true,
    [10918] = true, [10920] = true, [10921] = true, [10922] = true,
}
