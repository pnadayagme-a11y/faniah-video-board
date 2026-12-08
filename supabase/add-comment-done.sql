-- Adds the "Done" tick on comments. Safe to run more than once.
alter table public.comments add column if not exists done boolean not null default false;

create or replace function public.client_board(p_token text)
returns json language plpgsql stable security definer set search_path = public as $$
declare b public.boards;
begin
  select * into b from public.boards where share_token = p_token;
  if not found then return null; end if;
  return json_build_object(
    'board', json_build_object('id', b.id, 'name', b.name),
    'owner', (select json_build_object('display_name', pr.display_name, 'bio', pr.bio, 'avatar', pr.avatar, 'cover', pr.cover)
              from public.profiles pr where pr.id = b.owner_id),
    'posts', coalesce((
      select json_agg(json_build_object(
        'id', p.id, 'date', p.date, 'caption', p.caption, 'status', p.status, 'pub', p.pub,
        'drive_file_id', p.drive_file_id, 'file_name', p.file_name, 'thumb_path', p.thumb_path, 'added', p.added,
        'comments', coalesce((select json_agg(json_build_object('id', c.id, 'by_name', c.by_name, 'body', c.body,
                       'from_owner', c.from_owner, 'done', c.done, 'created_at', c.created_at) order by c.created_at)
                     from public.comments c where c.post_id = p.id), '[]'::json)
      ) order by p.date, p.added)
      from public.posts p where p.board_id = b.id), '[]'::json),
    'days', coalesce((
      select json_agg(json_build_object('date', d.date, 'note', d.note, 'status', d.status, 'pub', d.pub))
      from public.day_entries d where d.board_id = b.id), '[]'::json)
  );
end $$;
