# Game Design Document (GDD)

# Control-P

**Aluno:** João Miguel de Castro Menna

**E-mail:** joao.menna@catolica.edu.br

**Status do Projeto:**
Pesquisa / Prototipagem / **Produção** / Beta / Finalizado

**Versão do Documento:** v0.1

**Última atualização:** 30/11/2026

---

# 1. Visão Geral

## Elevated Pitch

Um jogo FPS rápido baseado no Quake e Ultrakill onde o jogador controla uma impressora humanóide encarregada de corrigir os dogmas da produção.

---

## Gênero

- Shooter de Primeira Pessoa
- Shooter de Movimento

---

## Público-Alvo

Jogadores casuais e competitivos entre 12 e 40 anos (nostálgicos) dispostos a jogarem jogos rápidos e desafiadores.

---

## Plataformas

- PC

---

# 2. Acesso ao Projeto

| Item                      | Link                                              |
| ------------------------- | ------------------------------------------------- |
| Build jogável             | [itch.io](https://nomikuh8.itch.io/control-p) (senha: controlpthebest) |
| Repositório (privado)     | [GitHub](https://github.com/mennaverse/control-p) |
| Vídeo gameplay (opcional) | [Youtube](https://youtu.be/Im8hPrAoleY)           |
| Instruções de execução    | Acessar a página da build no itch.io              |

---

# 3. Pesquisa e Referências

## Jogos de Referência

As referências abaixo orientam o ritmo, a movimentação e a progressão do jogo.

**Quake**: A velocidade de Quake me fascina, além dos seus mapas muito bem trabalhados. É um jogo fácil de pegar a lógica e jogar.

![quake](images/quake_1.jpg)

**Ultrakill**: A fluidez de Ultrakill é muito satisfatória, é um jogo bom e confortável de jogar.

![ultrakill](images/ultrakill_1.jpeg)

**Megaman**: A progressão de Megaman é interessante, você pode escolher o boss a enfrentar, o que não significa que você vai conseguir derrotar ele.

![megaman](images/megaman_1.png)

---

## Análise das Referências

Quake é um FPS (First-Person Shooter) rápido. Sua progressão é em capítulos, cada capítulo tem suas fases e seu chefe final. Eu gosto muito da velocidade do jogo, disposição de segredos pelos níveis, inimigos e etc.

Ultrakill também é um FPS (First-Person Shooter) rápido. Sua progressão é em Atos e Camadas do Inferno, cada ato possui 3 Camadas. Os níveis são jogados linearmente. Esse jogo adiciona muitas mecânicas ao estilo de jogo do Quake. Em Quake, apenas andava e atirava, no Ultrakill temos Parry (trocável para um braço de soco poderoso), Slide, Dash, entre outros movimentos. Apesar da movimentação aumentada, temos apenas 5 armas no momento, diferente do Quake que tem inúmeras, porém cada arma tem mais 2 modificações e uma versão alternativa. Eu gosto muito da velocidade, como seu game feel é maravilhoso e a quantidade de juice do jogo. Quero fazer algo confortável de jogar nesse nível.

Megaman é um jogo de plataforma. A progressão é na vontade do player, ele decide qual chefe derrotar primeiro, o jogo apenas mostra a tela de seleção de chefes, cada um te dá um poder diferente que serve para matar outro mais facilmente. Eu quero replicar essa progressão no meu jogo.

---

# 4. Hipóteses de Design

As hipóteses foram avaliadas no playtest descrito na seção 13.

| Hipótese                                              | Avaliação no playtest |
| ----------------------------------------------------- | --------------------- |
| Jogadores gostam de progressão rápida                 | Confirmada; 6 de 10 participantes terminaram a build e 3 completaram uma fase ou ciclo. |
| A fraqueza elemental é intuitiva pelo visual          | Confirmada no relatório; houve alternância para munição inflamável a partir de pistas visuais. |
| O parry é viável em alta velocidade                   | Inconclusiva; a mecânica não foi testada nesta build. |
| A mudança de tom pós-chefes gera impacto emocional    | Inconclusiva; a história e essa transição não estavam implementadas na build testada. |
| Os jogadores se divertem com a experiência            | Confirmada; 10 de 10 deram nota 4 ou 5, sendo 8 notas 5. |
| As mecânicas do jogo são interessantes                | Confirmada; 9 de 10 deram nota 4 ou 5. |
| Os controles respondem como esperado                  | Confirmada; 10 de 10 deram nota 4 ou 5. |
| A luta contra o chefe é um ponto forte                | Confirmada; 6 de 10 a citaram positivamente nos comentários abertos. |

## Pilares do jogo

1. Combate FPS "Quake-like" com Temática de Impressão: O núcleo da jogabilidade é um FPS rápido, inspirado no estilo clássico de Quake, mas com identidade visual e mecânica única baseada em papel e máquinas.
2. Progressão "Megaman" e Ciclo de Fraquezas: O avanço do jogador é definido pela derrota de chefes que concedem novas habilidades, criando um sistema de "pedra, papel e tesoura" técnico.
3. Customização Modular (munição e corpo): O jogo oferece profundidade tática através de modificações que alteram tanto o ataque quanto a movimentação.
4. Transição do "Herói que salva a Fábrica" para o "Sistema que se auto-elimina".

---

# 5. Gameplay

## Core Loop

Escolher boss -> passar nível -> matar boss -> pegar upgrade -> escolher próximo boss, sem chance de rejogar um boss

## Loops Secundários

Escolher boss -> procurar segredos -> passar nível -> matar boss -> pegar upgrade -> escolher próximo boss

Depois de matar todos os chefes, vem 3 níveis e um chefe final:

Ir para nível -> procurar segredos -> passar nível

---

## Mecânicas Principais

| Tipo                | Mecânica                | Descrição                                                          |
| ------------------- | ----------------------- | ------------------------------------------------------------------ |
| Combate             | Disparo de papel        | Ataque básico                                                      |
| Combate             | Modificações de munição | O jogador pode alternar entre tipos de munição especializados      |
| Mobilidade          | Suspensão               | Pulo duplo                                                         |
| Mobilidade          | Dispersão               | Lança granadas                                                     |
| Mobilidade          | Devolução               | Segundo braço giratório (parry)                                    |
| Ciclo de progressão | Sistema de chefes       | Cada chefe derrotado libera uma melhoria (fraqueza de outro chefe) |
| Ciclo de progressão | Hub Evolutivo           | Cada chefe derrotado quebra a estátua dele no hub                  |

## Câmera

- Primeira Pessoa

---

## Sistemas

**Vitória**

Derrotar o último chefe.

**Derrota**

Perder toda a vida em uma fase.

**Progressão**

Cada boss derrotado na escolha do jogador libera um upgrade, após isso são 3 níveis e então o chefe final.

---

# 6. Escopo do Projeto

## O jogo inclui

- **Escopo planejado:** 9 fases (6 de chefes e 3 níveis normais), além dos inimigos e mecânicas descritos neste documento.
- **Protótipo atual:** 3 fases jogáveis e 1 chefe implementado.
- Controles para teclado/mouse e controle.

## O jogo não inclui

- multiplayer online
- workshop de níveis customizados (ainda)

---

# 7. Prototipagem

Os protótipos foram usados para validar os sistemas centrais antes da expansão do conteúdo.

| Protótipo        | Objetivo            | Resultado |
| ---------------- | ------------------- | --------- |
| movimento básico | validar controle    | aprovado  |
| combate          | testar ritmo        | aprovado  |
| upgrades         | testar jogabilidade | aprovado  |

---

# 8. Interface (UI/UX)

## HUD

![hud](images/hud_1.png)

---

## Menus

### Menu Principal

![main menu](images/mockups/main_menu.png)

### Configurações

![configuracoes](images/mockups/settings.png)

### Menu de Pausa

![pause menu](images/mockups/pause.png)

### Menu de Game Over

![game over](images/mockups/game_over.png)

## Flow de menus

![flow menu](images/menu_flow_1.png)

## Controles

| Acao             | Teclado/Mouse                  | Controle           |
| ---------------- | ------------------------------ | ------------------ |
| Movimento        | W, A, S, D                     | Analógico esquerdo |
| Olhar            | Mouse                          | Analógico direito  |
| Pular            | Espaco                         | A                  |
| Usar/Interagir   | E                              | X                  |
| Atirar           | Mouse esquerdo e mouse direito | Trigger direito    |
| Parry            | F                              | Trigger esquerdo   |
| Granada          | G                              | B                  |
| Municao anterior | Scroll para baixo              | LB                 |
| Proxima municao  | Scroll para cima               | RB                 |
| Municao normal   | 1                              | -                  |
| Municao flame    | 2                              | -                  |
| Municao dense    | 3                              | -                  |
| Municao electric | 4                              | -                  |

![controller](images/controller.png)

---

# 9. Direção Visual

## Direção de Arte

Low Poly

![furnace](images/furnace_1.png)

---

# 10. Áudio

O protótipo utiliza efeitos sonoros para ações do jogador, inimigos, interações do cenário e encontros com o chefe. Os sons são recursos de terceiros sob licença CC0; as fontes e atribuições registradas estão em [CREDITS.md](../CREDITS.md). A lista de créditos consultada não identifica uma trilha musical.

---

# 11. Animação

Todas as animações utilizadas no protótipo são recursos produzidos internamente pela equipe de desenvolvimento.

---

# 12. Arquitetura de Software

O jogo é organizado em cenas reutilizáveis e scripts GDScript separados por responsabilidade. O jogador é composto por componentes de movimentação, câmera, arma, parry, lançador de granadas, vida, interação e morte. Inimigos e o chefe utilizam máquinas de estados para organizar seus comportamentos.

Gerenciadores globais (autoloads) coordenam sistemas compartilhados, como carregamento de fases, jogador, munição, colecionáveis, dificuldade, configurações e salvamento. As fases são montadas como cenas Godot; mapas `.map` são importados com o plugin FuncGodot.

---

## Tecnologias Utilizadas

| Categoria | Ferramenta / uso |
| --------- | ---------------- |
| Engine | Godot 4.7 |
| Linguagem | GDScript |
| Mapas | Arquivos `.map`, importados pelo FuncGodot |
| Testes | GUT para testes unitários |
| Versionamento | Git e GitHub; branches `main`, `dev` e branches de funcionalidades, como `dash` e `difficulty_system` |
| Modelos e artes | Produção própria e contribuição de Ricardo; recursos de terceiros são creditados em [CREDITS.md](../CREDITS.md) |

---

# 13. Testes e Playtests

## Testes unitários

O projeto contém 30 arquivos de testes unitários, executados com o framework GUT. Eles cobrem componentes e sistemas como movimentação, armas e projéteis, vida, inimigos, upgrades, salvamento e configurações. A existência desses testes não significa necessariamente que foi adotado TDD.

## Playtest

| Data | Participantes | Procedimento | Resultados e pontos de atenção |
| ---- | ------------- | ------------ | ------------------------------ |
| 26/10/2026 | 10 | Jogaram individualmente, sem instruções prévias, em computadores desktop. | 10/10 avaliaram controles e diversão com notas 4 ou 5; 9/10 avaliaram as mecânicas com notas 4 ou 5. Seis participantes elogiaram a luta contra o chefe. Foram apontadas dificuldade elevada, velocidade do personagem, locais de recuperação de vida e legibilidade da munição. |

## Melhorias implementadas após o playtest

- Ajustes de dificuldade.
- Mais locais para recuperar vida.
- Mais feedback visual ao acertar inimigos.
- Ajustes na velocidade do personagem.
- Implementação do dash.
- Melhor visibilidade da quantidade de munição.

---

# 14. Cronograma

| Data       | Milestone           |
| ---------- | ------------------- |
| 25/10/2026 | Entrega da build de playtest |
| 26/10/2026 | Realização do playtest com 10 participantes |

## Processo de desenvolvimento e versionamento

O código é versionado com Git e hospedado em um repositório privado no GitHub. O fluxo informado utiliza as branches `main`, `dev` e branches de funcionalidades, como `dash` e `difficulty_system`. Não foi utilizado um quadro Kanban; a organização e o acompanhamento diário das tarefas foram identificados como pontos a melhorar.

---

# 15. Riscos do Projeto

| Risco             | Impacto           | Mitigação                    |
| ----------------- | ----------------- | ---------------------------- |
| IA muito complexa | atraso no projeto | simplificar comportamento    |
| performance baixa | experiência ruim  | otimizar ou reduzir inimigos |

---

# 16. Limitações Conhecidas

- O protótipo atual possui 3 fases jogáveis e 1 chefe; as demais fases e chefes previstos ainda estão planejados.
- O jogo não inclui suporte a workshop de níveis customizados.

---

# 17. Decisões Importantes

| Momento | Decisão | Motivo |
| ------- | ------- | ------ |
| Após o playtest de 26/10/2026 | Implementar ajustes de dificuldade, vida, feedback de acerto, velocidade, dash e leitura da munição. | Responder aos pontos levantados pelos participantes; as melhorias estão disponíveis na build atual. |

---

# 18. Créditos

Ricardo contribuiu com alguns modelos e artes criados para o projeto. Os recursos de terceiros utilizados são licenciados sob CC0; suas fontes e atribuições estão registradas em [CREDITS.md](../CREDITS.md).

---

# 19. Reflexão Final

Um dos principais desafios foi encontrar formas de tornar o jogo divertido e trabalhar com inteligência artificial para jogos, uma área nova para mim. Durante o desenvolvimento, aprendi sobre máquinas de estados finitos (FSM) e árvores de comportamento (BT), que são úteis para estruturar os comportamentos do projeto.

O processo de desenvolvimento ocorreu como esperado. Para um próximo projeto, eu melhoraria a documentação e a organização das tarefas. A falta de um quadro Kanban ou de outro recurso de acompanhamento dificultou visualizar o que havia sido feito em cada dia e acompanhar o progresso.