<?php
require_once __DIR__ . '/../src/init.php';

//  Actions 
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $action    = $_POST['action'] ?? '';
    $idProduit = (int) ($_POST['id_produit'] ?? 0);
    $quantite  = (int) ($_POST['quantite'] ?? 0);

    switch ($action) {
        case 'ajouter':
            $requete = Database::get()->prepare(
                'SELECT nom, stock FROM produits WHERE id_produit = ? AND actif = 1'
            );
            $requete->execute([$idProduit]);
            $produit = $requete->fetch();

            if (!$produit || $quantite < 1 || $produit['stock'] < 1) {
                ajouterMessage('erreur', 'Ce produit ne peut pas être ajouté au panier.');
                break;
            }

            // Quantité totale, plafonnée au stock
            $total = ($_SESSION['panier'][$idProduit] ?? 0) + $quantite;
            $_SESSION['panier'][$idProduit] = min($total, (int) $produit['stock']);

            ajouterMessage('succes', $produit['nom'] . ' ajouté au panier.');
            break;

        case 'commander':
            foreach ($_POST['quantites'] ?? [] as $id => $nombre) {
                $id = (int) $id;
                $nombre = (int) $nombre;

                if (!isset($_SESSION['panier'][$id])) {
                    continue;
                }

                if ($nombre < 1) {
                    unset($_SESSION['panier'][$id]);
                } else {
                    $_SESSION['panier'][$id] = $nombre;
                }
            }

            if ($action === 'commander') {
                header('Location: /commander.php');
                exit;
            }

            ajouterMessage('succes', 'Panier mis à jour.');
            break;

        case 'supprimer':
            unset($_SESSION['panier'][$idProduit]);
            ajouterMessage('succes', 'Produit retiré du panier.');
            break;

        case 'vider':
            unset($_SESSION['panier']);
            ajouterMessage('succes', 'Panier vidé.');
            break;
    }

    header('Location: /panier.php');
    exit;
}

//  Affichage
$panier = lirePanier();

if ($panier['ajuste']) {
    ajouterMessage('erreur', 'Votre panier a été ajusté : certains produits ne sont plus disponibles en quantité suffisante.');
}

$titre = 'Panier';
include __DIR__ . '/../src/vues/header.php';
?>

<h1>Mon panier</h1>

<?php if (empty($panier['lignes'])): ?>
    <p>Votre panier est vide.</p>
    <a href="/" class="bouton">Voir le catalogue</a>
<?php else: ?>
    <table class="panier">
        <thead>
            <tr>
                <th>Produit</th>
                <th>Prix</th>
                <th>Quantité</th>
                <th>Sous-total</th>
                <th></th>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($panier['lignes'] as $ligne): ?>
                <tr class="ligne-panier" data-prix="<?= e($ligne['prix']) ?>">
                    <td>
                        <a href="/produit.php?id=<?= $ligne['id_produit'] ?>"><?= e($ligne['nom']) ?></a><br>
                        <span class="marque"><?= e($ligne['marque']) ?></span>
                    </td>
                    <td><?= prix($ligne['prix']) ?></td>
                    <td>
                        <div class="form-quantite">
                            <input type="number" name="quantites[<?= $ligne['id_produit'] ?>]" form="form-panier"
                                   value="<?= $ligne['quantite'] ?>" min="0" max="<?= (int) $ligne['stock'] ?>">
                        </div>
                    </td>
                    <td class="sous-total"><?= prix($ligne['sous_total']) ?></td>
                    <td>
                        <form method="post">
                            <?= champCsrf() ?>
                            <input type="hidden" name="action" value="supprimer">
                            <input type="hidden" name="id_produit" value="<?= $ligne['id_produit'] ?>">
                            <button type="submit" class="bouton-secondaire">Supprimer</button>
                        </form>
                    </td>
                </tr>
            <?php endforeach; ?>
        </tbody>
        <tfoot>
            <tr>
                <th colspan="3">Total</th>
                <th id="total-panier"><?= prix($panier['total']) ?></th>
                <th></th>
            </tr>
        </tfoot>
    </table>

    <div class="actions-panier">
        <form method="post" data-confirmer="Vider tout le panier ?">
            <?= champCsrf() ?>
            <input type="hidden" name="action" value="vider">
            <button type="submit" class="bouton-secondaire">Vider le panier</button>
        </form>
        <form method="post" id="form-panier" class="form-ligne">
            <?= champCsrf() ?>
            <button type="submit" name="action" value="commander">Commander</button>
        </form>
    </div>
<?php endif; ?>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
