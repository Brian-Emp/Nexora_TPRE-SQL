<?php
require __DIR__ . '/../src/init.php';

$pdo = Database::get();

// Id du produit dans l'URL
$idProduit = (int) ($_GET['id'] ?? 0);

$produit = false;
if ($idProduit > 0) {
    $requete = $pdo->prepare(
        'SELECT p.id_produit, p.reference, p.nom, p.marque, p.description, p.prix, p.stock,
                c.nom AS categorie, c.id_categorie
           FROM produits AS p
           JOIN categories AS c ON c.id_categorie = p.id_categorie
          WHERE p.id_produit = ? AND p.actif = 1'
    );
    $requete->execute([$idProduit]);
    $produit = $requete->fetch();
}

// inexistant ou désactivé : 404
if (!$produit) {
    http_response_code(404);
    $titre = 'Produit introuvable';
    include __DIR__ . '/../src/vues/header.php';
    echo '<h1>Produit introuvable</h1><p><a href="/">← Retour au catalogue</a></p>';
    include __DIR__ . '/../src/vues/footer.php';
    exit;
}

$titre = $produit['nom'];
include __DIR__ . '/../src/vues/header.php';
?>

<p><a href="/">← Retour au catalogue</a></p>

<article class="fiche-produit">
    <p class="marque">
        <a href="/?categorie=<?= $produit['id_categorie'] ?>"><?= e($produit['categorie']) ?></a>
        · Réf. <?= e($produit['reference']) ?>
    </p>
    <h1><?= e($produit['nom']) ?></h1>
    <p class="marque"><?= e($produit['marque']) ?></p>

    <p class="prix"><?= prix($produit['prix']) ?></p>

    <?php if ($produit['stock'] > 0): ?>
        <p>En stock (<?= (int) $produit['stock'] ?>)</p>
    <?php else: ?>
        <p class="rupture">Rupture de stock</p>
    <?php endif; ?>

    <?php if (!empty($produit['description'])): ?>
        <p><?= nl2br(e($produit['description'])) ?></p>
    <?php endif; ?>

    <!-- Lot 3 : formulaire "Ajouter au panier" -->
</article>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
