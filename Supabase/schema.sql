-- Nexus MVP schema
-- Run this in Supabase SQL editor

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  grade text not null,
  school text not null,
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.connections (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  addressee_id uuid not null references public.profiles(id) on delete cascade,
  status text not null check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  constraint connections_requester_addressee_unique unique (requester_id, addressee_id),
  constraint connections_not_self check (requester_id <> addressee_id)
);

create unique index if not exists connections_unique_unordered_pair
  on public.connections (
    least(requester_id::text, addressee_id::text),
    greatest(requester_id::text, addressee_id::text)
  );

create index if not exists connections_requester_id_idx on public.connections (requester_id);
create index if not exists connections_addressee_id_idx on public.connections (addressee_id);
create index if not exists connections_status_idx on public.connections (status);
create index if not exists profiles_school_idx on public.profiles (school);
create index if not exists profiles_name_idx on public.profiles (name);
