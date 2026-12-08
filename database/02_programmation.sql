use nexora;

--calculer le panier

DROP FUNCTION IF EXISTS totalCommande$$

CREATE FUNCTION totalCommande(p_id_commande INT)
RETURNS DECIMAL(10, 2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10, 2);

    SELECT COALESCE(SUM(quantite * prix_unitaire), 0)
      INTO v_total
      FROM details_commandes
     WHERE id_commande = p_id_commande;

    RETURN v_total;
END$$

--ajouter un composant au catalogue 

DROP PROCEDURE IF EXISTS ajouterProduit$$

CREATE PROCEDURE ajouterProduit(
    IN p_id_categorie INT,
    IN p_reference VARCHAR(100),
    IN p_nom VARCHAR(150),
    IN p_prix DECIMAL(10, 2),
    IN p_stock INT
)
BEGIN
    IF p_prix IS NULL OR p_prix <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Le prix doit être supérieur à zéro.';
    END IF;

    IF p_stock IS NULL OR p_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Le stock initial doit être positif ou nul.';
    END IF;

    INSERT INTO produits (id_categorie, reference, nom, prix, stock)
    VALUES (p_id_categorie, p_reference, p_nom, p_prix, p_stock);
END$$