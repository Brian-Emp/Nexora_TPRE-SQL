-- Rôle admin
CREATE ROLE administrateur;

-- Rôle client
CREATE ROLE client;

-- Droits admin
GRANT ALL PRIVILEGES ON DATABASE "nexora" TO administrateur;


GRANT SELECT ON TABLE nexora.commandes TO client;
GRANT SELECT ON TABLE nexora.details_commandes TO client;
GRANT SELECT ON TABLE nexora.livraisons TO client;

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
GRANT SELECT ON nexora.vue_utilisateurs_sans_mdp TO 'client';
GRANT SELECT ON nexora.commandes TO 'client';
GRANT SELECT ON nexora.vue_paiements_securises TO 'client';
GRANT SELECT ON nexora.livraisons TO 'client';
GRANT SELECT ON nexora.details_commandes TO 'client';



