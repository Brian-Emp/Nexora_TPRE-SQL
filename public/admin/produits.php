<?php
require_once __DIR__ . '/../../src/init.php';

exigerAdmin();

$pdo = Database::get('admin');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $action = $_POST['action'] ?? '';
    $prix = (float) str_replace(',', '.', $_POST['prix'] ?? '');
    $stock = (int) ($_POST['stock'] ?? -1);

    try {
        $pdo->prepare('SET @id_admin = ?')->execute([$_SESSION['id_utilisateur']]);

        if ($action === 'ajouter') {
            $reference = trim($_POST['reference'] ?? '');
            $nom = trim($_POST['nom'] ?? '');
            $marque = trim($_POST['marque'] ?? '');

            if ($reference === '' || $nom === '' || $marque === '') {
                ajouterMessage('erreur', 'Référence, nom et marque sont obligatoires.');
            } else {
                $requete = $pdo->prepare('CALL ajouterProduit(?, ?, ?, ?, ?, ?)');
                $requete->execute([(int) ($_POST['id_categorie'] ?? 0), $reference, $nom, $marque, $prix, $stock]);
                $requete->closeCursor();
                ajouterMessage('succes', 'Produit « ' . $nom . ' » ajouté.');
            }
        }

        if ($action === 'modifier') {
            if ($prix <= 0 || $stock < 0) {
                ajouterMessage('erreur', 'Prix supérieur à 0 et stock positif obligatoires.');
            } else {
                $requete = $pdo->prepare('UPDATE produits SET prix = ?, stock = ?, actif = ? WHERE id_produit = ?');
                $requete->execute([$prix, $stock, isset($_POST['actif']) ? 1 : 0, (int) ($_POST['id_produit'] ?? 0)]);
                ajouterMessage('succes', 'Produit mis à jour.');
            }
        }
    } catch (PDOException $e) {
        if ($e->getCode() === '45000') {
            ajouterMessage('erreur', $e->errorInfo[2]);
        } elseif ($e->getCode() === '23000') {
            ajouterMessage('erreur', 'Référence déjà utilisée ou catégorie invalide.');
        } else {
            ajouterMessage('erreur', 'Action impossible.');
        }
    }

    header('Location: /admin/produits.php');
    exit;
}

$categories = $pdo->query('SELECT id_categorie, nom FROM categories ORDER BY nom')->fetchAll();

$produits = $pdo->query(
    'SELECT p.id_produit, p.reference, p.nom, p.marque, p.prix, p.stock, p.actif, c.nom AS categorie
       FROM produits AS p
       JOIN categories AS c ON c.id_categorie = p.id_categorie
      ORDER BY p.actif DESC, p.nom'
)->fetchAll();

$historique = $pdo->query(
    "SELECT h.date_action, h.action, h.champ, h.ancienne_valeur, h.nouvelle_valeur,
            p.nom AS produit, CONCAT(u.prenom, ' ', u.nom) AS admin
       FROM historique_produits AS h
       JOIN produits AS p ON p.id_produit = h.id_produit
       JOIN vue_utilisateurs_sans_mdp AS u ON u.id_utilisateur = h.id_admin
      ORDER BY h.date_action DESC, h.id_historique DESC
      LIMIT 20"
)->fetchAll();

$titre = 'Produits';
include __DIR__ . '/../../src/vues/header.php';
?>

<p><a href="/admin/">← Administration</a></p>

<h1>Produits</h1>

<table>
    <thead>
        <tr>
            <th>Réf.</th>
            <th>Produit</th>
            <th>Catégorie</th>
            <th>Prix / Stock / Actif</th>
        </tr>
    </thead>
    <tbody>
        <?php foreach ($produits as $produit): ?>
            <tr class="<?= $produit['actif'] ? '' : 'inactif' ?>">
                <td><?= e($produit['reference']) ?></td>
                <td>
                    <?= e($produit['nom']) ?><br>
                    <span class="marque"><?= e($produit['marque']) ?></span>
                    <?php if ($produit['actif'] && $produit['stock'] == 0): ?>
                        <br><span class="rupture">Rupture</span>
                    <?php endif; ?>
                </td>
                <td><?= e($produit['categorie']) ?></td>
                <td>
                    <form method="post" class="form-ligne">
                        <?= champCsrf() ?>
                        <input type="hidden" name="action" value="modifier">
                        <input type="hidden" name="id_produit" value="<?= $produit['id_produit'] ?>">
                        <input type="number" name="prix" value="<?= e($produit['prix']) ?>" step="0.01" min="0.01" required>
                        <input type="number" name="stock" value="<?= (int) $produit['stock'] ?>" min="0" required>
                        <label><input type="checkbox" name="actif" <?= $produit['actif'] ? 'checked' : '' ?>> actif</label>
                        <button type="submit">OK</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
    </tbody>
</table>

<h2>Ajouter un produit</h2>

<form method="post" class="formulaire">
    <?= champCsrf() ?>
    <input type="hidden" name="action" value="ajouter">

    <label for="id_categorie">Catégorie</label>
    <select id="id_categorie" name="id_categorie" required>
        <?php foreach ($categories as $categorie): ?>
            <option value="<?= $categorie['id_categorie'] ?>"><?= e($categorie['nom']) ?></option>
        <?php endforeach; ?>
    </select>

    <label for="reference">Référence</label>
    <input type="text" id="reference" name="reference" maxlength="50" required>

    <label for="nom">Nom</label>
    <input type="text" id="nom" name="nom" maxlength="150" required>

    <label for="marque">Marque</label>
    <input type="text" id="marque" name="marque" maxlength="100" required>

    <label for="prix">Prix (€)</label>
    <input type="number" id="prix" name="prix" step="0.01" min="0.01" required>

    <label for="stock">Stock initial</label>
    <input type="number" id="stock" name="stock" min="0" value="0" required>

    <button type="submit">Ajouter</button>
</form>

<h2>Historique des modifications</h2>

<?php if (empty($historique)): ?>
    <p>Aucune modification enregistrée.</p>
<?php else: ?>
    <table>
        <thead>
            <tr>
                <th>Date</th>
                <th>Produit</th>
                <th>Action</th>
                <th>Avant</th>
                <th>Après</th>
                <th>Par</th>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($historique as $ligne): ?>
                <tr>
                    <td><?= date('d/m/Y H:i', strtotime($ligne['date_action'])) ?></td>
                    <td><?= e($ligne['produit']) ?></td>
                    <td><?= $ligne['action'] === 'ajout' ? 'Ajout' : e($ligne['champ']) ?></td>
                    <td><?= e($ligne['ancienne_valeur'] ?? '—') ?></td>
                    <td><?= e($ligne['nouvelle_valeur'] ?? '—') ?></td>
                    <td><?= e($ligne['admin']) ?></td>
                </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
<?php endif; ?>

<?php include __DIR__ . '/../../src/vues/footer.php'; ?>
