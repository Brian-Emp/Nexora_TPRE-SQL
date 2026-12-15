SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS nexora
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nexora;

CREATE TABLE categories (
    id_categorie INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
)ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE utilisateurs (
    id_utilisateur INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    telephone VARCHAR(20),
    adresse VARCHAR(255),
    role ENUM('admin', 'client') NOT NULL DEFAULT 'client',
    actif TINYINT(1) NOT NULL DEFAULT 1,
    date_inscription DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_utilisateurs_email CHECK (email LIKE '%_@_%._%')
)ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE produits (
    id_produit INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_categorie INT UNSIGNED NOT NULL,
    reference VARCHAR(50) NOT NULL UNIQUE,
    nom VARCHAR(150) NOT NULL,
    marque VARCHAR(100) NOT NULL,
    description TEXT,
    prix DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    image VARCHAR(255),
    actif TINYINT(1) NOT NULL DEFAULT 1,
    date_ajout DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_produits_prix CHECK (prix >= 0),
    CONSTRAINT chk_produits_stock CHECK (stock >= 0)
)ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE commandes (
    id_commande INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_utilisateur INT UNSIGNED NOT NULL,
    date_commande DATETIME DEFAULT CURRENT_TIMESTAMP,
    statut ENUM('en_attente','payee','expediee','livree','annulee')	 NOT NULL DEFAULT 'en_attente',
    montant_total DECIMAL(10, 2) NOT NULL,
    adresse_livraison VARCHAR(255) NOT NULL,
    CONSTRAINT chk_commandes_total CHECK (montant_total >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE details_commande (
    id_detail INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_commande INT UNSIGNED NOT NULL,
    id_produit INT UNSIGNED NOT NULL,
    quantite INT NOT NULL,
    prix_achat DECIMAL(10, 2) NOT NULL, -- prix du produit au moment de l'achat, figé
    CONSTRAINT chk_details_quantite CHECK (quantite > 0),
    CONSTRAINT chk_details_prix_achat CHECK (prix_achat >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE paiements (
    id_paiement INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_commande INT UNSIGNED NOT NULL UNIQUE,
    montant DECIMAL(10, 2) NOT NULL,
    methode ENUM('carte','paypal','virement') NOT NULL,
    carte_4_derniers CHAR(4),
    carte_expiration CHAR(5),
    token_paiement VARCHAR(255),
    statut ENUM('en_attente','valide','refuse','rembourse')	 NOT NULL DEFAULT 'en_attente',
    date_paiement DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_paiements_montant CHECK (montant >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE livraisons (
    id_livraison INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_commande INT UNSIGNED NOT NULL UNIQUE,
    transporteur VARCHAR(100),
    numero_suivi VARCHAR(100),
    statut ENUM('en_preparation','expediee','en_transit','livree') NOT NULL DEFAULT 'en_preparation',
    date_expedition DATETIME,
    date_livraison DATETIME
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE historique_produits (
    id_historique INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_produit INT UNSIGNED NOT NULL,
    id_admin INT UNSIGNED NOT NULL,
    action ENUM('ajout','modification') NOT NULL,
    champ VARCHAR(50),
    ancienne_valeur VARCHAR(255),
    nouvelle_valeur VARCHAR(255),
    date_action DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_historique_produit_date (id_produit, date_action)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- clefs etrangères et on delete

ALTER TABLE produits
    ADD INDEX idx_produits_categorie (id_categorie),
    ADD CONSTRAINT fk_produits_categorie
        FOREIGN KEY (id_categorie) REFERENCES categories(id_categorie)
        ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE commandes
    ADD CONSTRAINT fk_commandes_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateurs(id_utilisateur)
        ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE details_commande
    ADD CONSTRAINT uq_details_commande_produit UNIQUE (id_commande, id_produit),
    ADD CONSTRAINT fk_details_commande
        FOREIGN KEY (id_commande) REFERENCES commandes(id_commande)
        ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_details_produit
        FOREIGN KEY (id_produit) REFERENCES produits(id_produit)
        ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE paiements
    ADD CONSTRAINT fk_paiements_commande
        FOREIGN KEY (id_commande) REFERENCES commandes(id_commande)
        ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE livraisons
    ADD CONSTRAINT fk_livraisons_commande
        FOREIGN KEY (id_commande) REFERENCES commandes(id_commande)
        ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE historique_produits
    ADD CONSTRAINT fk_historique_produit
        FOREIGN KEY (id_produit) REFERENCES produits(id_produit)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_historique_admin
        FOREIGN KEY (id_admin) REFERENCES utilisateurs(id_utilisateur)
        ON DELETE RESTRICT ON UPDATE CASCADE;
