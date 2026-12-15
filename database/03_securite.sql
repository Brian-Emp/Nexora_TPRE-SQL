SET NAMES utf8mb4;
USE nexora;

-- Rôles
CREATE ROLE IF NOT EXISTS administrateur;
CREATE ROLE IF NOT EXISTS client;

-- Révocation des droits existants
REVOKE ALL PRIVILEGES, GRANT OPTION FROM administrateur, client;

-- Droits admin web
-- uniquement ceux nécessaires, pas besoin de drop etc
GRANT SELECT ON nexora.categories          TO administrateur;
GRANT SELECT ON nexora.commandes           TO administrateur;
GRANT SELECT ON nexora.historique_produits TO administrateur;
GRANT SELECT, UPDATE (prix, stock, actif) ON nexora.produits TO administrateur;
GRANT SELECT (id_utilisateur), UPDATE (role, actif) ON nexora.utilisateurs TO administrateur;

GRANT EXECUTE ON PROCEDURE nexora.ajouterProduit       TO administrateur;
GRANT EXECUTE ON PROCEDURE nexora.expedierCommande     TO administrateur;
GRANT EXECUTE ON PROCEDURE nexora.livrerCommande       TO administrateur;
GRANT EXECUTE ON PROCEDURE nexora.annulerCommande      TO administrateur;
GRANT EXECUTE ON PROCEDURE nexora.exporterCommandesCSV TO administrateur;

-- Utilisateurs : mdp masqué
CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vue_utilisateurs_sans_mdp AS
SELECT id_utilisateur, nom, prenom, email,
       telephone, adresse, role, actif, date_inscription
FROM utilisateurs;

-- Paiements : masquer infos de carte et token
CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vue_paiements_securises AS
SELECT id_paiement, id_commande, montant,
       methode, statut, date_paiement
FROM paiements;

-- L'admin lit les utilisateurs et paiements via les vues (sans mdp ni infos de carte)
GRANT SELECT ON nexora.vue_utilisateurs_sans_mdp TO administrateur;
GRANT SELECT ON nexora.vue_paiements_securises   TO administrateur;

-- Droits de lecture client
GRANT SELECT ON nexora.categories TO client;
GRANT SELECT ON nexora.produits   TO client;

-- Le client passe commande uniquement via la procédure
GRANT EXECUTE ON PROCEDURE nexora.passerCommande       TO client;
GRANT EXECUTE ON PROCEDURE nexora.produitsParCategorie TO client;

-- Espace client : uniquement via des procédures filtrées sur l'utilisateur connecté
GRANT EXECUTE ON PROCEDURE nexora.creerCompte          TO client;
GRANT EXECUTE ON PROCEDURE nexora.infosConnexion       TO client;
GRANT EXECUTE ON PROCEDURE nexora.modifierProfil       TO client;
GRANT EXECUTE ON PROCEDURE nexora.mesCommandes         TO client;
GRANT EXECUTE ON PROCEDURE nexora.detailCommande       TO client;
GRANT EXECUTE ON PROCEDURE nexora.suiviLivraison       TO client;
GRANT EXECUTE ON PROCEDURE nexora.infosCompte       TO client;
GRANT EXECUTE ON PROCEDURE nexora.payerCommande         TO client;
GRANT EXECUTE ON PROCEDURE nexora.ChangerMotDePasse      TO client; 
