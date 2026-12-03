# Registre des rotations — PWA

## Déploiement
1. Décompressez ce dossier.
2. Déployez le contenu du dossier sur un hébergement HTTPS (Vercel, Netlify, etc.).
3. Ouvrez l'URL publique.

## Installation
- Android/Chrome : menu ⋮ → Installer l'application (ou Ajouter à l'écran d'accueil).
- iPhone/Safari : bouton Partager → Sur l'écran d'accueil.

## Supabase
La configuration Supabase déjà présente dans le HTML a été conservée. Le fichier `config.js` reçu séparément n'a pas été inclus : il cible un autre projet Supabase (celui du portfolio). Les appels Supabase restent en ligne et ne sont pas mis en cache.

## Hors connexion
Le shell de l'application peut s'ouvrir depuis le cache après une première visite. L'authentification, la lecture/écriture des données et les appels Supabase nécessitent toujours Internet.

## Sécurité
La clé publique/publishable côté navigateur n'est pas une clé `service_role`. Vérifiez que les politiques RLS Supabase protègent toutes les tables et le stockage.

## Messagerie et statut en ligne (v8)
1. Dans Supabase : SQL Editor -> collez et exécutez le fichier `messagerie.sql` (une seule fois).
2. Un nouvel onglet « Messages » apparaît : discussion générale + messages privés, pastille verte « en ligne »,
   « Vu il y a… », indicateur « écrit… », accusé « Vu », badge de messages non lus.
3. Le statut en ligne utilise Supabase Realtime (Presence), sans table supplémentaire.
   Chaque utilisateur peut décocher « Apparaître en ligne » dans l'onglet Messages.
4. Les messages nécessitent Internet (comme le reste des écritures).

## Accueil personnalisé et notifications (v12)
- Nouvel onglet « Accueil » (page de démarrage) : zone « Quoi de neuf ? » (publie dans la discussion générale),
  « Pour vous » (vos prochaines tâches, tours dus/à recevoir), fil filtrable (Tout / Me concerne / Messages / Activité),
  profil et statistiques, prochaines réunions, contacts en ligne. Tout dépend du compte connecté.
  Pour voir ses tâches, le compte doit être affilié à une personne (Voir les comptes, côté admin).
- Cloche de notifications (en haut) : messages reçus, rappels « aujourd'hui / demain » de vos tâches,
  changements qui vous concernent dans le journal, nouveaux comptes à valider (admin).
- Notifications du système : bouton « Activer les notifications » (accueil ou cloche). Elles s'affichent quand
  l'application est ouverte en arrière-plan. Sur iPhone : installer d'abord l'application sur l'écran d'accueil.

### Notifications push application fermée (facultatif, nécessite Supabase)
1. SQL Editor : exécuter `push.sql`.
2. Générer des clés VAPID : `npx web-push generate-vapid-keys`.
3. Coller la clé PUBLIQUE dans index.html : `var VAPID_PUBLIC_KEY = '...'`.
4. Déployer la fonction : `supabase functions deploy send-push`, puis
   `supabase secrets set VAPID_PUBLIC_KEY=... VAPID_PRIVATE_KEY=... VAPID_SUBJECT=mailto:vous@exemple.com`.
5. Dashboard -> Database -> Webhooks : créer un webhook sur `public.messages` (INSERT) vers la fonction `send-push`.
Sans ces étapes, les alertes restent locales (appli ouverte ou en arrière-plan). Les rappels de tâches ne sont pas
envoyés par push (il faudrait une tâche planifiée côté serveur).
