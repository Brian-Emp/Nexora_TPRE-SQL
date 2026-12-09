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

## Avancement

| # | Étape | État | Dernière MAJ | Commentaire / choix |
|---|---|---|---|---|
| 1 | Analyse des besoins | ✅ | 08/12/2026 | `docs/Nexora - Analyse des besoins.pdf` |
| 2 | Modélisation | ✅ | 08/12/2026 | schéma dans le PDF |
| 3 | Création de la base | ✅ | 08/12/2026 | `01_schema.sql`, 8 tables |
| 4 | Procédures / fonctions | ✅ | 09/12/2026 | `02_programmation.sql` : la logique métier est en SQL (commande, stock, historique) |
| 5 | Triggers | ✅ | 09/12/2026 | sortie de stock + historique des produits |
| 6 | Curseurs | ✅ | 09/12/2026 | `produitsParCategorie` |
| 7 | Utilisateurs / privilèges | ✅ | 09/12/2026 | rôles `administrateur` et `client`, un compte MySQL par usage, jamais root dans le PHP |
| 8 | Sécurité | 🟡 | 09/12/2026 | droits limités au strict nécessaire ; script de démo REVOKE si nécessaire |
| 9 | Export CSV | ✅ | 09/12/2026 | `admin/export_commandes.php` : PHP génère le fichier, format Excel FR (`;`, `49,90`) |
| 10 | Sauvegardes | ✅ | 09/12/2026 | service Docker `backup` : `mysqldump` toutes les 24 h dans `backups/`, gardé 7 jours |
| 11 | Frontend | ⏳ | 09/12/2026 | en cours, branche `frontend` |
| 12 | Tests / déploiement | ⏳ | — | — |
