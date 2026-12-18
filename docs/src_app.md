# `src/app/`: estrutura global e configuração

O que vale para todas as páginas: organização das rotas, layout raiz, tema e CSS
global, 404, manifest, robots, sitemap, imagem de prévia do site, `proxy.ts` e
os arquivos de configuração.

## Organização das rotas

```
src/app/
  (member)/          sem login: home e página da ala
  (leader)/          área do líder: admin, acesso, redefinir-senha, dashboard
  api/               rotas de API (URLs em português = contrato)
  auth/confirmar/    link dos e-mails do Supabase Auth
  layout.tsx · globals.css · not-found.tsx · manifest.ts · robots.ts · sitemap.ts
  opengraph-image.tsx
src/proxy.ts         renova a sessão nas rotas do líder e recusa POST de outro site
```

- `(member)` e `(leader)` são **grupos de rota**: os parênteses fazem o Next
  ignorar o nome na URL. Só separam as duas áreas na árvore (`/admin`, não
  `/(leader)/admin`).
- `_components/` dentro de uma rota é **pasta privada**: o `_` faz o Next não
  criar rota. Componente de uma página só fica ali; o que 2+ páginas usam vai
  para `src/components/`.
- Pastas de rota e de API ficam **em português** (são URLs); o resto, em inglês.

## `layout.tsx`: layout raiz

- **Fontes** (`next/font/google`): Source Sans 3 (corpo) e Source Serif 4
  (títulos), a família tipográfica oficial da Igreja. Viram as variáveis
  `--font-source-sans` e `--font-source-serif` no `<html>`, usadas pelo tema.
  `display: swap`.
- **Metadata padrão** do site:
  - `metadataBase: urlPublica()` (`NEXT_PUBLIC_BASE_URL` ou
    `https://lunchsud.vercel.app`); nome "Almoço dos Missionários";
  - título padrão "Almoço dos Missionários" (é o da home), **sem template**:
    cada página dá o seu título curto, sem o sufixo do site (ver "Títulos da
    aba" abaixo);
  - descrição (escrita para quem chega na home, em geral a liderança):
    "Calendário simples para alas e ramos organizarem o almoço dos missionários.
    A presidência pede o calendário da ala, e as irmãs agendam pelo link, sem
    precisar criar conta.";
  - palavras-chave sem o nome da Igreja (o site não é oficial) e autor/criador
    "Luis Henrique Engel Saul";
  - `robots: index, follow` (a home é a única página para o Google; ver
    `robots.ts` e `sitemap.ts`). O **canônico** fica só na home
    (`src/app/(member)/page.tsx`, ver [routes_home.md](routes_home.md)), não
    aqui: no layout ele seria herdado por todas as páginas;
  - Open Graph (`pt_BR`, `siteName`, título, descrição) e Twitter
    `summary_large_image`. A imagem vem do `opengraph-image.tsx` (abaixo);
  - `verification.google` **só se** houver a variável `GOOGLE_SITE_VERIFICATION`
    (código do Google Search Console);
  - ícones `lunchsud32x32.png`, `lunchsud512x512.png` e Apple `lunchsud180x180.png`;
  - `appleWebApp` (título "Almoço"), `manifest: /manifest.webmanifest`;
  - `formatDetection.telephone: false`: o iPhone não transforma números em link
    sozinho (o painel mostra telefones e controla isso).
- **Viewport**: `themeColor #003057` (barra do navegador marinho, emendando na
  faixa azul), `colorScheme: 'only light'` (vira `<meta name="color-scheme">`;
  ver abaixo) e largura do aparelho. **Sem `interactiveWidget`**: o teclado do
  celular fica por cima da página (o padrão), e quem cuida dos campos dentro de
  modal é o `Modal` (ver [src_components.md](src_components.md)).
- `<html lang="pt-BR">`. `<body>` em coluna com `min-h-screen`: o conteúdo fica
  num `flex-1` e o **`Footer`** vai para o fim, em todas as páginas.
- `body` com **fundo creme** (`bg-cream`) e texto escuro (`text-text`). O azul é
  só a faixa do cabeçalho de cada página (`HeaderBand`, ver
  [src_components.md](src_components.md)).
- O **`<html>` é azul-marinho** (`background-color: var(--color-primary)` no
  `globals.css`). Ele só aparece quando a pessoa puxa a tela além do começo ou
  do fim no celular (o "puxão" do iPhone e do Android): assim o que aparece
  emenda com a faixa azul do topo e com o rodapé azul, em vez de um branco que
  destoava (pedido do dono). O conteúdo continua creme, porque o `body` tem
  `min-h-screen`.
- **`<Analytics />` e `<SpeedInsights />`**, depois do `Footer`. O primeiro
  (`@vercel/analytics/next`) conta páginas vistas e visitantes, sem cookie, no
  Web Analytics da Vercel; o segundo (`@vercel/speed-insights/next`) mede as
  Core Web Vitals de cada visita, no Speed Insights. Os scripts carregam com
  `defer` de `/_vercel/insights/` e `/_vercel/speed-insights/`, fora do
  `matcher` do `proxy.ts`; no `next dev` só registram no console.

## `globals.css`: tema e CSS global

### Tokens do tema (`@theme`, Tailwind 4)

Paleta da Igreja (valores do site oficial, `churchofjesuschrist.org`); só
`cream` e `accent-soft` são tons de apoio, clareados para fundo.

| Token | Cor | Uso | Contraste |
|---|---|---|---|
| `primary` | `#003057` marinho | textos do calendário, medalhões, fundo de modal e de aviso | branco sobre ele 13,46:1 |
| `secondary` | `#006184` azul de ação | botões, dia escolhido, links, foco, interruptor ligado, "Salvo." | branco sobre ele 6,90:1 |
| `accent` | `#bd0057` framboesa | dia ocupado, remover, erros, fitinha, toque feminino | sobre branco 6,36:1 |
| `accent-soft` | `#fdecf1` rosa-claro | fundo de destaque suave (dia ocupado, caixa de erro) | framboesa sobre ele 5,59:1 |
| `accent-on-dark` | `#fda1b2` rosa | texto rosa **sobre o azul** (o framboesa some ali). Hoje sem uso: avisos ficam no claro | sobre a faixa ≥ 5,5:1 |
| `gold` | `#ffb81c` dourado | **só enfeite**: fitinha, divisórias, miolo da flor; e o foco dentro da faixa azul | sobre a faixa ≥ 6:1; sobre branco 1,7:1 (nunca texto no claro) |
| `cream` | `#faf7f5` creme | fundo de todas as páginas (`body`) | texto secundário sobre ele 6,83:1 |
| `background` | `#ffffff` | cartões | — |
| `text` | `#212225` | texto principal | sobre branco 15,91:1 |
| `muted` | `#53575b` | texto secundário | sobre branco 7,29:1 |
| `faded` | `#676b6e` | cinza "apagado" que ainda se lê: dia que já passou, placeholder | sobre branco 5,38:1 |

**Não existe verde no site** (o verde-água antigo, `#1fb9a0`, dava 2,46:1 com
texto branco). Sucesso = azul + texto. O rosa não é cor de botão de confirmar:
ele já diz "ocupado", "erro" e "remover".

Use os tokens (`bg-primary`, `text-secondary`…), não hex solto. Exceções que
**precisam** de hex: a imagem do mês e a `Flower` (capturadas pelo
`html-to-image`) e os e-mails (estilos inline).
`--font-sans` e `--font-serif` apontam para as fontes do layout, com fallbacks.

### Animações (`--animate-aparecer`, `--animate-surgir`)

Movimento **só com função** (avisar que algo apareceu), curto e sem deslocar:

- `animate-aparecer`: fade de 200 ms. Mensagens, fundo de modal, lista que acabou de chegar.
- `animate-surgir`: 200 ms, opacidade + escala de 97% para 100%. A caixa do modal "vem para a frente".

**Nunca** em conteúdo que vem do servidor: esconderia a página até o CSS rodar.
Regras completas de animação no `CLAUDE.md`.

### Base

- **Tamanho da letra:** `html { font-size: 100% }` (**16px**, em % para
  respeitar o zoom e o tamanho de letra do sistema), igual no celular e no
  computador. `scroll-behavior: smooth`.

  **Escala por papel** (o que vale é o papel do texto, não a tela):

  | Papel | Classe | Tamanho |
  |---|---|---|
  | Título da página (o `h1` da faixa, em toda página) | `text-3xl` (`sm:text-4xl`) | 30px (36px a partir de 640px) |
  | Título de estado dentro de um cartão ("Olá, Rita!", "Link expirado") | `text-xl` | 20px |
  | Título de cartão do painel e de modal; nome do site na faixa; nome da ala na home; a instrução da página da ala ("Toque em um dia livre…", `h2`) | `text-xl` | 20px |
  | Subtítulo de seção; instrução ("Toque na sua ala:"); mensagem de resposta; botão principal; campo de formulário; abas do mês; número do dia | `text-lg` | 18px |
  | Texto, rótulo, botão do painel, legenda, dica, erro, rodapé | `text-base` | **16px, o mínimo** |

  Histórico (24/10/2026): 18px fixo e a letra que crescia com a tela (até
  22px) ficaram grandes demais para o dono; reduzir tudo junto (base 15,4px)
  deixou legenda, rodapé e erros com 13,5px. A medição no Chromium mostrou o
  problema: títulos grandes demais e textos pequenos demais ao mesmo tempo. A
  saída foi a base 16px com a escala acima: títulos e instruções diminuíram,
  textos pequenos subiram para 16px.

  **Como medir de novo:** Playwright/Chromium a 390×844, percorrendo cada
  tela (inclusive modais e mensagens) e listando `getComputedStyle().fontSize`
  de todo texto visível, agrupado pelo papel (título, botão, rótulo, campo,
  erro, rodapé). Nada pode sair abaixo de 16px.
- `scroll-padding-top: var(--altura-aviso, 0px)`: com um aviso do `NoticeBar`
  no topo, o elemento com foco do teclado rola para baixo dele, nunca fica
  escondido (a variável é gravada pelo próprio `NoticeBar`).
- `h1, h2, h3` com serifa (estética serena, como o site da Igreja).
- `body`: suavização de fonte e `text-rendering: optimizeLegibility`.
- `html { color-scheme: only light }` (e a meta do layout): o site é só claro.
  Sem isso, o modo escuro forçado do Chrome/Samsung Internet pode inverter as
  cores e estragar o contraste medido.
- `:focus-visible`: contorno de 3px com afastamento de 2px na cor
  `var(--focus-color, var(--color-secondary))`: **azul** no fundo claro
  (6,90:1); a `HeaderBand` troca `--focus-color` para **dourado**, porque o azul
  some sobre o azul (1,89:1). Componente que precise de outra cor de foco muda
  a variável, não o `outline`.

- `::placeholder`: cor `faded` (5,38:1) e `opacity: 1` em todo campo. O
  cinza padrão do navegador (e o `muted/60` de antes, ~2,8:1) não passava no
  contraste.

### `bg-pday`: o dia de P-day

Utilitário próprio: fundo cinza `#eff0f0` com listrinhas diagonais `#e0e2e2`.
É o segundo sinal do P-day no calendário (não depende só da cor) e entra
também no quadradinho da legenda.

### `bg-band`: o "céu" da faixa do cabeçalho

Utilitário próprio (`@utility bg-band`), usado só pela `HeaderBand`: gradiente
marinho (`#0b3a66` → `#003057` → `#00284a`) com duas "auroras" estáticas em
`radial-gradient`, luz dourada no alto e rosa à direita (as cores de `gold` e
da `Flower`). **Sem verde.** O `background-color` é o `primary`, para o caso de
o gradiente não carregar.

### `prefers-reduced-motion`

Quem pede menos movimento no sistema: animações e transições zeradas
(0,01 ms) e rolagem sem suavização. **Exceção: `.animate-spin`** continua
girando, devagar (1,5 s, infinito). O spinner é o aviso de "carregando", não
enfeite: parado, a pessoa acha que travou e toca de novo.

### `.scrollbar-mobile`

Barra de rolagem fina até 767px (Firefox `scrollbar-width: thin`; Chrome/Safari
6px, polegar cinza translúcido). **Hoje nenhum componente usa a classe.**

### Títulos da aba

A aba do celular e do navegador mostra só o começo do título (~20 letras), então
ele é **curto e começa pelo que importa**. Não há o sufixo
" · Almoço dos Missionários" (ele empurrava o que importa para fora da aba); o
ícone da aba já mostra que é o site.

| Página | Título |
|---|---|
| `/` | Almoço dos Missionários |
| `/[slug]` | o nome da ala ("Ala Ecoville") |
| `/admin` | Entrar |
| `/acesso` | Acesso ao painel |
| `/redefinir-senha` | Nova senha |
| `/dashboard` | Painel da ala |
| ala inexistente e 404 | Página não encontrada |

Página nova: título de até ~20 letras, sem o nome do site.

## `not-found.tsx`: 404 do site

Na prática, link de ala digitado errado ou de uma ala que não existe mais. Em
vez da tela padrão do Next (em inglês), um cartão calmo leva à busca de alas da
home (estado → cidade → ala):

- Título da aba: "Página não encontrada" (`metadata` do próprio arquivo, com
  `robots: noindex`), para endereços com mais de um nível (`/a/b`); os de um
  nível caem no `[slug]`, que dá o mesmo título.
- `<HeaderBand title="Página não encontrada" />` no topo e o cartão num
  `<main>` sobre o creme (sem título nem flor no cartão).
- Texto: "Confira o link que você recebeu ou procure a sua ala na página
  inicial." (a home é uma busca por estado e cidade, não uma lista).
- Botão **"Procurar a ala"** → `/`.

Também é usado pelo `notFound()` da página da ala (slug inexistente).

## `manifest.ts`

Web App Manifest (`/manifest.webmanifest`): nome "Almoço dos Missionários",
nome curto "Almoço", descrição "Calendário de almoços dos missionários para alas
e ramos. As irmãs agendam pelo link da ala.", `pt-BR`, `start_url: /`,
`display: standalone`, fundo e tema `#003057`, ícones 512 e 1024.

## `robots.ts`

`/robots.txt`. Cada parte do site tem um público, e os robôs seguem isso:

| Parte | Para quem | Robôs |
|---|---|---|
| `/` (home) | quem quer achar ou pedir uma ala (em geral, a liderança) | **indexada** (está no `sitemap.xml`) |
| `/<slug>` (página da ala) | as irmãs que agendam, pelo link do WhatsApp | **podem ler, mas não indexar** (`noindex, nofollow` na metadata): a página mostra quem recebe os missionários e em que dia; não deve aparecer no Google. Ler precisa ser permitido para a prévia do link (WhatsApp) funcionar |
| `/admin`, `/acesso`, `/dashboard`, `/redefinir-senha`, `/auth/` | a liderança | **proibidas** no `robots.txt` (e `noindex` na metadata) |
| `/api/` | o próprio site | **proibida** |

`sitemap: <site>/sitemap.xml` e `host: <site>`, com `urlPublica()`.

## `sitemap.ts`

`/sitemap.xml` com **só a home** (`changefreq` mensal, prioridade 1). As
páginas de ala ficam de fora de propósito (ver `robots.ts`).

## `opengraph-image.tsx`

A imagem de prévia do site (1200 × 630), usada pela home e por toda página que
não tem a sua: "Almoço dos Missionários", a flor entre linhas douradas e
"Calendário de almoços para alas e ramos", no fundo da faixa azul. Feita pelo
`imagemDePrevia` de `src/lib/server/og-image.tsx` (o mesmo da imagem da ala;
ver [src_lib.md](src_lib.md)). A página da ala tem a dela.

## `src/proxy.ts`

No Next 16 a convenção do "middleware" passou a se chamar **`proxy`** (mesma
função: roda antes da requisição). Aqui ela **renova a sessão do Supabase Auth**
(padrão do `@supabase/ssr`):

1. Cria um `createServerClient` que lê os cookies da requisição e, no `setAll`,
   grava os cookies novos na requisição e na resposta.
2. Chama `supabase.auth.getUser()`. **É essa chamada que dispara a renovação do token.**
3. Devolve a resposta com os cookies atualizados.

**Antes disso, recusa POST de outro site** (`vemDeOutroSite`), só em `/api/`
e só em método que escreve (GET, HEAD e OPTIONS passam):

- `Sec-Fetch-Site` presente e diferente de `same-origin`/`none` (o navegador
  marca `cross-site` ou `same-site`) → 403 `{ error: 'Pedido recusado.' }`;
- `Origin` presente e com host diferente do `Host` (ou `X-Forwarded-Host`), ou
  `Origin: null` → 403;
- sem `Origin`: passa. Quem não manda origem não é navegador e não carrega o
  cookie de ninguém.

É a segunda trava contra um site de fora usar a sessão do líder (a primeira é o
cookie `SameSite=Lax`). O `fetch` das nossas telas manda o próprio endereço e
passa. Testado na bateria de backend de 25/10/2026 (outro site, `null`,
subdomínio parecido, `cross-site`, `same-site` → 403; uso real pelo navegador →
passa).

### `matcher`: só as rotas do líder

```
/dashboard/:path*  /admin/:path*  /acesso/:path*  /redefinir-senha/:path*  /auth/:path*
/api/acesso/:path*  /api/agendamentos/update  /api/agendamentos/delete
/api/ala-atual  /api/alas/criar  /api/alas/pedir  /api/conta  /api/alas/aprovar
/api/alas/recusar  /api/avisos/:path*
```

`/api/alas/pedir` e `/api/conta` são públicas, mas leem a sessão quando há
alguém logado (pedido de ala com a própria conta), por isso entram.

O caminho do membro (home, calendário da ala, `/api/agendar`,
`/api/agendamentos/[slug]`, `/api/alas`) **não tem login**, então vai direto para
a rota, sem esse passo extra. O cron (`/api/cron/avisos`) também fica fora: não
tem sessão, é protegido pelo `CRON_SECRET`. **Rota nova que use sessão
(`getUsuario`/`getContexto`) precisa entrar no matcher.**

## Configuração

### `next.config.ts`

- `reactStrictMode: true`.
- **Modelo dos avisos por e-mail** (`MODELO_EMAIL` =
  `./src/lib/server/email/aviso.html`): se o arquivo não existir, a config lança
  "Falta o modelo dos avisos por e-mail" e o build (e o `dev`) para. E
  `outputFileTracingIncludes` leva o arquivo junto em todas as rotas `/api/**`:
  ele é lido do disco em tempo de execução e, sem isso, poderia ficar fora do
  pacote das funções na Vercel. Ver [src_lib.md](src_lib.md).
- **Headers de segurança** em todas as respostas (`/:path*`):

| Header | Valor | Por quê |
|---|---|---|
| `X-Content-Type-Options` | `nosniff` | impede o navegador de "adivinhar" o tipo do conteúdo |
| `X-Frame-Options` | `DENY` | bloqueia o site dentro de `<iframe>` de terceiros (clickjacking) |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | não vaza a URL completa para outros domínios |
| `Permissions-Policy` | `camera=(), microphone=(), geolocation=()` | desliga APIs sensíveis que o app não usa |
| `Strict-Transport-Security` | `max-age=63072000; includeSubDomains; preload` | força HTTPS por 2 anos (a Vercel já serve HTTPS) |

**CSP ficou de fora de propósito**: o app usa estilos inline (imagem do
calendário) e fontes, que uma CSP malfeita quebraria. Adicionar depois, com
cuidado e testando.

### `eslint.config.mjs`

Configs `core-web-vitals` e `typescript` do `eslint-config-next`, e
`globalIgnores` repetindo os ignores padrão (`.next/**`, `out/**`, `build/**`,
`next-env.d.ts`), que a config própria substitui. `npm run lint` = `eslint src`
(o `next lint` saiu no Next 16). Hoje passa limpo: 0 erros, 0 avisos.

### `postcss.config.mjs`

Só o plugin `@tailwindcss/postcss` (Tailwind 4: o tema fica no `globals.css`,
sem `tailwind.config`).

### `vercel.json`

`"regions": ["gru1"]`: as funções rodam em **São Paulo**, junto do banco
(Supabase `sa-east-1`). Com a função nos EUA, cada consulta cruzava o continente
(~1 s por página). Mantenha os dois juntos.

`"crons"`: um **Vercel Cron** por dia, `"0 11 * * *"` em `/api/cron/avisos`
(lembretes e resumos por e-mail). O horário do cron é **UTC**: 11:00 UTC = 08:00
em São Paulo (o Brasil não tem horário de verão). No plano Hobby a Vercel roda
o cron uma vez por dia e pode atrasar até ~1 hora. A Vercel chama a rota com
`Authorization: Bearer <CRON_SECRET>`; a variável precisa existir no projeto.
Ver [routes_api.md](routes_api.md).

### `tsconfig.json`

`strict`, `moduleResolution: bundler`, `jsx: react-jsx` e o atalho
**`@/*` → `src/*`** (`import { isPday } from '@/lib/date'`).

### `Makefile`

`make` sem comando lista os alvos (`make help`), com a descrição que cada um traz
no próprio arquivo. `make setup` roda `npm ci` e cria o `.env.local` a partir do
`.env.example`, se ele não existir. `make check` é a régua: `npm run typecheck`
(`tsc --noEmit`) e `npm run lint`. `make production` recusa rodar na `master` ou
com alteração sem commit, roda o `check`, faz merge da `dev` na `master` e dá
push; num conflito, desfaz o merge e volta para a `dev` sem publicar.

### `.github/`: CI e Dependabot

- **`workflows/check.yml`** roda, em todo push, os passos do `make check` e mais
  `npm audit --omit=dev --audit-level=moderate`, com o Node do `.nvmrc`. Falha
  nova publicada deixa o push vermelho sem mudança no código: a correção é
  atualizar o pacote, não desligar o passo. Passo novo no `make check` entra aqui
  também.
- **`dependabot.yml`** abre, toda segunda, um PR contra a `dev` com as
  atualizações de npm e do GitHub Actions. As de versão menor e de correção vêm
  num PR só; versão maior vem em PR próprio.

No GitHub ficam ligados os alertas do Dependabot, o reporte privado de
vulnerabilidade e a busca de segredo com bloqueio de push. Como reportar uma
falha e o que o site faz para se proteger estão no
[`SECURITY.md`](../SECURITY.md), que muda no mesmo trabalho quando uma proteção
entra ou sai.

### `.nvmrc`, `engines` e `.editorconfig`

O Node é o 26: o `.nvmrc` vale para o nvm e o Actions, e o `engines` do
`package.json` para a Vercel. Com `engines` aberto (`>=`), a Vercel ignorava a
versão do projeto e avisava a cada build que subiria sozinha de versão maior.
Trocar a versão é trocar os dois e o `@types/node`. O `.editorconfig` fixa UTF-8,
fim de linha `lf` e 4 espaços (2 em JSON e YAML, tab no `Makefile`).

### `.env.example`

A lista das variáveis do `.env.local`, sem valores. Variável nova entra nele e na
tabela do `README.md` no mesmo trabalho.
