-- =====================================================================
-- Notifications push — à exécuter UNE FOIS dans Supabase (SQL Editor)
-- =====================================================================
create table if not exists public.push_subscriptions (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references auth.users(id) on delete cascade,
  endpoint     text not null unique,
  subscription jsonb not null,
  created_at   timestamptz not null default now()
);
create index if not exists push_subscriptions_user_idx on public.push_subscriptions (user_id);

alter table public.push_subscriptions enable row level security;

drop policy if exists "push_select_own" on public.push_subscriptions;
create policy "push_select_own" on public.push_subscriptions for select to authenticated using (user_id = auth.uid());
drop policy if exists "push_insert_own" on public.push_subscriptions;
create policy "push_insert_own" on public.push_subscriptions for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "push_update_own" on public.push_subscriptions;
create policy "push_update_own" on public.push_subscriptions for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "push_delete_own" on public.push_subscriptions;
create policy "push_delete_own" on public.push_subscriptions for delete to authenticated using (user_id = auth.uid());

-- Envoi automatique d'une notification push à chaque nouveau message (remplace le « webhook » à créer à la main).
-- Si une erreur dit que le schéma supabase_functions n'existe pas : Database -> Webhooks -> « Enable webhooks », puis relancer.
drop trigger if exists send_push_on_message on public.messages;
create trigger send_push_on_message after insert on public.messages
  for each row execute function supabase_functions.http_request(
    'https://nkknemgijsswfztnidhx.supabase.co/functions/v1/send-push', 'POST',
    '{"Content-Type":"application/json"}', '{}', '5000');
