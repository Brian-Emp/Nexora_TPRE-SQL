USE nexora;

START TRANSACTION;

-- 1. Catégories
INSERT INTO categories (nom, description)
VALUES
('Stockage', 'SSD et disques durs'),
('Peripheriques', 'Claviers, souris et accessoires');

-- Récupérer les identifiants créés
SET @id_stockage = (
    SELECT id_categorie
    FROM categories
    WHERE nom = 'Stockage'
);

SET @id_peripheriques = (
    SELECT id_categorie
    FROM categories
    WHERE nom = 'Peripheriques'
);

-- 2. Produits
INSERT INTO produits
    (id_categorie, reference, nom, marque, description, prix, stock)
VALUES
(@id_stockage, 'SSD-001', 'SSD 500 Go', 'Kingston',
 'SSD pour ordinateur', 49.90, 10),

(@id_peripheriques, 'CLA-001', 'Clavier USB', 'Logitech',
 'Clavier filaire AZERTY', 24.90, 15),

(@id_peripheriques, 'SOU-001', 'Souris USB', 'Logitech',
 'Souris filaire', 14.90, 20);

-- 3. Utilisateurs du site
-- Mot de passe de test : Test1234!

SET @mdp_test =
'$2y$12$gUI3yErpxDijVYjtn5mWx.wr6ysoSI9Pv0/zXthrtsWbdh4yVfcHK';

INSERT INTO utilisateurs
    (nom, prenom, email, mot_de_passe,
     telephone, adresse, role)
VALUES
('Empereur', 'Brian', 'brian.admin@exemple.com', @mdp_test,
 '0600000000', '1 rue Exemple, 75000 Paris', 'admin'),

('Francon', 'Nono', 'nono.client@exemple.com', @mdp_test,
 '0600000001', '10 rue Exemple, 75001 Paris', 'client'),

('Dubrazil', 'Clac', 'clac.client@exemple.com', @mdp_test,
 '0600000002', '20 rue Exemple, 69001 Lyon', 'client');

COMMIT;

-- 4. Une commande de démonstration (passe par la procédure, décrémente le stock)
SET @id_nono = (
    SELECT id_utilisateur
    FROM utilisateurs
    WHERE email = 'nono.client@exemple.com'
);

CALL passerCommande(
    @id_nono,
    JSON_ARRAY(
        JSON_OBJECT('id_produit', (SELECT id_produit FROM produits WHERE reference = 'SSD-001'), 'quantite', 1),
        JSON_OBJECT('id_produit', (SELECT id_produit FROM produits WHERE reference = 'SOU-001'), 'quantite', 2)
    ),
    '10 rue Exemple, 75001 Paris',
    @id_commande_demo
);
