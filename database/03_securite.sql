USE nexora;

-- Rôles
CREATE ROLE IF NOT EXISTS administrateur;
CREATE ROLE IF NOT EXISTS client;

-- Droits admin : tout sur la base nexora
GRANT ALL PRIVILEGES ON nexora.* TO administrateur;

-- Utilisateurs : masquer mot_de_passe
CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vue_utilisateurs_sans_mdp AS
SELECT id_utilisateur, nom, prenom, email,
       telephone, adresse, role, actif, date_inscription
FROM utilisateurs;

-- Paiements : masquer les informations de carte et le token
CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vue_paiements_securises AS
SELECT id_paiement, id_commande, montant,
       methode, statut, date_paiement
FROM paiements;

-- Droits de lecture du rôle client
GRANT SELECT ON nexora.categories                TO client;
GRANT SELECT ON nexora.produits                  TO client;
GRANT SELECT ON nexora.vue_utilisateurs_sans_mdp TO client;
GRANT SELECT ON nexora.commandes                 TO client;
GRANT SELECT ON nexora.details_commande          TO client;
GRANT SELECT ON nexora.vue_paiements_securises   TO client;
GRANT SELECT ON nexora.livraisons                TO client;

-- Le client passe commande uniquement via la procédure
GRANT EXECUTE ON PROCEDURE nexora.passerCommande       TO client;
GRANT EXECUTE ON PROCEDURE nexora.produitsParCategorie TO client;
