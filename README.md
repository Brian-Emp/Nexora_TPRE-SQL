# Nexora

### README DE DEV, pour suivre l'avancée

## Après un pull

1. Vérifier que `.env` contient toutes les clés de `.env.example` (sinon les recopier/modifier).
2. Si un fichier de `database/` a changé, réinitialiser la base :
   ```bash
   docker compose down -v
   docker compose up -d --build
   ```
3. Site : http://localhost:8080
4. Après un `up --build`, les sessions PHP sont vidées : se reconnecter.

## Comptes de test

Mot de passe : `Test1234!`

- `brian.admin@exemple.com` : admin
- `nono.client@exemple.com` : client, avec une commande
- `clac.client@exemple.com` : client

## Règles

- Une branche par sujet, `feature/...` ou `fix/...`, puis merge dans `main`. Jamais de code directement sur `main`.
- Ne jamais commit `.env` ni `backups/`. Globalement aucune suppression dans le .gitignore
- Ne pas modifier les mots de passe MySQL de `.env.example` : ils doivent rester identiques à ceux de `05_utilisateurs.sql`.
- `database/` que des .sql
- Ne jamais commit un fichier qui contient `<<<<<<<` / `>>>>>>>` (conflit git non résolu) : ça casse l'init de la base.
- Avant de push du SQL : `down -v` + `up` et vérifier que `nexora_db` reste « Up ».

## Pièges PHP / MySQL

- Après chaque `CALL`, faire `closeCursor()` (sinon erreur « Commands out of sync »).
- Paramètre OUT : `CALL proc(?, @id)` puis `SELECT @id` sur la même connexion.
- `execute command denied` (1370) = nom de procédure faux ou GRANT manquant.
- Pages client : `Database::get()` ; pages admin : `Database::get('admin')`.
- Admin : `SET @id_admin = ?` avant de modifier un produit, sinon l'historique ne trace rien.

## Avancement

| # | Étape | État | Dernière MAJ | Commentaire / choix |
|---|---|---|---|---|
| 1 | Analyse des besoins | ✅ | 08/12/2026 | `docs/Nexora - Analyse des besoins.pdf` |
| 2 | Modélisation | ✅ | 08/12/2026 | schéma dans le PDF |
| 3 | Création de la base | ✅ | 08/12/2026 | `01_schema.sql`, 8 tables |
| 4 | Procédures / fonctions | ✅ | 14/12/2026 | `02_programmation.sql` : la logique métier est en SQL (commande, paiement, stock, historique, compte) |
| 5 | Triggers | ✅ | 09/12/2026 | sortie de stock + historique des produits |
| 6 | Curseurs | ✅ | 09/12/2026 | `produitsParCategorie`, `passerCommande` |
| 7 | Utilisateurs / privilèges | ✅ | 14/12/2026 | rôles `administrateur` et `client`, un compte MySQL par usage, jamais root dans le PHP, le client ne passe que par des procédures |
| 8 | Sécurité | 🟡 | 14/12/2026 | droits limités au strict nécessaire, CSRF, mots de passe hachés ; script de démo REVOKE si nécessaire |
| 9 | Export CSV | ✅ | 09/12/2026 | `admin/export_commandes.php` : PHP génère le fichier, format Excel FR (`;`, `49,90`) |
| 10 | Sauvegardes | ✅ | 09/12/2026 | service Docker `backup` : `mysqldump` toutes les 24 h dans `backups/`, gardé 7 jours |
| 11 | Frontend | ⏳ | 14/12/2026 | lots 0 à 5 faits et mergés, lot 6 (admin) en cours |
| 12 | Tests / déploiement | ⏳ | — | — |

## Frontend (étape 11)

| Lot | Contenu | Fichiers | État | Par |
|---|---|---|---|---|
| 0 | Socle | `src/init.php`, `auth.php`, `outils.php`, `vues/` | ✅ | |
| 1 | Catalogue | `index.php`, `produit.php` | ✅ | |
| 2 | Comptes | `inscription.php`, `connexion.php`, `deconnexion.php` | ✅ | |
| 3 | Panier | `panier.php`, `src/panier.php`, `js/app.js` | ✅ | |
| 4 | Commande + paiement | `commander.php`, `confirmation.php` ; procédures `payerCommande`, `infosCompte` | ✅ | |
| 5 | Espace client | `compte.php`, `commande.php` ; procédure `changerMotDePasse` | ✅ | |
| 6 | Admin | `admin/index.php`, `admin/commandes.php`, `admin/produits.php`, refacto export ; procédures `expedierCommande`, `livrerCommande`, `annulerCommande` | ⏳ | Brian |

Ensuite : revue du style, doc, rendu.
