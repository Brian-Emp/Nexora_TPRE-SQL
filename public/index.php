<?php
require __DIR__ . '/../src/Database.php';

// Page de test : vérifie que PHP voit bien la base
$pdo = Database::get();
$tables = $pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_COLUMN);
?>
<!DOCTYPE html>
<html lang="fr">
<head><meta charset="UTF-8"><title>Nexora</title></head>
<body>
  <h1>Nexora : connexion OK</h1>
  <p>Tables trouvées dans la base :</p>
  <ul>
    <?php foreach ($tables as $t): ?>
      <li><?= htmlspecialchars($t) ?></li>
    <?php endforeach; ?>
  </ul>
</body>
</html>
