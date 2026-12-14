<?php
require_once __DIR__ . '/../src/init.php';

exigerConnexion();

$idCommande = (int) ($_GET['id'] ?? 0);
$pdo = Database::get();

$requete = $pdo->prepare('CALL detailCommande(?, ?)');
$requete->execute([$idCommande, $_SESSION['id_utilisateur']]);
$detailsCommande = $requete->fetchAll();
$requete->closeCursor();

if (!$detailsCommande) {
    http_response_code(404);
    $titre = 'Commande introuvable';
    include __DIR__ . '/../src/vues/header.php';
    echo '<h1>Commande introuvable</h1><p><a href="/compte.php">← Mes commandes</a></p>';
    include __DIR__ . '/../src/vues/footer.php';
    exit;
}

$montantTotal = 0;
foreach ($detailsCommande as $detail) {
    $montantTotal += $detail['sous_total'];
}

$requete = $pdo->prepare('CALL suiviLivraison(?, ?)');
$requete->execute([$idCommande, $_SESSION['id_utilisateur']]);
$suivieLivraison = $requete->fetch();
$requete->closeCursor();

$statutsLivraison = [
    'en_preparation' => 'En préparation',
    'expediee'       => 'Expédiée',
    'en_transit'     => 'En transit',
    'livree'         => 'Livrée',
];

$titre = 'Commande #' . $idCommande;
include __DIR__ . '/../src/vues/header.php';
?>
<p><a href="/compte.php">← Mes commandes</a></p>

<h1>Commande #<?= $idCommande ?></h1>

<table>
    <thead>
        <tr>
            <th>Produit</th>
            <th>Quantité</th>
            <th>Prix unitaire</th>
            <th>Sous-total</th>
        </tr>
    </thead>
    <tbody>
        <?php foreach ($detailsCommande as $detail): ?>
            <tr>
                <td><?= e($detail['nom']) ?></td>
                <td><?= $detail['quantite'] ?></td>
                <td><?= prix($detail['prix_achat']) ?></td>
                <td><?= prix($detail['sous_total']) ?></td>
            </tr>
        <?php endforeach; ?>
    </tbody>
    <tfoot>
        <tr>
            <th colspan="3">Total</th>
            <th><?= prix($montantTotal) ?></th>
        </tr>
    </tfoot>
</table>

<h2>Livraison</h2>

<?php if ($suivieLivraison): ?>
    <table>
        <tr>
            <th>Transporteur</th>
            <td><?= e($suivieLivraison['transporteur'] ?? '—') ?></td>
        </tr>
        <tr>
            <th>N° de suivi</th>
            <td><?= e($suivieLivraison['numero_suivi'] ?? '—') ?></td>
        </tr>
        <tr>
            <th>Statut</th>
            <td><?= e($statutsLivraison[$suivieLivraison['statut']] ?? $suivieLivraison['statut']) ?></td>
        </tr>
        <tr>
            <th>Expédiée le</th>
            <td><?= $suivieLivraison['date_expedition'] ? date('d/m/Y', strtotime($suivieLivraison['date_expedition'])) : '—' ?></td>
        </tr>
        <tr>
            <th>Livrée le</th>
            <td><?= $suivieLivraison['date_livraison'] ? date('d/m/Y', strtotime($suivieLivraison['date_livraison'])) : '—' ?></td>
        </tr>
    </table>
<?php else: ?>
    <p>Pas encore expédiée.</p>
<?php endif; ?>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
