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

<div class="grille-stats">
    <a href="/admin/commandes.php?statut=payee" class="carte-stat">
        <span class="valeur"><?= (int) $aExpedier ?></span>
        <span>commande(s) à expédier</span>
    </a>
    <div class="carte-stat">
        <span class="valeur"><?= prix($chiffreAffaires) ?></span>
        <span>chiffre d'affaires</span>
    </div>
    <a href="/admin/produits.php" class="carte-stat">
        <span class="valeur"><?= (int) $ruptures ?></span>
        <span>produit(s) en rupture</span>
    </a>
</div>

<h2>Gestion</h2>

<ul class="liens-admin">
    <li><a href="/admin/commandes.php" class="bouton">Commandes</a></li>
    <li><a href="/admin/produits.php" class="bouton">Produits</a></li>
    <li><a href="/admin/utilisateurs.php" class="bouton">Utilisateurs</a></li>
    <li><a href="/admin/export_commandes.php" class="bouton bouton-secondaire">Export CSV des commandes</a></li>
</ul>

<?php include __DIR__ . '/../../src/vues/footer.php'; ?>
