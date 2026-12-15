<?php
require_once __DIR__ . '/../../src/init.php';

exigerAdmin();

$pdo = Database::get('admin');
$requete = $pdo->query('CALL exporterCommandesCSV()');
$lignes = $requete->fetchAll();
$requete->closeCursor();

header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename="export_commandes_' . date('Ymd_His') . '.csv"');

echo "\xEF\xBB\xBF";
foreach ($lignes as $ligne) {
    echo $ligne['ligne'] . "\r\n";
}
