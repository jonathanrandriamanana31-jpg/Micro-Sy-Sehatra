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

### Notifications push application fermée (messages)
1. Supabase -> SQL Editor : coller et exécuter push.sql (crée la table et l'envoi automatique à chaque message).
2. Supabase -> Edge Functions -> nouvelle fonction `send-push` : coller send-push-A-COLLER-DANS-SUPABASE.ts (fichier fourni à part,
   il contient la clé privée : ne pas le mettre sur GitHub), désactiver « Verify JWT », puis Deploy.
3. Sur chaque téléphone : installer l'application (iPhone : Partager -> Sur l'écran d'accueil), l'ouvrir depuis l'icône,
   puis « Activer les notifications ».
Les rappels de tâches ne sont pas envoyés par push.
