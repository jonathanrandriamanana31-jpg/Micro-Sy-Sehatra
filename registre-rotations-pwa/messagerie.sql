-- =====================================================================
-- Messagerie + statut « en ligne » — à exécuter UNE FOIS dans Supabase
-- (Dashboard → SQL Editor → New query → coller → Run)
-- =====================================================================

-- 1) Dernière connexion (affiche « Vu il y a 5 min » quand quelqu'un est hors ligne)
alter table public.profiles add column if not exists last_seen_at timestamptz;

-- 2) Outil : le compte est-il validé ?
create or replace function public.chat_is_approved()
returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and coalesce(status, 'approved') = 'approved'
  );
$$;

-- 3) Table des messages (recipient_id NULL = discussion générale)
create table if not exists public.messages (
  id           uuid primary key default gen_random_uuid(),
  sender_id    uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid references auth.users(id) on delete cascade,
  body         text not null check (char_length(body) between 1 and 2000),
  created_at   timestamptz not null default now(),
  read_at      timestamptz
);
create index if not exists messages_created_idx   on public.messages (created_at desc);
create index if not exists messages_recipient_idx on public.messages (recipient_id, created_at desc);
create index if not exists messages_sender_idx    on public.messages (sender_id, created_at desc);

alter table public.messages enable row level security;

drop policy if exists "messages_select" on public.messages;
create policy "messages_select" on public.messages for select to authenticated
  using (public.chat_is_approved()
         and (sender_id = auth.uid() or recipient_id = auth.uid() or recipient_id is null));

drop policy if exists "messages_insert" on public.messages;
create policy "messages_insert" on public.messages for insert to authenticated
  with check (public.chat_is_approved() and sender_id = auth.uid());

-- Le destinataire peut marquer « lu » (seul read_at est modifiable, voir le trigger)
drop policy if exists "messages_update_read" on public.messages;
create policy "messages_update_read" on public.messages for update to authenticated
  using (recipient_id = auth.uid()) with check (recipient_id = auth.uid());

drop policy if exists "messages_delete_own" on public.messages;
create policy "messages_delete_own" on public.messages for delete to authenticated
  using (sender_id = auth.uid());

create or replace function public.messages_guard_update()
returns trigger language plpgsql as $$
begin
  if new.sender_id is distinct from old.sender_id
     or new.recipient_id is distinct from old.recipient_id
     or new.body is distinct from old.body
     or new.created_at is distinct from old.created_at then
    raise exception 'Seul read_at peut être modifié';
  end if;
  return new;
end $$;
drop trigger if exists messages_guard_update on public.messages;
create trigger messages_guard_update before update on public.messages
  for each row execute function public.messages_guard_update();

-- 4) Temps réel (nouveaux messages instantanés)
do $$
begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null;
end $$;
