# Listua — Identidade Visual e Design System (Atlântico)

## 1. Essência da Marca
- **Nome oficial**: **Listua** (*Lis-tu-a*)
- **Tagline principal (PT-BR)**: *"Sua lista, feita junto."*
- **Tagline internacional (EN)**: *"Your shared list, effortlessly in sync."*
- **Personalidade**: Acolhedora, moderna, inteligente, limpa e colaborativa — com acabamento comercial de alto nível.

---

## 2. Logotipo e Arquitetura do Símbolo

O símbolo do **Listua** combina três elementos em traço contínuo e geométrico:
1. **Cesta estilizada**: contorno arredondado com alça em arco suave — remete às compras sem ficar preso a carrinhos genéricos de supermercado.
2. **Linhas de lista**: duas barras horizontais internas representando itens organizados com clareza.
3. **Ponto vivo verde-água (`#62D6B8`)**: simboliza colaboração em tempo real e progresso concluído.

### Versões oficiais
- **Horizontal (Dark / Light)**: [`listua_logo_horizontal_dark.svg`](../assets/brand/listua_logo_horizontal_dark.svg) e [`listua_logo_horizontal_light.svg`](../assets/brand/listua_logo_horizontal_light.svg) — uso em splash, onboarding, cabeçalhos web e materiais institucionais.
- **Compacta / Símbolo (Dark / Light)**: [`listua_mark_dark.svg`](../assets/brand/listua_mark_dark.svg) e [`listua_mark_light.svg`](../assets/brand/listua_mark_light.svg) — uso em barra superior do app, favicon, avatar de notificações e selos (legível até `24px`).
- **Ícone de Aplicativo**: [`listua_app_icon.svg`](../assets/brand/listua_app_icon.svg) — gradiente sutil Atlântico (`#19334A` → `#0B1B2B`) com brilho verde-água discreto e margem de segurança de 22% para máscaras iOS/Android.

---

## 3. Paleta de Cores — Atlântico (Contraste WCAG AA/AAA)

| Token Semântico | Dark Theme (Padrão) | Light Theme | Uso |
|---|---|---|---|
| `bg.canvas` | `#0B1B2B` | `#DCE4EC` | Fundo principal das telas (cinza azulado fosco no Light — zero branco puro) |
| `bg.surface` | `#13273A` | `#E5ECF2` | Cards primários e folhas em cinza suave para conforto ocular |
| `bg.surfaceElevated` | `#19334A` | `#EDF2F6` | Cards em destaque, bottom sheets e navegação (sem estourar brilho) |
| `bg.surfaceSubtle` | `#1E3C56` | `#D1DCE6` | Chips, campos de busca e estados hover/pressed |
| `border.subtle` | `#24445F` | `#BCCAD8` | Divisores e contornos suaves |
| `text.primary` | `#EDF3F7` | `#11202E` | Títulos, nomes de produtos e valores principais (contraste > 12:1) |
| `text.secondary` | `#A9BAC9` | `#3E5366` | Metadados, unidades, subtítulos (contraste > 6.5:1) |
| `text.muted` | `#7A92A6` | `#576C80` | Placeholders e labels auxiliares |
| `brand.primary` | `#78B8F5` | `#1A5FA6` | Ações principais, botões primários, foco e links |
| `brand.primarySoft` | `#A8D4F8` | `#CDE0F2` | Highlights, ícones de destaque e badges primários |
| `brand.onPrimary` | `#081624` | `#EDF2F6` | Texto/ícone sobre botão primário (contraste > 7:1) |
| `accent.progress` | `#62D6B8` | `#138268` | Progresso de compras, check comprado e presença ao vivo |
| `accent.progressSoft` | `#163B3D` | `#CBE6DF` | Fundo de badges de progresso e atividade colaborativa |
| `semantic.warning` | `#F5B971` | `#A85F0C` | Orçamento próximo do limite (> 85%) |
| `semantic.danger` | `#F27B82` | `#B8323F` | Exclusão, orçamento excedido e erros de validação |

> **Regra de acessibilidade**: Nenhum estado depende exclusivamente de cor. Itens comprados combinam check preenchido + risco sutil + opacidade controlada + rótulo semântico (`"Comprado"`).

---

## 4. Tipografia (Escalável e Mobile-First)

- **Família principal**: `Plus Jakarta Sans` (títulos, wordmark, números com `tabular-nums`) e `Inter` (corpo e leitura densa em listas), com fallback limpo para fontes do sistema.
- **Escala tipográfica**:
  - `display`: `28sp` / `34sp` — Bold (`700`), tracking `-0.02em` (saudação e destaque)
  - `headline`: `22sp` / `28sp` — Bold (`700`), tracking `-0.015em` (título de tela/lista)
  - `title`: `18sp` / `24sp` — SemiBold (`600`) (títulos de seção e cards)
  - `bodyLarge`: `16sp` / `22sp` — Medium (`500`) (nome do produto no Modo Mercado)
  - `body`: `15sp` / `21sp` — Regular (`400`) (descrições, observações)
  - `label`: `13sp` / `18sp` — SemiBold (`600`) (chips, unidades, badges)
  - `caption`: `12sp` / `16sp` — Medium (`500`) (carimbos de tempo e metadados — mínimo absoluto `12sp`)
- **Acessibilidade**: Respeito total ao `textScaler` do sistema até `2.0x` sem truncamento crítico.

---

## 5. Espaçamento, Raios e Profundidade

- **Grid base**: múltiplos de `4dp` (`4, 8, 12, 16, 20, 24, 32`).
- **Alvos de toque**: mínimo `48x48dp` em todo o app; **mínimo `56dp` de altura** nos itens e botões principais do **Modo Mercado** (uso confortável com uma mão).
- **Raios**:
  - Botões / Inputs: `14dp`
  - Cards padrão: `20dp`
  - Cards destaque / Bottom Sheets: `24dp`
  - Chips / Pills / Progresso: `999dp`
- **Profundidade**:
  - Dark Theme: separação por luminosidade de superfície (`#0B1B2B` → `#13273A` → `#19334A`) + borda sutil `1px` em `#24445F`, evitando sombras pesadas.
  - Light Theme: contraste suave de superfície (`#EDF3F7` → `#F6F9FC` → `#FFFFFF`) + sombra difusa fria `rgba(11, 27, 43, 0.06)`.

---

## 6. Motion & Microinterações (Meta 60 FPS)

- **Curvas**:
  - Entrada / expansão: `cubic-bezier(0.22, 1, 0.36, 1)` (`Curves.easeOutCubic`)
  - Resposta tátil / check: spring leve (`220ms`, leve overshoot controlado)
  - Saída / fechamento: `cubic-bezier(0.4, 0, 1, 1)` (`180ms`)
- **Durações padrão**:
  - Micro feedback (botão, check): `140–220ms`
  - Progresso e reordenação de item: `260–340ms`
  - Transição entre telas / Modo Mercado: `280–320ms`
- **Movimento reduzido**: Quando `MediaQuery.disableAnimations` (ou preferência do usuário no Perfil) estiver ativo, substitui deslocamentos/springs por cross-fades curtos (`100ms`) ou atualização direta.

---

## 7. Padrões de Componentes

1. **Card de Lista Ativa**: título, avatares dos colaboradores com ponto verde-água ao vivo, barra de progresso animada, contador (`14/20 itens`), pílula de orçamento opcional e CTA único *"Continuar compra"*.
2. **Linha de Produto (Planejamento vs. Mercado)**:
   - *Planejamento*: miniatura/ícone de categoria, nome, quantidade + unidade, observação, preço estimado opcional e ações rápidas.
   - *Modo Mercado*: altura generosa (`>= 64dp`), área inteira tocável para marcar comprado com uma mão, animação fluida de check + atualização imediata da barra de progresso fixa no topo.
3. **Barra de Adição Rápida**: input inline no rodapé/topo da lista para adicionar itens sem trocar de tela + botão expandido para foto, unidade, observação, preço estimado e slots preparados para *Código de Barras* e *Scanner de Preço* (futuros).
4. **Navegação Inferior**: 4 destinos claros (`Listas`, `Mercado`, `Histórico`, `Perfil`) com rótulo visível, contraste alto e indicador pill suave.
