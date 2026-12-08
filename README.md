# Invitation 50 ans, Cyrille Antonio NGANE NLATE

Site d'invitation hébergé gratuitement sur **GitHub Pages**, avec une base de données **Supabase** (gratuite) qui enregistre les réservations et compte les visites.

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| `index.html` | L'invitation publique, avec le formulaire de réservation |
| `admin.html` | L'espace organisateur : liste des réservations, statistiques, export CSV |
| `config.js` | Adresse et clé de la base de données (à remplir) |
| `schema.sql` | Création des tables et des règles de sécurité (à coller dans Supabase) |
| `portrait.jpg` | La photo |

Comment ça marche : GitHub Pages ne fait que servir les pages. Quand un invité valide le formulaire, son navigateur envoie la réservation directement à Supabase. Le public peut seulement **ajouter** des lignes. Lire, modifier ou supprimer est réservé au compte administrateur.

---

## Étape 1. Créer le projet Supabase

1. Créez un compte sur https://supabase.com (gratuit).
2. Cliquez sur **New project**, donnez un nom (par exemple `invitation-50ans`), choisissez un mot de passe pour la base et la région la plus proche de vos invités (par exemple Europe).
3. Attendez que le projet soit prêt (environ 2 minutes).

## Étape 2. Créer les tables

1. Dans Supabase, ouvrez **SQL Editor** puis **New query**.
2. Ouvrez le fichier `schema.sql`, copiez tout son contenu et collez-le dans l'éditeur.
3. **Avant de lancer** : dans l'éditeur Supabase, repérez la ligne
   `select coalesce(auth.jwt() ->> 'email', '') = 'votre-email@exemple.com'`
   et remplacez `votre-email@exemple.com` par **votre adresse e-mail** (celle du compte administrateur de l'étape 3). Ne modifiez pas le fichier sur GitHub : votre e-mail resterait visible publiquement.
4. Cliquez sur **Run**. Le message « Success » doit apparaître.

## Étape 3. Créer le compte administrateur

1. Dans Supabase, ouvrez **Authentication** puis **Users** et cliquez sur **Add user** (création avec e-mail et mot de passe). Utilisez **exactement l'e-mail** de l'étape 2 et un mot de passe solide. Cochez la confirmation automatique de l'e-mail si la case est proposée.
2. Toujours dans **Authentication**, dans les réglages de connexion (**Sign In / Providers** ou **Providers**), **désactivez l'inscription libre** (« Allow new users to sign up »). Ainsi, personne d'autre ne peut créer de compte.

## Étape 4. Relier le site à la base

1. Dans Supabase, ouvrez **Project Settings** puis **API** (ou **API Keys**).
2. Copiez l'**adresse du projet** (Project URL, de la forme `https://xxxx.supabase.co`) et la clé **anon / publishable**.
3. Ouvrez `config.js` et remplacez les deux valeurs.

> La clé anon est publique par conception : la sécurité vient des règles de `schema.sql`. **Ne mettez jamais** la clé `service_role` (ou « secret ») dans ce fichier.

## Étape 5. Publier sur GitHub Pages

1. Créez un compte sur https://github.com si besoin, puis un nouveau dépôt **public** nommé par exemple `invitation-50ans`.
2. Cliquez sur **Add file** puis **Upload files**, glissez les fichiers du dossier (`index.html`, `admin.html`, `config.js`, `portrait.jpg`, `README.md`, `schema.sql`) et validez avec **Commit changes**.
3. Ouvrez **Settings** puis **Pages**. Sous **Build and deployment**, choisissez **Deploy from a branch**, branche `main`, dossier `/ (root)`, puis **Save**.
4. Après une à deux minutes, le site est disponible à l'adresse
   `https://VOTRE-PSEUDO.github.io/invitation-50ans/`
5. Dans `index.html`, remplacez les deux occurrences de `VOTRE-PSEUDO.github.io/invitation-50ans` (lignes `og:image` et `og:url`) par votre vraie adresse. C'est ce qui affiche la photo et le titre quand le lien est partagé sur WhatsApp ou Facebook.

## Étape 6. Tester avant de partager

1. Ouvrez le site, faites une réservation d'essai avec votre propre numéro.
2. Ouvrez `https://VOTRE-PSEUDO.github.io/invitation-50ans/admin.html`, connectez-vous avec le compte de l'étape 3 : la réservation doit apparaître, et le compteur de visites doit afficher au moins 1.
3. Supprimez la réservation d'essai depuis la liste.

---

## Utilisation

- **Partager l'invitation** : envoyez le lien du site. Pour savoir d'où viennent les visites, ajoutez une étiquette : `...github.io/invitation-50ans/?src=whatsapp`, `?src=facebook`, `?src=sms`. La page admin affiche le nombre de visites par étiquette.
- **Visites** : une visite est comptée une fois par session de navigation. Les « visiteurs uniques » sont comptés avec un identifiant aléatoire gardé dans le navigateur de chaque personne. Aucune adresse IP n'est enregistrée.
- **Réservations** : la page admin affiche le nombre de réservations, de présents, d'absents et de **personnes attendues**. Le bouton **Exporter en CSV** produit un fichier lisible dans Excel.
- **Un invité veut corriger sa réservation** : il vous donne son code (`ANS50-XXXXX`). Supprimez l'ancienne ligne depuis la page admin et laissez-le refaire sa réservation.

## À savoir

- **Données personnelles** : les noms et numéros de téléphone sont stockés chez Supabase. N'en faites pas d'autre usage que l'organisation de la fête. Le formulaire l'indique aux invités.
- **Anti-spam** : le formulaire contient un champ piège contre les robots simples. Un utilisateur malveillant pourrait malgré tout envoyer de fausses réservations. Si cela arrive, supprimez-les depuis la page admin.
- **Limite d'affichage** : la liste admin affiche les 1 000 réservations les plus récentes, largement suffisant pour cet événement.
- **Offre gratuite Supabase** : un projet gratuit peut être mis en pause après une période sans activité. Vérifiez les conditions actuelles, ouvrez le tableau de bord avant l'événement et réveillez le projet si besoin.
- **Sauvegarde** : exportez le CSV régulièrement, et une dernière fois la veille de l'événement.
- **Changer le texte, la date ou le lieu** : modifiez `index.html` directement dans GitHub (icône crayon), puis validez.
