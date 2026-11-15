# Game Design Document (GDD)

# Control-P

**Aluno:** João Miguel de Castro Menna

**E-mail:** joao.menna@catolica.edu.br

**Status do Projeto:**
Pesquisa / Prototipagem / **Produção** / Beta / Finalizado

**Versão do Documento:** v0.1

**Última atualização:** 13/05/2026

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
| Build jogável             | Ainda Indisponível                                |
| Repositório (privado)     | [GitHub](https://github.com/mennaverse/control-p) |
| Vídeo gameplay (opcional) | [Youtube](https://youtu.be/Im8hPrAoleY)           |
| Instruções de execução    | Ainda Indisponível                                |

---

# 3. Pesquisa e Referências

## Jogos de Referência

para cada jogo descreva brevemente o jogo, os aspectos que inpiram. Adicione imagens para ilustrar.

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

Liste hipóteses que serão testadas durante o desenvolvimento.

| Hipótese                                              | Como será testada                                                                                                                    |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Jogadores gostam de progressão rápida                 | Playtest com fases curtas                                                                                                            |
| A fraqueza elemental é intuitiva pelo visual          | O jogador alterna para munição inflamável baseado em pistas visuais                                                                  |
| O Parry é viável em alta velocidade                   | Testar janela de parry generosa que retorna o projétil inimigo                                                                       |
| Mudança de tom pós-bosses gera impacto emocional      | Medir o tempo que o jogador leva para perceber que os inimigos estão fugindo e anotar se isso causa desconforto ou sensação de poder |
| Os jogadores se divertem com a experiência de jogo    | Avaliar as respostas à pergunta sobre diversão no formulário de playtest.                                                            |
| As mecânicas do jogo são interessantes                | Avaliar as respostas à pergunta sobre interesse nas mecânicas no formulário de playtest.                                             |
| Os controles respondem como esperado                  | Avaliar as respostas à pergunta sobre os controles no formulário de playtest.                                                        |
| A luta contra o chefe é um ponto forte da experiência | Agrupar e contabilizar os feedbacks abertos sobre o que funcionou no jogo.                                                           |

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

- 9 fases (6 de chefes, 3 níveis normais)
- 2 tipos de inimigos diferentes para cada chefe, mais uns 3 inimigos comuns
- 7 mecânicas principais
- suporte a mouse, teclado e controle

## O jogo não inclui

- multiplayer online
- workshop de níveis customizados (ainda)

---

# 7. Prototipagem

Descreva os protótipos realizados durante o desenvolvimento.

| Protótipo        | Objetivo            | Resultado |
| ---------------- | ------------------- | --------- |
| movimento básico | validar controle    | aprovado  |
| combate          | testar ritmo        | aprovado  |
| upgrades         | testar jogabilidade | aprovado  |

---

# 8. Interface (UI/UX)

## HUD

(Temporário)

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
