# QuadraFC: guia para colocar no ar

Tudo já está pronto no código. Falta só preencher 4 campos no começo do `index.html`, que você consegue depois dos passos 2 e 3:

```js
const CONFIG={
  GA_ID:'',              // passo 2
  SUPABASE_URL:'',       // passo 3
  SUPABASE_ANON_KEY:'',  // passo 3
  APP_URL:'https://quadrafc.com.br/', // já preenchido
  DEBUG:false
};
```

Enquanto os campos estiverem vazios, o app funciona normalmente e salva tudo no próprio aparelho.

## Arquivos

| Arquivo | Para que serve |
|---|---|
| `index.html` | O app inteiro |
| `manifest.webmanifest` | Nome, cores e ícones do app instalado |
| `sw.js` | Faz o app abrir sem internet e se atualizar sozinho |
| `icons/` | Ícones do celular, do computador e do iPhone |
| `supabase.sql` | Cria o banco de dados com a segurança configurada |

## 1. Hospedagem e domínio

1. Crie um repositório no GitHub e envie todos os arquivos desta pasta.
2. Em **Settings > Pages**, publique a branch `main`.
3. Aponte o domínio (ex.: `quadrafc.com.br`) em **Settings > Pages > Custom domain** e ative **Enforce HTTPS**.
4. Coloque o endereço final em `APP_URL`.

A instalação no celular só aparece com **HTTPS**.

## 2. Google Analytics 4

1. No Analytics: **Administrador > Criar > Propriedade**, com o nome QuadraFC.
2. Crie um **fluxo de dados Web** com o endereço do app.
3. Copie o **ID de medição** (`G-...`) para `GA_ID`.
4. Para conferir, deixe `DEBUG:true`, abra o app e veja os eventos no console. Depois volte para `false`.

### Eventos que o app já envia

| Evento | Quando acontece | Detalhes enviados |
|---|---|---|
| `abriu_app` | Abriu o app | instalado: sim ou não |
| `page_view` | Trocou de tela | ex.: `org/pelada`, `galera/apostas`, `tv` |
| `escolheu_perfil` | Escolheu o perfil na tela inicial | perfil: org, galera, camp ou bar |
| `login` | Entrou com Google | method: google |
| `clicou_instalar` / `app_instalado` | Pediu para instalar / instalou | resultado |
| `sorteou_times` | Sorteou os times da pelada | presentes, por_time, regra |
| `iniciou_jogo` / `encerrou_jogo` | Começou ou terminou um jogo | modo: pelada ou campeonato |
| `gol` | Lançou um gol | modo |
| `gerou_tabela` | Montou um campeonato | formato, times |
| `fez_palpite` | Fez um palpite | fichas |
| `criou_rateio` | Criou um rateio | tipo: quadra, churras ou outro |
| `marcou_pagamento` / `pagou_fornecedor` | Marcou quem pagou / pagou a quadra | |
| `copiou_cobranca` / `copiou_mensagem` / `abriu_whatsapp` | Divulgou no grupo | origem |
| `abriu_tv` | Abriu o Modo TV | perfil |
| `cadastrou_time` / `cadastrou_jogador` / `enviou_escudo` | Cadastros | |
| `adicionou_item_compra` / `sugeriu_lista_compras` / `marcou_item_comprado` | Lista do churrasco | |

### Ajustes recomendados no painel

- **Eventos principais** (Administrador > Eventos): marque `login`, `app_instalado`, `sorteou_times`, `gerou_tabela` e `criou_rateio`. São os sinais de que a pessoa realmente usa o app.
- **Dimensão personalizada** (Administrador > Definições personalizadas): crie uma do tipo **Usuário** com o parâmetro `perfil`. Assim você vê quantos organizadores, donos de bar e jogadores usam o app.
- **Dimensões de evento** para `modo`, `tipo` e `formato`, se quiser filtrar os relatórios por elas.

## 3. Login com Google (Supabase)

### 3.1 Projeto
1. Crie um projeto em supabase.com.
2. Abra **SQL Editor**, cole o conteúdo de `supabase.sql` e clique em **Run**.
3. Em **Project Settings > API**, copie a **Project URL** para `SUPABASE_URL` e a chave **anon public** para `SUPABASE_ANON_KEY`. Essa chave pode ficar no código, porque a segurança está nas regras do banco.

### 3.2 Credencial do Google
1. No Google Cloud Console: **APIs e serviços > Tela de consentimento OAuth**, tipo **Externo**, com nome do app, e-mail e logo.
2. Em **Credenciais > Criar credenciais > ID do cliente OAuth**, escolha o tipo **Aplicativo da Web**.
3. Em **URIs de redirecionamento autorizados**, coloque `https://SEU-PROJETO.supabase.co/auth/v1/callback`.
4. Copie o **ID do cliente** e a **Chave secreta**.

### 3.3 Ligar no Supabase
1. Em **Authentication > Providers > Google**: ative e cole o ID e a chave secreta.
2. Em **Authentication > URL Configuration**: em **Site URL**, coloque o endereço do app. Em **Redirect URLs**, adicione `https://quadrafc.com.br/**`.

### Como funciona depois
- O organizador entra com Google, e o app cria a arena dele na nuvem.
- O link de divulgação já sai como `https://quadrafc.com.br/?arena=...`. Quem abre esse link (a galera ou a TV do bar) vê tudo em tempo real, mesmo sem login.
- Para o palpite valer no ranking, a pessoa entra com Google.

## 4. Instalação no celular e no computador

Já está pronto:
- No **Android e no computador**, o botão **Instalar** abre o aviso de instalação do próprio navegador.
- No **iPhone**, o botão abre um passo a passo (Compartilhar > Adicionar à Tela de Início).
- O guia mostra primeiro o aparelho da pessoa, e as outras opções ficam logo abaixo.
- Tem um atalho para o **Modo TV** no ícone do app (toque longo no Android).

## 5. Política de privacidade (LGPD)

Com o login, o app passa a guardar **nome, e-mail e foto da conta Google**, além dos dados que o organizador cadastra (nomes dos jogadores, pagamentos). A política de privacidade precisa citar:
- o login com Google e quais dados vêm dele;
- o Google Analytics;
- onde os dados ficam (Supabase);
- como pedir para apagar a conta.

A tela de consentimento do Google também pede o link dessa política.

## 6. Conferência final

- [ ] Abre no domínio com HTTPS
- [ ] Aparece o botão Instalar, e o app instala no Android e no iPhone
- [ ] Entrar com Google funciona e volta para o app já logado
- [ ] Um gol lançado no celular aparece na TV em poucos segundos
- [ ] Os eventos aparecem em **Analytics > Relatórios > Tempo real**

## 7. Monetização

### Como funciona
| | Grátis | Pro |
|---|---|---|
| Todas as funções (pelada, contas, churrasco, campeonato, palpites, TV) | Sim | Sim |
| Anúncios no app | Sim, em poucos lugares | **Nenhum** |
| Vinheta "Baixe o QuadraFC" entre os slides da TV | Sim | **Não** |
| Patrocinador do bar ou da pelada na TV (logo e frase) | Não | **Sim** |
| A galera da arena também fica sem anúncios | Não | **Sim** |

### Onde os anúncios aparecem
Os anúncios ficam só em telas de consulta, nunca nos botões de controle do organizador (gol, cronômetro, sorteio):
- Galera: Pelada, Jogos do campeonato, Tabela e Ranking
- Organizador: fim da lista do Churrasco

Cada espaço tem o link **"Tirar anúncios"**, que abre a tela do Pro.

### O que preencher no `CONFIG`
```js
ADSENSE_CLIENT:'ca-pub-...',   // AdSense > Conta > Informações da conta
ADSENSE_SLOT:'1234567890',     // AdSense > Anúncios > Por bloco de anúncio > Display responsivo
CHECKOUT_MENSAL:'https://...', // link de pagamento do Pro mensal
CHECKOUT_ANUAL:'https://...',  // link de pagamento do Pro anual
PRECO:{mensal:'R$ 9,90',anual:'R$ 79,90'}  // os preços que aparecem na tela
```
- Sem AdSense configurado, os espaços ficam invisíveis no app publicado. Eles só aparecem tracejados na prévia.
- O AdSense pede o domínio aprovado e o arquivo `ads.txt` na raiz do site. O próprio AdSense mostra o conteúdo desse arquivo.
- Os preços são sugestões. Ajuste à vontade.

### Liberar o Pro para quem pagou
O `supabase.sql` cria a tabela `assinaturas`. Quando alguém paga:
- **Agora, de forma manual:** confira o pagamento e rode no SQL Editor o comando comentado no fim do `supabase.sql`, trocando o ID do usuário (fica em Authentication > Users).
- **Depois, de forma automática:** um webhook do Mercado Pago ou do Stripe grava na tabela sozinho.

Quando o dono da arena é Pro, o app grava a validade na arena, e a galera dele também deixa de ver anúncios.

### Teste
Na prévia, a tela do Pro tem o botão **"Ver o app como Pro (teste)"**, que mostra o app sem anúncios. Esse botão não aparece no app publicado.

### Eventos no Analytics
`viu_paywall` (com a origem: qual anúncio ou tela levou até ali), `clicou_assinar` (plano), `status_pro` e `cadastrou_patrocinador`. Assim dá para ver qual espaço converte mais.

### Atenção à LGPD
O AdSense usa cookies de publicidade. Para visitantes do Brasil, a política de privacidade precisa citar isso. Se o app alcançar a Europa, o Google exige um aviso de consentimento de cookies.
