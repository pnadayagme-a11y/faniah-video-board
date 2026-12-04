-- Lets clients change Scheduled / Published from their board link.
-- Paste into Supabase > SQL Editor > New query, then Run.

create or replace function public.client_set_pub(p_token text, p_post uuid, p_pub text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_pub not in ('','scheduled','published') then raise exception 'bad value'; end if;
  update public.posts p set pub = p_pub
  from public.boards b
  where p.id = p_post and b.id = p.board_id and b.share_token = p_token;
  if not found then raise exception 'not allowed'; end if;
end $$;
revoke all on function public.client_set_pub(text, uuid, text) from public;
grant execute on function public.client_set_pub(text, uuid, text) to anon, authenticated;
