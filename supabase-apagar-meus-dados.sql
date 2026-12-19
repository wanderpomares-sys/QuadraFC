-- QuadraFC: botão "Excluir meus dados da nuvem" apaga tudo que é da pessoa logada.
-- Cole no Supabase > SQL Editor do projeto e clique em Run.
-- Sem este script o app ainda apaga anúncios, pedidos e grupos direto pelas tabelas;
-- o script acrescenta as denúncias que a pessoa fez (que o app sozinho não consegue apagar).
-- Não apaga o cadastro do login (auth.users), porque ele é compartilhado com outros apps deste projeto.
create or replace function public.qfc_apagar_meus_dados()
returns void language plpgsql security definer set search_path = public as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'login necessario'; end if;
  delete from public.qfc_denuncias where user_id = uid;
  delete from public.qfc_posts     where user_id = uid;
  delete from public.qfc_pedidos   where user_id = uid;
  delete from public.qfc_mural     where user_id = uid;
  delete from public.qfc_palpites  where user_id = uid;
  delete from public.qfc_arenas    where owner   = uid;
end $$;
revoke all on function public.qfc_apagar_meus_dados() from public, anon;
grant execute on function public.qfc_apagar_meus_dados() to authenticated;
