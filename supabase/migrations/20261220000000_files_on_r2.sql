-- Book files move to Cloudflare R2 (the Worker "lightlib", cloudflare/files.js):
-- the project's own storage is 1 GB for the whole organisation. The
-- Worker asks this, with the caller's own token, before it reads or
-- writes a file: the caller's id when the caller is an owner, else null.
-- (The project checks the token; the Worker holds no secret.)

create or replace function public.file_user()
returns uuid
language sql
stable
security invoker
set search_path = ''
as $$
  select case when (select private.is_owner()) then (select auth.uid()) end;
$$;
revoke all on function public.file_user() from public, anon;
grant execute on function public.file_user() to authenticated;
