<?php
require_once __DIR__ . '/../src/init.php';

exigerConnexion();

// Récupération des informations de l'utilisateur connecté
$pdo = Database::get();
$idcompte = $_SESSION['id_utilisateur'] ?? null;

// Appel des infos du compte en base 
$requete = $pdo->prepare('CALL infosCompte(?)');
$requete->execute([$idcompte]);

$utilisateur = $requete->fetch(PDO::FETCH_ASSOC);
$requete->closeCursor();

// Appel des commandes de l'utilisateur en base
$requete_commandes = $pdo->prepare('CALL mesCommandes(?)');
$requete_commandes->execute([$idcompte]);

$commandes = $requete_commandes->fetchAll(PDO::FETCH_ASSOC);
$requete_commandes->closeCursor();

// Changement du mdp
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $ancien_mdp = $_POST['ancien_mdp'] ?? '';
    $nouveau_mdp = $_POST['nouveau_mdp'] ?? '';
    $confirmation = $_POST['confirmation'] ?? '';

    // Récupérer le mot de passe haché
    $requete_mdp = $pdo->prepare('CALL infosConnexion(?)');
    $requete_mdp->execute([$utilisateur['email']]);

    $compte = $requete_mdp->fetch(PDO::FETCH_ASSOC);
    $requete_mdp->closeCursor();

    // Vérifications
    if (!$compte || !password_verify($ancien_mdp, $compte['mot_de_passe'])) {
        ajouterMessage('erreur', 'Ancien mot de passe incorrect.');

    } elseif (strlen($nouveau_mdp) < 8) {
        ajouterMessage('erreur', 'Minimum 8 caractères.');

    } elseif ($nouveau_mdp !== $confirmation) {
        ajouterMessage('erreur', 'Les mots de passe ne correspondent pas.');

    } else {
        $hash = password_hash($nouveau_mdp, PASSWORD_DEFAULT);
        $requete_update = $pdo->prepare('CALL changerMotDePasse(?, ?)');
        $requete_update->execute([$idcompte, $hash]);
        $requete_update->closeCursor();
        ajouterMessage('succes', 'Mot de passe modifié.');
        header('Location: /compte.php');
        exit;
    }
}

$titre = 'Compte';
$statuts = ['en_attente' => 'En attente', 'payee' => 'Payée', 'expediee' => 'Expédiée', 'livree' => 'Livrée', 'annulee' => 'Annulée'];
$utilisateur['date_inscription'] = date('d/m/Y', strtotime($utilisateur['date_inscription']));

include __DIR__ . '/../src/vues/header.php';
?>

<h1>Mon compte</h1>
<p>Bienvenue <?= e($utilisateur['prenom'] ?? '') ?> <?= e($utilisateur['nom'] ?? '') ?></p>

<h2>Mes informations</h2>
<?php
$champs = [
    'nom'              => 'Nom',
    'prenom'           => 'Prénom',
    'email'            => 'Email',
    'telephone'        => 'Téléphone',
    'adresse'          => 'Adresse',
    'date_inscription' => "Date d'inscription",
];
?>
<dl class="compte">
    <?php foreach ($champs as $champ => $info): ?>
        <dt><?= e($info) ?></dt>
        <dd><?= e($utilisateur[$champ] ?? '') ?></dd>
    <?php endforeach; ?>
</dl>

<h2>Changer de mot de passe</h2>
<form method="post" class="formulaire">
    <?= champCsrf() ?>
    <label for="ancien_mdp">Ancien mot de passe</label>
    <input type="password" id="ancien_mdp" name="ancien_mdp" required>
    <label for="nouveau_mdp">Nouveau mot de passe</label>
    <input type="password" id="nouveau_mdp" name="nouveau_mdp" minlength="8" required>
    <label for="confirmation">Confirmation du nouveau mot de passe</label>
    <input type="password" id="confirmation" name="confirmation" minlength="8" required>
    <button type="submit">Modifier mon mot de passe</button>
</form>

<h2>Mes commandes</h2>
<?php if (empty($commandes)): ?>
    <p>Aucune commande passée.</p>
<?php endif; ?>
<?php foreach ($commandes as $commande): ?>
    <div class="commande">
        <a href="/commande.php?id=<?= $commande['id_commande'] ?>">Commande n°<?= $commande['id_commande'] ?></a>
        <p><?= date('d/m/Y', strtotime($commande['date_commande'])) ?></p>
        <span class="statut statut-<?= e($commande['statut']) ?>"><?= e($statuts[$commande['statut']] ?? $commande['statut']) ?></span>
        <p><?= prix($commande['montant_total']) ?></p>
    </div>
<?php endforeach; ?>

<?php include __DIR__ . '/../src/vues/footer.php'; ?>
