# Guia de Itens da Sodoma (v1.41.0) - WoW Forever

Inclui o GPS de Profissão 1-300.

O addon tem duas partes:
- **Guia de Itens da Sodoma:** o que guardar, vender no leilão ou vender no vendedor, todos os dias. É o que abre ao clicar no botão do addon.
- **GPS de Profissão:** guia do 1 ao 300 das suas profissões. Abre pelo botão destacado no topo do Guia de Itens, com o botão direito no botão do addon, ou com `/gps profissao`.

O GPS **detecta sozinho** as profissões que o personagem já tem (até 2 primárias e 2 secundárias) e começa o guia do seu nível. Ao aprender uma profissão nova, ela entra sozinha também. Para escolher outras, use as Configurações.

Guia de profissões 1-300 em português. Ele aparece como um painel de missões ao lado da tela.

## Instalação
1. Feche o WoW.
2. Copie a pasta `GPSProfissao` para `World of Warcraft\_forever_\Interface\AddOns\`.
   O arquivo `GPSProfissao.toc` tem que ficar direto dentro de `AddOns\GPSProfissao\`.
3. Abra o jogo e ative "GPS de Profissão" no botão AddOns da tela de personagens.

## Comandos
- `/gps`: mostra ou esconde o painel de missões
- `/gps vender`: abre a janela "Vender hoje"
- `/gps scan`: escaneia a Casa de Leilões (ela precisa estar aberta)
- `/gps itens`: abre o guia de itens (`/gps item nome` já pesquisa)
- `/gps intervalo 60`: minutos entre avisos do mesmo item
- `/gps rede` e `/gps sincronizar`: rede de preços com guilda e amigos
- `/gps bloquear Nome` / `/gps desbloquear Nome`: ignora os dados de um jogador
- `/gps aviso`: mostra de novo o aviso da rede aberta
- `/gps config`: abre as configurações
- `/gps abas`: abas embaixo da janela (como na Casa de Leilões) ou em cima; depois `/reload`
- `/gps profissoes`: troca as 2 profissões do guia
- `/gps diag`: mostra por que um ponto não aparece no mapa
- `/gps compartilhar`: liga ou desliga a troca de pontos com guilda e grupo
- `/gps pinos`: liga ou desliga os treinadores no mapa-múndi
- `/gps pontos`: mostra quantos locais o addon já conhece
- `/gps reset`: devolve o painel e o ícone para a posição padrão

## Primeira vez com o personagem
Na primeira vez que você entra com um personagem, aparece a tela **"Escolha suas 2 profissões"**. O painel mostra só essas duas, em abas. Para trocar, use a engrenagem do painel ou `/gps profissoes`.

## Guardar ou vender?
Quando você saqueia um item de profissão, aparece um aviso ao lado da tela:
- **GUARDE (verde):** uma das suas 2 profissões vai usar o item, direto ou depois de fundir (ex.: minério de estanho vira barra de bronze para a Ferraria). O aviso mostra quanto você precisa e quanto já tem.
- **LEILÃO (dourado):** suas profissões não usam, e no leilão rende bem mais do que no vendedor.
- **VENDEDOR (cinza):** item cinza, ou o leilão paga quase o mesmo que o vendedor.
- **SEM PREÇO (azul):** suas profissões não usam e ainda não há scan do leilão.

Ao passar o mouse sobre um material na bolsa, o tooltip ganha um bloco **GPS de Profissão** com o conselho, o **próximo passo** (ex.: "Fundir em Barra de Estanho, depois em Barra de Bronze, para usar em Perneiras de Bronze"), até quantos guardar, os preços e quem usa o item. Cada aviso mostra o tipo do item, quantos você tem, até quantos guardar, quantos pode vender, os preços no leilão e no vendedor, quanto vale o saque e em que missão o item é usado. **Clique no aviso para pausar o tempo** e leia com calma. Clique de novo para continuar. Arraste para mudar o lugar e use o botão direito ou o X para fechar. Os avisos acompanham o tema e o tamanho escolhidos nas Configurações. Dá para desligar nas Configurações. Para testar sem saquear: `/gps teste 2771`.

**Intervalo:** o aviso de um mesmo item aparece no máximo uma vez por hora, mesmo depois de /reload. Se o aviso ainda estiver na tela, a nova quantidade é somada nele. Para mudar o intervalo: `/gps intervalo 30` (em minutos; 0 = sem intervalo).

## Guia de Itens da Sodoma (botão do addon, lupa no painel ou /gps)
No topo fica o **resumo do dia**: quantos materiais da bolsa guardar, quantos vender no leilão (e quanto rendem) e quantos vender no vendedor. Ao lado fica o botão destacado **GPS de Profissão**.

Funciona como a Casa de Leilões:
- **Barra de busca:** digite o nome (português ou inglês, com ou sem acento) e aperte **Enter** ou **Pesquisar**. **Limpar** apaga a busca.
- **Filtros:** "Só o que tenho" e "Só das minhas rotas".
- **Categorias à esquerda:** Todos, Tecido, Couro e pele, Metal e Pedra, Erva, Elemental, Encantamento, Gema, Alquimia e Outros.
- **Tabela de resultados:** colunas Item, Você tem, Leilão (cada), Vendedor e Conselho. Clique no título de uma coluna para ordenar (de novo para inverter). Role com a roda do mouse. Preços estimados pela média aparecem com `~` azul.
- **Ficha embaixo:** clique num item para ver quanto guardar e vender, os preços, a média de 14 dias, a tendência, onde vender, quem usa, em que missão entra e onde conseguir.
- **Shift+clique** num item da bolsa, do banco ou do chat pesquisa na hora.

Materiais de todas as profissões aparecem, mesmo as que você não escolheu, além de qualquer material da sua bolsa ou do último scan do leilão.

## Pedidos e conversa (só dentro do addon)
- Botão "Pedidos" no Guia, ou /gps pedidos e /gps chat.
- **Meus pedidos:** comece a digitar o item e escolha na lista (todos os itens negociáveis do jogo; várias palavras em qualquer ordem, nomes em português do Guia também; setas e Enter). O preço do leilão já vem sugerido. Ou Shift + clique num item, quantidade, quanto paga (prata cada, 0 = a combinar) e um recado. O pedido aparece para a guilda e os amigos que usam o addon, vale 24 h e é reanunciado a cada 10 min.
- **Pedidos:** lista dos pedidos abertos; os que você pode atender vêm primeiro ("você tem 12"). Abra uma caixa de correio e clique em "Enviar": o addon preenche o destinatário e o assunto, anexa os itens e põe cobrança na entrega se o pedido tiver preço. Você confere e clica em Enviar.
- Quem pediu vê "Fulano vai mandar 10".
- **Conversa:** chat só de quem usa o addon. Nada vai para o chat do jogo.
- Discreto: uma bolinha verde no botão do addon quando chega um pedido que você pode atender.
- Só guilda e amigos (o canal aberto não recebe pedidos nem conversa).

## Abas do Guia
- Em cima da janela, presas na borda de cima (como na Casa de Leilões): **Itens | Vender agora | Fazer hoje | Pedidos | Gráfico | GPS de Profissão**.
- Cada aba mostra a sua parte dentro da mesma janela; os números verdes nas abas dizem quantos itens dão lucro, quantas receitas valem a pena hoje e quantos pedidos você pode atender.
- A aba GPS abre o painel do GPS de Profissão ao lado da tela.
- Configurações: botão de engrenagem vermelho no título do Guia, ao lado do X. O painel do GPS ficou sem engrenagem e sem o botão de scan (o scan fica no painel da Casa de Leilões).
- Coluna nova na tabela de itens: **Lucro (-5%)**, o que você recebe no leilão por unidade já sem a taxa. Verde quando passa do vendedor. A ficha mostra quanto a mais que no vendedor.

## Alquimia no GPS de Profissão
- Rota de Alquimia 1-300 do WoW Forever (guia do Wowhead): elixires e poções de mana, porque no Forever as poções de cura foram para Primeiros Socorros.
- 1-12 Elixir of Minor Force, 12-55 Elixir of Minor Defense, 55-65 Minor Mana Potion, 65-90 Elixir of Minor Fortitude, 90-160 Elixir of Wisdom e Lesser Mana Potion, 160-195 Mana Potion, 195-205 Elixir of Agility, 205-240 Greater Mana Potion (com a Philosopher's Stone em 225), 240-260 Draught of Detect Undead, 260-270 Superior Mana Potion, 270-300 Major Discolored Healing Potion.
- Treinadores com coordenadas da base do Forever; vendedores das receitas especiais nas dicas.

## Receitas com recarga
- Transmutações (essências, Arcanite, Ferro em Ouro, Mithril em Truesilver), Mooncloth e Cured Rugged Hide são marcadas "1x/dia" ou "1x/N dias". O addon também descobre sozinho qualquer receita "Transmute" ou que o jogo mostre em recarga, e aprende o tempo.
- No "Fazer hoje", essas receitas sugerem só 1 e, se ainda estiverem em recarga, mostram "em 5h". O tooltip diz quando fica pronta.

## Onde farmar
- Aba "Onde farmar" no Guia (ou /gps farm): os monstros comuns (não elite) do mundo aberto que rendem mais ouro hoje com os materiais negociáveis que derrubam (pano, carne, elementais...).
- Valor a cada 100 abates e por hora (uns 90 monstros/h), com os 3 melhores drops, nível e zona. Botão "Ir" marca no mapa.
- Junta os dados do jogo (1.341 monstros com chances de drop), os preços do leilão de agora (seus, da guilda e da rede) e o que você e a guilda saqueiam de verdade: depois de 15 abates vistos, as chances reais substituem as do jogo (marcado com * verde).
- "Só no meu nível" mostra monstros de até 10 níveis abaixo e 2 acima de você.

## Quantos vendem por hora
- O jogo não mostra as vendas do leilão, então o addon compara dois scans seguidos (15 min a 6 h de diferença): anúncio que sumiu antes de poder expirar conta como vendido.
- Não conta: anúncios que podiam ter expirado no intervalo, trocas de preço (mesmo vendedor repondo a mesma quantidade) e anúncios muito caros (mais de 1,5x o preço justo), que quase sempre são cancelados.
- A média acompanha o mercado e melhora a cada scan.
- **Fazer hoje:** "Faça até" passa a ser o que dá para vender em ~1 dia (metade das vendas, porque você divide com os outros vendedores). Item que quase não vende sai do "lucro certo". Coluna "À venda / vende" e lucro do lote no tooltip.
- **Vender agora:** avisa quando você tem mais do que vende em um dia ("venda aos poucos").
- Tooltip, ficha e gráfico mostram "Vende: ~3 por hora". Na janela "Criar para vender" há a coluna "Vende" para todas as receitas.

## Gráfico de preços
- Botão "Gráfico de preço" na ficha do Guia, ou /gps grafico [item] (com autocompletar).
- Três vistas: **por hora do dia** (preço médio em cada hora), **7 dias** e **30 dias**. Linha verde quando sobe, vermelha quando desce; passe o mouse nos pontos.
- Dicas: melhor hora para vender e para comprar, variação da semana e do mês, item em alta.
- O tooltip dos materiais mostra "Melhor hora: vender às 20h (+12%), comprar às 6h (-9%)" quando há dados.
- O histórico agora guarda 30 dias e um perfil por hora (que esquece aos poucos os dados antigos). Quanto mais scans em horários diferentes (seus e da guilda), melhor.

## Fazer e vender hoje
- Botão "Fazer hoje" no topo do Guia (ou /gps hoje): receitas das SUAS profissões em que comprar os materiais e vender o produto no leilão dá lucro agora.
- Só entra com tudo de scan recente: materiais pelo preço médio das 20 unidades mais baratas (o que você paga de verdade) ou pelo vendedor, produto pelo anúncio mais barato menos 1 cobre, já sem a taxa de 5% e o depósito. Pelo menos 5 prata de lucro por criação e 10% de margem. Não entra produto com preço 25% abaixo do normal.
- Mostra quantos estão à venda e quantas fazer sem derrubar o preço (até 1/3 do que já está à venda).
- Depois do seu scan, uma linha no chat avisa as receitas novas que valem a pena no dia.
- Receitas da sua profissão que você ainda não sabe aparecem como "(não sabe)": vale a pena aprender.

## Criar para vender (mercado das profissões)
- Abra a janela da sua profissão (Alquimia, Ferraria, Alfaiataria, Couraria, Engenharia, Culinária, Primeiros Socorros ou Fundição) uma vez: o addon lê todas as receitas que você sabe e passa para a guilda e os amigos. Quem não tem a profissão também passa a ver o mercado dela.
- Janela "Criar para vender" (botão no Guia, botão "Lucro" na janela da profissão ou /gps criar):
  - Custo: comprar os materiais agora (o mais barato entre vendedor e leilão).
  - Vende por: leilão já sem a taxa de 5% e o depósito, ou vendedor (o que pagar mais).
  - Lucro, margem e quantas você consegue fazer com o que tem na bolsa e no banco.
  - Filtros por profissão e "só as que eu sei". Cor laranja/amarela = ainda dá ponto de skill.
  - Seta = produto em alta no leilão. "~" = preço estimado (faça um scan para ter certeza).
  - Passe o mouse para ver cada material, de onde vem o preço e quanto você tem.
- No Guia de Itens, as poções e comidas aparecem nas categorias Alquimia e Culinária; os outros produtos em "Criações", com custo e lucro na ficha.
- Encantamento não entra (os encantos não viram item).

## Vender hoje: só lucro
No topo do Guia de Itens tem o botão **Vender agora**, que mostra quantos itens dão lucro e quanto rendem, e abre a lista.

Um item só entra na lista se passar por todas estas regras:
- Preço de um scan de até 8 horas (média, Auctionator ou scan antigo não valem).
- Conta com o anúncio mais barato de agora menos 1 cobre, para vender de verdade.
- Já tirando os 5% do leilão e o depósito (estimado alto, caso não venda), rende mais do que vender no vendedor.
- Rende mais do que o item custa no vendedor ou do que você pagou nele.
- Não está 25% ou mais abaixo do preço normal (não vende na baixa).
- O que as suas rotas usam fica guardado. Itens cinza vão para o vendedor.
Os itens que ficaram de fora aparecem no rodapé com o motivo.

## De onde veio cada item (dropado ou comprado)
- O addon anota a origem de tudo que entra: dropado de monstro, criado por você, recompensa ou comprado no vendedor (com o preço pago).
- Dropado, criado e recompensa não custaram nada: no "Vender hoje" aparecem como "você ganha X (não custou nada)".
- Comprado só entra se o leilão pagar mais do que você pagou; senão vai para "fora da lista" com o motivo.
- Se você tem dos dois tipos (ex.: 5 dropados e 20 comprados), a lista sugere vender só os dropados.
- O que as rotas de profissão usam sai primeiro dos comprados.
- Quando você usa ou vende parte, o addon desconta das origens na mesma proporção.
- Itens que você já tinha antes desta versão ficam "sem origem conhecida": se o vendedor vende esse item, só entram se o leilão pagar mais do que o vendedor cobra.
- O tooltip mostra "Seus: 5 dropados, 20 comprados (7s 20c cada)".

## Conhecimento da rede para o "Vender agora"
- Quando você ou alguém da rede saqueia um monstro, o addon aprende que aquele item é drop e compartilha.
- Quando alguém da rede abre um vendedor, os preços dele vão para todos. Da rede, vale sempre o preço mais alto (mais seguro).
- De quem não é da guilda/amigos, só vale quando 2 pessoas dizem a mesma coisa.
- Compras no leilão são anotadas com o preço pago (contam quando você pega o item no correio).
- Itens que você cria "custam" o que os materiais valiam: só entram se o leilão pagar mais do que isso.
- Itens sem origem conhecida só entram se forem drop/coleta conhecido, ou se o leilão pagar mais do que o vendedor cobra. Senão ficam de fora ("pode ter sido comprado no leilão").
- "Comprar no vendedor e revender" saiu da janela (depende de alguém comprar) e virou o comando /gps revender.

## Em alta no leilão
- Depois de cada scan, o addon compara o preço de agora com o preço normal dos dias anteriores.
- Se um item que você tem (bolsa ou banco) está 30% ou mais acima do normal, abre a janela "Em alta no leilão" com quantos você tem, o preço de agora, o normal e quanto ganha a mais.
- No "Vender hoje" esses itens vêm primeiro, com seta e porcentagem. O tooltip e a ficha do Guia também mostram.
- Avisa no máximo uma vez por item por dia. /gps alta abre a lista quando quiser.
- Precisa de pelo menos 3 dias com scan para saber o que é "normal". O que as suas rotas usam não entra.

## Alertas da rede (discretos)
- Quando alguém da rede escaneia e acha um item 50% ou mais acima do normal (e pelo menos 1 prata a mais), o addon avisa os outros.
- Você recebe só uma linha no chat com o item clicável e "(você tem X)" se tiver. Nada aparece no meio da tela.
- Se for um item que você tem, aparece uma bolinha amarela no botão do addon. O tooltip do botão lista os alertas das últimas 8 h.
- O alerta é conferido com o seu próprio histórico. Sem histórico, só vale se vier da guilda ou de amigos. Só alertas da sua facção.
- Um aviso por item por dia. A janela "Em alta" só abre depois do SEU scan.

## Pontos sorteados no mapa (minérios e ervas)
- Em muitos lugares o jogo sorteia o que nasce: o mesmo ponto pode virar Tin, Silver, Iron, Gold ou Mithril (em Stranglethorn, por exemplo).
- Esses pontos aparecem um pouco mais apagados e o tooltip diz "Aqui pode nascer: ...". Confira o nome no minimapa.
- Os pontos que são só do item da missão vêm primeiro no mapa e no "Me leve lá".
- Com o Questie instalado, os pontos vêm da base do WoW Forever dele; sem ele, da base embutida (CMaNGOS), agora com os pontos sorteados.
- Heavy Thorium Vein (Mount Hyjal): desde a 1.40.0 os pontos vêm do QuestieDB, se ele estiver instalado. O addon também aprende o ponto quando alguém da rede minera um.
- Treinadores e NPCs das missões conferidos com a base do Forever (3 coordenadas corrigidas). Zonas de Tório corrigidas (Swamp of Sorrows não tem Tório).

## Encaixar no OneForAll
- **Encaixar:** Shift + clique no botão do addon. Também dá para arrastar e soltar em cima do OneForAll (ou do minimapa), ou usar /gps encaixar.
- **Desencaixar:** Shift + clique no ícone encaixado, ou /gps desencaixar. O botão volta perto do mouse.
- Encaixado, ele vira um botão de minimapa padrão (LibDBIcon, que vem junto com o addon), com o ícone e o nome certos na barra do OneForAll.
- Clique abre o Guia, botão direito abre o GPS, igual ao botão solto. O encaixe fica salvo.
- O botão sempre aparece: se não estiver encaixado nem visível na tela, volta sozinho para o meio da tela. Perdeu o botão? /gps botao.

## Preço de compra (lucro ou prejuízo)
- Toda vez que você abre um vendedor, o addon aprende quanto ele cobra por cada item.
- Também lembra quanto você pagou nas suas compras no vendedor.
- No "Vender hoje", itens que o vendedor vende mostram o custo e se o leilão dá lucro ou prejuízo. Se você comprou e o leilão paga menos do que custou, ele não sugere vender.
- No fim do "Vender hoje" aparecem até 3 itens que vale comprar no vendedor e revender no leilão (25% de lucro ou mais).
- O tooltip mostra "Vendedor cobra" ou "Você pagou" e quanto o leilão daria.

## Onde conseguir
- Ao passar o mouse num material, aparecem até 3 NPCs que derrubam o item, com nível, zona e chance de drop (dados do CMaNGOS).
- Minérios e ervas mostram que vêm de coleta, com os pontos no mapa do GPS.
- A ficha do Guia também mostra essas fontes em "Onde conseguir".

## Painel de scan na Casa de Leilões
- Ao abrir a Casa de Leilões, aparece um painel ao lado dela com o botão **ESCANEAR AGORA**.
- Mostra quando foi o último scan, quantos itens têm preço, barra de progresso e a contagem regressiva de 15 minutos até o próximo scan completo.
- O botão pisca quando os preços estão com mais de 8 horas.
- Atalhos para "Vender hoje" e para o Guia. Feche no X; ele volta na próxima vez que abrir o leilão.

## Bolsa, banco e dinheiro da rota
- Toda vez que você abre o banco, o addon guarda o que tem lá (fica salvo entre sessões).
- A rota, o Guia de Itens e os avisos contam bolsa + banco. Nos objetivos aparece "(3 no banco)" quando parte do material está guardada.
- O painel mostra quanto custa comprar o que falta para terminar a profissão e compara com o seu ouro. Minério conta como barra.
- Se faltar ouro, ele diz quanto você junta vendendo o que sobra (inclusive o que está no banco) e mostra o botão **O que vender**.
- "Vender hoje" mostra bolsa e banco, marca o que está no banco e nunca sugere vender o que as suas rotas ainda vão usar. Itens cinza entram como "vendedor".
- O custo não inclui o treino nos treinadores.

## Rede de preços (guilda e amigos)
- Quando alguém da sua **guilda** ou da sua **lista de amigos** que usa o GPS escaneia o leilão, os preços dos materiais de profissão chegam para você, e os seus chegam para eles.
- Ao entrar no jogo, o GPS pergunta aos que estão online se eles têm preços mais novos e recebe o que faltar.
- Vale sempre o scan mais recente. O Guia de itens mostra quem fez o scan ("scan há 12 min, por Fulano").
- Só aceita mensagens de membros da guilda e de amigos, da mesma facção, e descarta valores absurdos.
- Funciona entre jogadores do mesmo servidor e da mesma facção que estejam online.
- Os pontos de coleta também são trocados com os amigos, além da guilda e do grupo.
- **Quem está online:** uma bolinha verde com um número no botão do GPS e o texto "• 3 online" no painel mostram quantos amigos e membros da guilda estão com o GPS agora. Passe o mouse para ver os nomes. A lista se atualiza sozinha quando alguém entra ou sai. Também dá para ver com `/gps online`.
- `/gps rede` mostra o status e `/gps sincronizar` pede preços novos na hora. Dá para desligar nas Configurações.

## Rede aberta do servidor (grupo oculto)
Na primeira vez, o GPS mostra um aviso: ao usar o addon, você entra num **canal de chat invisível** com todos que usam o GPS no seu servidor. Por ele são trocados os preços do leilão, os pontos de coleta e quem está online. Só vão o nome do personagem, os preços e as coordenadas. Você pode escolher **Participar** ou **Só guilda e amigos**, e mudar depois nas Configurações.

**Pedido a todos:** não altere o addon nem envie preços falsos. A rede só funciona se todo mundo jogar limpo.

Proteções:
- **Consenso:** preço de um estranho só vale se outro jogador confirmar um valor parecido (até 25% de diferença), ou se bater com um preço seu de menos de 24 h.
- Guilda e amigos continuam sendo de confiança.
- Quem manda mensagens demais é ignorado por 10 minutos.
- `/gps bloquear Nome` ignora de vez os dados de um jogador, e `/gps desbloquear Nome` desfaz.
- O canal fica escondido do chat. Se ele estiver ocupado ou com senha, o GPS tenta outro.
- Limite do WoW: no máximo 10 canais por personagem.

## Preço justo
O scan não usa mais o menor anúncio. Usa a média das unidades mais baratas que somam 15% do que está à venda, então um anúncio absurdo (1 unidade por 1 cobre, por exemplo) não distorce o preço.

## Histórico e média de preços
- Todo scan (o seu ou um recebido da guilda, dos amigos ou da rede) fica registrado por dia no histórico dos materiais de profissão. O histórico guarda os últimos 14 dias.
- **Scan recente (menos de 8 h):** o preço aparece normal, ex.: `8s 40c`.
- **Sem scan recente:** o GPS usa sozinho a média do histórico e avisa com `~` e um rótulo azul, ex.: `~8s 10c (média de 5 dias)`. Isso vale para o painel, o Guia de itens, os avisos de saque, o tooltip e a janela "Vender hoje".
- A média usa a mediana das médias de cada dia, então um dia com preço estranho não distorce o resultado.
- O Guia de itens mostra também a **média de 14 dias** e a **tendência** (subindo, caindo ou estável) quando há pelo menos 3 dias com scan.

## Auctionator (opcional)
Se você usa o Auctionator, o GPS aproveita o preço dele enquanto não tiver um scan próprio. Esse preço aparece com `~` e "(Auctionator)".

## Tamanho dos dados
O addon não cresce sem parar. Uma limpeza roda ao entrar no jogo e depois de cada scan:
- **Preços:** fica só o último de cada item. Itens que não são de profissão saem depois de 7 dias sem scan, e materiais de profissão depois de 30 dias.
- **Histórico:** só os últimos 14 dias e só dos materiais de profissão (um número por dia).
- **Pontos aprendidos:** no máximo 300 por zona em cada profissão. Quando passa disso, ficam os mais coletados.
- **Intervalo dos avisos:** lembra só do último dia.

`/gps dados` mostra quanto o addon está guardando.

## Configurações (engrenagem do painel ou /gps config)
- **Tamanho do painel**, **tamanho do botão** e **opacidade do fundo**.
- **Temas:** Aliança (padrão: azul real com dourado), Noite Azul, Forja, Floresta, Arcano, Pergaminho e Gelo. Todas as janelas e os avisos têm cantos arredondados, com a mesma borda das tooltips do WoW.
- **Cor de fundo personalizada** (com "Cor do tema" para voltar ao original).
- Ligar ou desligar os treinadores no mapa-múndi e a troca de pontos com amigos.
- Trocar as profissões e restaurar o padrão.

## Botão do GPS
- Um botão redondo pequeno (pino de GPS com picareta e martelo) aparece sempre que o jogo abre ou você dá /reload.
- Arraste o botão para onde quiser. A posição fica salva.
- Clique para abrir ou fechar o painel. O botão direito abre "Vender hoje".
- `/gps tamanho 1.3` deixa o botão maior, e `/gps tamanho 0.8` deixa menor.

## Profissões
- **Primárias:** Mineração, Herborismo e Ferraria (1-300).
- **Secundárias:** Culinária e Primeiros Socorros (1-300).

O painel tem 4 abas: 2 primárias e 2 secundárias. Na escolha de profissões há uma seção para cada tipo. Uma aba vazia mostra "+ escolher".

## Missões e livros que liberam ranks
Algumas profissões não sobem de rank só no treinador:
- **Primeiros Socorros:** Especialista pelo livro "Expert First Aid - Under Wraps" (Deneb Walker, Planalto Arathi) e Artesão pela missão **Triage** (Theramore).
- **Culinária:** Especialista pelo Expert Cookbook (Shandrina, Vale Gris) e Artesão pela missão **Clamlette Surprise** (Gadgetzan).

Quando a rota chega nesse ponto, o cartão mostra o botão **Guia da missão** (ou **Guia do livro**). Ele abre uma janela com:
- os requisitos, marcados em verde quando você já tem;
- quem dá a missão ou vende o livro, com botão de mapa;
- a missão anterior, se houver;
- os itens a entregar, com quantos você já tem e onde conseguir;
- o passo a passo;
- dicas para facilitar (ex.: macro para a Triage).

O "Me leve lá" leva até esse NPC, e os itens da missão aparecem como GUARDE nos avisos e no Guia de itens.

## Mapinha do guia de profissão
- Fica no GPS de Profissão, na missão de coletar. Mostra a zona inteira e detalhada, mesmo as partes que você ainda não explorou.
- **Pontos:** onde o minério ou a erva nasce. São fixos. Prata, Ouro e Veraprata nascem nos mesmos lugares do minério principal.
- **Linha dourada:** uma volta sugerida passando pelos pontos (só nos minérios).
- **Próximo ponto:** marca o ponto mais perto de você; clicando de novo, segue a volta. "Me leve lá" faz o mesmo quando você já está na zona.
- Roda do mouse dá zoom, arrastar move, clicar num ponto marca o destino nele.
- No mapa-múndi (tecla M) ficam só os treinadores, quando a missão é treinar, e o destino marcado.

### De onde vêm os pontos
- **Minérios:** posições vistas no WoW Forever (Wowhead e QuestieDB).
- **Ervas e Ferro Negro:** QuestieDB, se estiver instalado, ou o banco embutido (dados do Classic).
- **Aprendizado:** cada coleta continua salva e trocada com a guilda e o grupo (`/gps compartilhar` desliga), mas não aparece mais como ponto novo no mapinha.

## O que já funciona
- Lê a sua skill de Mineração e Ferraria e começa o guia de onde você está (ex.: skill 100 → missão de 65-125), pulando as missões que já ficaram para trás.
- Mostra objetivos com o que você tem na bolsa, quantos crafts faltam e o custo do que falta comprar.
- Anuncia "Missão concluída" com som e passa para a próxima missão.
- O botão "Me leve lá" marca o local no mapa (waypoint). Se a missão tiver mais de um local, cada clique vai para o próximo.
- Faz o scan completo da Casa de Leilões e salva o menor preço de cada item.
- "Vender hoje" mostra os itens da bolsa que rendem mais no leilão do que no vendedor, já descontando a taxa de 5% do leilão.

## Testes a fazer no jogo (versão 0.1)
- [ ] O addon carrega sem erro (instale o BugSack para ver os erros)
- [ ] O cabeçalho mostra a skill certa (ex.: "Mineração 87/150")
- [ ] O número de interface: `/dump select(4, GetBuildInfo())` precisa dar 16001
- [ ] "Me leve lá" marca o ponto certo. Os IDs de mapa vieram do Classic e podem ser diferentes no Forever.
- [ ] Os nomes dos itens aparecem em português. Eles vêm do próprio jogo pelo ID do item.
- [ ] O scan termina e mostra "scan concluído: N itens"
- [ ] As receitas e faixas de Ferraria batem com o Forever. Anote as diferenças.

## Arquivos
- `Core.lua`: leitura de skill, etapas, waypoints, eventos e comandos
- `Dados\*.lua`: as rotas. Para adicionar uma profissão, crie um arquivo novo aqui e coloque-o no .toc.
- `Leilao.lua`: scan, preços e cálculo do "vender hoje"
- `Interface.lua`: painel de missões e janela de vendas

## Licença e créditos
- O GPS de Profissão é software livre sob a licença **GPLv3** (veja LICENSE.md).
- As posições de veios e ervas vêm do **CMaNGOS classic-db** (https://github.com/cmangos/classic-db), também GPLv3, um projeto educacional e sem fins lucrativos. Não use este addon para fins comerciais.
- Rotas e treinadores foram compilados de guias públicos do WoW Forever (timesaver.gg, icy-veins.com, rankedboost.com).
- World of Warcraft é marca registrada da Blizzard Entertainment. Este addon não tem ligação com a Blizzard.

## Bibliotecas incluídas
LibStub (domínio público), CallbackHandler-1.0, LibDataBroker-1.1 (domínio público) e LibDBIcon-1.0, dos seus autores, usadas sem alteração na pasta Libs.


## Novidades da 1.28.0
- Visual da Casa de Leilões do WoW Forever: tema novo "Casa de Leilões" (fundo grafite, moldura de metal, títulos dourados), padrão para quem não escolheu outro tema.
- Abas iguais às da Casa de Leilões (Comprar / Vender / Leilões): usam o próprio modelo de aba do jogo, embaixo da janela. `/gps abas` põe em cima.
- Cabeçalhos das tabelas (Itens, Fazer hoje, Onde farmar) no estilo da Casa de Leilões.
- Contadores nas abas aparecem como "Vender agora (3)".
- Cálculo: "Vender agora" compara o lucro já sem o depósito também para itens comprados, criados e sem origem (antes só comparava sem depósito com o preço do vendedor).
- Cálculo: depósito mínimo de 1 cobre por anúncio (regra do Forever) em vender, criar e revender.

## Novidades da 1.29.0
- Origem dos itens no correio: o que você anuncia no leilão guarda a origem (criado, dropado, comprado). Se expirar ou for cancelado e voltar pelo correio, a origem volta junto. Itens pegos no correio nunca mais contam como "dropados".
- Itens com "<Feito por Você>" contam como criados (custo = materiais da receita), corrigindo anotações antigas.
- Encalhe: o que voltou do leilão sem vender sai do "Vender agora" (até os scans mostrarem vendas) e do "Fazer hoje" por 3 dias.
- Fazer hoje: só mostra receitas que o seu personagem sabe (abra a janela de cada profissão uma vez). Sem dados de vendas, sugere no máximo 2.
- Mapa: o addon não abre mais o mapa sozinho e só marca o destino com o mapa fechado. Isso acaba com o aviso "bloqueado de uma ação disponível só para a interface da Blizzard" ao tirar o destino.

## Novidades da 1.29.1
- O Guia agora abre já com as abas na primeira vez (antes abria a tela antiga até você clicar numa aba).

## Novidades da 1.29.2
- Fazer hoje: a lista de receitas que você sabe começa do zero (abra a janela de cada profissão uma vez) e é refeita toda vez que você abre a profissão, sem filtro. Só aparecem receitas que o personagem sabe, das profissões que ele tem.

## Novidades da 1.30.0
- Fazer hoje: lê as receitas pela janela moderna (que diz se você aprendeu); a antiga só entra se a moderna não existir. A lista recomeça do zero de novo.
- Fazer hoje: no fim aparecem até 5 receitas que você ainda NÃO sabe e dariam lucro, com onde aprender (plano no leilão com preço, ou treinador) e em quantas criações o plano se paga.
- Na janela da profissão, o botão "Lucro" virou "Fazer hoje".
- `/gps receitas`: mostra as receitas que o addon acha que você sabe.

## Novidades da 1.31.0
- Guia de Itens mostra TUDO: todos os itens negociáveis do jogo (mais de 8 mil) e tudo que aparece no leilão, de todas as profissões, não só os das suas rotas.
- Categorias novas pelo tipo do item: Alquimia (todas as poções, elixires e frascos), Culinária, Armas, Armaduras, Receitas (planos, padrões...), além de tecido, couro, metal, erva, elemental, encantamento e gema.
- Tudo o que está na sua bolsa aparece no Guia.

## Novidades da 1.31.1
- Guia de Itens: só reagentes (materiais de profissão, reagentes e gemas de todas as profissões). Sem armas, armaduras, planos ou bolsas.
- Busca otimizada: catálogo montado uma vez, nomes e categorias guardados, quantidades lidas de uma tabela só, conselho completo só para itens com preço ou que você tem.

## Novidades da 1.31.2
- Pedidos: Shift + clique num item (bolsa, banco, chat, leilão, janela da profissão) com a janela de Pedidos aberta vai para "Meus pedidos", preenche o item e o preço do leilão e deixa o cursor na quantidade. (Antes o Guia "roubava" o clique.)

## Novidades da 1.31.3
- Primeira versão publicada automaticamente no CurseForge. A partir de agora, cada versão nova aparece para atualizar no app do CurseForge.
- Pedidos: Shift + clique num item com a janela de Pedidos aberta preenche o pedido (item, preço e quantidade).
- Guia de Itens: todos os reagentes de todas as profissões, com busca mais rápida.

## Novidades da 1.32.0
- "Vale mais": na dica do item e na ficha do Guia, o addon mostra quando um reagente rende mais transformado do que vendido cru. Exemplo: Coarse Stone virando Coarse Grinding Stone, com o valor por pedra, o valor cru e quanto a mais rende.
- A conta usa o que o produto rende no leilão (sem taxa e depósito) ou no vendedor, menos o custo dos outros materiais, dividido por quantos do reagente a receita usa. Só com preços de scan recente.
- Primeiro aparecem receitas que você sabe; se a melhor for uma que você não sabe, ele avisa.

## Novidades da 1.33.0
- Vender agora: quando um reagente vale mais transformado (ex.: Coarse Stone -> Coarse Grinding Stone), aparece uma linha verde "Criar": quantos criar, com quantos reagentes seus, quanto rende no leilão e quanto a mais do que vender cru.
- Passando o mouse na linha "Criar": quantas vezes criar, o que falta comprar (e onde), e o limite de quantidade pelo que o produto vende.
- Só entram receitas que você sabe, com preço de scan recente e sem recarga pendente. A quantidade é limitada a meio dia de vendas do produto (sem dados de vendas: até 5).
- O que sobra do reagente continua na lista para vender cru.
- Vender agora: entre todas as receitas que você sabe, escolhe a que rende MAIS no total (não só a de maior valor por unidade).
- Preços da rede: quem escaneia agora manda também o anúncio mais barato de cada item (antes só o preço justo). A venda segura de quem recebe fica igual à de quem escaneou. Quando chegam preços novos da guilda, o Vender agora e o Fazer hoje se refazem na hora.
- Aviso de versão nova: se alguém da guilda ou amigo estiver com uma versão mais nova, ao abrir o Guia aparece uma faixa verde discreta em cima da janela ("Versão nova X disponível, você tem Y"). Passando o mouse, mostra como atualizar pelo CurseForge; o X esconde até a próxima sessão. Também aparece na dica do botão do addon e numa linha no chat.
- Venda automática no vendedor: ao abrir um vendedor, o addon vende sozinho os reagentes da bolsa que rendem mais no vendedor do que no leilão (já sem taxa e depósito). Nunca vende o que as rotas usam, o que você comprou, o que vale mais transformado numa receita sua, nem itens em alta ou sem preço confiável. Mostra tudo numa linha no chat; errou, use a aba Recomprar. `/gps autovenda` liga/desliga.
- Ordens de artesão do Forever (Craftsman's Writ): a dica do item mostra o item pedido, a profissão que faz, o nível (Journeyman/Expert/Artisan), a reputação e a bolsinha que paga, quanto custa o item (comprar ou criar), e o conselho: COMPLETE (dá mais que vender), VENDA no leilão, ou COMPLETE se quer reputação (com o preço de cada 100 de reputação). Considera se você já está Exaltado com a facção. O Vender agora segue o mesmo conselho.
- Painel do leilão novo e compacto: o botão de scan virou o ícone do addon escrito "Sodoma", com status curto ao lado e uma barrinha fina que só aparece durante o scan ou a espera de 15 min.
- Gaveta "Para anunciar agora": embaixo do botão, o que está na sua bolsa e dá lucro no leilão. O botão "Anunciar" anuncia item por item, 1 cobre abaixo do anúncio mais barato de outra pessoa, com o preço conferido no leilão na hora (não corta o seu próprio anúncio). Só anuncia se ainda der lucro com o preço de agora; quantidade limitada ao que vende num dia. "Pular" passa para o próximo; clique numa linha para escolher.
- Conversa virou uma seção própria do Guia (aba "Conversa", ao lado do GPS de Profissão), com contador de mensagens novas.
- Corrigido: a sua mensagem aparecia duas vezes na conversa (no Forever o nome pode vir com sobrenome e o addon não reconhecia que era você). O mesmo conserto vale para respostas aos seus pedidos e para os outros recados da rede.
- GPS de Profissão: nas missões de treinar, "Me leve lá" marca o treinador MAIS PERTO de você (clicar de novo vai para o próximo). Em mapas que não aceitam o alfinete (cidades, cavernas), o destino é marcado na zona de cima, no mesmo lugar. O alfinete some clicando nele.
- Janela da profissão: ao lado de cada material que dá para coletar (minério, erva) ou que monstros derrubam, um botãozinho com lupa ("Me leve lá"). Marca no mapa onde tem mais desse material (a zona onde você está, se tiver bastante; senão a melhor do seu continente), mostra todos os pontos da zona no mapa por 30 min e lista as outras zonas boas. Passando o mouse: as 3 zonas com mais pontos.
- Aprender pelo minimapa: passando o mouse num veio ou erva do minimapa ("Copper Vein"), o addon calcula onde ele está (sua posição + distância do cursor, pelo zoom e pela rotação do minimapa) e encaixa no ponto de coleta conhecido mais perto (até ~35 jardas). Não cria ponto no mapa: vira memória ("aqui nasce Cobre"). O "Me leve lá" da janela da profissão e o do GPS de Profissão passam a levar primeiro a esses lugares confirmados. Pontos novos, longe de tudo, só valem vistos 2 vezes. A memória vai para a guilda. `/gps minimapa` liga/desliga.

- Rede que evolui sozinha: depois de cada scan, o addon manda para a guilda, os amigos e o canal do addon tudo o que aprendeu de profissões desde a última vez: receitas, itens que dropam, preços de vendedor, lugares confirmados pelo minimapa e (uma vez por dia) os pontos que você coletou. Uma vez por dia vai tudo, para quem entrou depois também receber. De desconhecidos, só vale o que 2 pessoas confirmarem. `/gps sincronizar` manda tudo na hora.
- Confiança: (mudou na 1.37.2) guilda e amigos valem direto; de desconhecidos, só o que 2 pessoas confirmarem.

## Novidades da 1.33.1
- Corrigido: o aviso "Your AddOns are experiencing a large number of errors". As partes novas da 1.33.0 (ordens de artesão, venda automática, painel do leilão, origem dos itens e minimapa) usavam uma função de item que não existe no cliente do Forever (GetItemInfo); a cada dica de item aparecia um erro. Agora usam a versão do Forever (C_Item.GetItemInfo).
- A dica das ordens de artesão ficou protegida: se algo der errado nela, a dica normal aparece e nenhum erro se repete.

## Novidades da 1.33.2
- Painel do leilão: o scan agora é um botão vermelho "Escanear leilão" (mostra "Aguarde 11:44" enquanto o jogo não libera); a lista "Para anunciar agora" mostra até 10 itens.
- Corrigido: o botão Anunciar às vezes usava um preço errado (ex.: 49g numa ordem de artesão de 92s). O servidor não manda os anúncios em ordem de preço para itens que não empilham; agora o addon lê todos os anúncios, pega o mais barato de outra pessoa e anuncia 1 cobre abaixo. Por segurança, nunca anuncia mais de 50% acima do mais barato do scan.
- Vender agora e a lista de anúncios não oferecem mais itens de missão (ex.: Grimesilt Outhouse Key) nem ferramentas de profissão (Blacksmith Hammer, Mining Pick, Skinning Knife, varas de encantamento...). As ordens de artesão continuam com o conselho próprio.

## Novidades da 1.34.0
- Visual da Casa de Leilões do Forever: no tema "Casa de Leilões" (o padrão), as janelas usam a mesma moldura das janelas modernas do jogo (borda de metal escuro, fundo grafite, título centralizado). Categorias do Guia viraram botões com relevo, como os da Casa de Leilões.
- Sem "?" nas listas: o ícone vem do próprio jogo mesmo antes de o item carregar, e o nome vem da última vez que foi visto (ou da lista embutida). Quando o item termina de carregar, a seção aberta se atualiza sozinha.
- Vender agora sem preço recente (nem seu, nem da guilda): aparece "Faça um scan na Casa de Leilões para começar a usar esta seção", com o passo a passo.
- Venda automática no vendedor: agora só vende materiais de profissão, reagentes e gemas. Comida (ex.: Curiously Tasty Omelet, que dá experiência), poções e outros consumíveis nunca são vendidos. Também não vende o que é material de uma receita que você sabe (ex.: carnes para Culinária).

## Novidades da 1.34.1
- Quem usa o addon: um botãozinho discreto no topo do Guia (ao lado da engrenagem) mostra quantos estão online agora; passando o mouse, os nomes; clicando, a lista de todos que já usaram o addon perto de você, com a versão de cada um (laranja = desatualizada), se é da guilda ou amigo e quando foi visto pela última vez. Também em `/gps quem`.
- Corrigido: nas abas Vender agora, Fazer hoje, Pedidos, Gráfico, Onde farmar e Conversa o Guia ficava transparente (a moldura nova ia junto com o conteúdo da aba Itens e sumia nas outras abas).
- Corrigido: no GPS de Profissão (e nas outras janelas) a barra de título da moldura cobria o título e o botão de fechar. Agora título, X, engrenagem e o botão de quem usa o addon ficam sempre por cima.

## Novidades da 1.34.2
- Vender agora e a lista "Para anunciar agora" incluem equipamentos BoE da bolsa (armas e armaduras não vinculadas) que dão lucro no leilão. Antes eles ficavam de fora como "sem origem conhecida".
- Equipamento que pode ser melhoria para você (nível maior que o do item equipado no mesmo lugar, ou lugar vazio) não entra: aparece na lista de fora com o motivo. Só os downgrades vão para a venda.
- Itens vinculados (soulbound) nunca entram, porque o leilão não aceita.

## Novidades da 1.34.3
- Scan mais rápido, em etapas: 1) ler os anúncios, 2) calcular os preços, 3) vendas por hora, 4) atualizar as listas. O painel mostra "Etapa X de 4" e uma barra única do começo ao fim.
- Cada etapa usa um pedaço fixo de tempo de cada quadro (~12 ms): o jogo não trava e, quando está leve, o scan vai bem mais rápido do que antes (que lia um número fixo de anúncios por quadro).
- Durante o scan, a lista "Para anunciar agora" não é recalculada e o addon não faz consultas ao leilão (antes isso disputava o jogo com o scan).
- Compartilhar os preços com a guilda, os alertas e a sincronia do conhecimento ficam para depois que o scan termina.

## Novidades da 1.34.4
- Painel do leilão com o mesmo visual da Casa de Leilões: moldura de metal, fundo de pedra e o título "Sodoma" centralizado na barra de cima, como "Browse Auctions".
- O painel fica grudado na Casa de Leilões, sem o espaço entre as duas janelas.

## Novidades da 1.34.5
- A lista "Para anunciar agora" não some mais depois do scan: o que entrou nela continua lá (por até 1 hora) enquanto estiver na bolsa. Na hora de anunciar, o botão confere de novo com o preço do leilão naquele momento e explica se não der mais lucro.
- Painel do leilão mais largo (até mais ou menos a metade da altura da Casa de Leilões), com os textos sem sair do lugar. Passando o mouse num item: preço do anúncio, quanto você recebe, quanto o vendedor daria, quantos vendem por dia e a origem.
- Scan mais rápido: na Casa de Leilões o scan usa uma fatia maior de cada quadro (~25 ms).

## Novidades da 1.34.6
- "Para anunciar agora" só mostra o que dá lucro com o preço mais recente: assim que o addon confere o preço no leilão (ou chega um scan novo) e o item não dá mais lucro (o vendedor paga mais, ou daria prejuízo sobre o que você pagou/gastou), ele sai da lista na hora e fica fora por 30 minutos. Antes, um item que tinha entrado na lista continuava lá mesmo depois da conferência mostrar prejuízo.
- A conta de lucro da lista usa o custo de verdade de cada item (comprado ou criado); dropados contam custo zero.

## Novidades da 1.34.7
- Painel do leilão: a conferência de preço decide sozinha. Se o item não vale mais a pena no leilão, ele sai da lista na hora (com o motivo no chat). Se vale, o botão vira "Anunciar N a X". Se o leilão não responder em 3 segundos (ninguém mais anuncia o item), vale o preço do scan.
- A lista e o botão usam exatamente a mesma conta (preço de agora, taxa, depósito, vendedor, custo e preço normal): nada fica preso em "Conferir preço".

## Novidades da 1.34.8
- A venda automática no vendedor agora vem DESLIGADA e é opcional: quem quiser liga nas configurações (engrenagem > "Vender sozinho no vendedor o que rende mais lá") ou com `/gps autovenda`.

## Novidades da 1.34.9
- Vender agora / Para anunciar agora, revisão completa:
  - Item que voltou do leilão sem vender continua na lista (antes ficava de fora 24 h). O anúncio novo sai 1c abaixo do mais barato de agora; a linha avisa que ele voltou.
  - Item sem origem conhecida (pérolas de mariscos, baús, correio, coisas de antes do addon) agora entra como de graça, a não ser que o addon já tenha visto você comprar esse item alguma vez.
  - Equipamento BoE: arma de uma mão não é mais tratada como "melhoria" só porque a mão secundária está vazia quando você usa uma arma de duas mãos; e item que a sua classe não pode usar (ex.: adaga para paladino, texto vermelho na dica) entra na venda.

## Novidades da 1.34.10
- Painel do leilão: o preço do anúncio agora é SEMPRE 1 cobre abaixo do anúncio mais barato de outra pessoa naquele momento. Antes, uma "trava" trocava o preço pelo do scan quando o leilão estava bem mais caro que no scan (ex.: anunciava a 6g quando o mais barato era 12g). A trava foi removida.
- Itens que não empilham (equipamentos, planos, receitas): o preço é lido com a chave exata que o leilão devolve, e todas as páginas de resultados são lidas.
- Se o leilão não responde, o addon pergunta de novo (até 3 vezes) antes de concluir que ninguém está vendendo. Só nesse caso usa o preço justo do scan (nunca o mais barato antigo).
- A linha mostra "conferindo..." até ter o preço de agora, e a dica mostra "Mais barato agora" ao lado de "Anunciar a".

## Novidades da 1.34.11
- "Para anunciar agora" e "Vender agora" usam só o scan de agora. Item que não apareceu no último scan não usa mais o preço de um scan anterior e fica fora da lista de leilão.
- Ao terminar um scan, o painel esquece tudo que veio de antes (itens lembrados, itens descartados, preços conferidos) e monta a lista do zero.

## Novidades da 1.34.12
- Painel do leilão: corrigido o "Anunciar" pela metade do preço. Em anúncios com mais de uma unidade, o leilão deste servidor já informa o preço POR UNIDADE, e o addon ainda dividia pela quantidade (12g 49s virava 6g 24s). Agora o preço é conferido com o scan de agora para saber se precisa dividir.
- Trava final: se o "mais barato agora" estiver muito abaixo (menos de 60%) do mais barato do scan feito há menos de 30 min, o addon não anuncia. O botão vira "Conferir de novo" e o chat explica.
- O preço conferido vence em 60 s; o painel confere de novo sozinho, sem precisar clicar.
- Scan um pouco mais rápido (usa mais tempo de cada quadro enquanto você está na Casa de Leilões).

## Novidades da 1.35.0
- Painel do leilão simplificado: "Para anunciar agora" mostra exatamente os itens de leilão do "Vender agora" que estão na bolsa, com o mesmo preço (1 cobre abaixo do mais barato do último scan). Não existe mais a conferência extra no leilão, que fazia itens sumirem e mostrava preços diferentes.
- O botão "Anunciar" continua com 1 clique por anúncio, mas só funciona com scan de até 30 minutos. Com scan mais velho, ele pede para escanear de novo.

## Novidades da 1.35.1
- Painel do leilão: antes de anunciar, o addon busca o item na aba Browse do leilão (o mesmo preço que você vê na coluna Price) e anuncia 1 cobre abaixo do mais barato de AGORA. O scan só monta a lista.
- O preço conferido vale 30 segundos. Sem resposta do leilão, o botão vira "Conferir de novo" e nada é anunciado.
- Se com o preço de agora o item não compensar (vendedor paga mais, abaixo do que você pagou ou 25% abaixo do normal), o botão vira "Tirar da lista" e o chat explica o motivo.
- Na lista, o preço cinza com "~" é só a referência do scan; o branco é o conferido agora.

## Novidades da 1.35.2
- Corrigido o travamento ao selecionar um item no painel do leilão: o addon podia pedir o preço ao leilão sem parar (um pedido puxava o outro). Agora é no máximo 1 busca por item a cada 30 segundos sozinho, ou 1 a cada 3 segundos com clique.
- O preço só é buscado sozinho quando você seleciona o item. Depois de 30 segundos o botão vira "Conferir preço" e um clique busca de novo; assim o addon não fica trocando o que aparece na sua aba Browse.
- O preço do scan na lista aparece em cinza, sem o "~" que parecia um sinal de menos.

## Novidades da 1.35.3
- Mais leve: a lista do "Vender agora" (que lê toda a bolsa e os preços) era recalculada a cada 2 segundos. Agora só é recalculada quando algo muda (bolsa, scan, preços da rede, anúncio) ou a cada 30 segundos.
- O painel do leilão só remonta a lista quando o "Vender agora" muda, em vez de a cada 3 segundos.
- As linhas do Guia na dica dos itens são calculadas uma vez e reaproveitadas por 3 segundos (o jogo refaz a dica várias vezes por segundo enquanto o mouse está em cima).
- O "Fazer hoje" também só recalcula quando a bolsa ou os preços mudam (ou a cada 30 segundos).

## Novidades da 1.35.4
- Preço fora da realidade: quando o anúncio mais barato está mais de 3x acima do preço normal (ex.: Copper Claymore de 16s anunciada a 333g), o addon usa o preço NORMAL para decidir o que vender, o que criar e o que mostrar nas dicas. Não aparece mais como "em alta" (+202348%).
- Esses anúncios absurdos também não entram no histórico, para o "normal" não subir com preços que ninguém paga.
- No painel do leilão, se o mais barato de agora estiver fora da realidade, o anúncio sai pelo preço normal.

## Novidades da 1.35.5
- O addon volta a mostrar e usar SEMPRE o preço real do leilão. Quando esse preço está mais de 3x acima do normal (ex.: Copper Claymore de 16s anunciada a 333g), aparece o aviso "normalmente não vende por esse preço" (com o preço normal) no lugar do "em alta +202348%": no Vender agora, no Fazer hoje, nas dicas dos itens e no painel do leilão.
- A janela "Em alta no leilão" não mostra esses itens.

## Novidades da 1.35.6
- Origem dos itens corrigida: o addon não reconhecia NENHUM aviso de saque do jogo (erro no formato do texto), então tudo o que você criava aparecia como "dropado". Agora reconhece:
  - criado por você (com o valor dos materiais);
  - dropado / coletado;
  - comprado no vendedor (com o preço pago);
  - comprado no leilão (novo: lê o valor pago na carta do leilão);
  - voltou do leilão (expirou ou cancelado): volta com a origem que tinha antes;
  - recebido de outro jogador pelo correio (novo: "de outro jogador").
- Correção automática dos registros antigos: itens que você sabe fazer e estavam como "dropados" passam a "criados" (uma vez só).
- O aviso "vendeu no leilão" também voltou a ser reconhecido.

## Novidades da 1.35.7
- Painel do leilão: um item que entrou em "Para anunciar agora" fica na lista até você anunciar tudo, o preço de agora mostrar prejuízo ou você fazer um scan novo. Antes, itens apareciam e sumiam sozinhos quando o "Vender agora" era recalculado (preços recebidos da rede, bolsa mexendo). O preço continua sendo conferido ao vivo antes de cada anúncio.
- O item selecionado no painel não muda mais sozinho quando a lista muda de ordem.
- Custo das receitas: preço de vendedor com estoque limitado não é mais usado quando o item tem preço no leilão (ex.: Gromsblood aparecia a 10s "vendedor" em vez do preço do leilão).

## Novidades da 1.35.8
- O painel do leilão fica na mesma camada das janelas do jogo: a janela de profissão (e outras) aberta por cima cobre o painel, em vez de o painel atravessar tudo. Clicar no painel traz ele para frente.

## Novidades da 1.35.9
- "Fazer hoje" → "Todas as receitas": agora mostra TODAS as receitas da profissão, mesmo as que você não sabe (marcadas com "(não sei)"), dando lucro ou prejuízo. Marque "Só as que eu sei" para ver só as suas.
- Como o addon aprende o catálogo: quando alguém abre a janela de uma profissão, o addon lê também as receitas ainda não aprendidas dela (1 vez por sessão) e passa para a guilda/amigos pela rede. Antes ele só guardava as receitas aprendidas, por isso a Alquimia aparecia quase vazia para quem não é alquimista.
- Para a lista de Alquimia ficar completa, o alquimista do grupo precisa abrir a janela de Alquimia uma vez com esta versão.
- Sem queda de FPS: as receitas não aprendidas são lidas aos poucos (no máximo ~2 ms por quadro) e o custo/lucro de todas as receitas é calculado em segundo plano, também aos poucos. Enquanto calcula, a lista mostra "calculando N...".
- O jogo também entrega receitas do Season of Discovery que não existem no Forever: elas ficam de fora (na Ferraria, 441 de 507 receitas são reais).

## Novidades da 1.36.0
- GPS de Profissão agora é uma aba do Guia (não é mais uma janela solta na tela). O clique direito no botão do addon abre direto essa aba.
- Fazer hoje (Hoje) mostra só o que dá lucro. As receitas com prejuízo continuam em "Todas as receitas".
- Itens de receita (Recipe, Plans, Pattern...) na bolsa aparecem no Fazer hoje com o conselho: aprender e fazer, ou vender no leilão. A dica do item diz para qual profissão serve (e se você tem), se vende bem e se aparece muito no leilão.
- Aviso sutil (pontinho dourado) nas abas Conversa e Pedidos quando chega mensagem ou pedido novo.
- Ao entrar no jogo (3 s depois), o addon lê as receitas sozinho: abre a 1ª profissão, lê, abre a 2ª, lê e fecha, com a janela invisível (menos de 1 segundo). Não faz nada em combate nem com outra janela do jogo aberta (leilão, correio, banco, vendedor...): espera e tenta de novo. É opcional e vem DESLIGADO: ligue em Configurações ("Ler as receitas das profissões sozinho ao entrar no jogo") ou com /gps autoprofissao.
- Vendas por hora mais certas: a conta agora é por vendedor (reposição com outro preço ou outra quantidade não conta como venda) e soma as vendas pelas horas observadas, com mais peso para os dias recentes. Mostra "~" e "ainda pouca medida" enquanto há poucas comparações de scans.

## Novidades da 1.36.1
- Corrigido: Shift + clique para dividir uma pilha de itens abria a janela de dividir e ela sumia na hora. O addon só fecha essa janela quando o clique é usado pelo Guia (pesquisa ou pedido, com o Guia aberto). Com o Guia fechado, dividir pilha funciona normal.

## Novidades da 1.36.2
- Configurações: abrem ao lado do Guia (à direita; se não couber na tela, à esquerda), não mais por cima dele, e com fundo sem transparência (antes o conteúdo do Guia aparecia através da janela).

## Novidades da 1.36.3
- Removida a opção "Ler as receitas das profissões sozinho ao entrar no jogo": no Forever o jogo bloqueia addons de abrir a janela de profissão (aparecia "Interface action failed because of an AddOn"). As receitas continuam sendo lidas quando você abre a profissão.

## Novidades da 1.36.4
- Dados atualizados com os hotfixes do Forever (nov-dez/2026):
  - Rota de Ferraria: de 75 a 85 agora faz Pedra de Amolar Grosseira (dá ponto até 90 depois do hotfix), e as pedras já servem para as receitas mais à frente.
  - Nomes novos: Totem of the Storm agora é Totem of the Maelstrom; Recipe: Elixir of Greater Firepower agora é Recipe: Elixir of Holy Power.
  - Pedidos não sugerem mais itens que viraram vinculados ao pegar: Pattern: Stormshroud Pants, Schematic: Gyrofreeze Ice Reflector, venenos de Rogue e Blinding Powder (temporário).

## Novidades da 1.36.5
- Receitas atualizadas com o hotfix de Alquimia de 11/dez/2026 (frascos com 20 ervas no lugar de 30, elixires e poções com menos ervas, Frasco de Cristal no lugar do Imbued Vial). Antes, receitas que você não sabe e as que vieram de amigos ficavam com os materiais antigos para sempre, e o custo e o lucro saíam errados. Agora, quando o jogo ou um amigo mostra materiais diferentes, o addon troca.
- Rota de Alquimia: Superior Mana Potion agora pede 1 Sungrass e 1 Blindweed (era 2 de cada).
- Preços: quando o preço de um item sobe de verdade e continua alto (3 scans ou mais, ao longo de 36 horas, com 3+ unidades à venda), o addon aceita o novo preço. Antes, um item que passou de 3x o preço antigo ficava preso no preço velho e com o aviso "normalmente não vende" para sempre.
- Sem scan recente, o preço usado é o dos últimos 7 dias (antes era o mês inteiro, que ficava atrasado depois de um patch). O "preço normal" usa os últimos 14 dias.

## Novidades da 1.36.6
- Painel do leilão: o preço é sempre o valor real do anúncio no leilão, nunca inventado. Cada item mostra o que o addon sabe:
  - sem ícone: preço certo (anúncio da mesma peça no leilão agora);
  - "?" amarelo, "Não tenho certeza do preço": tem anúncio, mas só da mesma peça com outro sufixo, só o seu, só 1 anúncio sem histórico, ou muito acima do normal. Anuncia mesmo assim, com o motivo escrito;
  - X vermelho, "Este item não está no leilão": ninguém vende esta peça agora. Aparece um campo para você digitar o preço (vem preenchido com o último preço real em que ela apareceu nos seus scans, se apareceu).
- Itens que ninguém mais vende (comum com BoE) e equipamentos que podem ser melhoria para você voltam a aparecer na lista (antes sumiam).
- Preço por variação, como o One for All faz: o mesmo item com sufixo diferente ("of the Eagle", "of the Bear") tem preço próprio. Antes um "of the Monkey" barato puxava o preço do seu "of the Eagle".
- Seus próprios anúncios não contam mais como preço do scan (antes o addon podia rebaixar o seu próprio anúncio).
- O addon lê junto o scan completo de outros addons (Auctionator, One for All): preços novos sem esperar os 15 minutos.
- Painel do leilão maior: letras, ícones, linhas e botões maiores.
- Corrigido: a dica ao passar o mouse nas linhas do painel do leilão não aparecia.
- GPS de Profissão abre de uma vez (antes abria com as caixinhas vazias e preenchia depois).

## Novidades da 1.36.7
- Onde farmar corrigido. Os dados do jogo tinham chances absurdas em alguns monstros (os redemoinhos de Desolace, como o Whirlwind Shredder, diziam 80% de Elemental Air; o real é uns 7%), e eles apareciam no topo da lista. Agora:
  - a chance de cada item é comparada com a dos outros monstros que derrubam o mesmo item; se for absurda, é corrigida (aparece "chance corrigida");
  - o que você e a guilda saqueiam de verdade entra desde o primeiro abate, misturado com os dados do jogo, e vai pesando mais a cada abate (antes só valia depois de 15 abates);
  - monstro sem dados do jogo (os novos do Forever) com poucos abates não vira mais "100% de chance";
  - equipamentos e receitas que caem (peças únicas) contam pelo preço do vendedor; o valor no leilão aparece à parte como sorte;
  - por hora considera o seu nível: monstro bem abaixo do seu nível morre mais rápido (90 a 150 por hora);
  - a dica mostra "1 a cada N abates", mais fácil de entender.
- Scan mais leve: o preço por sufixo só é lido para o equipamento que está na sua bolsa (era o passo mais caro), e as vendas por hora são calculadas aos poucos (o fim do scan não dá mais aquela travadinha).

## Novidades da 1.36.8
- Itens que valem pouco mais que o vendedor (muitos BoE) voltam a aparecer no painel do leilão. O addon descontava sempre o depósito do anúncio de 48 h (60% do preço do vendedor), como se o item nunca fosse vender, e mandava esses itens para o vendedor. Agora ele escolhe a duração do anúncio que compensa: 48 h, 24 h ou 12 h (depósito de 60%, 30% ou 15% do preço do vendedor). Se só compensa quando vende, o item aparece com o "?" amarelo explicando o depósito.
- O anúncio sai com a duração escolhida, e a mensagem no chat mostra as horas.
- Diagnóstico do preço por sufixo guardado no registro (dbgVar), para conferir o scan.

## Novidades da 1.36.9
- Preço do leilão na dica de QUALQUER item negociável (passar o mouse), sempre dizendo de quando é: "seu scan, há 25 min", "scan do Fulano, há 2 h", "conferido ao vivo há 1 min" (quando o painel do leilão acabou de conferir) ou "não estava à venda". Equipamento com sufixo usa o preço da mesma variação, quando o scan leu.
- Quando o seu preço tem mais de 1 hora, o Guia pergunta em segundo plano a quem usa o addon na guilda e na lista de amigos se alguém escaneou mais recente; a resposta atualiza a dica (sem encher o chat).

## Novidades da 1.37.0
- Scan do leilão: o botão avisa "não feche o leilão ainda" durante a etapa 1 e "já pode fechar o leilão" quando a lista já foi lida. O addon espera o servidor até 6 min (antes desistia aos 2 min e você perdia a espera de 15 min). O painel mostra há quantos segundos está esperando. Se a lista chegar atrasada, ou se você fechar o leilão antes e reabrir em até 15 min, ela é lida mesmo assim.
- Nova ordem das abas: Fazer hoje, Vender agora, Itens, Pedidos, Gráfico, Onde farmar, GPS de Profissão, Conversa.
- Onde farmar: drop raro (que leva mais de 30 min, em média, para cair) conta pela metade no total e no "por hora", marcado como [raro]. A dica mostra quanto tempo cada item leva para cair.
- GPS de Profissão com altura fixa (não cresce e encolhe ao trocar de profissão) e troca de profissão sem a travadinha: só o GPS é redesenhado na hora.
- Meus pedidos: uma grade de itens para clicar embaixo do campo. Sem digitar, mostra o que falta nas etapas atuais das suas rotas (com a quantidade) e o que você já pediu; enquanto você digita, mostra os itens encontrados. Clicou, o pedido já vem com o item, a quantidade e o preço sugerido.
- O Guia tem a mesma altura em todas as abas (antes a janela crescia e encolhia a cada aba e a cada item escolhido). Só cresce se alguma aba precisar de mais espaço, e o tamanho fica guardado.
- Melhor uso do espaço do Guia: o GPS de Profissão, o Vender agora, os Pedidos, a Conversa e o Gráfico ficam maiores (letras, ícones e botões) para ocupar a janela; o Fazer hoje mostra 20 linhas (eram 12), o Onde farmar 17 (eram 11) e o Vender agora 8 (eram 6); na Conversa as mensagens começam no topo.
- Ícone novo do addon, mais discreto, no mesmo estilo da Rota Certa (fundo azul, anel dourado fino, sombra suave e brilho só com o mouse em cima).

## Novidades da 1.37.2
- Segurança: o addon agora só confia direto em guilda e amigos. Preços, receitas e pontos de coleta de desconhecidos só valem quando 2 pessoas confirmam, e sussurros de desconhecidos que você não pediu são ignorados.
- Privacidade: na rede aberta, o ponto onde você coletou só é enviado de 5 a 15 minutos depois, para ninguém saber onde você está agora. Guilda, amigos e grupo continuam recebendo na hora.
- A venda automática no vendedor nunca usa preço vindo de desconhecidos.
- Alertas de alta no chat, só de guilda e amigos.
- Proteção contra enxurrada de mensagens e contra mensagens malformadas.
- O aviso da rede aberta explica melhor o que é compartilhado (`/gps aviso` mostra de novo).

## Novidades da 1.37.1
- Onde farmar: poções de mana caem o dobro (hotfix de 17/dez).
- Corrigido: com duas peças iguais na bolsa, uma presa a você e outra BoE livre, o painel do leilão mandava a presa e o leilão respondia "Internal auction error" (e a quantidade ia para "x-1"). Agora ele anuncia só a peça sem vínculo (com sufixo, a do sufixo conferido) e a quantidade nunca fica negativa.
- Aba nova **Mercado** (ao lado de Conversa), em cartões:
  - **Materiais que você usa em baixa**: o que suas receitas e a rota das suas profissões usam e está 25% ou mais abaixo do preço normal no scan recente. Depois de cada scan aparece um aviso curto no chat.
  - **Suas vendas no leilão**: hoje, 7 dias e 30 dias, o que mais rendeu na semana e as últimas vendas (lidas das cartas do leilão quando você pega o dinheiro no correio).
  - **Scans da guilda e dos amigos**: quem escaneou e quando. Ninguém precisa escanear; é só para saber se os preços já estão em dia.
- Painel da Casa de Leilões: se alguém escaneou há menos de 30 min, aparece "Preços em dia" e que não precisa escanear.
- Fazer hoje: a dica da receita mostra também o lucro **colhendo você mesmo** as ervas ou minérios (para quem tem Herborismo ou Mineração).
- GPS de Profissão em duas colunas, ocupando o Guia inteiro:
  - Esquerda: a missão, com "Me leve lá" e "Vender hoje" dentro do cartão, e embaixo os próximos passos (ícone de cada etapa, a atual em destaque).
  - Direita, em etapa de coleta: **mapa grande** da zona com mais pontos, com a sua setinha. Azul = ponto do jogo, **verde = ponto que você (ou a guilda) já coletou**, cinza = outro minério/erva que você já coletou ali. Embaixo, as 5 melhores zonas com barra de quantidade (clique para trocar o mapa). Clicar no mapa marca o ponto mais perto.
  - Direita, em etapa de criação: materiais das próximas etapas, quanto custa o que falta e o custo até o fim da rota.
- Ao coletar num ponto novo, aparece uma linha no chat (uma vez por minério/erva) e o mapa atualiza na hora.
- Mapa-múndi: os pontos do GPS ficaram menores, e os que você já coletou ficam verdes.
- **Guia mais largo** (860) e **todas as abas refeitas para a largura dele**, com a letra no tamanho normal (antes as abas estreitas eram ampliadas até 35% e a letra ficava grande). As abas de baixo agora cabem todas dentro da janela.
  - Fazer hoje, Onde farmar e Gráfico: colunas mais largas e mais linhas; o gráfico ficou mais alto.
  - Vender agora: duas colunas, até 20 itens.
  - Pedidos: lista na largura toda, 13 pedidos; em "Meus pedidos", formulário mais largo e grade de 36 itens para clicar.
  - GPS: tabela de zonas com **Certos** (pontos já coletados por você ou pela guilda) e **Pontos** (todos do mapa do jogo); clique numa zona para ver o mapa dela.
  - Mercado: tabela **Quanto você ganhou** com Leilão, **Vendedor** e Total (hoje, 7 dias, 30 dias). O ouro do vendedor é contado quando você vende para ele (consertar e comprar não contam; recomprar desconta).
- **Configurações refeitas**:
  - Tamanho das janelas e do botão do minimapa com **barrinhas deslizantes** (arraste ou use a roda do mouse), com o valor em % e marcas de mínimo, 100% e máximo.
  - **Todos os temas usam a moldura da Casa de Leilões**; o tema muda só a cor do fundo, que agora é **sempre sólida** (a opção de transparência saiu).
  - Opções separadas em Itens, Mapa e Guilda e amigos, com explicação ao passar o mouse; nenhum texto sai da janela.

## Novidades da 1.37.3
- Mercado, "Quanto você ganhou": o Total não quebra mais a linha (a moeda de cobre caía para baixo). As três colunas têm a mesma largura e a mesma letra, alinhadas com a lista de vendas.
- Valores muito altos escondem o cobre em vez de sair da coluna.

## Novidades da 1.38.0
- **Preços dentro da janela de profissão**, em todas as profissões:
  - Ao lado de cada material: quanto custa a quantidade que a receita pede (**Total**). Receita com 5 ou mais materiais mostra o valor embaixo do nome.
  - Embaixo, 3 linhas: **preço no leilão**, **custo para fazer** e **lucro** (em ouro e em %, já sem a taxa do leilão).
  - Encantamentos que não viram item mostram só o custo.
  - Passe o mouse para ver os detalhes (preço de 1, taxa, o que falta comprar); clique num preço, ou em "Ver no Guia", para abrir o item no Guia.
  - Dá para desligar em Configurações, "Preços na janela de profissão".
- Botão "Fazer hoje" alinhado com a barra de perícia (antes ficava em cima da borda da janela).

## Novidades da 1.39.0
- **Itens atualizados com a base do Forever de 24/12/2026**:
  - Entraram 1.534 itens que faltavam na busca: receitas e planos novos, materiais, poções, chás, comidas, bombas, armaduras e bolsas de reagente.
  - Saíram 1.177 que não existem no Forever (itens de teste e livros de feitiço antigos) e 59 ficaram com o nome certo (ex.: "Elixir of Giants" agora é "Elixir of Greater Strength").
  - 137 materiais novos com ficha (quem usa e, quando se sabe, de onde vem) e histórico de preço. Dos novos do Forever: Death Lotus, Pyrite, Pristine Leather, Fel Leather, Heavy Thorium Bar, Legionite Bar, Cerulean Dye e outros.
- Pedidos: item vinculado ao pegar não aparece mais nas sugestões, assim que o jogo informa o vínculo.
- **Fazer hoje**: a última coluna não passa mais da borda da tabela, e o resumo do topo não é mais cortado.
- **Criar para vender**: os filtros agora mostram todas as profissões (antes só as 4 primeiras).
- **Onde farmar**: a chance do 3º drop não encosta mais no botão "Ir", e as colunas de ouro ficaram mais largas.

## Novidades da 1.40.0
- **GPS de Mineração corrigido**:
  - Zonas refeitas com os registros do Forever: Elwynn, Dun Morogh e Zephras Isle no começo, Redridge para Tin, Riverglades para Iron, Mount Hyjal para Rich Thorium. Saíram Duskwood do nível inicial e Silithus do Rich Thorium.
  - As dicas dizem até quando fundir cada barra dá ponto.
  - Dark Iron: Burning Steppes também tem, não só Searing Gorge.
  - Heavy Thorium Vein reconhecido no mapa e no minimapa (pontos do QuestieDB).
- Treinadores de Zephras Isle (Mineração, Ferraria e Herborismo) apontavam para um mapa errado.
- **Herborismo**: zonas atualizadas (Redridge, Riverglades, Mount Hyjal e outras).
- **Materiais errados nas rotas**: Thorium Helm (Yellow Power Crystal), Thorium Leggings (Red Power Crystal), Truesilver Skeleton Key, Slitherskin Mackerel, Strong Anti-Venom (Large Venom Sac) e Healing Potion (Hot Spices). Seis receitas que estavam sem ID agora abrem no Guia e têm preço.
- **Receitas depois dos hotfixes de 8, 11 e 17/dez**: mais 17 receitas de Alquimia com a quantidade nova de ervas. Receitas antigas de todas as profissões, vindas da rede ou do catálogo, são trocadas na próxima leitura.
- **Scan do leilão**:
  - Usa só a folga de cada quadro (8 a 25 ms; antes eram 40 ms fixos), para não derrubar o FPS.
  - Pede ao jogo o tempo restante só dos itens que entram nas vendas por hora.
  - A mesma lista repetida pelo jogo não é mais lida duas vezes nem reinicia a espera de 15 min.
  - Lista vazia não conta mais como scan, e um erro no meio não deixa o botão preso.
- Item novo na busca: Recipe: Soaring Pamplona. A ficha do item agora diz "Média 7 dias", que é o que a conta usa.

## Novidades da 1.41.0
Feche e abra o jogo depois de atualizar (há arquivos novos).
- **Mapinha do guia de profissão refeito**:
  - A zona aparece inteira e detalhada, mesmo sem ter explorado. Técnica e dados do "Remove Fog" do addon One for All (GPL-3.0).
  - Pontos de minério fixos, com posições vistas no WoW Forever. Coletar não faz mais brotar ponto novo.
  - Volta sugerida entre os pontos, botão "Próximo ponto", zoom na roda do mouse e arrastar.
  - Os pontos de coleta saíram do mapa-múndi. Lá ficam só os treinadores e o destino.
- **Vendas por hora**: conta nova, preço por preço. Anúncio cancelado ou que pode ter expirado deixou de contar como venda. As medidas antigas foram zeradas: precisa de dois scans, com 15 min a 6 h entre eles, para voltar a aparecer.
- **Fazer hoje**:
  - Itens com lucro sumiam da lista quando chegava um preço da rede. Corrigido.
  - A ordem agora é pelo que rende em um dia de vendas.
  - O custo considera que comprar muito material sai mais caro, e "Faça até" não passa do que existe à venda.
  - Sem medida de vendas, sugere no máximo 2.
- **Transformar ou vender**: não sugere mais transformar em item que quase não vende ou que voltou encalhado.
- **Guardar ou vender**: Bronze conta certo (1 cobre + 1 estanho = 2 barras) e as barras que você já tem descontam do minério a guardar. A comparação com o vendedor inclui o depósito do leilão.
