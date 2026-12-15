<?php
require_once __DIR__ . '/../../src/init.php';

exigerAdmin();

$pdo = Database::get('admin');
$requete = $pdo->query('CALL exporterCommandesCSV()');
$lignes = $requete->fetchAll();
$requete->closeCursor();

// Protection csv : empêche Excel d'exécuter une formule
function celluleCsv($valeur): string
{
    $valeur = (string) $valeur;
    if ($valeur !== '' && in_array($valeur[0], ['=', '+', '-', '@'], true)) {
        $valeur = "'" . $valeur;
    }
    return $valeur;
}

header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename="export_commandes_' . date('Ymd_His') . '.csv"');
$output = fopen('php://output', 'w');
fwrite($output, "\xEF\xBB\xBF");

fputcsv($output, ['Date', 'ID Commande', 'Nom', 'Prénom', 'Email', 'Statut', 'Référence Produit', 'Nom Produit', 'Quantité', 'Prix Achat', 'Sous total'], ';');
foreach ($lignes as $ligne) {
    fputcsv($output, [
        date('d/m/Y', strtotime($ligne['date_commande'])),
        $ligne['id_commande'],
        celluleCsv($ligne['nom']),
        celluleCsv($ligne['prenom']),
        celluleCsv($ligne['email']),
        $ligne['statut'],
        celluleCsv($ligne['reference']),
        celluleCsv($ligne['produit']),
        $ligne['quantite'],
        number_format((float) $ligne['prix_achat'], 2, ',', ''),
        number_format((float) $ligne['sous_total'], 2, ',', ''),
    ], ';');
}
fclose($output);
