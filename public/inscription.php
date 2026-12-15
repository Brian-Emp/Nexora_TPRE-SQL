<?php
require_once __DIR__ . '/../src/init.php';

if (estConnecte()) {
    header('Location: /');
    exit;
}

$erreurs = [];

// Valeurs du formulaires
$nom       = trim($_POST['nom'] ?? '');
$prenom    = trim($_POST['prenom'] ?? '');
$email     = trim($_POST['email'] ?? '');
$telephone = trim($_POST['telephone'] ?? '');
$adresse   = trim($_POST['adresse'] ?? '');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $motDePasse   = $_POST['mot_de_passe'] ?? '';
    $confirmation = $_POST['confirmation'] ?? '';

    // Vérifications
    if ($nom === '' || $prenom === '' || $email === '') {
        $erreurs[] = 'Veuillez remplir tous les champs obligatoires.';
    }
    if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $erreurs[] = 'Veuillez saisir une adresse email valide.';
    }
    if (strlen($motDePasse) < 8) {
        $erreurs[] = 'Le mot de passe doit contenir au moins 8 caractères.';
    }
    if ($motDePasse !== $confirmation) {
        $erreurs[] = 'Les deux mots de passe ne sont pas identiques.';
    }

    if (empty($erreurs)) {
        try {
            $requete = Database::get()->prepare('CALL creerCompte(?, ?, ?, ?, ?, ?)');
            $requete->execute([
                $nom,
                $prenom,
                $email,
                $telephone !== '' ? $telephone : null,
                $adresse !== '' ? $adresse : null,
                password_hash($motDePasse, PASSWORD_DEFAULT),
            ]);
            $requete->closeCursor();

            ajouterMessage('succes', 'Compte créé, vous pouvez vous connecter.');
            header('Location: /connexion.php');
            exit;
        } catch (PDOException $exception) {
            // 23000 = email UNIQUE
            if ($exception->getCode() === '23000') {
                $erreurs[] = 'Cet email est déjà utilisé.';
            } else {
                throw $exception;
            }
        }
    }
}

$titre = 'Inscription';
include __DIR__ . '/../src/vues/header.php';
?>

<div class="page-centree">
<h1>Créer un compte</h1>

<?php foreach ($erreurs as $erreur): ?>
    <p class="flash erreur"><?= e($erreur) ?></p>
<?php endforeach; ?>

<form method="post" class="formulaire">
    <?= champCsrf() ?>

    <label for="nom">Nom *</label>
    <input type="text" id="nom" name="nom" value="<?= e($nom) ?>" required>

    <label for="prenom">Prénom *</label>
    <input type="text" id="prenom" name="prenom" value="<?= e($prenom) ?>" required>

    <label for="email">Email *</label>
    <input type="email" id="email" name="email" value="<?= e($email) ?>" required>

    <label for="telephone">Téléphone</label>
    <input type="tel" id="telephone" name="telephone" value="<?= e($telephone) ?>">

    <label for="adresse">Adresse</label>
    <input type="text" id="adresse" name="adresse" value="<?= e($adresse) ?>">

    <label for="mot_de_passe">Mot de passe * (8 caractères minimum)</label>
    <input type="password" id="mot_de_passe" name="mot_de_passe" minlength="8" required>

    <label for="confirmation">Confirmer le mot de passe *</label>
    <input type="password" id="confirmation" name="confirmation" minlength="8" required>

    <button type="submit">Créer mon compte</button>
</form>

<p>Déjà un compte ? <a href="/connexion.php">Se connecter</a></p>
</div>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
