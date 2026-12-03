// Edge Function « send-push » : envoie une notification push à chaque nouveau message.
// Déclenchée par un Database Webhook (table public.messages, évènement INSERT).
import webpush from "npm:web-push@3.6.7";
import { createClient } from "npm:@supabase/supabase-js@2";

webpush.setVapidDetails(
  Deno.env.get("VAPID_SUBJECT")!,          // ex. mailto:vous@exemple.com
  Deno.env.get("VAPID_PUBLIC_KEY")!,
  Deno.env.get("VAPID_PRIVATE_KEY")!,
);
const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

Deno.serve(async (req) => {
  const { record: m } = await req.json();
  if (!m) return new Response("no record");

  const { data: sender } = await sb.from("profiles").select("display_name").eq("id", m.sender_id).maybeSingle();
  let q = sb.from("push_subscriptions").select("id, subscription");
  q = m.recipient_id ? q.eq("user_id", m.recipient_id) : q.neq("user_id", m.sender_id);
  const { data: subs } = await q;

  const payload = JSON.stringify({
    title: (sender?.display_name ?? "Registre") + (m.recipient_id ? "" : " · Discussion générale"),
    body: String(m.body).slice(0, 120),
    tab: "messages",
    tag: "msg:" + m.id,
  });

  await Promise.all((subs ?? []).map(async (s) => {
    try { await webpush.sendNotification(s.subscription, payload); }
    catch (e) {
      // abonnement expiré : on le supprime
      if (e.statusCode === 404 || e.statusCode === 410) await sb.from("push_subscriptions").delete().eq("id", s.id);
    }
  }));
  return new Response("ok");
});
