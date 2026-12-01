-- Resenha FC — banco de dados no Supabase
-- Cole tudo em: Supabase > SQL Editor > New query > Run

-- 1) Arenas: cada organizador/dono tem a sua (pelada, campeonato, finanças, times)
create table if not exists public.arenas (
  id          uuid primary key default gen_random_uuid(),
  owner       uuid not null references auth.users(id) on delete cascade,
  nome        text,
  dados       jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists arenas_owner_idx on public.arenas(owner);

-- 2) Palpites da galera (um registro por pessoa por arena)
create table if not exists public.palpites (
  arena_id    uuid not null references public.arenas(id) on delete cascade,
  user_id     uuid not null references auth.users(id) on delete cascade,
  nome        text,
  dados       jsonb not null default '[]'::jsonb,
  updated_at  timestamptz not null default now(),
  primary key (arena_id, user_id)
);

-- 3) Segurança (RLS)
alter table public.arenas   enable row level security;
alter table public.palpites enable row level security;

-- Quem tem o link da arena consegue ver (TV do bar e galera, mesmo sem login)
drop policy if exists "arena: leitura com link" on public.arenas;
create policy "arena: leitura com link" on public.arenas for select using (true);

-- Só o dono cria, altera e apaga a própria arena
drop policy if exists "arena: dono cria" on public.arenas;
create policy "arena: dono cria" on public.arenas for insert with check (auth.uid() = owner);
drop policy if exists "arena: dono altera" on public.arenas;
create policy "arena: dono altera" on public.arenas for update using (auth.uid() = owner) with check (auth.uid() = owner);
drop policy if exists "arena: dono apaga" on public.arenas;
create policy "arena: dono apaga" on public.arenas for delete using (auth.uid() = owner);

-- Palpites: todos veem (para o ranking), cada um mexe só no seu
drop policy if exists "palpite: leitura" on public.palpites;
create policy "palpite: leitura" on public.palpites for select using (true);
drop policy if exists "palpite: cria o seu" on public.palpites;
create policy "palpite: cria o seu" on public.palpites for insert with check (auth.uid() = user_id);
drop policy if exists "palpite: altera o seu" on public.palpites;
create policy "palpite: altera o seu" on public.palpites for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 4) Tempo real (TV e celulares atualizam sozinhos)
do $$ begin
  alter publication supabase_realtime add table public.arenas;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.palpites;
exception when duplicate_object then null; end $$;

-- 5) Plano Pro (sem anúncios). Quem grava aqui é a sua integração de pagamento
--    (webhook do Mercado Pago/Stripe usando a chave service_role), nunca o app.
create table if not exists public.assinaturas (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  plano       text not null default 'pro_mensal',   -- pro_mensal | pro_anual
  valido_ate  timestamptz not null,
  updated_at  timestamptz not null default now()
);
alter table public.assinaturas enable row level security;
drop policy if exists "assinatura: dono lê" on public.assinaturas;
create policy "assinatura: dono lê" on public.assinaturas for select using (auth.uid() = user_id);
-- Para liberar o Pro manualmente para alguém (ex.: teste ou pagamento via Pix):
-- insert into public.assinaturas (user_id, plano, valido_ate)
-- values ('ID-DO-USUARIO', 'pro_mensal', now() + interval '30 days')
-- on conflict (user_id) do update set plano = excluded.plano, valido_ate = excluded.valido_ate, updated_at = now();
