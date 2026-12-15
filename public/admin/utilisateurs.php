<?php
require_once __DIR__ . '/../../src/init.php';

exigerAdmin();

$pdo = Database::get('admin');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $action = $_POST['action'] ?? '';
    $idUtilisateur = (int) ($_POST['id_utilisateur'] ?? 0);

    if ($idUtilisateur === (int) $_SESSION['id_utilisateur']) {
        ajouterMessage('erreur', 'Vous ne pouvez pas modifier votre propre compte.');
    } elseif ($action === 'role') {
        $role = ($_POST['role'] ?? '') === 'admin' ? 'admin' : 'client';
        $pdo->prepare('UPDATE utilisateurs SET role = ? WHERE id_utilisateur = ?')->execute([$role, $idUtilisateur]);
        ajouterMessage('succes', 'Rôle mis à jour.');
    } elseif ($action === 'actif') {
        $actif = ($_POST['actif'] ?? '') === '1' ? 1 : 0;
        $pdo->prepare('UPDATE utilisateurs SET actif = ? WHERE id_utilisateur = ?')->execute([$actif, $idUtilisateur]);
        ajouterMessage('succes', $actif ? 'Compte réactivé.' : 'Compte désactivé.');
    }

    header('Location: /admin/utilisateurs.php');
    exit;
}

$utilisateurs = $pdo->query(
    'SELECT id_utilisateur, nom, prenom, email, role, actif, date_inscription
       FROM vue_utilisateurs_sans_mdp
      ORDER BY role, nom, prenom'
)->fetchAll();

$titre = 'Utilisateurs';
include __DIR__ . '/../../src/vues/header.php';
?>

<p><a href="/admin/">← Administration</a></p>

<h1>Utilisateurs</h1>

<p>Pour créer un administrateur : la personne crée un compte via l'inscription, puis un admin le passe en « admin » ici.</p>

<table>
    <thead>
        <tr>
            <th>Nom</th>
            <th>Email</th>
            <th>Inscrit le</th>
            <th>Rôle</th>
            <th>Compte</th>
        </tr>
    </thead>
    <tbody>
        <?php foreach ($utilisateurs as $utilisateur): ?>
            <?php $soiMeme = (int) $utilisateur['id_utilisateur'] === (int) $_SESSION['id_utilisateur']; ?>
            <tr class="<?= $utilisateur['actif'] ? '' : 'inactif' ?>">
                <td><?= e($utilisateur['prenom'] . ' ' . $utilisateur['nom']) ?></td>
                <td><?= e($utilisateur['email']) ?></td>
                <td><?= date('d/m/Y', strtotime($utilisateur['date_inscription'])) ?></td>
                <td>
                    <?= $utilisateur['role'] === 'admin' ? 'Admin' : 'Client' ?>
                    <?php if (!$soiMeme): ?>
                        <form method="post" class="form-ligne"
                              data-confirmer="Changer le rôle de <?= e($utilisateur['email']) ?> ?">
                            <?= champCsrf() ?>
                            <input type="hidden" name="action" value="role">
                            <input type="hidden" name="id_utilisateur" value="<?= $utilisateur['id_utilisateur'] ?>">
                            <input type="hidden" name="role" value="<?= $utilisateur['role'] === 'admin' ? 'client' : 'admin' ?>">
                            <button type="submit" class="bouton-secondaire">
                                <?= $utilisateur['role'] === 'admin' ? 'Passer client' : 'Passer admin' ?>
                            </button>
                        </form>
                    <?php endif; ?>
                </td>
                <td>
                    <?= $utilisateur['actif'] ? 'Actif' : 'Désactivé' ?>
                    <?php if (!$soiMeme): ?>
                        <form method="post" class="form-ligne">
                            <?= champCsrf() ?>
                            <input type="hidden" name="action" value="actif">
                            <input type="hidden" name="id_utilisateur" value="<?= $utilisateur['id_utilisateur'] ?>">
                            <input type="hidden" name="actif" value="<?= $utilisateur['actif'] ? '0' : '1' ?>">
                            <button type="submit" class="bouton-secondaire">
                                <?= $utilisateur['actif'] ? 'Désactiver' : 'Réactiver' ?>
                            </button>
                        </form>
                    <?php else: ?>
                        <span class="marque">(vous)</span>
                    <?php endif; ?>
                </td>
            </tr>
        <?php endforeach; ?>
    </tbody>
</table>

<?php include __DIR__ . '/../../src/vues/footer.php'; ?>
