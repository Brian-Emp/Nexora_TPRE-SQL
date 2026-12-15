SET NAMES utf8mb4;
USE nexora;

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
DROP TRIGGER IF EXISTS trg_historique_ajout$$

CREATE TRIGGER trg_historique_ajout
AFTER INSERT ON produits
FOR EACH ROW
BEGIN
    -- sans id_admin on ne trace pas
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

    SELECT p.id_produit, p.reference, p.nom, p.marque, p.prix, p.stock, p.image
      FROM produits AS p
      JOIN tmp_produits_categorie AS t ON t.id_produit = p.id_produit
     ORDER BY p.nom, p.id_produit;

    DROP TEMPORARY TABLE tmp_produits_categorie;
END$$

-- 8. Générer le contenu CSV des commandes
DROP PROCEDURE IF EXISTS exporterCommandesCSV$$

CREATE PROCEDURE exporterCommandesCSV()
BEGIN
    SELECT c.id_commande, c.date_commande, c.statut,
       u.nom, u.prenom, u.email,
       p.reference, p.nom AS produit,
       d.quantite, d.prix_achat, d.quantite * d.prix_achat AS sous_total
    FROM details_commande d
    JOIN commandes    c ON c.id_commande    = d.id_commande
    JOIN utilisateurs u ON u.id_utilisateur = c.id_utilisateur
    JOIN produits     p ON p.id_produit     = d.id_produit 
    ORDER BY c.date_commande, c.id_commande, d.id_produit;
END$$

-- 9. Procedures coté client

-- Creation de compte
DROP PROCEDURE IF EXISTS creerCompte$$

CREATE PROCEDURE creerCompte(
    IN p_nom VARCHAR(100),
    IN p_prenom VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_telephone VARCHAR(20),
    IN p_adresse VARCHAR(255),
    IN p_mot_de_passe VARCHAR(255) -- hash généré par password_hash() en PHP, jamais le mot de passe en clair
)
BEGIN
    -- role, actif et date_inscription prennent leur valeur par défaut
    INSERT INTO utilisateurs (nom, prenom, email, telephone, adresse, mot_de_passe)
    VALUES (p_nom, p_prenom, p_email, p_telephone, p_adresse, p_mot_de_passe);
END$$

-- Infomation de connexion, pour php password_verify()
DROP PROCEDURE IF EXISTS infosConnexion$$

CREATE PROCEDURE infosConnexion(IN p_email VARCHAR(255))
BEGIN
    SELECT id_utilisateur, mot_de_passe, role
      FROM utilisateurs
     WHERE email = p_email
       AND actif = 1;
END$$

-- Modification du profil
DROP PROCEDURE IF EXISTS modifierProfil$$

CREATE PROCEDURE modifierProfil(
    IN p_id_utilisateur INT UNSIGNED,
    IN p_telephone VARCHAR(20),
    IN p_adresse VARCHAR(255)
)
BEGIN
    UPDATE utilisateurs
       SET telephone = p_telephone,
           adresse = p_adresse
     WHERE id_utilisateur = p_id_utilisateur;
END$$

-- Visualisation de ses commandes
DROP PROCEDURE IF EXISTS mesCommandes$$

CREATE PROCEDURE mesCommandes(IN p_id_utilisateur INT UNSIGNED)
BEGIN
    SELECT id_commande, date_commande, statut, montant_total
      FROM commandes
     WHERE id_utilisateur = p_id_utilisateur
     ORDER BY date_commande DESC;
END$$

-- Visualisation du détail d'une commande (seulement si elle appartient à l'utilisateur)
DROP PROCEDURE IF EXISTS detailCommande$$

CREATE PROCEDURE detailCommande(
    IN p_id_commande INT UNSIGNED,
    IN p_id_utilisateur INT UNSIGNED
)
BEGIN
    SELECT d.id_produit, p.nom, p.marque, d.quantite, d.prix_achat,
           d.quantite * d.prix_achat AS sous_total
      FROM details_commande AS d
      JOIN commandes AS c ON c.id_commande = d.id_commande
      JOIN produits  AS p ON p.id_produit  = d.id_produit
     WHERE d.id_commande = p_id_commande
       AND c.id_utilisateur = p_id_utilisateur;
END$$

-- Suivi de livraison d'une commande (seulement si elle appartient à l'utilisateur)
DROP PROCEDURE IF EXISTS suiviLivraison$$

CREATE PROCEDURE suiviLivraison(
    IN p_id_commande INT UNSIGNED,
    IN p_id_utilisateur INT UNSIGNED
)
BEGIN
    SELECT l.transporteur, l.numero_suivi, l.statut,
           l.date_expedition, l.date_livraison
      FROM livraisons AS l
      JOIN commandes AS c ON c.id_commande = l.id_commande
     WHERE l.id_commande = p_id_commande
       AND c.id_utilisateur = p_id_utilisateur;
END$$
-- Affichage des informations du compte

DROP PROCEDURE IF EXISTS infosCompte$$

CREATE PROCEDURE infosCompte(
    IN p_id_utilisateur INT UNSIGNED
)
BEGIN
    SELECT nom,prenom,email,telephone,adresse,date_inscription
      FROM utilisateurs
     WHERE id_utilisateur = p_id_utilisateur
     AND actif = 1;
END$$

DROP PROCEDURE IF EXISTS changerMotDePasse$$

CREATE PROCEDURE changerMotDePasse(
    IN p_id_utilisateur INT UNSIGNED,
    IN p_nouveau_mot_de_passe VARCHAR(255)
)
BEGIN
    UPDATE utilisateurs
    SET mot_de_passe = p_nouveau_mot_de_passe
    WHERE id_utilisateur = p_id_utilisateur
    AND actif = 1;
END$$


-- Paiement simulé d'une commande (seulement si elle appartient à l'utilisateur et n'est pas encore payée)
DROP PROCEDURE IF EXISTS payerCommande$$

CREATE PROCEDURE payerCommande(
    IN p_id_commande INT UNSIGNED,
    IN p_id_utilisateur INT UNSIGNED,
    IN p_methode VARCHAR(20),
    IN p_carte_4_derniers CHAR(4) -- jamais le numéro complet
)
BEGIN
    DECLARE v_montant DECIMAL(10, 2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_montant = (
        SELECT montant_total
          FROM commandes
         WHERE id_commande = p_id_commande
           AND id_utilisateur = p_id_utilisateur
           AND statut = 'en_attente'
           FOR UPDATE
    );

    IF v_montant IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Commande introuvable ou déjà payée.';
    END IF;

    INSERT INTO paiements (id_commande, montant, methode, carte_4_derniers, statut)
    VALUES (p_id_commande, v_montant, p_methode,
            IF(p_methode = 'carte', p_carte_4_derniers, NULL), 'valide');

    UPDATE commandes
       SET statut = 'payee'
     WHERE id_commande = p_id_commande;

    COMMIT;
END$$

-- 10. Procédures admin : cycle de vie d'une commande

-- Expédition : la commande doit être payée, on crée la livraison
DROP PROCEDURE IF EXISTS expedierCommande$$

CREATE PROCEDURE expedierCommande(
    IN p_id_commande INT UNSIGNED,
    IN p_transporteur VARCHAR(100),
    IN p_numero_suivi VARCHAR(100)
)
BEGIN
    DECLARE v_statut VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_statut = (
        SELECT statut FROM commandes WHERE id_commande = p_id_commande FOR UPDATE
    );

    IF v_statut IS NULL OR v_statut <> 'payee' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seule une commande payée peut être expédiée.';
    END IF;

    IF p_transporteur IS NULL OR p_transporteur = '' OR p_numero_suivi IS NULL OR p_numero_suivi = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transporteur et numéro de suivi obligatoires.';
    END IF;

    INSERT INTO livraisons (id_commande, transporteur, numero_suivi, statut, date_expedition)
    VALUES (p_id_commande, p_transporteur, p_numero_suivi, 'expediee', NOW());

    UPDATE commandes SET statut = 'expediee' WHERE id_commande = p_id_commande;

    COMMIT;
END$$

-- Livraison : la commande doit être expédiée
DROP PROCEDURE IF EXISTS livrerCommande$$

CREATE PROCEDURE livrerCommande(IN p_id_commande INT UNSIGNED)
BEGIN
    DECLARE v_statut VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_statut = (
        SELECT statut FROM commandes WHERE id_commande = p_id_commande FOR UPDATE
    );

    IF v_statut IS NULL OR v_statut <> 'expediee' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seule une commande expédiée peut être marquée livrée.';
    END IF;

    UPDATE livraisons
       SET statut = 'livree', date_livraison = NOW()
     WHERE id_commande = p_id_commande;

    UPDATE commandes SET statut = 'livree' WHERE id_commande = p_id_commande;

    COMMIT;
END$$

-- Annulation : remet le stock de chaque ligne (curseur), possible avant expédition
DROP PROCEDURE IF EXISTS annulerCommande$$

CREATE PROCEDURE annulerCommande(IN p_id_commande INT UNSIGNED)
BEGIN
    DECLARE v_statut VARCHAR(20);
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_id_produit INT UNSIGNED;
    DECLARE v_quantite INT;

    DECLARE cur_lignes CURSOR FOR
        SELECT id_produit, quantite
          FROM details_commande
         WHERE id_commande = p_id_commande;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_statut = (
        SELECT statut FROM commandes WHERE id_commande = p_id_commande FOR UPDATE
    );

    IF v_statut IS NULL OR v_statut NOT IN ('en_attente', 'payee') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seule une commande en attente ou payée peut être annulée.';
    END IF;

    OPEN cur_lignes;

    lecture: LOOP
        FETCH cur_lignes INTO v_id_produit, v_quantite;
        IF v_fin THEN
            LEAVE lecture;
        END IF;

        UPDATE produits SET stock = stock + v_quantite WHERE id_produit = v_id_produit;
    END LOOP;

    CLOSE cur_lignes;

    UPDATE commandes SET statut = 'annulee' WHERE id_commande = p_id_commande;

    UPDATE paiements SET statut = 'rembourse' WHERE id_commande = p_id_commande;

    COMMIT;
END$$

DELIMITER ;
