<?php

require_once __DIR__ . '/../src/init.php';

if (estConnecte() === false) {
    header('Location: /');
    $erreurs[] = 'Vous devez être connecté pour voir vos commandes.';
    exit;
}
$erreurs = [];
$idCommande = (int) ($_GET['id'] ?? 0);
//requete pour verif si commande appartient à l'utilisateur connecté
$pdo = Database::get();
$requete = $pdo->prepare('CALL detailCommande(?, ?)');
$requete->execute([$idCommande, $_SESSION['id_utilisateur']]);
$detailsCommande = $requete->fetchAll();
$requete->closeCursor();

//calcul du montant total de la commande
$montantTotal = 0;
foreach ($detailsCommande as $detail) {
    $montantTotal += $detail['prix_achat'] * $detail['quantite'];
}

//commande introuvable
if (!$detailsCommande) {
    http_response_code(404);
    $titre = 'Commande introuvable';
    include __DIR__ . '/../src/vues/header.php';
    echo '<h1>Commande introuvable</h1><p><a href="/">← Retour au catalogue</a></p>';
    include __DIR__ . '/../src/vues/footer.php';
    exit;
}

//commande trouvée
$titre = 'Commande #' . $idCommande;
include __DIR__ . '/../src/vues/header.php';
?>
<p><a href="/">← Retour au catalogue</a></p>

<h1>Commande #<?= $idCommande ?></h1>
<?php foreach ($erreurs as $erreur): ?>
    <p class="flash erreur"><?= e($erreur) ?></p>
<?php endforeach; ?>
<table>
    <thead>
        <tr>
            <th>Produit</th>
            <th>Quantité</th>
            <th>Prix unitaire</th>
            <th>Total</th>
        </tr>
    </thead>
    <tbody>
        <?php foreach ($detailsCommande as $detail): ?>
            <tr>
                <td><?= e($detail['nom']) ?></td>
                <td><?= $detail['quantite'] ?></td>
                <td><?= prix($detail['prix_achat']) ?></td>
                <td><?= prix($detail['prix_achat'] * $detail['quantite']) ?></td>
            </tr>
        <?php endforeach; ?>
    </tbody>
</table>
<h3>Montant total: <?= prix($montantTotal) ?></h3>
<?php
include __DIR__ . '/../src/vues/footer.php';

