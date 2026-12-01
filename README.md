# QuadraFC

Pelada, campeonato, rateio da quadra, churrasco e TV do bar num app só.

- **App:** https://quadrafc.com.br
- **Perfis:** organizador da pelada, galera, organizador de campeonato, bar ou quadra
- **Tecnologia:** um único `index.html` (PWA), Supabase para login com Google e sincronização, Google Analytics 4, AdSense e plano Pro

## Arquivos
| Arquivo | Para que serve |
|---|---|
| `index.html` | O app inteiro; configuração no bloco `CONFIG` no topo do script |
| `manifest.webmanifest`, `sw.js`, `icons/` | Instalação no celular e no computador e uso sem internet |
| `supabase.sql` | Cria o banco (arenas, palpites, assinaturas) com as regras de segurança |
| `CNAME` | Domínio do GitHub Pages |
| `GUIA-DE-INSTALACAO.md` | Passo a passo: domínio, Analytics, login com Google, monetização |
