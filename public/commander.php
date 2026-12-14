<?php

require_once __DIR__ . '/../src/init.php';

exigerConnexion();

$panier = lirePanier();

if (empty($panier['lignes']) || $panier['ajuste']) {
    ajouterMessage('erreur', 'Veuillez vérifier votre panier.');
    header('Location: /panier.php');
    exit;
}

$pdo = Database::get();
$methodes = ['carte' => 'Carte bancaire', 'paypal' => 'PayPal', 'virement' => 'Virement'];
$erreur = null;
$ville = '';
$codePostal = '';
$complement = '';
$adresse = '';
$methode = 'carte';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    verifierCsrf();

    $ville = trim($_POST['ville'] ?? '');
    $codePostal = trim($_POST['code_postal'] ?? '');
    $complement = trim($_POST['complement'] ?? '');
    $methode = $_POST['methode'] ?? '';
    $numeroCarte = preg_replace('/\D/', '', $_POST['numero_carte'] ?? '');
    $adresse = $complement . ', ' . $codePostal . ' ' . $ville;

    if ($ville === '' || $codePostal === '' || $complement === '') {
        $erreur = 'Veuillez saisir une adresse de livraison.';
    } elseif (mb_strlen($adresse) > 255) {
        $erreur = 'Adresse trop longue.';
    } elseif (!isset($methodes[$methode])) {
        $erreur = 'Moyen de paiement invalide.';
    } elseif (!preg_match('/^\d{5}$/', $codePostal)) {
        $erreur = 'Code postal invalide.';    
    } elseif ($methode === 'carte' && strlen($numeroCarte) !== 16) {
        $erreur = 'Le numéro de carte doit contenir 16 chiffres.';
    } else {

        $articles = [];
        foreach ($panier['lignes'] as $ligne) {
            $articles[] = [
                'id_produit' => (int) $ligne['id_produit'],
                'quantite' => (int) $ligne['quantite']
            ];
        }

        try {
            $requete = $pdo->prepare('CALL passerCommande(?, ?, ?, @id_commande)');
            $requete->execute([$_SESSION['id_utilisateur'], json_encode($articles), $adresse]);
            $requete->closeCursor();

            $idCommande = (int) $pdo->query('SELECT @id_commande')->fetchColumn();

            unset($_SESSION['panier']);
        } catch (PDOException $e) {
            if ($e->getCode() === '45000') {
                $erreur = $e->errorInfo[2];
            } else {
                $erreur = 'Impossible de finaliser la commande. Vérifiez votre panier.';
            }
        }

        if ($erreur === null) {
            try {
                $requete = $pdo->prepare('CALL payerCommande(?, ?, ?, ?)');
                $requete->execute([
                    $idCommande,
                    $_SESSION['id_utilisateur'],
                    $methode,
                    $methode === 'carte' ? substr($numeroCarte, -4) : null
                ]);
                $requete->closeCursor();

                ajouterMessage('succes', 'Commande n°' . $idCommande . ' payée avec succès !');
            } catch (PDOException $e) {
                ajouterMessage('erreur', 'Commande n°' . $idCommande . ' enregistrée, mais le paiement a échoué.');
            }

            header('Location: /confirmation.php?id=' . $idCommande);
            exit;
        }
    }

} else {

    $requete = $pdo->prepare('CALL infosCompte(?)');
    $requete->execute([$_SESSION['id_utilisateur']]);
    $profil = $requete->fetch();
    $requete->closeCursor();

    $complement = $profil['adresse'] ?? '';
}

$titre = 'Commander';

include __DIR__ . '/../src/vues/header.php';

?>
<h1>Finaliser ma commande</h1>

<?php if ($erreur): ?>
    <p class="flash erreur"><?= e($erreur) ?></p>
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

<h2>Livraison et paiement</h2>

<form method="post" class="formulaire">

    <?= champCsrf() ?>

   <label for="ville">Ville</label>
<input type="text" id="ville" name="ville"
       placeholder="Lyon"
       value="<?= e($ville) ?>" required>

<label for="code_postal">Code postal</label>
<input type="text" id="code_postal" name="code_postal"
       placeholder="69002"
       maxlength="5" pattern="[0-9]{5}"
       inputmode="numeric"
       value="<?= e($codePostal) ?>" required>

<label for="complement">Adresse et complément d'adresse</label>
<input type="text" id="complement" name="complement"
       placeholder="12 rue de la République, bâtiment A"
       value="<?= e($complement) ?>" required>

    <label for="methode">Moyen de paiement</label>
    <select id="methode" name="methode">
        <?php foreach ($methodes as $valeur => $libelle): ?>
            <option value="<?= $valeur ?>" <?= $methode === $valeur ? 'selected' : '' ?>><?= $libelle ?></option>
        <?php endforeach; ?>
    </select>

    <label for="numero_carte">Numéro de carte (si carte bancaire)</label>
    <input type="text" id="numero_carte" name="numero_carte" inputmode="numeric"
        maxlength="19" placeholder="4242 4242 4242 4242" autocomplete="off">

    <button type="submit">Payer et confirmer</button>
    <a href="/panier.php" class="bouton bouton-secondaire">Retour au panier</a>

</form>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
