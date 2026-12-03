-- QuadraFC: apaga da nuvem grupos sem atividade há 30 dias (roda todo dia às 03:17 de Brasília)
-- Cole no Supabase > SQL Editor do projeto e clique em Run.
create extension if not exists pg_cron;
create or replace function public.qfc_limpar_inativas()
returns int language plpgsql security definer set search_path = public as $$
declare n int;
begin
  delete from public.qfc_palpites p using public.qfc_arenas a
    where p.arena_id = a.id and a.updated_at < now() - interval '30 days';
  delete from public.qfc_arenas where updated_at < now() - interval '30 days';
  get diagnostics n = row_count; return n;
end $$;
revoke all on function public.qfc_limpar_inativas() from public, anon, authenticated;
select cron.schedule('quadrafc-limpa-grupos-inativos', '17 6 * * *', 'select public.qfc_limpar_inativas()');
