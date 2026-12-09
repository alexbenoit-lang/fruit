# Fruits Partagés

Carte collaborative d'arbres fruitiers : les particuliers partagent la récolte de leur arbre, les mairies et entreprises publient des récoltes ouvertes sur leur patrimoine (alignements, vergers scolaires, ronciers spontanés), et les récolteurs trouvent les fruits près de chez eux.

## Les trois volets

1. **Propriétaires privés** — référencent leur arbre, proposent un don ou une récolte ouverte, gèrent les inscriptions.
2. **Gestionnaires publics** (mairies, entreprises, écoles) — comptes « organisation », événements de récolte encadrés, modération des fiches de leur territoire, recensement des fruticées spontanées.
3. **Récolteurs** — carte filtrable, inscription aux créneaux de récolte, signalement de l'état des fruits.

## Stack

- **Flutter** (Android + iOS, un seul code source)
- **Supabase** : authentification, base PostgreSQL, stockage, Row Level Security
- **flutter_map** + tuiles OpenStreetMap pour la carte (pas de clé API nécessaire)

## Démarrer

1. Installer [Flutter](https://docs.flutter.dev/get-started/install) puis générer les dossiers natifs Android/iOS :

   ```bash
   cd fruits_partages
   flutter create . --org fr.fruitspartages --project-name fruits_partages
   flutter pub get
   ```

2. Créer un projet gratuit sur [supabase.com](https://supabase.com), puis exécuter `supabase/schema.sql` dans l'éditeur SQL du tableau de bord.

3. Lancer l'app avec vos identifiants Supabase (onglet Settings > API) :

   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://VOTRE-PROJET.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=VOTRE_CLE_ANON
   ```

## Contenu du MVP

- Inscription / connexion par email (Supabase Auth)
- Carte des arbres avec filtre par statut : privé, public (organisation), sauvage
- Ajout d'un arbre à la position actuelle : type de fruit, période de récolte, description
- Fiche arbre : détails, créneaux de récolte, inscription
- Signalements communautaires de l'état des fruits (mûrs / cueillis / abîmés)
- Schéma SQL complet avec politiques RLS dans `supabase/schema.sql`

## Suite prévue

- Photos des arbres (stockage Supabase)
- Notifications de proximité, messagerie, import en masse pour les organisations, modération
