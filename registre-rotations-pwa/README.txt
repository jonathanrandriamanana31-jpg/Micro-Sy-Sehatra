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
