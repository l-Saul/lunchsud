# Segurança

## Como reportar uma falha

Use o reporte privado do GitHub: aba **Security** do repositório, botão
**Report a vulnerability**. Não abra issue pública com os detalhes da falha.
Conte o que acontece, como reproduzir e o que fica exposto.

## O que está coberto

A versão em produção, em `https://lunchsud.vercel.app`, publicada a partir da
branch `master`.

## Como o site se protege

- **Entrada:** toda rota de API valida o que recebe
  (`src/lib/server/validation.ts`): teto de tamanho do corpo, formato e charset.
- **Banco:** o navegador (`anon` e `authenticated`) só lê `id`, `ala_id`,
  `data` e `nome` de `agendamento`. Telefone, as outras tabelas e toda escrita
  são só do service-role, cuja chave fica no servidor. Tabela nova nasce sem
  acesso para o navegador.
- **Sem SQL montado à mão:** toda consulta passa pelo query builder do
  Supabase, que é parametrizado.
- **Outros sites:** as rotas que leem sessão recusam POST vindo de outro site
  (`Sec-Fetch-Site` e `Origin`), além do cookie `SameSite=Lax`.
- **Erros:** a mensagem do banco nunca chega ao navegador.
- **Pedido de ala nova:** campo-armadilha, tempo mínimo de 5 segundos no
  formulário, no máximo 10 pedidos pendentes e nada público antes da aprovação.
- **Sem limite por IP, de propósito:** muitas pessoas agendam do mesmo Wi-Fi. Se
  houver abuso, a resposta é uma regra de rate limit no Firewall da Vercel.
- **Cron:** a rota do aviso diário exige o `CRON_SECRET`.
- **Cabeçalhos:** HSTS, `X-Frame-Options: DENY`, `X-Content-Type-Options:
  nosniff`, `Referrer-Policy` e `Permissions-Policy`.
- **Segredos:** só o `.env.example`, sem valores, vai para o git. O GitHub
  procura segredo em todo push e recusa o push que tiver um.

## Dependências

- O GitHub Actions roda `npm audit --omit=dev --audit-level=moderate` em todo
  push. Falha nova deixa o push vermelho.
- O Dependabot avisa de falha conhecida nas dependências e abre, toda segunda,
  um PR contra a `dev` com as atualizações de npm e do GitHub Actions.
