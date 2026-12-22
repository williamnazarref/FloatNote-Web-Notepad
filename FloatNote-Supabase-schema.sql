-- Execute in the Supabase SQL editor for your project.
begin;
create table if not exists public.floatnote_notes (
 owner_id uuid not null references auth.users(id) on delete cascade,
 id uuid not null,
 payload jsonb not null,
 version bigint not null default 1,
 updated_at timestamptz not null,
 device_id text not null,
 primary key(owner_id,id)
);
create table if not exists public.floatnote_versions (
 owner_id uuid not null references auth.users(id) on delete cascade,
 note_id uuid not null,
 revision_id bigint generated always as identity primary key,
 payload jsonb not null,
 reason text not null,
 saved_at timestamptz not null default now()
);
create index if not exists floatnote_versions_lookup on public.floatnote_versions(owner_id,note_id,saved_at desc);
alter table public.floatnote_notes enable row level security;
alter table public.floatnote_versions enable row level security;
drop policy if exists read_own_notes on public.floatnote_notes;
create policy read_own_notes on public.floatnote_notes for select to authenticated using (owner_id=auth.uid());
drop policy if exists read_own_versions on public.floatnote_versions;
create policy read_own_versions on public.floatnote_versions for select to authenticated using (owner_id=auth.uid());
revoke all on public.floatnote_notes, public.floatnote_versions from anon, authenticated;
grant select on public.floatnote_notes, public.floatnote_versions to authenticated;
-- SECURITY DEFINER is constrained to the authenticated owner; all writes go through this RPC.
create or replace function public.sync_note(incoming jsonb, base_version bigint default 0)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
 u uuid := auth.uid();
 n uuid := (incoming->>'id')::uuid;
 t timestamptz := (incoming->>'updatedAt')::timestamptz;
 d text := incoming->>'deviceId';
 old public.floatnote_notes%rowtype;
 next_version bigint;
 canonical jsonb;
begin
 if u is null then raise exception 'Authentication required'; end if;
 if n is null or t is null or d is null or length(d)>200 or jsonb_typeof(incoming)<>'object'
    or jsonb_typeof(incoming->'content') is distinct from 'string'
    or jsonb_typeof(incoming->'title') is distinct from 'string'
    or octet_length(incoming::text)>2000000 or base_version<0 then
  raise exception 'Invalid note';
 end if;
 -- Serialize concurrent writes even before the first row exists.
 perform pg_advisory_xact_lock(hashtextextended(u::text||':'||n::text,0));
 select * into old from public.floatnote_notes where owner_id=u and id=n for update;
 if found then
  if base_version>old.version then raise exception 'Unknown base version'; end if;
  if t=old.updated_at and d=old.device_id then return old.payload; end if; -- retry
  if (t, d collate "C") <= (old.updated_at, old.device_id collate "C") then
   insert into public.floatnote_versions(owner_id,note_id,payload,reason) values(u,n,incoming,'conflict: incoming lost');
   return old.payload;
  end if;
  insert into public.floatnote_versions(owner_id,note_id,payload,reason) values(u,n,old.payload,case when base_version=old.version then 'edit' else 'conflict: previous lost' end);
  next_version:=old.version+1;
 else
  if base_version<>0 then raise exception 'Unknown note version'; end if;
  next_version:=1;
 end if;
 canonical:=incoming||jsonb_build_object('version',next_version,'updatedAt',to_char(t at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'));
 insert into public.floatnote_notes(owner_id,id,payload,version,updated_at,device_id) values(u,n,canonical,next_version,t,d)
 on conflict(owner_id,id) do update set payload=excluded.payload,version=excluded.version,updated_at=excluded.updated_at,device_id=excluded.device_id;
 return canonical;
end $$;
revoke all on function public.sync_note(jsonb,bigint) from public,anon;
grant execute on function public.sync_note(jsonb,bigint) to authenticated;
do $$ begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='floatnote_notes') then
  alter publication supabase_realtime add table public.floatnote_notes;
 end if;
end $$;
commit;
