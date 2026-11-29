# 🏴‍☠️ Tesouro dos Pontos Cardeais

> Um jogo educativo de exploração em perspectiva top-down, desenvolvido em Godot Engine, voltado ao ensino de orientação espacial e pontos cardeais.

---

## 📖 Sobre o Jogo

**Tesouro dos Pontos Cardeais** coloca o jogador no papel de um pirata que percorre ilhas misteriosas em busca de um tesouro escondido. Para encontrá-lo, é preciso interpretar uma série de pistas escritas exclusivamente com linguagem geográfica — Norte, Sul, Leste, Oeste — e contagem de passos.

O desafio está em **traduzir instruções cardinais em movimentos precisos** pelo mapa. Nada de setas indicativas ou marcadores no chão: a única bússola disponível é a rosa dos ventos fixa na HUD, e o sucesso depende de raciocínio espacial genuíno.

O jogo é inspirado na proposta pedagógica do artigo *Geonde?* (2024), que fundamenta o uso de jogos digitais para o ensino de orientação espacial e pontos cardeais no contexto da Educação Básica.

---

## 🎮 Gameplay

### Loop Principal

```
Menu Principal
  └─► Fase 1
        ├─ Leia as pistas na HUD
        ├─ Navegue pelo mapa usando os pontos cardeais
        ├─ Pressione ESPAÇO no local que você acredita ser o tesouro
        │       ├─ ACERTO → animação de poeira + +10 pts → Fase 2
        │       └─ ERRO   → perde uma vida → 0 vidas = Derrota
        └─► Fase 2
                └─ [mesma dinâmica, dificuldade maior]
                        └─ ACERTO → Tela de Vitória 🏆
```

### Controles

| Ação | Tecla principal | Tecla alternativa |
|---|---|---|
| Mover para o **Norte** | `W` | `↑` |
| Mover para o **Sul** | `S` | `↓` |
| Mover para o **Leste** | `D` | `→` |
| Mover para o **Oeste** | `A` | `←` |
| **Cavar** | `Espaço` | — |
| **Resetar posição** | `R` | — |

> Os nomes das ações no input map (`move_norte`, `move_sul`, `move_leste`, `move_oeste`) foram intencionalmente mapeados para o vocabulário geográfico, tornando os pontos cardeais parte integrante da mecânica.

---

## 🧩 Mecânicas Principais

### Movimentação em Grid
O mundo é dividido em células de **16 × 16 pixels**. O personagem sempre ocupa exatamente uma célula e se desloca de forma discreta — uma célula por vez. Cada passo é suavizado por uma animação de **0,2 segundos**, que bloqueia novos inputs enquanto o movimento está em andamento.

### Colisão Preventiva
Antes de qualquer deslocamento, um `RayCast2D` aponta para a célula de destino. Se houver um objeto sólido no caminho (árvore, rocha, edifício etc.), o movimento é cancelado — sem atravessar nada.

### Sistema de Vidas
O jogador começa com **3 vidas**. Cada cavada incorreta consome uma vida. Não há recuperação de vidas entre tentativas, nem entre fases — a pressão acumula ao longo da jornada.

### Sistema de Pontuação
Cada tesouro encontrado vale **+10 pontos**. Com duas fases, a pontuação máxima possível é **20 pontos**, exibida ao final seja na vitória ou na derrota.

### Efeitos Visuais de Escavação
Ao pressionar ESPAÇO, dois feedbacks visuais são possíveis:
- ✅ **Acerto** → animação de poeira (`dust`)
- ❌ **Erro** → animação de explosão (`explosion`)

### Resetar Posição
A qualquer momento, `R` retorna o personagem ao ponto de partida da fase — útil quando o jogador se perde durante a leitura das pistas.

---

## 🗺️ As Fases

### Fase 1 — Ilha Inicial
- **Tema:** Ilha com vegetação e tocos de árvore
- **Pistas:** 5 instruções cardinais
- **Marcos visuais:** Árvores, tocos, construções

### Fase 2 — Ilha das Rochas
- **Tema:** Ilha com rochas, machado cravado e vegetação densa
- **Pistas:** 6 instruções cardinais (sequência mais longa e complexa)
- **Progressão:** Marcos menos óbvios, múltiplas rochas e risco acumulado de vidas

A dificuldade cresce entre as fases tanto pela complexidade das rotas quanto pelo fato de que **as vidas não se recuperam** entre elas.

---

## 🖥️ Interface e Arte

- **Resolução base:** 1920 × 1080 (16:9), adaptável a outras resoluções
- **HUD permanente:** ícones de vida, placar, rosa dos ventos e painel de pistas
- **Arte:** [Tiny Swords (Free Pack)](https://pixelfrog-assets.itch.io/tiny-swords) para ambiente, edifícios e efeitos de partícula
- **Personagem:** sprite animado de pirata com animações `idle` e `run`
- **Cursor customizado** e câmera centrada no personagem com zoom 2×

---

## 🏗️ Estrutura do Projeto

```
projeto-final/
├── project.godot           # Configuração do projeto, input map, autoloads
├── player.gd               # Lógica do personagem (movimentação, colisão, escavação)
├── ui.gd                   # Lógica da HUD (vidas, pontuação, pistas)
├── assets/
│   ├── backgrounds/        # Imagens de fundo (menu, vitória, derrota)
│   ├── skin/               # Sprites do personagem
│   ├── Tiny Swords (Free Pack)/   # Arte de ambiente e objetos
│   └── ui/                 # Cena da HUD, ícones, bússola, cursor
├── entitities/
│   └── player.tscn         # Cena do personagem (CharacterBody2D)
├── scenes/
│   ├── main_menu.tscn/.gd  # Menu principal
│   ├── level_1.tscn/.gd    # Fase 1
│   ├── level_2.tscn/.gd    # Fase 2
│   ├── victory.tscn/.gd    # Tela de vitória
│   ├── defeat.tscn/.gd     # Tela de derrota
│   └── treasure_point.tscn # Marcador de posição do tesouro
├── scripts/
│   └── game_manager.gd     # Autoload global — estado da partida e sinais
└── tilesets/
    ├── agua_tileset.tres    # Tileset da água
    ├── borda_tileset.tres   # Tileset da borda/costa
    ├── ilha_tileset.tres    # Tileset do chão da ilha
    └── objetos_tileset.tres # Tileset de objetos colidíveis
```

### Arquitetura — GameManager

O `GameManager` é registrado como **Autoload** e funciona como ponto central de estado da partida. Toda comunicação entre o estado do jogo e os elementos visuais (HUD, animações, transições de cena) acontece via **sinais GDScript**:

| Sinal | Significado |
|---|---|
| `lives_changed` | Número de vidas foi alterado |
| `score_changed` | Pontuação foi alterada |
| `level_completed` | Tesouro foi encontrado |
| `game_over` | O jogador ficou sem vidas |

---

## 🛠️ Como Executar

### Pré-requisitos
- [Godot Engine 4.x](https://godotengine.org/download) (recomendado: versão 4.3+)

### Passos
1. Clone ou baixe este repositório
2. Abra o Godot Engine
3. Clique em **"Import"** e selecione o arquivo `project.godot` dentro da pasta `projeto-final/`
4. Pressione **F5** (ou clique em ▶) para rodar o projeto

> O jogo abrirá direto no menu principal. Nenhuma configuração adicional é necessária.

---

## 🚀 Possíveis Expansões Futuras

Funcionalidades não implementadas na versão atual, mas documentadas para iterações futuras:

- 🔊 **Trilha sonora e efeitos sonoros** — passos, cavada, jingles de vitória/derrota
- 🧭 **Rosa dos ventos dinâmica** — rotação com base na orientação do mapa
- 🌑 **Fase sem bússola** — orientação apenas pelas sombras dos objetos
- 🗺️ **Fases adicionais** — layouts mais complexos, pontos colaterais (Nordeste, Sudoeste etc.)
- 🎮 **Suporte a gamepad** — mapeamento para controles analógicos
- 🏆 **Placar de recordes local** — highscore salvo em arquivo
- 📚 **Modo de aprendizado guiado** — tutoriais interativos para iniciantes

---

## 📋 Ficha Técnica

| Atributo | Valor |
|---|---|
| **Engine** | Godot 4.x |
| **Linguagem** | GDScript |
| **Plataforma** | PC (Windows / Linux) |
| **Renderização** | GL Compatibility |
| **Resolução base** | 1920 × 1080 |
| **Gênero** | Puzzle / Exploração educativa top-down |
| **Sessão típica** | 5–15 minutos |
| **Arte** | Tiny Swords (Free Pack) |

---

## 📄 Licença

A arte utilizada neste projeto pertence ao pack **Tiny Swords (Free Pack)**, distribuído gratuitamente pelo autor original. Consulte os termos de uso do pack para maiores informações.

Este projeto foi desenvolvido para fins **acadêmicos e educacionais**.
