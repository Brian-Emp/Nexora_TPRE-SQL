# Nexora

Nexora est une boutique en ligne de matériel informatique.

Équipe : Gay Raphaël, Terraou Christian et Empereur Brian.

Le sujet demande un système de gestion des commandes en ligne avec MySQL et PHP. Dans Nexora, la logique métier est dans la base : passer une commande, payer, gérer le stock, annuler, exporter. Le PHP affiche les pages et appelle les procédures stockées.

Stack : MySQL 8, PHP 8.3 (PDO), HTML, CSS, un peu de JavaScript, Docker.


## Lancer le projet

Prérequis : Docker Desktop.

```bash
cp .env.example .env        # puis changer DB_ROOT_PASSWORD
docker compose up -d --build
```

- Site : http://localhost:8080
- MySQL : `localhost:3306`

Au premier lancement, MySQL exécute les scripts de `database/` dans l'ordre (01 à 05). Ils ne sont relancés que sur une base vide, donc après une modification d'un fichier SQL :

```bash
docker compose down -v
docker compose up -d --build
```

### Comptes de démo

Mot de passe pour tous : `Test1234!`

| Email | Rôle | Remarque |
|---|---|---|
| brian.admin@exemple.com | admin | |
| sarah.admin@exemple.com | admin | |
| nono.client@exemple.com | client | 5 commandes, dont une en attente |
| clac.client@exemple.com | client | |
| zoe.bonnet@exemple.com | client | compte désactivé, la connexion est refusée |


Le jeu de démo contient 8 catégories, 24 produits réels, avec leur photo (chargée depuis le site LDLC, il faut une connexion internet), 24 utilisateurs et 60 commandes réparties de septembre à décembre, avec tous les statuts.


## Organisation du dépôt

```
database/
  01_schema.sql          tables, clés étrangères, contraintes
  02_programmation.sql   procédures, fonctions, triggers, curseurs
  03_securite.sql        rôles, droits, vues
  04_donnee.sql          jeu de données de démo
  05_utilisateurs.sql    comptes MySQL de l'application
public/                  seul dossier servi par Apache
  admin/                 pages réservées aux administrateurs
  js/app.js              recalcul du panier, confirmations
  style/style.css
src/                     connexion BDD, session, panier, header/footer
tests/tests.sql          tests de la base
docker/Dockerfile        image PHP + Apache
docs/                    analyse des besoins et schéma de la base
backups/                 sauvegardes automatiques (non versionnées)
```


## Base de données

Le schéma de la base est dans `docs/Nexora - Analyse des besoins.pdf`.

### Tables

| Table | Contenu |
|---|---|
| `categories` | catégories du catalogue |
| `produits` | catalogue : prix, stock, image, actif |
| `utilisateurs` | clients et administrateurs (rôle `client` ou `admin`) |
| `commandes` | une commande par achat : client, date, statut, montant, adresse |
| `details_commande` | les lignes d'une commande : produit, quantité, prix au moment de l'achat |
| `paiements` | un paiement par commande (paiement simulé) |
| `livraisons` | une livraison par commande : transporteur, suivi, dates |
| `historique_produits` | modifications faites par les admins sur les produits |

Un utilisateur peut passer plusieurs commandes. Une commande contient plusieurs produits, à travers `details_commande`.

Statuts d'une commande : `en_attente` → `payee` → `expediee` → `livree`, ou `annulee` (possible avant l'expédition).

### Procédures et fonctions

Fonctions :

| Nom | Rôle |
|---|---|
| `totalCommande(id)` | calcule le total d'une commande à partir de ses lignes |
| `celluleCsv(texte)` | prépare un texte pour le CSV (guillemets, protection contre les formules Excel) |

Procédures du sujet :

| Nom | Rôle |
|---|---|
| `ajouterProduit` | ajoute un produit, refuse un prix ou un stock négatif |
| `passerCommande` | crée la commande et ses lignes à partir du panier, tout ou rien (transaction) |
| `produitsParCategorie` | liste les produits d'une catégorie, avec un curseur |
| `exporterCommandesCSV` | renvoie les commandes au format CSV, avec un curseur |

Procédures côté client :

| Nom | Rôle |
|---|---|
| `creerCompte` | inscription |
| `infosConnexion` | hash du mot de passe et rôle, pour la connexion |
| `infosCompte` | infos du compte connecté |
| `changerMotDePasse` | changement de mot de passe |
| `modifierProfil` | modification du téléphone et de l'adresse (pas encore de page) |
| `mesCommandes` | commandes du client connecté |
| `detailCommande` | lignes d'une commande, seulement si elle appartient au client |
| `suiviLivraison` | suivi d'une commande, seulement si elle appartient au client |
| `payerCommande` | paie une commande en attente du client |

Procédures côté admin :

| Nom | Rôle |
|---|---|
| `expedierCommande` | commande payée → expédiée, crée la livraison |
| `livrerCommande` | commande expédiée → livrée |
| `annulerCommande` | annule une commande en attente ou payée, remet le stock, rembourse le paiement |

### Triggers

| Nom | Quand | Rôle |
|---|---|---|
| `trg_sortie_stock` | après l'ajout d'une ligne de commande | retire la quantité du stock, bloque si le stock est insuffisant |
| `trg_historique_ajout` | après l'ajout d'un produit | trace l'ajout dans `historique_produits` |
| `trg_historique_modification` | après la modification d'un produit | trace chaque champ modifié (ancienne et nouvelle valeur) |

Les triggers d'historique savent quel admin a fait la modification grâce à la variable `@id_admin`, que le PHP définit avant chaque action admin sur les produits et les commandes.

### Curseurs

| Procédure | Ce que parcourt le curseur |
|---|---|
| `passerCommande` | les articles du panier, un par un, pour vérifier et insérer chaque ligne |
| `produitsParCategorie` | les produits actifs d'une catégorie |
| `annulerCommande` | les lignes de la commande, pour remettre le stock |
| `exporterCommandesCSV` | les lignes de toutes les commandes, pour construire le CSV |

### Vues

| Vue | Ce qu'elle cache |
|---|---|
| `vue_utilisateurs_sans_mdp` | le mot de passe |
| `vue_paiements_securises` | les données de carte et le token de paiement |


## Utilisateurs MySQL et droits

Le PHP ne se connecte jamais en root. Il y a un compte MySQL par usage, chacun avec un rôle :

| Compte | Rôle | Utilisé par |
|---|---|---|
| `nexora_client` | `client` | toutes les pages publiques et l'espace client |
| `nexora_admin` | `administrateur` | les pages de `public/admin/` |
| `nexora_backup` | droits de lecture seulement | le service de sauvegarde |

## Sauvegardes

Le service Docker `backup` lance un `mysqldump` complet de la base (tables, procédures, triggers) toutes les 24 heures, avec le compte `nexora_backup`. Les fichiers sont écrits dans `backups/` et gardés 7 jours.

Pour restaurer une sauvegarde :

```bash
docker exec -i nexora_db sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" nexora' < backups/nexora_AAAAMMJJ_HHMM.sql
```


## Tests

```bash
docker exec -i nexora_db sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" nexora' < tests/tests.sql
```

Le script affiche OK ou ECHEC pour chaque test. Il crée ses propres données et les supprime à la fin, il peut donc être relancé.

## Choix techniques

- **Le prix est figé dans `details_commande`.** Une commande garde le prix payé, même si le prix du produit change ensuite.
- **Suppression logique.** On ne supprime ni produit ni utilisateur, on passe `actif` à 0. Les anciennes commandes et l'historique restent valides.
- **Historique en 1-N** vers `produits` et `utilisateurs`, avec des clés étrangères `ON DELETE RESTRICT`. Elles ne sont pas en `SET NULL`, pour ne jamais perdre l'auteur d'une modification.
- **Panier en session PHP.** Le stock n'est réservé qu'au moment de la commande. `passerCommande` travaille dans une transaction : si un seul article pose problème, toute la commande est annulée.
