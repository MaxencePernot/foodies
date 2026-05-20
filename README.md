# 🍜 Foodies — Guide de déploiement complet

Site de gestion et découverte de restaurants, multi-utilisateurs, en temps réel.

---

## ✅ Ce que vous allez faire (30 minutes au total)

1. Créer la base de données sur Supabase (10 min)
2. Déployer le site sur Netlify (10 min)
3. Relier les deux (5 min)

---

## ÉTAPE 1 — Supabase (base de données)

### 1.1 Créer un compte
→ Allez sur **https://supabase.com** → "Start for free" → connectez-vous avec GitHub ou email

### 1.2 Créer un projet
- Cliquez **"New project"**
- Nom du projet : `foodies`
- Mot de passe : choisissez-en un (peu importe, vous n'en aurez plus besoin)
- Région : **West EU (Ireland)** — la plus proche de la France
- Cliquez **"Create new project"** → attendez ~1 minute

### 1.3 Créer les tables (la base de données)
- Dans le menu gauche, cliquez sur **"SQL Editor"**
- Cliquez **"New query"**
- Ouvrez le fichier **`SCHEMA_SUPABASE.sql`** (dans le dossier foodies)
- Copiez **tout son contenu** et collez-le dans Supabase
- Cliquez **"Run"** (bouton vert en bas à droite)
- Vous devez voir : "Success. No rows returned"

### 1.4 Créer le bucket pour les photos
- Dans le menu gauche, cliquez **"Storage"**
- Cliquez **"New bucket"**
- Nom : `restaurant-photos`
- Cochez **"Public bucket"** ✅
- Cliquez **"Save"**

### 1.5 Récupérer vos clés
- Dans le menu gauche, cliquez **"Settings"** (icône engrenage) → **"API"**
- Copiez et notez :
  - **Project URL** → ressemble à `https://abcdefgh.supabase.co`
  - **anon public** (sous "Project API Keys") → longue chaîne commençant par `eyJ...`

---

## ÉTAPE 2 — GitHub (hébergement du code)

### 2.1 Créer un compte GitHub
→ Allez sur **https://github.com** → "Sign up" (gratuit)

### 2.2 Créer un dépôt
- Cliquez sur le **"+"** en haut à droite → **"New repository"**
- Nom : `foodies`
- Visibilité : **Public** ou **Private** (au choix)
- NE cochez rien d'autre
- Cliquez **"Create repository"**

### 2.3 Uploader les fichiers
- Sur la page du dépôt vide, cliquez **"uploading an existing file"**
- Glissez-déposez **tout le contenu** du dossier `foodies/` (pas le dossier lui-même, son contenu)
- Cliquez **"Commit changes"**

---

## ÉTAPE 3 — Netlify (mise en ligne)

### 3.1 Créer un compte Netlify
→ Allez sur **https://netlify.com** → "Sign up" → connectez-vous avec GitHub

### 3.2 Connecter votre dépôt
- Cliquez **"Add new site"** → **"Import an existing project"**
- Choisissez **GitHub**
- Autorisez Netlify à accéder à GitHub
- Sélectionnez votre dépôt **foodies**

### 3.3 Configurer le build
Netlify détecte automatiquement React. Vérifiez :
- **Build command** : `npm run build`
- **Publish directory** : `build`
- Cliquez **"Deploy site"** → attendez 2-3 minutes

### 3.4 ⭐ Ajouter vos clés Supabase (IMPORTANT)
Sans cette étape, le site ne fonctionnera pas.

- Dans Netlify, allez dans **"Site configuration"** → **"Environment variables"**
- Cliquez **"Add a variable"** et ajoutez ces deux variables :

| Key | Value |
|-----|-------|
| `REACT_APP_SUPABASE_URL` | Votre Project URL Supabase |
| `REACT_APP_SUPABASE_ANON_KEY` | Votre anon public key Supabase |

- Cliquez **"Save"**
- Allez dans **"Deploys"** → **"Trigger deploy"** → **"Deploy site"**

### 3.5 ✅ Votre site est en ligne !
Netlify vous donne une URL du type `https://random-name.netlify.app`

Vous pouvez la personnaliser dans **"Site configuration"** → **"Change site name"**

---

## Utilisation quotidienne

### Inviter quelqu'un (votre frère, amis…)
Envoyez-lui simplement l'URL de votre site. Il peut :
- Voir tous les restaurants sans compte
- Créer un compte (bouton "Connexion" → "Inscription") pour ajouter des restaurants et des avis

### Ajouter un restaurant
1. Connectez-vous
2. Cliquez **"+ Ajouter"** dans la barre de navigation
3. Remplissez le formulaire — l'adresse est géolocalisée automatiquement
4. Si le restaurant existe déjà, vous pouvez simplement ajouter votre avis

### Mettre à jour le site
Si vous modifiez des fichiers et les ré-uploadez sur GitHub, Netlify redéploie automatiquement.

---

## Structure du projet

```
foodies/
├── public/
│   └── index.html
├── src/
│   ├── components/
│   │   ├── layout/
│   │   │   └── Navbar.jsx          ← barre de navigation
│   │   ├── restaurant/
│   │   │   ├── RestaurantCard.jsx  ← carte restaurant (galerie)
│   │   │   ├── RestaurantDetail.jsx ← modal détail + avis
│   │   │   ├── AddRestaurantModal.jsx ← ajout avec anti-doublon
│   │   │   └── FiltersBar.jsx      ← filtres et recherche
│   │   └── ui/
│   │       └── UI.jsx              ← composants réutilisables
│   ├── hooks/
│   │   └── useAuth.js              ← authentification
│   ├── lib/
│   │   ├── supabase.js             ← client Supabase
│   │   └── api.js                  ← toutes les fonctions API
│   ├── pages/
│   │   ├── HomePage.jsx            ← page "Tous les restaurants"
│   │   ├── ATesterPage.jsx         ← page "À tester"
│   │   ├── CartePage.jsx           ← carte interactive
│   │   └── AuthPage.jsx            ← connexion / inscription
│   ├── App.jsx                     ← routage principal
│   └── index.js                    ← point d'entrée
├── .env                            ← vos clés (NE PAS partager)
├── netlify.toml                    ← config déploiement
├── SCHEMA_SUPABASE.sql             ← schéma base de données
└── package.json
```

---

## Fonctionnalités incluses

- ✅ Inscription / Connexion multi-utilisateurs
- ✅ Galerie de restaurants avec filtres (cuisine, prix, note, statut, recherche)
- ✅ Page "À tester" (wishlist)
- ✅ Carte interactive (OpenStreetMap) avec géolocalisation
- ✅ Détection de doublons anti-doublon intelligente
- ✅ Système d'avis avec note (étoiles) et commentaire
- ✅ Recalcul automatique de la note moyenne
- ✅ Upload de photos
- ✅ Géocodage automatique des adresses
- ✅ Design responsive mobile + desktop
- ✅ Animations fluides
