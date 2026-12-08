USE nexora;

-- Le client mysql coupe les requêtes sur ";" : on change de délimiteur
-- pour pouvoir écrire des ";" à l'intérieur des fonctions, procédures et triggers.
DELIMITER $$

-- 1. Calculer le total d'une commande
DROP FUNCTION IF EXISTS totalCommande$$

CREATE FUNCTION totalCommande(p_id_commande INT UNSIGNED)
RETURNS DECIMAL(10, 2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10, 2);

    SELECT COALESCE(SUM(quantite * prix_achat), 0)
      INTO v_total
      FROM details_commande
     WHERE id_commande = p_id_commande;

    RETURN v_total;
END$$

-- 2. Ajouter un composant au catalogue
DROP PROCEDURE IF EXISTS ajouterProduit$$

CREATE PROCEDURE ajouterProduit(
    IN p_id_categorie INT UNSIGNED,
    IN p_reference VARCHAR(50),
    IN p_nom VARCHAR(150),
    IN p_marque VARCHAR(100),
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

    INSERT INTO produits (id_categorie, reference, nom, marque, prix, stock)
    VALUES (p_id_categorie, p_reference, p_nom, p_marque, p_prix, p_stock);
END$$

-- 3. Retirer le stock à chaque ligne de commande
DROP TRIGGER IF EXISTS trg_sortie_stock$$

CREATE TRIGGER trg_sortie_stock
AFTER INSERT ON details_commande
FOR EACH ROW
BEGIN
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
END$$

-- 4. Historique produits : ajout
-- PHP fait "SET @id_admin = ..." avant la requête côté admin.
-- Sans @id_admin (commande client, jeu de données), on ne trace pas.
DROP TRIGGER IF EXISTS trg_historique_ajout$$

CREATE TRIGGER trg_historique_ajout
AFTER INSERT ON produits
FOR EACH ROW
BEGIN
    IF @id_admin IS NOT NULL THEN
        INSERT INTO historique_produits (id_produit, id_admin, action)
        VALUES (NEW.id_produit, @id_admin, 'ajout');
    END IF;
END$$

-- 5. Historique produits : modification (une ligne par champ modifié)
DROP TRIGGER IF EXISTS trg_historique_modification$$

CREATE TRIGGER trg_historique_modification
AFTER UPDATE ON produits
FOR EACH ROW
BEGIN
    IF @id_admin IS NOT NULL THEN
        -- <=> compare en gérant les NULL
        IF NOT (OLD.nom <=> NEW.nom) THEN
            INSERT INTO historique_produits (id_produit, id_admin, action, champ, ancienne_valeur, nouvelle_valeur)
            VALUES (NEW.id_produit, @id_admin, 'modification', 'nom', OLD.nom, NEW.nom);
        END IF;
        IF NOT (OLD.marque <=> NEW.marque) THEN
            INSERT INTO historique_produits (id_produit, id_admin, action, champ, ancienne_valeur, nouvelle_valeur)
            VALUES (NEW.id_produit, @id_admin, 'modification', 'marque', OLD.marque, NEW.marque);
        END IF;
        IF NOT (OLD.prix <=> NEW.prix) THEN
            INSERT INTO historique_produits (id_produit, id_admin, action, champ, ancienne_valeur, nouvelle_valeur)
            VALUES (NEW.id_produit, @id_admin, 'modification', 'prix', OLD.prix, NEW.prix);
        END IF;
        IF NOT (OLD.stock <=> NEW.stock) THEN
            INSERT INTO historique_produits (id_produit, id_admin, action, champ, ancienne_valeur, nouvelle_valeur)
            VALUES (NEW.id_produit, @id_admin, 'modification', 'stock', OLD.stock, NEW.stock);
        END IF;
        IF NOT (OLD.id_categorie <=> NEW.id_categorie) THEN
            INSERT INTO historique_produits (id_produit, id_admin, action, champ, ancienne_valeur, nouvelle_valeur)
            VALUES (NEW.id_produit, @id_admin, 'modification', 'id_categorie', OLD.id_categorie, NEW.id_categorie);
        END IF;
        IF NOT (OLD.actif <=> NEW.actif) THEN
            INSERT INTO historique_produits (id_produit, id_admin, action, champ, ancienne_valeur, nouvelle_valeur)
            VALUES (NEW.id_produit, @id_admin, 'modification', 'actif', OLD.actif, NEW.actif);
        END IF;
    END IF;
END$$

-- 6. Passer une commande complète à partir du panier (JSON envoyé par PHP)
DROP PROCEDURE IF EXISTS passerCommande$$

CREATE PROCEDURE passerCommande(
    IN p_id_utilisateur INT UNSIGNED,
    IN p_panier JSON,
    IN p_adresse_livraison VARCHAR(255),
    OUT p_id_commande INT UNSIGNED
)
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_id_produit INT UNSIGNED;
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

    -- Une erreur sur un seul article annule toute la commande
    -- et les retraits de stock des articles précédents.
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

    -- Le montant est recalculé à la fin, une fois les lignes insérées.
    INSERT INTO commandes (id_utilisateur, montant_total, adresse_livraison)
    VALUES (p_id_utilisateur, 0, p_adresse_livraison);

    SET p_id_commande = LAST_INSERT_ID();

    OPEN cur_panier;

    lecture: LOOP
        FETCH cur_panier INTO v_id_produit, v_quantite;
        IF v_fin THEN
            LEAVE lecture;
        END IF;

        -- Le prix vient du catalogue (produit actif uniquement).
        -- On verrouille le produit jusqu'à la fin de la transaction.
        SET v_prix = (
            SELECT prix
              FROM produits
             WHERE id_produit = v_id_produit
               AND actif = 1
             FOR UPDATE
        );

        IF v_prix IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Un produit du panier est introuvable ou retiré de la vente.';
        END IF;

        -- prix_achat = prix au moment de l'achat, figé dans la ligne.
        INSERT INTO details_commande
            (id_commande, id_produit, quantite, prix_achat)
        VALUES
            (p_id_commande, v_id_produit, v_quantite, v_prix);
        -- Cet INSERT déclenche automatiquement trg_sortie_stock.
    END LOOP;

    CLOSE cur_panier;

    UPDATE commandes
       SET montant_total = totalCommande(p_id_commande)
     WHERE id_commande = p_id_commande;

    COMMIT;
END$$

-- 7. Parcourir les produits d'une catégorie
DROP PROCEDURE IF EXISTS produitsParCategorie$$

CREATE PROCEDURE produitsParCategorie(IN p_id_categorie INT UNSIGNED)
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_id INT UNSIGNED;

    DECLARE cur_produits CURSOR FOR
        SELECT id_produit
          FROM produits
         WHERE id_categorie = p_id_categorie
           AND actif = 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    -- On rassemble les résultats pour renvoyer un seul tableau à PHP.
    DROP TEMPORARY TABLE IF EXISTS tmp_produits_categorie;
    CREATE TEMPORARY TABLE tmp_produits_categorie (
        id_produit INT UNSIGNED PRIMARY KEY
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

    SELECT p.id_produit, p.reference, p.nom, p.marque, p.prix, p.stock
      FROM produits AS p
      JOIN tmp_produits_categorie AS t ON t.id_produit = p.id_produit
     ORDER BY p.nom, p.id_produit;

    DROP TEMPORARY TABLE tmp_produits_categorie;
END$$

-- 8. Générer le contenu CSV des commandes
DROP PROCEDURE IF EXISTS exporterCommandesCSV$$

CREATE PROCEDURE exporterCommandesCSV()
BEGIN
    SELECT ligne AS csv
      FROM (
          SELECT 0 AS ordre, 0 AS commande, 0 AS produit,
                 'id_commande;id_produit;quantite;prix_achat;sous_total' AS ligne
          UNION ALL
          SELECT 1, id_commande, id_produit,
                 CONCAT_WS(';', id_commande, id_produit, quantite,
                           prix_achat, quantite * prix_achat)
            FROM details_commande
      ) AS export
     ORDER BY ordre, commande, produit;
END$$

DELIMITER ;
