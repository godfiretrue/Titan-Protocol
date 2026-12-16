# Brainstorm — para fazer Titan Protocol cozinhar

Uma lista de possibilidades, não uma lista de tarefas obrigatórias. A ideia é escolher poucas, testá-las em jogo e ver quais tornam a experiência mais divertida. A prioridade inicial é ter um minuto de jogo que já sabe bem antes de construir um mapa enorme.

## A direção que eu escolheria

**Fantasia:** és um piloto sem bandeira, preso entre um distrito corporativo em colapso, três grupos armados com interesses próprios e um Titan que te acompanha, mas não é invencível.

**Promessa de jogo:** atravessa o combate como piloto; decide quando arriscar o Titan; deixa o campo de batalha contar às pessoas o que fizeste.

**Loop de missão:** observar → escolher uma rota → entrar em combate → improvisar entre piloto e Titan → lidar com o que ficou para trás → ver a resposta do mundo na próxima área.

O truque é fazer com que mobilidade, mech e consequências se alimentem mutuamente. Se forem três sistemas separados, o jogo parece uma lista de features. Se um deslize te põe na lateral de um Titan, que derruba uma porta e expõe um objetivo, já parece uma experiência.

## Primeiro: melhorar a próxima sessão de jogo

1. Corrigir o mech a andar para trás e confirmar que o forward local, a câmara e a direção de movimento concordam.
2. Corrigir os botões de escolha e testar clique, teclado, foco da janela e todas as escolhas consecutivas.
3. Garantir que o jogo arranca sempre sem erros antes de voltar a adicionar conteúdo.
4. Fazer o menu preencher o ecrã com uma composição intencional: logo, fundo animado ou cena do Titan, botão principal grande, opções secundárias discretas.
5. Redesenhar o HUD com três níveis: informação imediata, objetivo atual e telemetria opcional.
6. Adicionar mira, impacto visual e sonoro, indicador de acerto, recuo e feedback de recarga à arma.
7. Criar uma arena pequena com leitura clara, em vez de um mapa grande e vazio.
8. Colocar um alvo de teste para experimentar correr, saltar, deslizar, disparar, recarregar e entrar no Titan sem interrupção.
9. Fazer um combate de 60–90 segundos que tenha início, mudança e conclusão.
10. Medir a performance numa cena real e anotar a resolução e a máquina usada.

## Movimento do piloto

11. Criar uma rota de treino curta que ensine corrida → slide → salto → wall-run → salto de parede sem um tutorial em texto longo.
12. Usar cor, luz, setas ambientais e silhuetas para mostrar superfícies que aceitam wall-run.
13. Dar um pequeno impulso ou recompensa de velocidade quando o jogador mantém uma sequência de movimento limpa.
14. Fazer o slide passar por baixo de obstáculos baixos e alterar a postura/câmara com uma animação suave.
15. Adicionar coyote time, para o salto ainda funcionar por uma fração de segundo depois de sair de uma borda.
16. Adicionar jump buffering, para um salto premido ligeiramente antes de tocar no chão acontecer ao aterrar.
17. Permitir variar a altura do salto ao soltar o botão mais cedo.
18. Tornar o wall-run intencional: procurar uma superfície válida, conservar velocidade e sair com um salto claro.
19. Evitar wall-run involuntário em qualquer parede; marcar paredes válidas com materiais, tiras ou geometria coerente.
20. Acrescentar um dash de piloto com carga ou cooldown, se não competir com o slide.
21. Dar ao jogador uma opção para ajustar FOV, sensibilidade, inversão vertical e intensidade de movimento da câmara.
22. Usar animações de mãos/arma e um ligeiro balanço de câmara, com opções para reduzir enjoo.
23. Fazer o mapa ensinar uma técnica primeiro e depois pedir ao jogador que a use sob pressão.
24. Usar atalhos verticais e rotas laterais que recompensem mobilidade, não apenas corredores no chão.

## Titan: companheiro e veículo

25. Fazer o Titan caminhar para a frente na direção em que está orientado e adicionar testes visuais para frente/trás/esquerda/direita.
26. Criar uma silhueta reconhecível à distância: cabeça, ombros, braços e arma devem ler-se mesmo em movimento.
27. Dar ao Titan três ordens simples: **segue-me**, **segura esta posição**, **ataca este alvo**.
28. Mostrar a ordem atual no mundo e no HUD para o jogador perceber porque é que o Titan está parado ou a lutar.
29. Dar ao Titan uma personalidade curta através de frases de combate, sem transformar tudo em exposição de lore.
30. Fazer o Titan reagir ao que o piloto faz: cobrir uma aproximação, abrir uma porta ou distrair inimigos.
31. Introduzir uma barra de energia ou calor para a arma pesada, criando pausas e decisões de alvo.
32. Dar ao dash do Titan uma função concreta: atravessar fogo, esmagar cobertura leve ou reposicionar-se para proteger o piloto.
33. Tornar o embarque e a ejeção momentos visuais e sonoros marcantes, com uma janela curta de vulnerabilidade.
34. Ter pontos de embarque claros e seguros, mas permitir entrar em combate se o jogador aceitar o risco.
35. Fazer o Titan sofrer dano persistente durante a missão e permitir reparações limitadas em zonas de serviço.
36. Ao ficar sem vida, o Titan não desaparece sem drama: cai, bloqueia uma rota ou entra num estado de recuperação.
37. Permitir um resgate simples do Titan abatido, com os inimigos a tentar capturá-lo ou destruí-lo.
38. Dar escolha entre dois chassis com diferenças fáceis de sentir: um rápido e frágil, outro lento e resistente.
39. Mostrar a arma do Titan a apontar para o alvo e usar projéteis ou rastos que deixem claro onde acertou.
40. Impedir que a IA do Titan bloqueie portas, escadas ou rotas necessárias ao piloto.

## Combate e inimigos

41. Fazer cada arma ter uma função: rifle fiável, shotgun para perto, arma de precisão para alvos marcados, ferramenta anti-Titan.
42. Dar à arma atual som, clarão, recuo, animação, impacto, feedback de acerto e recarga com ritmo.
43. Criar inimigos que pressionam de maneiras diferentes: avançam, flanqueiam, seguram cobertura, protegem um especialista.
44. Dar sinais legíveis antes de ataques perigosos: laser de mira, som de carga, pose ou cor.
45. Fazer os inimigos perderem precisão quando o jogador se move depressa, para a mobilidade ser defesa ativa.
46. Dar ao piloto opções contra um grupo: eliminar o atirador, contornar a cobertura, chamar o Titan ou fugir para uma rota superior.
47. Usar cobertura que se possa destruir ou contornar, sem exigir simulação complicada em todo o mapa.
48. Fazer impactos diferentes em metal, vidro, escudo e armadura, com efeitos visuais e som.
49. Acrescentar um inimigo que tente separar o jogador do Titan, criando uma razão para dar ordens.
50. Ter um inimigo anti-Titan que force o jogador a sair do mech e tratar uma ameaça específica.
51. Variar encontros com objetivos: defender alguém, interromper um sinal, recuperar um módulo, escapar de uma zona a fechar.
52. Evitar que todos os combates terminem apenas por esvaziar uma barra de vida.

## Decisões sem menu a explicar a moral

53. Remover o painel explícito «poupar ou eliminar» e deixar o jogador agir no mundo.
54. Dar ao inimigo abatido comportamentos legíveis: pode tentar render-se, chamar reforços, fugir ou continuar a apontar uma arma.
55. Permitir ao jogador afastar-se, desarmar, algemar, interrogar ou executar, se estas ações encaixarem no tom do jogo.
56. Não obrigar sempre a uma resposta imediata. Deixar o alvo para trás pode ser uma decisão com resultado próprio.
57. Fazer companheiros e inimigos comentarem o comportamento observado, sem mostrar uma pontuação de moral.
58. Deixar a consequência aparecer numa missão seguinte: uma porta abre, alguém avisa o jogador, surge uma emboscada ou uma personagem recusa ajuda.
59. Criar rumores e reputações por grupo, em vez de um único número universal de «standing».
60. Fazer a reputação depender de evidência. Se ninguém viu a ação, a facção pode não saber exatamente quem a praticou.
61. Deixar a própria missão lembrar escolhas pequenas: um rádio com uma voz conhecida, um acampamento abandonado ou um alvo que reconhece o jogador.
62. Criar duas ou três reações fortes e visíveis antes de tentar ramificações narrativas enormes.
63. Fazer decisões mudarem relações, recursos, rotas ou riscos, não só texto no fim.
64. Deixar o jogador descobrir o que as facções valorizam pelas ações e pelas reações delas.

## Fações e identidade

65. Dar a cada facção uma forma de combater, uma paleta, um símbolo, um tipo de equipamento e um objetivo.
66. Kestrel pode agir como equipa profissional: marca alvos, usa cobertura e tenta capturar o piloto.
67. Rust Hounds pode improvisar: investe, usa explosivos e reaproveita equipamento.
68. Vulture Syndicate pode evitar confronto direto: flanqueia, corta energia e rouba recursos durante o caos.
69. Helix pode parecer uma máquina corporativa: ordens repetidas, drones, sensores e reforços coordenados.
70. Dar a cada grupo uma introdução visual curta, sem janela de texto: bandeiras, graffitis, uniformes, transmissão ou uma formação de combate.
71. Evitar depender só da cor para distinguir inimigos; usar formas, capacetes, armas e animações.
72. Fazer os grupos também discordarem entre si para o jogador poder explorar conflitos, não só lutar contra todos ao mesmo tempo.

## Mapa e direção de arte

73. Construir primeiro uma arena pequena em forma de anel, com uma área central e duas rotas de flanqueamento.
74. Criar três alturas de combate: rua, passarela e telhado, com transições de movimento claras.
75. Dar a cada espaço uma função visual: mercado, estação de energia, cais de carga, torre corporativa.
76. Usar luzes de objetivo e marcos no horizonte para o jogador sempre saber onde está a missão.
77. Colocar detalhes ambientais que expliquem a vida local: anúncios, linhas de transporte, manutenção, barricadas e sinais de evacuação.
78. Usar poucos materiais bem escolhidos e reservar as cores mais vivas para interações importantes.
79. Fazer o Titan parecer enorme ao compará-lo com portas, veículos e pessoas, não só ao aumentar o modelo.
80. Criar uma zona onde o Titan não cabe e o piloto tem de avançar sozinho.
81. Criar uma zona larga onde o Titan pode dominar o espaço e alterar o combate.
82. Usar ruínas e cobertura com silhueta clara; evitar chão escuro sem detalhe que pareça um vazio.
83. Dar ao cenário mudanças durante a missão: luzes que falham, portas que fecham, fumo, evacuação ou reforços.
84. Fazer um mapa compacto com caminhos que se cruzam, atalhos desbloqueáveis e linhas de visão interessantes.
85. Dar ao menu uma cena de fundo viva: Titan em manutenção, chuva na cidade ou dropship a aproximar-se.
86. Manter consistência entre splash, menu, HUD e arena através de tipografia, cor e linguagem de formas.
87. Usar os modelos Sculta como base, mas criar silhuetas específicas para armas, inimigos e props importantes.

## HUD, menus e acessibilidade

88. Colocar saúde, munições e estado do Titan em posições previsíveis e com tamanho de leitura confortável.
89. Mover FPS, velocidade e estado interno de movimento para um modo de debug acionado por tecla.
90. Usar um indicador discreto para objetivos próximos e marcadores no mundo para alvos relevantes.
91. Dar aos botões espaço, foco visível, estado hover e área clicável grande.
92. Confirmar que navegação por rato, teclado e comando chegam às mesmas opções.
93. Não deixar fundos translúcidos ou o jogo a correr por trás competir com o texto de escolha.
94. Dar legendas, controlo de volume por categoria, remapeamento e escalas de UI.
95. Incluir opções para reduzir tremor, blur, flashes e movimento da câmara.
96. Usar símbolos e rótulos além da cor para comunicar estados e facções.
97. Apresentar um objetivo de cada vez com verbo e resultado: «chega ao elevador», «desativa o sinal», «protege o Titan».
98. Mostrar feedback de confirmação quando uma ação importante é registada.

## Som e ritmo

99. Fazer o som vender escala: passos pesados do Titan, servo-motores, arma a carregar e impactos no cenário.
100. Criar uma camada de som de movimento do piloto que aumenta com a velocidade sem cansar.
101. Usar música que reage a descoberta, combate e fuga, com transições suaves.
102. Dar às facções vozes de rádio distintas e mensagens curtas que revelem a situação tática.
103. Fazer o silêncio depois de uma escolha ou combate dar espaço para perceber o que aconteceu.
104. Tornar cada arma reconhecível mesmo sem olhar para a interface.

## Estrutura de missão e narrativa

105. Começar com uma situação, não uma explicação: o piloto chega quando um acordo correu mal.
106. Dar ao jogador um objetivo inicial simples e revelar a complicação depois do primeiro combate.
107. Fazer o jogador descobrir que os grupos mercenários não são todos igualmente culpados ou inocentes.
108. Manter o piloto sem facção, mas dar-lhe uma razão concreta para estar ali.
109. Dar ao Titan uma relação com o piloto que se constrói com ações e conversas curtas.
110. Fazer cada missão ter uma imagem ou acontecimento memorável: uma evacuação, um Titan preso, uma ponte a colapsar.
111. Criar finais de missão que mudem a situação local e preparem a próxima zona.
112. Evitar prometer campanha, co-op e muitos sistemas antes de existir uma missão curta que as pessoas queiram repetir.

## Progressão e personalização

113. Dar melhorias com compensações: mais dano mas mais recuo, mais velocidade mas menos armadura.
114. Fazer o jogador encontrar módulos no campo em vez de navegar menus longos.
115. Permitir equipar uma habilidade de piloto e uma habilidade de Titan com efeitos claros.
116. Dar cosméticos desbloqueados por feitos específicos, não apenas por uma loja genérica.
117. Deixar o jogador personalizar as cores sem esconder a leitura das facções.
118. Começar com três escolhas significativas, não dezenas de peças sem diferenças sentidas.

## Ideias mais malucas

119. O Titan tem memória operacional: comenta lugares onde quase foi destruído ou pessoas que o piloto salvou.
120. Uma facção começa a transmitir vídeos editados das ações do jogador, mudando a opinião pública.
121. O Titan pode recusar uma ordem se estiver danificado ou se a ordem contradizer uma relação construída na história.
122. O piloto pode entrar numa batalha sem chamar o Titan; a escolha afeta a surpresa e a resposta dos inimigos.
123. Um combate ocorre num comboio em movimento, com o piloto a saltar entre carruagens e o Titan a correr ao lado.
124. Uma missão acontece numa fábrica onde o jogador altera linhas de produção para criar cobertura ou bloquear inimigos.
125. Um Titan inimigo copia os movimentos do jogador e obriga a quebrar ritmo e linha de visão.
126. O jogador encontra uma unidade inimiga que já poupou antes, agora num papel inesperado.
127. A cidade tem população civil a evacuar; proteger rotas muda a forma como as facções se movem.
128. O Titan usa sucata de combate para reparar-se, mas isso consome recursos que poderiam ajudar pessoas.
129. Um objetivo pode ser concluído de três formas: velocidade, discrição ou força, cada uma com custo visível.
130. O cenário guarda marcas dos combates anteriores: crateras, barricadas, cartazes e máquinas abandonadas.
131. O Titan fica de guarda enquanto o piloto atravessa um espaço apertado e pode ser ouvido a combater ao longe.
132. O rádio capta pedidos de ajuda contraditórios; o jogador não consegue salvar toda a gente.
133. Uma missão começa com o Titan a falhar e transforma a mobilidade do piloto na ferramenta de sobrevivência.
134. A ejeção pode tornar-se uma manobra ofensiva rara, mas arriscada, em vez de apenas um botão de saída.

## O que eu não faria já

- Não faria um mapa enorme antes de acertar a densidade e o ritmo de uma arena pequena.
- Não acrescentaria online co-op enquanto movimento, combate, IA e respawn ainda precisarem de validação local.
- Não criaria muitas armas antes de a arma atual ter som, impacto e recarga satisfatórios.
- Não construiria uma árvore de moral com dezenas de ramos; faria primeiro duas consequências visíveis e memoráveis.
- Não colocaria mais texto no HUD para resolver falta de orientação; usaria cenário, som e composição.
- Não aumentaria apenas o número de inimigos. Cada encontro novo deve ensinar ou testar uma coisa diferente.
- Não tentaria polir todos os modelos ao mesmo tempo. Escolheria primeiro piloto, arma, inimigo básico e Titan.

## Plano de protótipo que eu testaria

### Fatia A — 1 minuto

Uma sala de treino, movimento fluido, arma satisfatória, alvo com reação clara e HUD legível.

### Fatia B — 3 minutos

Uma rua compacta com rota alta, rota baixa, três inimigos com papéis diferentes e uma entrada do Titan que muda o encontro.

### Fatia C — 5 minutos

Um alvo rende-se ou continua perigoso. O jogador age sem menu moral. Na área seguinte, uma pessoa ou facção reage ao que aconteceu.

Se estas três fatias forem divertidas sem lore longa, o núcleo está a funcionar. Depois disso, acrescentar uma segunda arena e uma segunda consequência.

## As dez ideias que eu escolheria primeiro

1. Corrigir e testar o arranque do projeto.
2. Corrigir o mech a andar de costas.
3. Resolver de vez os cliques nos botões e a navegação de UI.
4. Redesenhar menu e HUD com hierarquia e dimensões corretas.
5. Remover o painel moral explícito e prototipar consequências no mundo.
6. Refazer feedback da arma antes de adicionar armas novas.
7. Fazer uma arena curta que ensina mobilidade e tem landmarks.
8. Dar ao Titan três ordens compreensíveis e boa navegação.
9. Dar a cada facção um comportamento tático distinto.
10. Medir uma sessão real e voltar a avaliar com o build a correr.

**Regra de ouro:** cada ideia nova deve tornar o movimento mais divertido, o Titan mais expressivo ou as consequências mais sentidas. Se não fizer pelo menos uma dessas coisas, provavelmente pode esperar. Agora sim, dá para cozinhar sem transformar o projeto num mapa gigante de features. 🔥
