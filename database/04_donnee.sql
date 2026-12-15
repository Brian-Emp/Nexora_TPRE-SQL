SET NAMES utf8mb4;
USE nexora;

-- Jeu de données de démonstration
-- Mot de passe de tous les comptes : Test1234!

START TRANSACTION;

-- 1. Catégories
INSERT INTO categories (nom, description)
VALUES
('Stockage', 'SSD et disques durs'),
('Périphériques', 'Claviers, souris, casques et webcams'),
('Processeurs', 'Processeurs AMD et Intel'),
('Cartes graphiques', 'Cartes graphiques NVIDIA et AMD'),
('Mémoire RAM', 'Barrettes DDR4 et DDR5'),
('Cartes mères', 'Cartes mères AM5 et LGA 1700'),
('Écrans', 'Écrans bureautique et gaming'),
('Alimentations', 'Alimentations certifiées 80+');

SET @stockage = (SELECT id_categorie FROM categories WHERE nom = 'Stockage');
SET @peripheriques = (SELECT id_categorie FROM categories WHERE nom = 'Périphériques');
SET @processeurs = (SELECT id_categorie FROM categories WHERE nom = 'Processeurs');
SET @graphiques = (SELECT id_categorie FROM categories WHERE nom = 'Cartes graphiques');
SET @memoire = (SELECT id_categorie FROM categories WHERE nom = 'Mémoire RAM');
SET @cartes_meres = (SELECT id_categorie FROM categories WHERE nom = 'Cartes mères');
SET @ecrans = (SELECT id_categorie FROM categories WHERE nom = 'Écrans');
SET @alimentations = (SELECT id_categorie FROM categories WHERE nom = 'Alimentations');

-- 2. Produits (id dans l'ordre d'insertion, utilisés plus bas dans les commandes)
INSERT INTO produits
    (id_categorie, reference, nom, marque, description, prix, stock, image)
VALUES
(@stockage, 'SSD-001', 'SSD NVMe 1 To 980 Pro', 'Samsung', 'SSD M.2 PCIe 4.0, 7000 Mo/s en lecture', 109.90, 40, 'https://media.ldlc.com/r500/ld/products/00/05/73/74/LD0005737471_1.jpg'), -- 1
(@stockage, 'SSD-002', 'SSD SATA 1 To MX500', 'Crucial', 'SSD 2,5 pouces, idéal pour remplacer un disque dur', 74.90, 40, 'https://media.ldlc.com/r500/ld/products/00/03/66/07/LD0003660722_2_0003779782_0004712795.jpg'), -- 2
(@stockage, 'HDD-001', 'Disque dur 4 To IronWolf', 'Seagate', 'Disque dur 3,5 pouces pour NAS', 119.90, 25, 'https://media.ldlc.com/r500/ld/products/00/06/00/95/LD0006009500.jpg'), -- 3
(@peripheriques, 'CLA-001', 'Clavier mécanique K70', 'Corsair', 'Clavier mécanique rétroéclairé, switchs rouges', 149.90, 30, 'https://media.ldlc.com/r500/ld/products/00/06/07/36/LD0006073633.jpg'), -- 4
(@peripheriques, 'SOU-001', 'Souris gaming G502', 'Logitech', 'Souris filaire 25 600 DPI, 11 boutons', 59.90, 45, 'https://media.ldlc.com/r500/ld/products/00/05/88/25/LD0005882559_1.jpg'), -- 5
(@peripheriques, 'CAS-001', 'Casque Cloud II', 'HyperX', 'Casque gaming filaire avec micro', 89.90, 35, 'https://media.ldlc.com/r500/ld/products/00/05/81/52/LD0005815261_1.jpg'), -- 6
(@processeurs, 'CPU-001', 'Ryzen 5 7600', 'AMD', '6 cœurs, 12 threads, socket AM5', 219.90, 30, 'https://media.ldlc.com/r500/ld/products/00/05/99/73/LD0005997301.jpg'), -- 7
(@processeurs, 'CPU-002', 'Ryzen 7 7800X3D', 'AMD', '8 cœurs, 3D V-Cache, le plus rapide en jeu', 399.90, 25, 'https://media.ldlc.com/r500/ld/products/00/06/02/14/LD0006021478.jpg'), -- 8
(@processeurs, 'CPU-003', 'Core i7-14700K', 'Intel', '20 cœurs, socket LGA 1700', 419.90, 20, 'https://media.ldlc.com/r500/ld/products/00/06/07/49/LD0006074904.jpg'), -- 9
(@graphiques, 'GPU-001', 'GeForce RTX 4060 Ventus 2X', 'MSI', '8 Go GDDR6, pour le jeu en 1080p', 309.90, 25, 'https://media.ldlc.com/r500/ld/products/00/06/04/51/LD0006045153.jpg'), -- 10
(@graphiques, 'GPU-002', 'GeForce RTX 4070 Super Dual', 'ASUS', '12 Go GDDR6X, pour le jeu en 1440p', 649.90, 20, 'https://media.ldlc.com/r500/ld/products/00/06/09/72/LD0006097248.jpg'), -- 11
(@graphiques, 'GPU-003', 'Radeon RX 7800 XT Pulse', 'Sapphire', '16 Go GDDR6', 529.90, 15, 'https://media.ldlc.com/r500/ld/products/00/06/06/16/LD0006061660.jpg'), -- 12
(@memoire, 'RAM-001', 'DDR5 32 Go (2 x 16) 6000 MHz Vengeance', 'Corsair', 'Kit 2 barrettes, profils EXPO et XMP', 119.90, 40, 'https://media.ldlc.com/r500/ld/products/00/05/96/95/LD0005969567_0005969592_0005969595_0005969598_0005969628_0006027330_0006040605_0006056924_0006117668.jpg'), -- 13
(@memoire, 'RAM-002', 'DDR5 16 Go 5600 MHz Fury Beast', 'Kingston', '1 barrette de 16 Go', 59.90, 45, 'https://media.ldlc.com/r500/ld/products/00/05/90/13/LD0005901337_1_0005914674_0005982161.jpg'), -- 14
(@memoire, 'RAM-003', 'DDR4 16 Go (2 x 8) 3200 MHz', 'Crucial', 'Kit 2 barrettes DDR4', 39.90, 40, 'https://media.ldlc.com/r500/ld/products/00/05/69/73/LD0005697316_1.jpg'), -- 15
(@cartes_meres, 'CM-001', 'MAG B650 Tomahawk WiFi', 'MSI', 'ATX, socket AM5, Wi-Fi 6E', 219.90, 20, 'https://media.ldlc.com/r500/ld/products/00/05/98/50/LD0005985056.jpg'), -- 16
(@cartes_meres, 'CM-002', 'B760M DS3H', 'Gigabyte', 'Micro-ATX, socket LGA 1700', 129.90, 20, 'https://media.ldlc.com/r500/ld/products/00/06/00/40/LD0006004029.jpg'), -- 17
(@cartes_meres, 'CM-003', 'Z790 Aorus Elite AX', 'Gigabyte', 'ATX, socket LGA 1700, Wi-Fi 6E', 259.90, 15, 'https://media.ldlc.com/r500/ld/products/00/06/06/86/LD0006068669.jpg'), -- 18
(@ecrans, 'ECR-001', 'Écran 24" 24G2 144 Hz', 'AOC', 'Dalle IPS Full HD, 1 ms', 159.90, 25, 'https://media.ldlc.com/r500/ld/products/00/05/94/63/LD0005946377.jpg'), -- 19
(@ecrans, 'ECR-002', 'Écran 27" UltraGear 27GP850', 'LG', 'Dalle Nano IPS QHD, 165 Hz', 329.90, 20, 'https://media.ldlc.com/r500/ld/products/00/05/84/00/LD0005840013_1.jpg'), -- 20
(@ecrans, 'ECR-003', 'Écran 32" incurvé Odyssey G5', 'Samsung', 'Dalle VA QHD, 165 Hz', 349.90, 15, 'https://media.ldlc.com/r500/ld/products/00/06/23/56/LD0006235699.jpg'), -- 21
(@alimentations, 'ALI-001', 'Alimentation 650 W RM650e', 'Corsair', '80+ Gold, modulaire', 99.90, 30, 'https://media.ldlc.com/r500/ld/products/00/06/22/66/LD0006226600.jpg'), -- 22
(@alimentations, 'ALI-002', 'Alimentation 850 W Pure Power 12 M', 'be quiet!', '80+ Gold, modulaire, ATX 3.0', 129.90, 25, 'https://media.ldlc.com/r500/ld/products/00/06/18/51/LD0006185113.jpg'), -- 23
(@alimentations, 'ALI-003', 'Alimentation 550 W MWE Bronze', 'Cooler Master', '80+ Bronze', 59.90, 25, 'https://media.ldlc.com/r500/ld/products/00/05/74/32/LD0005743234_1.jpg'); -- 24

-- 3. Utilisateurs du site
SET @mdp_test =
'$2y$12$gUI3yErpxDijVYjtn5mWx.wr6ysoSI9Pv0/zXthrtsWbdh4yVfcHK';

INSERT INTO utilisateurs
    (nom, prenom, email, mot_de_passe, telephone, adresse, role, date_inscription)
VALUES
('Empereur', 'Brian', 'brian.admin@exemple.com', @mdp_test, '0600000000', '1 rue Exemple, 75000 Paris', 'admin', '2026-06-01 09:00:00'), -- 1
('Francon', 'Nono', 'nono.client@exemple.com', @mdp_test, '0600000001', '10 rue Exemple, 75001 Paris', 'client', '2026-06-12 18:20:00'), -- 2
('Dubrazil', 'Clac', 'clac.client@exemple.com', @mdp_test, '0600000002', '20 rue Exemple, 69001 Lyon', 'client', '2026-06-20 14:05:00'), -- 3
('Morel', 'Sarah', 'sarah.admin@exemple.com', @mdp_test, '0600000003', '5 rue Exemple, 69002 Lyon', 'admin', '2026-06-01 09:30:00'), -- 4
('Martin', 'Lucas', 'lucas.martin@exemple.com', @mdp_test, '0625988000', '42 rue de la République, 69003 Lyon', 'client', '2026-06-17 16:41:00'), -- 5
('Bernard', 'Emma', 'emma.bernard@exemple.com', @mdp_test, '0623775684', '115 avenue Jean Jaurès, 75011 Paris', 'client', '2026-06-08 22:38:00'), -- 6
('Petit', 'Hugo', 'hugo.petit@exemple.com', @mdp_test, '0693414184', '73 rue Victor Hugo, 13006 Marseille', 'client', '2026-06-14 20:36:00'), -- 7
('Robert', 'Chloé', 'chloe.robert@exemple.com', @mdp_test, '0683526008', '109 boulevard Gambetta, 31000 Toulouse', 'client', '2026-06-24 20:49:00'), -- 8
('Richard', 'Louis', 'louis.richard@exemple.com', @mdp_test, '0675888073', '98 rue Pasteur, 59000 Lille', 'client', '2026-06-25 17:28:00'), -- 9
('Durand', 'Léa', 'lea.durand@exemple.com', @mdp_test, '0642203407', '2 rue du Général de Gaulle, 44000 Nantes', 'client', '2026-06-20 09:07:00'), -- 10
('Dubois', 'Gabriel', 'gabriel.dubois@exemple.com', @mdp_test, '0648552728', '106 avenue de la Gare, 33000 Bordeaux', 'client', '2026-06-04 15:00:00'), -- 11
('Moreau', 'Manon', 'manon.moreau@exemple.com', @mdp_test, '0675805171', '88 rue des Lilas, 38000 Grenoble', 'client', '2026-07-11 11:25:00'), -- 12
('Laurent', 'Nathan', 'nathan.laurent@exemple.com', @mdp_test, '0643757517', '46 place Bellecour, 67000 Strasbourg', 'client', '2026-07-12 20:24:00'), -- 13
('Simon', 'Camille', 'camille.simon@exemple.com', @mdp_test, '0678932553', '83 rue Nationale, 35000 Rennes', 'client', '2026-07-03 19:21:00'), -- 14
('Michel', 'Jules', 'jules.michel@exemple.com', @mdp_test, '0622034628', '73 rue de la Paix, 34000 Montpellier', 'client', '2026-07-18 12:18:00'), -- 15
('Lefebvre', 'Inès', 'ines.lefebvre@exemple.com', @mdp_test, '0671397604', '20 cours Lafayette, 06000 Nice', 'client', '2026-07-21 19:45:00'), -- 16
('Leroy', 'Arthur', 'arthur.leroy@exemple.com', @mdp_test, '0687500451', '41 rue Saint-Michel, 21000 Dijon', 'client', '2026-07-01 21:45:00'), -- 17
('Roux', 'Sarah', 'sarah.roux@exemple.com', @mdp_test, '0659505484', '48 allée des Tilleuls, 74000 Annecy', 'client', '2026-07-15 14:05:00'), -- 18
('David', 'Tom', 'tom.david@exemple.com', @mdp_test, '0663522449', '116 rue Voltaire, 69100 Villeurbanne', 'client', '2026-08-19 16:31:00'), -- 19
('Bertrand', 'Jade', 'jade.bertrand@exemple.com', @mdp_test, '0625629378', '56 avenue Foch, 63000 Clermont-Ferrand', 'client', '2026-08-17 20:48:00'), -- 20
('Morel', 'Enzo', 'enzo.morel@exemple.com', @mdp_test, '0690552815', '114 rue du Moulin, 37000 Tours', 'client', '2026-08-16 14:58:00'), -- 21
('Fournier', 'Lina', 'lina.fournier@exemple.com', @mdp_test, '0680417695', '35 rue Carnot, 57000 Metz', 'client', '2026-08-28 14:36:00'), -- 22
('Girard', 'Théo', 'theo.girard@exemple.com', @mdp_test, '0674315788', '67 impasse des Roses, 42000 Saint-Étienne', 'client', '2026-08-17 20:01:00'), -- 23
('Bonnet', 'Zoé', 'zoe.bonnet@exemple.com', @mdp_test, '0687244482', '30 rue Jules Ferry, 51100 Reims', 'client', '2026-08-25 10:52:00'); -- 24

COMMIT;

-- 4. Commandes, passées avec les procédures du site
-- (passerCommande déclenche le trigger de stock, annulerCommande remet le stock)

-- Commande 1 : Clac Dubrazil, livrée
CALL passerCommande(3, '[{"id_produit": 11, "quantite": 1}, {"id_produit": 15, "quantite": 1}, {"id_produit": 3, "quantite": 2}]', '20 rue Exemple, 69001 Lyon', @c);
CALL payerCommande(@c, 3, 'paypal', NULL);
CALL expedierCommande(@c, 'DPD', '253459424283');
CALL livrerCommande(@c);

-- Commande 2 : Emma Bernard, livrée
CALL passerCommande(6, '[{"id_produit": 9, "quantite": 1}, {"id_produit": 22, "quantite": 2}]', '115 avenue Jean Jaurès, 75011 Paris', @c);
CALL payerCommande(@c, 6, 'virement', NULL);
CALL expedierCommande(@c, 'UPS', '1Z3842279313');
CALL livrerCommande(@c);

-- Commande 3 : Jade Bertrand, livrée
CALL passerCommande(20, '[{"id_produit": 7, "quantite": 2}]', '56 avenue Foch, 63000 Clermont-Ferrand', @c);
CALL payerCommande(@c, 20, 'virement', NULL);
CALL expedierCommande(@c, 'Colissimo', '6A1367377426');
CALL livrerCommande(@c);

-- Commande 4 : Jade Bertrand, livrée
CALL passerCommande(20, '[{"id_produit": 10, "quantite": 1}, {"id_produit": 21, "quantite": 1}]', '56 avenue Foch, 63000 Clermont-Ferrand', @c);
CALL payerCommande(@c, 20, 'paypal', NULL);
CALL expedierCommande(@c, 'DPD', '257646420503');
CALL livrerCommande(@c);

-- Commande 5 : Nono Francon, livrée
CALL passerCommande(2, '[{"id_produit": 5, "quantite": 1}]', '10 rue Exemple, 75001 Paris', @c);
CALL payerCommande(@c, 2, 'carte', '4109');
CALL expedierCommande(@c, 'Chronopost', 'XR9155765753');
CALL livrerCommande(@c);

-- Commande 6 : Théo Girard, livrée
CALL passerCommande(23, '[{"id_produit": 23, "quantite": 2}, {"id_produit": 22, "quantite": 1}, {"id_produit": 4, "quantite": 1}]', '67 impasse des Roses, 42000 Saint-Étienne', @c);
CALL payerCommande(@c, 23, 'carte', '5678');
CALL expedierCommande(@c, 'DPD', '252669075354');
CALL livrerCommande(@c);

-- Commande 7 : Arthur Leroy, annulée
CALL passerCommande(17, '[{"id_produit": 19, "quantite": 2}, {"id_produit": 12, "quantite": 2}]', '41 rue Saint-Michel, 21000 Dijon', @c);
CALL annulerCommande(@c);

-- Commande 8 : Manon Moreau, livrée
CALL passerCommande(12, '[{"id_produit": 22, "quantite": 1}]', '88 rue des Lilas, 38000 Grenoble', @c);
CALL payerCommande(@c, 12, 'virement', NULL);
CALL expedierCommande(@c, 'Colissimo', '6A8077170640');
CALL livrerCommande(@c);

-- Commande 9 : Tom David, livrée
CALL passerCommande(19, '[{"id_produit": 22, "quantite": 1}]', '116 rue Voltaire, 69100 Villeurbanne', @c);
CALL payerCommande(@c, 19, 'virement', NULL);
CALL expedierCommande(@c, 'DPD', '253217020808');
CALL livrerCommande(@c);

-- Commande 10 : Inès Lefebvre, livrée
CALL passerCommande(16, '[{"id_produit": 10, "quantite": 1}, {"id_produit": 5, "quantite": 1}, {"id_produit": 2, "quantite": 1}]', '20 cours Lafayette, 06000 Nice', @c);
CALL payerCommande(@c, 16, 'carte', '9832');
CALL expedierCommande(@c, 'Chronopost', 'XR1704108340');
CALL livrerCommande(@c);

-- Commande 11 : Inès Lefebvre, livrée
CALL passerCommande(16, '[{"id_produit": 22, "quantite": 1}]', '20 cours Lafayette, 06000 Nice', @c);
CALL payerCommande(@c, 16, 'paypal', NULL);
CALL expedierCommande(@c, 'Colissimo', '6A8910956260');
CALL livrerCommande(@c);

-- Commande 12 : Arthur Leroy, livrée
CALL passerCommande(17, '[{"id_produit": 22, "quantite": 1}, {"id_produit": 17, "quantite": 1}]', '41 rue Saint-Michel, 21000 Dijon', @c);
CALL payerCommande(@c, 17, 'carte', '5958');
CALL expedierCommande(@c, 'Chronopost', 'XR3285489905');
CALL livrerCommande(@c);

-- Commande 13 : Lina Fournier, livrée
CALL passerCommande(22, '[{"id_produit": 12, "quantite": 1}]', '35 rue Carnot, 57000 Metz', @c);
CALL payerCommande(@c, 22, 'carte', '5065');
CALL expedierCommande(@c, 'Chronopost', 'XR6696377500');
CALL livrerCommande(@c);

-- Commande 14 : Théo Girard, livrée
CALL passerCommande(23, '[{"id_produit": 1, "quantite": 1}]', '67 impasse des Roses, 42000 Saint-Étienne', @c);
CALL payerCommande(@c, 23, 'carte', '2198');
CALL expedierCommande(@c, 'UPS', '1Z5799836290');
CALL livrerCommande(@c);

-- Commande 15 : Enzo Morel, livrée
CALL passerCommande(21, '[{"id_produit": 23, "quantite": 1}, {"id_produit": 15, "quantite": 1}]', '114 rue du Moulin, 37000 Tours', @c);
CALL payerCommande(@c, 21, 'carte', '9171');
CALL expedierCommande(@c, 'Colissimo', '6A8796570265');
CALL livrerCommande(@c);

-- Commande 16 : Léa Durand, livrée
CALL passerCommande(10, '[{"id_produit": 3, "quantite": 1}, {"id_produit": 15, "quantite": 1}]', '2 rue du Général de Gaulle, 44000 Nantes', @c);
CALL payerCommande(@c, 10, 'virement', NULL);
CALL expedierCommande(@c, 'DPD', '251354547282');
CALL livrerCommande(@c);

-- Commande 17 : Inès Lefebvre, livrée
CALL passerCommande(16, '[{"id_produit": 22, "quantite": 1}, {"id_produit": 7, "quantite": 2}]', '20 cours Lafayette, 06000 Nice', @c);
CALL payerCommande(@c, 16, 'paypal', NULL);
CALL expedierCommande(@c, 'Colissimo', '6A8767100634');
CALL livrerCommande(@c);

-- Commande 18 : Tom David, livrée
CALL passerCommande(19, '[{"id_produit": 6, "quantite": 1}, {"id_produit": 19, "quantite": 1}]', '116 rue Voltaire, 69100 Villeurbanne', @c);
CALL payerCommande(@c, 19, 'paypal', NULL);
CALL expedierCommande(@c, 'DPD', '251970868432');
CALL livrerCommande(@c);

-- Commande 19 : Nono Francon, annulée
CALL passerCommande(2, '[{"id_produit": 9, "quantite": 1}]', '10 rue Exemple, 75001 Paris', @c);
CALL payerCommande(@c, 2, 'carte', '9294');
CALL annulerCommande(@c);

-- Commande 20 : Arthur Leroy, livrée
CALL passerCommande(17, '[{"id_produit": 3, "quantite": 2}]', '41 rue Saint-Michel, 21000 Dijon', @c);
CALL payerCommande(@c, 17, 'carte', '6287');
CALL expedierCommande(@c, 'UPS', '1Z7026137003');
CALL livrerCommande(@c);

-- Commande 21 : Enzo Morel, livrée
CALL passerCommande(21, '[{"id_produit": 3, "quantite": 1}, {"id_produit": 4, "quantite": 1}]', '114 rue du Moulin, 37000 Tours', @c);
CALL payerCommande(@c, 21, 'carte', '8585');
CALL expedierCommande(@c, 'Chronopost', 'XR9245225103');
CALL livrerCommande(@c);

-- Commande 22 : Arthur Leroy, livrée
CALL passerCommande(17, '[{"id_produit": 14, "quantite": 1}, {"id_produit": 7, "quantite": 1}]', '41 rue Saint-Michel, 21000 Dijon', @c);
CALL payerCommande(@c, 17, 'paypal', NULL);
CALL expedierCommande(@c, 'DPD', '252639078152');
CALL livrerCommande(@c);

-- Commande 23 : Chloé Robert, livrée
CALL passerCommande(8, '[{"id_produit": 12, "quantite": 2}]', '109 boulevard Gambetta, 31000 Toulouse', @c);
CALL payerCommande(@c, 8, 'carte', '3090');
CALL expedierCommande(@c, 'UPS', '1Z6444425109');
CALL livrerCommande(@c);

-- Commande 24 : Arthur Leroy, livrée
CALL passerCommande(17, '[{"id_produit": 14, "quantite": 1}, {"id_produit": 20, "quantite": 2}, {"id_produit": 3, "quantite": 1}]', '41 rue Saint-Michel, 21000 Dijon', @c);
CALL payerCommande(@c, 17, 'paypal', NULL);
CALL expedierCommande(@c, 'DPD', '259017767738');
CALL livrerCommande(@c);

-- Commande 25 : Chloé Robert, livrée
CALL passerCommande(8, '[{"id_produit": 8, "quantite": 1}]', '109 boulevard Gambetta, 31000 Toulouse', @c);
CALL payerCommande(@c, 8, 'carte', '9931');
CALL expedierCommande(@c, 'DPD', '256301247644');
CALL livrerCommande(@c);

-- Commande 26 : Lucas Martin, livrée
CALL passerCommande(5, '[{"id_produit": 4, "quantite": 1}]', '42 rue de la République, 69003 Lyon', @c);
CALL payerCommande(@c, 5, 'virement', NULL);
CALL expedierCommande(@c, 'Colissimo', '6A6445632091');
CALL livrerCommande(@c);

-- Commande 27 : Arthur Leroy, livrée
CALL passerCommande(17, '[{"id_produit": 17, "quantite": 1}, {"id_produit": 9, "quantite": 1}]', '41 rue Saint-Michel, 21000 Dijon', @c);
CALL payerCommande(@c, 17, 'carte', '7573');
CALL expedierCommande(@c, 'UPS', '1Z9683224758');
CALL livrerCommande(@c);

-- Commande 28 : Sarah Roux, livrée
CALL passerCommande(18, '[{"id_produit": 11, "quantite": 1}]', '48 allée des Tilleuls, 74000 Annecy', @c);
CALL payerCommande(@c, 18, 'paypal', NULL);
CALL expedierCommande(@c, 'UPS', '1Z2446704254');
CALL livrerCommande(@c);

-- Commande 29 : Gabriel Dubois, livrée
CALL passerCommande(11, '[{"id_produit": 19, "quantite": 1}, {"id_produit": 23, "quantite": 2}]', '106 avenue de la Gare, 33000 Bordeaux', @c);
CALL payerCommande(@c, 11, 'carte', '9104');
CALL expedierCommande(@c, 'Chronopost', 'XR7117907502');
CALL livrerCommande(@c);

-- Commande 30 : Théo Girard, livrée
CALL passerCommande(23, '[{"id_produit": 12, "quantite": 2}]', '67 impasse des Roses, 42000 Saint-Étienne', @c);
CALL payerCommande(@c, 23, 'carte', '1983');
CALL expedierCommande(@c, 'UPS', '1Z4111429280');
CALL livrerCommande(@c);

-- Commande 31 : Nono Francon, livrée
CALL passerCommande(2, '[{"id_produit": 4, "quantite": 1}, {"id_produit": 19, "quantite": 1}, {"id_produit": 15, "quantite": 1}]', '10 rue Exemple, 75001 Paris', @c);
CALL payerCommande(@c, 2, 'carte', '5131');
CALL expedierCommande(@c, 'Chronopost', 'XR9113986788');
CALL livrerCommande(@c);

-- Commande 32 : Louis Richard, livrée
CALL passerCommande(9, '[{"id_produit": 15, "quantite": 1}]', '98 rue Pasteur, 59000 Lille', @c);
CALL payerCommande(@c, 9, 'carte', '1614');
CALL expedierCommande(@c, 'Chronopost', 'XR3732759415');
CALL livrerCommande(@c);

-- Commande 33 : Enzo Morel, annulée
CALL passerCommande(21, '[{"id_produit": 13, "quantite": 1}, {"id_produit": 14, "quantite": 1}]', '114 rue du Moulin, 37000 Tours', @c);
CALL annulerCommande(@c);

-- Commande 34 : Gabriel Dubois, livrée
CALL passerCommande(11, '[{"id_produit": 8, "quantite": 1}]', '106 avenue de la Gare, 33000 Bordeaux', @c);
CALL payerCommande(@c, 11, 'carte', '5401');
CALL expedierCommande(@c, 'DPD', '258001526225');
CALL livrerCommande(@c);

-- Commande 35 : Clac Dubrazil, livrée
CALL passerCommande(3, '[{"id_produit": 15, "quantite": 1}, {"id_produit": 14, "quantite": 1}]', '20 rue Exemple, 69001 Lyon', @c);
CALL payerCommande(@c, 3, 'carte', '4074');
CALL expedierCommande(@c, 'Colissimo', '6A5220176369');
CALL livrerCommande(@c);

-- Commande 36 : Gabriel Dubois, livrée
CALL passerCommande(11, '[{"id_produit": 2, "quantite": 2}, {"id_produit": 3, "quantite": 1}]', '106 avenue de la Gare, 33000 Bordeaux', @c);
CALL payerCommande(@c, 11, 'carte', '4594');
CALL expedierCommande(@c, 'UPS', '1Z3891126850');
CALL livrerCommande(@c);

-- Commande 37 : Nono Francon, livrée
CALL passerCommande(2, '[{"id_produit": 21, "quantite": 1}]', '10 rue Exemple, 75001 Paris', @c);
CALL payerCommande(@c, 2, 'paypal', NULL);
CALL expedierCommande(@c, 'Colissimo', '6A7732900397');
CALL livrerCommande(@c);

-- Commande 38 : Inès Lefebvre, livrée
CALL passerCommande(16, '[{"id_produit": 1, "quantite": 1}, {"id_produit": 5, "quantite": 1}, {"id_produit": 12, "quantite": 2}]', '20 cours Lafayette, 06000 Nice', @c);
CALL payerCommande(@c, 16, 'paypal', NULL);
CALL expedierCommande(@c, 'Chronopost', 'XR1464096519');
CALL livrerCommande(@c);

-- Commande 39 : Camille Simon, livrée
CALL passerCommande(14, '[{"id_produit": 9, "quantite": 1}]', '83 rue Nationale, 35000 Rennes', @c);
CALL payerCommande(@c, 14, 'carte', '7873');
CALL expedierCommande(@c, 'Colissimo', '6A5245578895');
CALL livrerCommande(@c);

-- Commande 40 : Lina Fournier, livrée
CALL passerCommande(22, '[{"id_produit": 7, "quantite": 1}]', '35 rue Carnot, 57000 Metz', @c);
CALL payerCommande(@c, 22, 'virement', NULL);
CALL expedierCommande(@c, 'UPS', '1Z6760693957');
CALL livrerCommande(@c);

-- Commande 41 : Lina Fournier, livrée
CALL passerCommande(22, '[{"id_produit": 24, "quantite": 2}, {"id_produit": 15, "quantite": 2}]', '35 rue Carnot, 57000 Metz', @c);
CALL payerCommande(@c, 22, 'carte', '8859');
CALL expedierCommande(@c, 'DPD', '252074180788');
CALL livrerCommande(@c);

-- Commande 42 : Zoé Bonnet, livrée
CALL passerCommande(24, '[{"id_produit": 5, "quantite": 1}, {"id_produit": 18, "quantite": 1}, {"id_produit": 15, "quantite": 2}]', '30 rue Jules Ferry, 51100 Reims', @c);
CALL payerCommande(@c, 24, 'carte', '3182');
CALL expedierCommande(@c, 'Colissimo', '6A6867730361');
CALL livrerCommande(@c);

-- Commande 43 : Manon Moreau, expédiée
CALL passerCommande(12, '[{"id_produit": 5, "quantite": 2}, {"id_produit": 18, "quantite": 1}]', '88 rue des Lilas, 38000 Grenoble', @c);
CALL payerCommande(@c, 12, 'paypal', NULL);
CALL expedierCommande(@c, 'UPS', '1Z6148523758');

-- Commande 44 : Inès Lefebvre, expédiée
CALL passerCommande(16, '[{"id_produit": 21, "quantite": 1}]', '20 cours Lafayette, 06000 Nice', @c);
CALL payerCommande(@c, 16, 'carte', '7552');
CALL expedierCommande(@c, 'DPD', '259867193182');

-- Commande 45 : Nathan Laurent, expédiée
CALL passerCommande(13, '[{"id_produit": 1, "quantite": 2}]', '46 place Bellecour, 67000 Strasbourg', @c);
CALL payerCommande(@c, 13, 'paypal', NULL);
CALL expedierCommande(@c, 'DPD', '259508469211');

-- Commande 46 : Chloé Robert, expédiée
CALL passerCommande(8, '[{"id_produit": 3, "quantite": 1}, {"id_produit": 6, "quantite": 1}]', '109 boulevard Gambetta, 31000 Toulouse', @c);
CALL payerCommande(@c, 8, 'carte', '9349');
CALL expedierCommande(@c, 'DPD', '257396213793');

-- Commande 47 : Théo Girard, expédiée
CALL passerCommande(23, '[{"id_produit": 8, "quantite": 1}]', '67 impasse des Roses, 42000 Saint-Étienne', @c);
CALL payerCommande(@c, 23, 'carte', '6899');
CALL expedierCommande(@c, 'Chronopost', 'XR4427081419');

-- Commande 48 : Inès Lefebvre, expédiée
CALL passerCommande(16, '[{"id_produit": 4, "quantite": 1}]', '20 cours Lafayette, 06000 Nice', @c);
CALL payerCommande(@c, 16, 'paypal', NULL);
CALL expedierCommande(@c, 'UPS', '1Z3708154545');

-- Commande 49 : Léa Durand, expédiée
CALL passerCommande(10, '[{"id_produit": 4, "quantite": 1}, {"id_produit": 15, "quantite": 1}]', '2 rue du Général de Gaulle, 44000 Nantes', @c);
CALL payerCommande(@c, 10, 'virement', NULL);
CALL expedierCommande(@c, 'Chronopost', 'XR5418988008');

-- Commande 50 : Jade Bertrand, payée
CALL passerCommande(20, '[{"id_produit": 5, "quantite": 1}]', '56 avenue Foch, 63000 Clermont-Ferrand', @c);
CALL payerCommande(@c, 20, 'carte', '8028');

-- Commande 51 : Nono Francon, annulée
CALL passerCommande(2, '[{"id_produit": 12, "quantite": 1}]', '10 rue Exemple, 75001 Paris', @c);
CALL payerCommande(@c, 2, 'carte', '9627');
CALL annulerCommande(@c);

-- Commande 52 : Nathan Laurent, payée
CALL passerCommande(13, '[{"id_produit": 14, "quantite": 1}]', '46 place Bellecour, 67000 Strasbourg', @c);
CALL payerCommande(@c, 13, 'carte', '4461');

-- Commande 53 : Chloé Robert, payée
CALL passerCommande(8, '[{"id_produit": 14, "quantite": 2}, {"id_produit": 11, "quantite": 1}]', '109 boulevard Gambetta, 31000 Toulouse', @c);
CALL payerCommande(@c, 8, 'paypal', NULL);

-- Commande 54 : Théo Girard, payée
CALL passerCommande(23, '[{"id_produit": 16, "quantite": 1}, {"id_produit": 19, "quantite": 1}]', '67 impasse des Roses, 42000 Saint-Étienne', @c);
CALL payerCommande(@c, 23, 'carte', '9004');

-- Commande 55 : Léa Durand, payée
CALL passerCommande(10, '[{"id_produit": 23, "quantite": 1}, {"id_produit": 20, "quantite": 2}]', '2 rue du Général de Gaulle, 44000 Nantes', @c);
CALL payerCommande(@c, 10, 'carte', '6337');

-- Commande 56 : Jules Michel, en attente
CALL passerCommande(15, '[{"id_produit": 6, "quantite": 1}, {"id_produit": 12, "quantite": 1}]', '73 rue de la Paix, 34000 Montpellier', @c);

-- Commande 57 : Louis Richard, en attente
CALL passerCommande(9, '[{"id_produit": 9, "quantite": 1}]', '98 rue Pasteur, 59000 Lille', @c);

-- Commande 58 : Sarah Roux, annulée
CALL passerCommande(18, '[{"id_produit": 14, "quantite": 1}, {"id_produit": 7, "quantite": 1}, {"id_produit": 1, "quantite": 1}]', '48 allée des Tilleuls, 74000 Annecy', @c);
CALL annulerCommande(@c);

-- Commande 59 : Tom David, en attente
CALL passerCommande(19, '[{"id_produit": 17, "quantite": 1}, {"id_produit": 2, "quantite": 1}]', '116 rue Voltaire, 69100 Villeurbanne', @c);

-- Commande 60 : Nono Francon, en attente
CALL passerCommande(2, '[{"id_produit": 16, "quantite": 2}, {"id_produit": 1, "quantite": 1}]', '10 rue Exemple, 75001 Paris', @c);

-- 5. Dates étalées du 15/09 au 13/12 (les procédures mettent la date du jour)
UPDATE commandes
   SET date_commande = TIMESTAMP('2026-09-14 09:00:00')
                       + INTERVAL (id_commande * 3) DIV 2 DAY
                       + INTERVAL (id_commande * 47) % 600 MINUTE;

UPDATE paiements AS p
  JOIN commandes AS c ON c.id_commande = p.id_commande
   SET p.date_paiement = c.date_commande + INTERVAL 10 MINUTE;

UPDATE livraisons AS l
  JOIN commandes AS c ON c.id_commande = l.id_commande
   SET l.date_expedition = c.date_commande + INTERVAL 1 DAY;

UPDATE livraisons AS l
  JOIN commandes AS c ON c.id_commande = l.id_commande
   SET l.date_livraison = c.date_commande + INTERVAL 3 DAY
 WHERE l.statut = 'livree';

UPDATE produits SET date_ajout = '2026-09-01 09:00:00';

-- 6. Modifications faites par un admin (tracées par le trigger d'historique)
SET @id_admin = 1;

UPDATE produits SET prix = 99.90  WHERE reference = 'SSD-001';
UPDATE produits SET prix = 629.90 WHERE reference = 'GPU-002';
UPDATE produits SET prix = 379.90 WHERE reference = 'CPU-002';
UPDATE produits SET stock = 0     WHERE reference = 'GPU-003';
UPDATE produits SET stock = 0     WHERE reference = 'CPU-003';
UPDATE produits SET actif = 0     WHERE reference = 'ALI-003';

SET @id_admin = 4;

UPDATE produits SET stock = stock + 20 WHERE reference = 'RAM-001';
UPDATE produits SET actif = 0          WHERE reference = 'HDD-001';

SET @id_admin = NULL;

-- 7. Un compte client désactivé
UPDATE utilisateurs SET actif = 0 WHERE email = 'zoe.bonnet@exemple.com';
