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

-- Envoi automatique à la fonction « quick-service » (adaptez le nom si votre fonction s'appelle autrement)
create extension if not exists pg_net;

create or replace function public.notify_push_on_message()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  begin
    perform net.http_post(
      url := 'https://nkknemgijsswfztnidhx.supabase.co/functions/v1/quick-service',
      headers := '{"Content-Type":"application/json"}'::jsonb,
      body := jsonb_build_object('record', jsonb_build_object('id', new.id))
    );
  exception when others then
    null; -- une erreur d'envoi ne doit jamais bloquer l'envoi du message
  end;
  return new;
end $$;

drop trigger if exists send_push_on_message on public.messages;
create trigger send_push_on_message after insert on public.messages
  for each row execute function public.notify_push_on_message();
