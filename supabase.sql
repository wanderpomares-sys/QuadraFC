-- QuadraFC — banco de dados no Supabase
-- JÁ APLICADO no projeto "Babá Pet App" em 01/12/2026 (migração quadrafc_tabelas).
-- Para recriar em outro projeto: Supabase > SQL Editor > New query > Run
-- Todas as tabelas começam com "qfc_", então este script pode rodar num projeto
-- que já é usado por outro app (ex.: Babá do Pet) sem mexer nas tabelas dele.

-- 1) Arenas: cada organizador/dono tem a sua (pelada, campeonato, finanças, times)
create table if not exists public.qfc_arenas (
  id          uuid primary key default gen_random_uuid(),
  owner       uuid not null references auth.users(id) on delete cascade,
  nome        text,
  dados       jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists qfc_arenas_owner_idx on public.qfc_arenas(owner);

-- 2) Palpites da galera (um registro por pessoa por arena)
create table if not exists public.qfc_palpites (
  arena_id    uuid not null references public.qfc_arenas(id) on delete cascade,
  user_id     uuid not null references auth.users(id) on delete cascade,
  nome        text,
  dados       jsonb not null default '[]'::jsonb,
  updated_at  timestamptz not null default now(),
  primary key (arena_id, user_id)
);

-- 3) Segurança (RLS)
alter table public.qfc_arenas   enable row level security;
alter table public.qfc_palpites enable row level security;

-- Quem tem o link da arena consegue ver (TV do bar e galera, mesmo sem login)
drop policy if exists "arena: leitura com link" on public.qfc_arenas;
create policy "arena: leitura com link" on public.qfc_arenas for select using (true);

-- Só o dono cria, altera e apaga a própria arena
drop policy if exists "arena: dono cria" on public.qfc_arenas;
create policy "arena: dono cria" on public.qfc_arenas for insert with check (auth.uid() = owner);
drop policy if exists "arena: dono altera" on public.qfc_arenas;
create policy "arena: dono altera" on public.qfc_arenas for update using (auth.uid() = owner) with check (auth.uid() = owner);
drop policy if exists "arena: dono apaga" on public.qfc_arenas;
create policy "arena: dono apaga" on public.qfc_arenas for delete using (auth.uid() = owner);

-- Palpites: todos veem (para o ranking), cada um mexe só no seu
drop policy if exists "palpite: leitura" on public.qfc_palpites;
create policy "palpite: leitura" on public.qfc_palpites for select using (true);
drop policy if exists "palpite: cria o seu" on public.qfc_palpites;
create policy "palpite: cria o seu" on public.qfc_palpites for insert with check (auth.uid() = user_id);
drop policy if exists "palpite: altera o seu" on public.qfc_palpites;
create policy "palpite: altera o seu" on public.qfc_palpites for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 4) Tempo real (TV e celulares atualizam sozinhos)
do $$ begin
  alter publication supabase_realtime add table public.qfc_arenas;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.qfc_palpites;
exception when duplicate_object then null; end $$;

-- 5) Plano Pro (sem anúncios). Quem grava aqui é a sua integração de pagamento
--    (webhook do Mercado Pago/Stripe usando a chave service_role), nunca o app.
create table if not exists public.qfc_assinaturas (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  plano       text not null default 'pro_mensal',   -- pro_mensal | pro_anual
  valido_ate  timestamptz not null,
  updated_at  timestamptz not null default now()
);
alter table public.qfc_assinaturas enable row level security;
drop policy if exists "assinatura: dono lê" on public.qfc_assinaturas;
create policy "assinatura: dono lê" on public.qfc_assinaturas for select using (auth.uid() = user_id);
-- Para liberar o Pro manualmente para alguém (ex.: teste ou pagamento via Pix):
-- insert into public.qfc_assinaturas (user_id, plano, valido_ate)
-- values ('ID-DO-USUARIO', 'pro_mensal', now() + interval '30 days')
-- on conflict (user_id) do update set plano = excluded.plano, valido_ate = excluded.valido_ate, updated_at = now();
