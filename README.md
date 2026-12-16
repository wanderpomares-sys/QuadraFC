# QuadraFC

Fut de quadra e society, campeonato, rateio da quadra, churrasco e TV do bar num app só.

- **App:** https://quadrafc.com.br
- **Perfis:** organizador do fut, galera, organizador de campeonato, bar ou quadra
- **Tecnologia:** um único `index.html` (PWA), Supabase para login com Google e sincronização, Google Analytics 4. Versão 1 gratuita e sem anúncios

## Arquivos
| Arquivo | Para que serve |
|---|---|
| `index.html` | O app inteiro; configuração no bloco `CONFIG` no topo do script |
| `manifest.webmanifest`, `sw.js`, `icons/` | Instalação no celular e no computador e uso sem internet |
| `supabase.sql` | Cria o banco (arenas; a tabela de palpites ficou sem uso) com as regras de segurança |
| `CNAME` | Domínio do GitHub Pages |
| `GUIA-DE-INSTALACAO.md` | Passo a passo: domínio, Analytics, login com Google |
