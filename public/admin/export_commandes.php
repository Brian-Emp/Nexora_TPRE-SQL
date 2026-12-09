<?php
session_start();
require_once(__DIR__ . '/../../src/Database.php');

if (empty($_SESSION['id_utilisateur'])) {
    http_response_code(401);
    exit('Vous devez être connecté pour accéder à cette page.');
}
if (($_SESSION['role'] ?? '') !== 'admin') {
    http_response_code(403);
    exit('Vous devez être administrateur pour accéder à cette page.');
}

$pdo = Database::get('admin');
$lignes = $pdo->query('CALL exporterCommandesCSV()')->fetchAll();

// Protection csv
function celluleCsv($valeur): string
{
    $valeur = (string) $valeur;
    // Empêche Excel d'exécuter une formule
    if ($valeur !== '' && in_array($valeur[0], ['=', '+', '-', '@'], true)) {
        $valeur = "'" . $valeur;
    }
    return $valeur;
}

// Génération du CSV
header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename="export_commandes_' . date('Ymd_His') . '.csv"');
$output = fopen('php://output', 'w');
fwrite($output, "\xEF\xBB\xBF");

// En-tête du CSV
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




