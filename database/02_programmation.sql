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

-- 3.retirer le stock et tracer la sortie.
DROP TRIGGER IF EXISTS trg_sortie_stock$$

CREATE TRIGGER trg_sortie_stock
AFTER INSERT ON details_commandes
FOR EACH ROW
BEGIN
    IF NEW.quantite IS NULL OR NEW.quantite <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La quantité commandée doit être positive.';
    END IF;

    -- La condition et le retrait se font dans la même opération.
    -- Deux clients ne peuvent pas acheter la même dernière unité.
    UPDATE produits
       SET stock = stock - NEW.quantite
     WHERE id_produit = NEW.id_produit
       AND stock >= NEW.quantite;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock insuffisant pour ce produit.';
    END IF;

    INSERT INTO mouvements_stock (id_produit, type_mouvement, quantite)
    VALUES (NEW.id_produit, 'SORTIE', NEW.quantite);
END$$

-- 4. Passer une commande complète à partir d'un panier JSON.

DROP PROCEDURE IF EXISTS passerCommande$$

CREATE PROCEDURE passerCommande(
    IN p_id_utilisateur INT,
    IN p_panier JSON,
    OUT p_id_commande INT
)
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_id_produit INT;
    DECLARE v_quantite BIGINT;
    DECLARE v_prix DECIMAL(10, 2);

    -- Si le même produit apparaît deux fois, on regroupe ses quantités.

    DECLARE cur_panier CURSOR FOR
        SELECT article.id_produit, SUM(article.quantite)
          FROM JSON_TABLE(
              p_panier, '$[*]' COLUMNS (
                  id_produit INT PATH '$.id_produit',
                  quantite   INT PATH '$.quantite'
              )
          ) AS article
         GROUP BY article.id_produit
         ORDER BY article.id_produit;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    -- Une erreur sur un seul article annule toute la commande et les retraits de stock des articles précédents.

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_id_commande = NULL;
    START TRANSACTION;

    IF p_panier IS NULL OR JSON_SCHEMA_VALID(
        '{
            "type": "array",
            "minItems": 1,
            "items": {
                "type": "object",
                "required": ["id_produit", "quantite"],
                "properties": {
                    "id_produit": {"type":"integer","minimum":1,"maximum":2147483647},
                    "quantite":   {"type":"integer","minimum":1,"maximum":2147483647}
                }
            }
        }', p_panier
    ) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Panier vide ou article invalide.';
    END IF;

    INSERT INTO commandes (id_utilisateur)
    VALUES (p_id_utilisateur);

    SET p_id_commande = LAST_INSERT_ID();

    OPEN cur_panier;

    lecture: LOOP
        FETCH cur_panier INTO v_id_produit, v_quantite;
        IF v_fin THEN
            LEAVE lecture;
        END IF;

        -- Le prix vient du catalogue. On verrouille le produit jusqu'à la fin de la transaction.
        SET v_prix = (
            SELECT prix
              FROM produits
             WHERE id_produit = v_id_produit
             FOR UPDATE
        );

        IF v_prix IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Un produit du panier est introuvable.';
        END IF;

        INSERT INTO details_commandes
            (id_commande, id_produit, quantite, prix_unitaire)
        VALUES
            (p_id_commande, v_id_produit, v_quantite, v_prix);
        -- Cet INSERT déclenche automatiquement trg_sortie_stock.
    END LOOP;

    CLOSE cur_panier;
    COMMIT;
END$$


-- 5. Parcourir les produits d'une catégorie.
DROP PROCEDURE IF EXISTS produitsParCategorie$$

CREATE PROCEDURE produitsParCategorie(IN p_id_categorie INT)
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_id INT;

    DECLARE cur_produits CURSOR FOR
        SELECT id_produit
          FROM produits
         WHERE id_categorie = p_id_categorie;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    -- On rassemble les résultats pour renvoyer un seul tableau à PHP.
    DROP TEMPORARY TABLE IF EXISTS tmp_produits_categorie;
    CREATE TEMPORARY TABLE tmp_produits_categorie (
        id_produit INT PRIMARY KEY
    );

    OPEN cur_produits;

    lecture: LOOP
        FETCH cur_produits INTO v_id;
        IF v_fin THEN
            LEAVE lecture;
        END IF;

        INSERT INTO tmp_produits_categorie (id_produit) VALUES (v_id);
    END LOOP;

    CLOSE cur_produits;

    SELECT p.id_produit, p.reference, p.nom, p.prix, p.stock
      FROM produits AS p
      JOIN tmp_produits_categorie AS t ON t.id_produit = p.id_produit
     ORDER BY p.nom, p.id_produit;

    DROP TEMPORARY TABLE tmp_produits_categorie;
END$$


-- 6. Générer le contenu CSV des commandes.
DROP PROCEDURE IF EXISTS exporterCommandesCSV$$

CREATE PROCEDURE exporterCommandesCSV()
BEGIN
    SELECT ligne AS csv
      FROM (
          SELECT 0 AS ordre, 0 AS commande, 0 AS produit,
                 'id_commande;id_produit;quantite;prix_unitaire;sous_total' AS ligne
          UNION ALL
          SELECT 1, id_commande, id_produit,
                 CONCAT_WS(';', id_commande, id_produit, quantite,
                           prix_unitaire, quantite * prix_unitaire)
            FROM details_commandes
      ) AS export
     ORDER BY ordre, commande, produit;
END$$
