<?php

require_once __DIR__ . '/../src/init.php';

// Vérifier que le client est connecté
exigerConnexion();

// Récupérer le panier
$panier = lirePanier();

// Vérifier que le panier contient des produits
if (empty($panier['lignes']) || $panier['ajuste']) {
    ajouterMessage('erreur', 'Veuillez vérifier votre panier.');
    header('Location: /panier.php');
    exit;
}

$erreur = null;
$adresse = '';

// Traitement du formulaire
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    verifierCsrf();

    $adresse = trim($_POST['adresse_livraison'] ?? '');

    if (empty($adresse)) {

        $erreur = 'Veuillez saisir une adresse de livraison.';

    } elseif (mb_strlen($adresse) > 255) {

        $erreur = 'Adresse trop longue.';

    } else {

        try {

            // Connexion à la base de données
            $pdo = Database::get();

            // Préparer les produits pour la procédure SQL
            $articles = [];

            foreach ($panier['lignes'] as $ligne) {
                $articles[] = [
                    'id_produit' => (int) $ligne['id_produit'],
                    'quantite' => (int) $ligne['quantite']
                ];
            }

            // Conversion du panier en JSON
            $panierJson = json_encode($articles);

            // Appeler la procédure stockée
            $requete = $pdo->prepare(
                'CALL passerCommande(?, ?, ?, @id_commande)'
            );

            $requete->execute([
                $_SESSION['id_utilisateur'],
                $panierJson,
                $adresse
            ]);

            $requete->closeCursor();

            // Vider le panier après la commande
            unset($_SESSION['panier']);

            // Récupérer le numéro de commande
            $idCommande = $pdo->query(
                'SELECT @id_commande'
            )->fetchColumn();

            // Message de confirmation
            ajouterMessage(
                'succes',
                'Commande n°' . $idCommande . ' enregistrée avec succès !'
            );

            header('Location: /index.php');
            exit;

        } catch (PDOException $e) {

            $erreur = 'Impossible de finaliser la commande. Vérifiez votre panier.';

        }
    }
}

$titre = 'Commander';

include __DIR__ . '/../src/vues/header.php';

?>
<h1>Finaliser ma commande</h1>

<?php if ($erreur): ?>
    <p class="flash erreur">
        <?= e($erreur) ?>
    </p>
<?php endif; ?>

<h2>Récapitulatif de la commande</h2>

<table class="panier">

    <thead>
        <tr>
            <th>Produit</th>
            <th>Prix unitaire</th>
            <th>Quantité</th>
            <th>Sous-total</th>
        </tr>
    </thead>

    <tbody>

        <?php foreach ($panier['lignes'] as $ligne): ?>

            <tr>
                <td><?= e($ligne['nom']) ?></td>
                <td><?= prix($ligne['prix']) ?></td>
                <td><?= $ligne['quantite'] ?></td>
                <td><?= prix($ligne['sous_total']) ?></td>
            </tr>

        <?php endforeach; ?>

    </tbody>

    <tfoot>
        <tr>
            <th colspan="3">Total</th>
            <th><?= prix($panier['total']) ?></th>
        </tr>
    </tfoot>

</table>

<h2>Informations de livraison</h2>

<form method="post" class="formulaire">

    <?= champCsrf() ?>

    <label for="adresse_livraison">
        Adresse de livraison
    </label>

    <textarea
        id="adresse_livraison"
        name="adresse_livraison"
        rows="4"
        maxlength="255"
        placeholder="12 rue de la République, 69002 Lyon"
        required >  <?= e($adresse) ?></textarea>

    <button type="submit">
        Confirmer la commande
    </button>

    <a href="/panier.php" class="bouton">
        Retour au panier
    </a>

</form>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>