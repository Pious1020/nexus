-- Nexus MVP RLS policies
-- Run after schema.sql

alter table public.profiles enable row level security;
alter table public.connections enable row level security;

create or replace function public.current_user_school()
returns text
language sql
security definer
set search_path = public
as $$
  select school
  from public.profiles
  where id = auth.uid()
  limit 1;
$$;

revoke all on function public.current_user_school() from public;
grant execute on function public.current_user_school() to authenticated;

drop policy if exists profiles_select_same_school on public.profiles;
create policy profiles_select_same_school
on public.profiles
for select
to authenticated
using (
  id = auth.uid()
  or school = public.current_user_school()
);

drop policy if exists profiles_insert_self on public.profiles;
create policy profiles_insert_self
on public.profiles
for insert
to authenticated
with check (id = auth.uid());

drop policy if exists profiles_update_self on public.profiles;
create policy profiles_update_self
on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

drop policy if exists connections_select_participant on public.connections;
create policy connections_select_participant
on public.connections
for select
to authenticated
using (
  requester_id = auth.uid()
  or addressee_id = auth.uid()
);

drop policy if exists connections_insert_requester_only on public.connections;
create policy connections_insert_requester_only
on public.connections
for insert
to authenticated
with check (
  requester_id = auth.uid()
  and status = 'pending'
);

drop policy if exists connections_update_addressee_only on public.connections;
create policy connections_update_addressee_only
on public.connections
for update
to authenticated
using (addressee_id = auth.uid())
with check (addressee_id = auth.uid());

drop policy if exists connections_delete_participants on public.connections;
create policy connections_delete_participants
on public.connections
for delete
to authenticated
using (
  requester_id = auth.uid()
  or addressee_id = auth.uid()
);
