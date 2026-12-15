<?php
require_once __DIR__ . '/../src/init.php';

if (estConnecte()) {
    header('Location: /');
    exit;
}

$erreur = null;
$email  = trim($_POST['email'] ?? '');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $motDePasse = $_POST['mot_de_passe'] ?? '';

    // procédure ne renvoie que les comptes actifs
    $requete = Database::get()->prepare('CALL infosConnexion(?)');
    $requete->execute([$email]);
    $compte = $requete->fetch();
    $requete->closeCursor();

    if (!$compte || !password_verify($motDePasse, $compte['mot_de_passe'])) {
        $erreur = 'Email ou mot de passe incorrect.';
    } else {
        connecter((int) $compte['id_utilisateur'], $compte['role']);
        ajouterMessage('succes', 'Bienvenue !');
        header('Location: /');
        exit;
    }
}

$titre = 'Connexion';
include __DIR__ . '/../src/vues/header.php';
?>

<div class="page-centree">
<h1>Connexion</h1>

<?php if ($erreur): ?>
    <p class="flash erreur"><?= e($erreur) ?></p>
<?php endif; ?>

<form method="post" class="formulaire">
    <?= champCsrf() ?>

    <label for="email">Email</label>
    <input type="email" id="email" name="email" value="<?= e($email) ?>" required>

    <label for="mot_de_passe">Mot de passe</label>
    <input type="password" id="mot_de_passe" name="mot_de_passe" required>

    <button type="submit">Se connecter</button>
</form>

<p>Pas de compte ? <a href="/inscription.php">Créer un compte</a></p>
</div>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
