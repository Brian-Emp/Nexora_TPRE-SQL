USE nexora;

CREATE TEMPORARY TABLE resultats (test VARCHAR(100), ok BOOLEAN);

DELIMITER $$

CREATE PROCEDURE lancerTests()
BEGIN
    DECLARE v_produit, v_client, v_cmd1, v_cmd2 INT UNSIGNED;
    DECLARE v_erreur BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_erreur = TRUE;

    -- Données de test
    CALL ajouterProduit(1, 'TEST-001', 'Produit test', 'Test', 10.00, 5);
    SET v_produit = (SELECT id_produit FROM produits WHERE reference = 'TEST-001');
    CALL creerCompte('Test', 'Client', 'test@exemple.com', '0600000000', '1 rue Test', 'hash');
    SET v_client = (SELECT id_utilisateur FROM utilisateurs WHERE email = 'test@exemple.com');

    -- Procédures, fonction et trigger de stock
    SET v_erreur = FALSE;
    CALL ajouterProduit(1, 'TEST-002', 'Prix faux', 'Test', -5, 1);
    INSERT INTO resultats VALUES ('ajouterProduit refuse un prix négatif', v_erreur);

    CALL passerCommande(v_client, JSON_ARRAY(JSON_OBJECT('id_produit', v_produit, 'quantite', 3)), '1 rue Test', @cmd);
    SET v_cmd1 = @cmd;
    INSERT INTO resultats VALUES ('passerCommande + trigger : stock 5 -> 2', (SELECT stock FROM produits WHERE id_produit = v_produit) = 2);
    INSERT INTO resultats VALUES ('totalCommande = 30', totalCommande(v_cmd1) = 30);

    SET v_erreur = FALSE;
    CALL passerCommande(v_client, JSON_ARRAY(JSON_OBJECT('id_produit', v_produit, 'quantite', 10)), '1 rue Test', @cmd);
    INSERT INTO resultats VALUES ('stock insuffisant refusé, stock inchangé', v_erreur AND (SELECT stock FROM produits WHERE id_produit = v_produit) = 2);

    SET v_erreur = FALSE;
    CALL passerCommande(v_client, '[{"id_produit": "1 OR 1=1", "quantite": 1}]', '1 rue Test', @cmd);
    INSERT INTO resultats VALUES ('injection dans le panier refusée', v_erreur);

    -- Cycle de vie d'une commande
    CALL payerCommande(v_cmd1, v_client, 'carte', '4242');
    CALL expedierCommande(v_cmd1, 'Colissimo', 'TEST123');
    CALL livrerCommande(v_cmd1);
    INSERT INTO resultats VALUES ('payer -> expédier -> livrer', (SELECT statut FROM commandes WHERE id_commande = v_cmd1) = 'livree');

    CALL passerCommande(v_client, JSON_ARRAY(JSON_OBJECT('id_produit', v_produit, 'quantite', 2)), '1 rue Test', @cmd);
    SET v_cmd2 = @cmd;
    CALL annulerCommande(v_cmd2);
    INSERT INTO resultats VALUES ('annulation : le curseur remet le stock', (SELECT stock FROM produits WHERE id_produit = v_produit) = 2);

    -- Trigger d'historique
    SET @id_admin = 1;
    UPDATE produits SET prix = 12 WHERE id_produit = v_produit;
    SET @id_admin = NULL;
    INSERT INTO resultats VALUES ('historique : changement de prix tracé', (SELECT COUNT(*) FROM historique_produits WHERE id_produit = v_produit AND champ = 'prix') = 1);

    -- Droits (étape 8)
    INSERT INTO resultats VALUES ('admin : aucun droit sur paiements',
        (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE GRANTEE = "'administrateur'@'%'" AND TABLE_NAME = 'paiements') = 0);
    INSERT INTO resultats VALUES ('admin : mot_de_passe non lisible',
        (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE GRANTEE = "'administrateur'@'%'" AND TABLE_NAME = 'utilisateurs') = 0
        AND (SELECT COUNT(*) FROM information_schema.COLUMN_PRIVILEGES WHERE GRANTEE = "'administrateur'@'%'" AND COLUMN_NAME = 'mot_de_passe') = 0);
    INSERT INTO resultats VALUES ('client : aucun droit sur utilisateurs',
        (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE GRANTEE = "'client'@'%'" AND TABLE_NAME = 'utilisateurs') = 0);

    -- Nettoyage
    DELETE FROM commandes WHERE id_utilisateur = v_client;
    DELETE FROM historique_produits WHERE id_produit = v_produit;
    DELETE FROM produits WHERE id_produit = v_produit;
    DELETE FROM utilisateurs WHERE id_utilisateur = v_client;
END$$

DELIMITER ;

CALL lancerTests();
DROP PROCEDURE lancerTests;

SELECT test, IF(ok, 'OK', 'ECHEC') AS resultat FROM resultats;
