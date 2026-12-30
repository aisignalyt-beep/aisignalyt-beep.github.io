-- DreamMotion AI schema. Run once in Supabase Dashboard > SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text, display_name text, avatar_url text,
  credits int not null default 10 check (credits >= 0),
  created_at timestamptz not null default now()
);
create table if not exists public.generations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  prompt text not null, mode text not null check (mode in ('text','image')),
  status text not null default 'queued' check (status in ('queued','processing','done','failed')),
  video_url text, created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.generations enable row level security;
drop policy if exists "own profile read" on public.profiles;
create policy "own profile read" on public.profiles for select using (auth.uid() = id);
drop policy if exists "own generations read" on public.generations;
create policy "own generations read" on public.generations for select using (auth.uid() = user_id);
-- Auto-create profile with 10 free credits on signup
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id,email,display_name,avatar_url)
  values (new.id,new.email,new.raw_user_meta_data->>'full_name',new.raw_user_meta_data->>'avatar_url')
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();
-- Queue a generation: atomically spend 1 credit, no client-side credit editing
create or replace function public.queue_generation(p_prompt text, p_mode text)
returns uuid language plpgsql security definer set search_path = public as $$
declare v_id uuid;
begin
  if auth.uid() is null then raise exception 'Login required'; end if;
  update public.profiles set credits = credits - 1
   where id = auth.uid() and credits > 0;
  if not found then raise exception 'No credits left'; end if;
  insert into public.generations (user_id,prompt,mode)
  values (auth.uid(), left(p_prompt,2000), p_mode) returning id into v_id;
  return v_id;
end $$;
revoke all on function public.queue_generation(text,text) from public;
grant execute on function public.queue_generation(text,text) to authenticated;
