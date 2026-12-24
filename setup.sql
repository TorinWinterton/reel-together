-- Reel Together shared rooms. Run in Supabase SQL Editor.
-- The six-character invite code is the room access token. Use nicknames only.
create table if not exists public.movie_rooms (
  code text primary key check (code ~ '^[A-Z0-9]{6}$'),
  host_token text not null,
  services text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table if not exists public.movie_votes (
  room_code text not null references public.movie_rooms(code) on delete cascade,
  voter_id text not null,
  name text not null check (char_length(name) between 1 and 22),
  mood text not null,
  age_group text not null,
  updated_at timestamptz not null default now(),
  primary key (room_code, voter_id)
);

alter table public.movie_rooms enable row level security;
alter table public.movie_votes enable row level security;
revoke all on public.movie_rooms, public.movie_votes from anon, authenticated;

create or replace function public.rt_create_room(p_code text, p_host_token text, p_name text)
returns boolean language plpgsql security definer set search_path = public, pg_temp as $$
begin
  insert into movie_rooms(code,host_token) values (upper(p_code),p_host_token);
  insert into movie_votes(room_code,voter_id,name,mood,age_group)
    values (upper(p_code),'host-'||p_host_token,left(coalesce(nullif(p_name,''),'Host'),22),'heart','all');
  return true;
exception when unique_violation then return false;
end; $$;

create or replace function public.rt_room(p_code text)
returns jsonb language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'code',r.code,'services',r.services,
    'votes',coalesce((select jsonb_agg(jsonb_build_object('voter_id',v.voter_id,'name',v.name,'mood',v.mood,'age',v.age_group)) from movie_votes v where v.room_code=r.code),'[]'::jsonb)
  ) from movie_rooms r where r.code=upper(p_code);
$$;

create or replace function public.rt_services(p_code text,p_host_token text,p_services text[])
returns boolean language plpgsql security definer set search_path = public, pg_temp as $$
begin
  update movie_rooms set services=p_services where code=upper(p_code) and host_token=p_host_token;
  return found;
end; $$;

create or replace function public.rt_vote(p_code text,p_voter_id text,p_name text,p_mood text,p_age text)
returns boolean language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if not exists(select 1 from movie_rooms where code=upper(p_code)) then return false; end if;
  insert into movie_votes(room_code,voter_id,name,mood,age_group,updated_at)
    values (upper(p_code),p_voter_id,left(p_name,22),p_mood,p_age,now())
  on conflict(room_code,voter_id) do update set name=excluded.name,mood=excluded.mood,age_group=excluded.age_group,updated_at=now();
  return true;
end; $$;

revoke all on function public.rt_create_room(text,text,text), public.rt_room(text), public.rt_services(text,text,text[]), public.rt_vote(text,text,text,text,text) from public;
grant execute on function public.rt_create_room(text,text,text), public.rt_room(text), public.rt_services(text,text,text[]), public.rt_vote(text,text,text,text,text) to anon, authenticated;
