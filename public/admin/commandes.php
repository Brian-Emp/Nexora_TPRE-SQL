<?php
require_once __DIR__ . '/../../src/init.php';

exigerAdmin();

$pdo = Database::get('admin');

$statuts = [
    'en_attente' => 'En attente',
    'payee'      => 'Payée',
    'expediee'   => 'Expédiée',
    'livree'     => 'Livrée',
    'annulee'    => 'Annulée',
];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();

    $action = $_POST['action'] ?? '';
    $idCommande = (int) ($_POST['id_commande'] ?? 0);
    $filtre = $_POST['filtre'] ?? '';

    try {
        $pdo->prepare('SET @id_admin = ?')->execute([$_SESSION['id_utilisateur']]);

        switch ($action) {
            case 'expedier':
                $requete = $pdo->prepare('CALL expedierCommande(?, ?, ?)');
                $requete->execute([
                    $idCommande,
                    trim($_POST['transporteur'] ?? ''),
                    trim($_POST['numero_suivi'] ?? ''),
                ]);
                $requete->closeCursor();
                ajouterMessage('succes', 'Commande n°' . $idCommande . ' expédiée.');
                break;

            case 'livrer':
                $requete = $pdo->prepare('CALL livrerCommande(?)');
                $requete->execute([$idCommande]);
                $requete->closeCursor();
                ajouterMessage('succes', 'Commande n°' . $idCommande . ' marquée livrée.');
                break;

            case 'annuler':
                $requete = $pdo->prepare('CALL annulerCommande(?)');
                $requete->execute([$idCommande]);
                $requete->closeCursor();
                ajouterMessage('succes', 'Commande n°' . $idCommande . ' annulée, stock remis à jour.');
                break;
        }
    } catch (PDOException $e) {
        if ($e->getCode() === '45000') {
            ajouterMessage('erreur', $e->errorInfo[2]);
        } else {
            ajouterMessage('erreur', 'Action impossible sur la commande n°' . $idCommande . '.');
        }
    }

    header('Location: /admin/commandes.php' . (isset($statuts[$filtre]) ? '?statut=' . $filtre : ''));
    exit;
}

$filtre = $_GET['statut'] ?? '';
if (!isset($statuts[$filtre])) {
    $filtre = '';
}

// Récupération des commandes avec jointure sur les utilisateurs et les paiements
$requete = $pdo->prepare(
    "SELECT c.id_commande, c.date_commande, c.statut, c.montant_total,
            u.nom, u.prenom, u.email, p.methode
       FROM commandes AS c
       JOIN vue_utilisateurs_sans_mdp AS u ON u.id_utilisateur = c.id_utilisateur
       LEFT JOIN vue_paiements_securises AS p ON p.id_commande = c.id_commande
      WHERE ? = '' OR c.statut = ?
      ORDER BY c.date_commande DESC, c.id_commande DESC"
);
$requete->execute([$filtre, $filtre]);
$commandes = $requete->fetchAll();

$titre = 'Commandes';
include __DIR__ . '/../../src/vues/header.php';
?>

<p><a href="/admin/">← Administration</a></p>

<h1>Commandes</h1>

<nav class="filtres">
    <a href="/admin/commandes.php" class="<?= $filtre === '' ? 'actif' : '' ?>">Toutes</a>
    <?php foreach ($statuts as $valeur => $libelle): ?>
        <a href="/admin/commandes.php?statut=<?= $valeur ?>" class="<?= $filtre === $valeur ? 'actif' : '' ?>"><?= $libelle ?></a>
    <?php endforeach; ?>
</nav>

<?php if (empty($commandes)): ?>
    <p>Aucune commande.</p>
<?php else: ?>
    <table>
        <thead>
            <tr>
                <th>N°</th>
                <th>Date</th>
                <th>Client</th>
                <th>Montant</th>
                <th>Paiement</th>
                <th>Statut</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($commandes as $commande): ?>
                <tr>
                    <td><?= $commande['id_commande'] ?></td>
                    <td><?= date('d/m/Y H:i', strtotime($commande['date_commande'])) ?></td>
                    <td>
                        <?= e($commande['prenom'] . ' ' . $commande['nom']) ?><br>
                        <span class="marque"><?= e($commande['email']) ?></span>
                    </td>
                    <td><?= prix($commande['montant_total']) ?></td>
                    <td><?= e($commande['methode'] ?? '—') ?></td>
                    <td><span class="statut statut-<?= e($commande['statut']) ?>"><?= e($statuts[$commande['statut']] ?? $commande['statut']) ?></span></td>
                    <td class="actions-admin">
                        <?php if ($commande['statut'] === 'payee'): ?>
                            <form method="post" class="form-ligne">
                                <?= champCsrf() ?>
                                <input type="hidden" name="action" value="expedier">
                                <input type="hidden" name="id_commande" value="<?= $commande['id_commande'] ?>">
                                <input type="hidden" name="filtre" value="<?= e($filtre) ?>">
                                <input type="text" name="transporteur" placeholder="Transporteur" required>
                                <input type="text" name="numero_suivi" placeholder="N° de suivi" required>
                                <button type="submit">Expédier</button>
                            </form>
                        <?php endif; ?>

                        <?php if ($commande['statut'] === 'expediee'): ?>
                            <form method="post" class="form-ligne">
                                <?= champCsrf() ?>
                                <input type="hidden" name="action" value="livrer">
                                <input type="hidden" name="id_commande" value="<?= $commande['id_commande'] ?>">
                                <input type="hidden" name="filtre" value="<?= e($filtre) ?>">
                                <button type="submit">Marquer livrée</button>
                            </form>
                        <?php endif; ?>

                        <?php if (in_array($commande['statut'], ['en_attente', 'payee'], true)): ?>
                            <form method="post" class="form-ligne" data-confirmer="Annuler la commande n°<?= $commande['id_commande'] ?> ?">
                                <?= champCsrf() ?>
                                <input type="hidden" name="action" value="annuler">
                                <input type="hidden" name="id_commande" value="<?= $commande['id_commande'] ?>">
                                <input type="hidden" name="filtre" value="<?= e($filtre) ?>">
                                <button type="submit" class="bouton-secondaire">Annuler</button>
                            </form>
                        <?php endif; ?>
                    </td>
                </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
<?php endif; ?>

<?php include __DIR__ . '/../../src/vues/footer.php'; ?>
