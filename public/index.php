<?php
require __DIR__ . '/../src/init.php';
$titre = 'Catalogue';

$pdo = Database::get();

//categories filtre
$categories = $pdo->query('SELECT id_categorie, nom FROM categories ORDER BY nom')->fetchAll();

// Catégorie demandée dans l'URL (0 = toutes)
$idCategorie = (int) ($_GET['categorie'] ?? 0);

if ($idCategorie > 0) {
    $requete = $pdo->prepare('CALL produitsParCategorie(?)');
    $requete->execute([$idCategorie]);
    $produits = $requete->fetchAll();
    //libere connexion
    $requete->closeCursor();
} else {
    $produits = $pdo->query(
        'SELECT id_produit, reference, nom, marque, prix, stock, image
           FROM produits
          WHERE actif = 1
          ORDER BY nom, id_produit'
    )->fetchAll();
}

include __DIR__ . '/../src/vues/header.php';
?>

<h1>Catalogue</h1>

<nav class="filtres">
    <a href="/" class="<?= $idCategorie === 0 ? 'actif' : '' ?>">Tous</a>
    <?php foreach ($categories as $categorie): ?>
        <a href="/?categorie=<?= $categorie['id_categorie'] ?>"
           class="<?= $idCategorie === (int) $categorie['id_categorie'] ? 'actif' : '' ?>">
            <?= e($categorie['nom']) ?>
        </a>
    <?php endforeach; ?>
</nav>

<?php if (empty($produits)): ?>
    <p>Aucun produit dans cette catégorie.</p>
<?php else: ?>
    <div class="grille-produits">
        <?php foreach ($produits as $produit): ?>
            <article class="carte-produit">
                <?php if (!empty($produit['image'])): ?>
                    <img src="<?= e($produit['image']) ?>" alt="<?= e($produit['nom']) ?>">
                <?php else: ?>
                    <div class="sans-image"></div>
                <?php endif; ?>
                <h2>
                    <a href="/produit.php?id=<?= $produit['id_produit'] ?>"><?= e($produit['nom']) ?></a>
                </h2>
                <p class="marque"><?= e($produit['marque']) ?></p>
                <p class="prix"><?= prix($produit['prix']) ?></p>
                <?php if ($produit['stock'] > 0): ?>
                    <p>En stock</p>
                <?php else: ?>
                    <p class="rupture">Rupture</p>
                <?php endif; ?>
            </article>
        <?php endforeach; ?>
    </div>
<?php endif; ?>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
