<?php
require_once __DIR__ . '/../../src/init.php';

exigerAdmin();

$pdo = Database::get('admin');

$aExpedier = $pdo->query("SELECT COUNT(*) FROM commandes WHERE statut = 'payee'")->fetchColumn();

$chiffreAffaires = $pdo->query(
    "SELECT COALESCE(SUM(montant_total), 0) FROM commandes WHERE statut IN ('payee', 'expediee', 'livree')"
)->fetchColumn();

$ruptures = $pdo->query('SELECT COUNT(*) FROM produits WHERE actif = 1 AND stock = 0')->fetchColumn();

$titre = 'Administration';
include __DIR__ . '/../../src/vues/header.php';
?>

<h1>Administration</h1>

<p>Chiffre d'affaires : <?php echo prix($chiffreAffaires); ?></p>

<ul class="liens-admin">
    <li><a href="/admin/commandes.php" class="bouton">Commandes</a></li>
    <li><a href="/admin/produits.php" class="bouton">Produits</a></li>
    <li><a href="/admin/utilisateurs.php" class="bouton">Utilisateurs</a></li>
</ul>
<a href="/admin/export_commandes.php" class="bouton bouton-secondaire">Exporter les commandes</a>

<?php include __DIR__ . '/../../src/vues/footer.php'; ?>
