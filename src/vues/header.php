<?php
if (isset($titre)) {
    $titre = $titre . ' - Nexora';
} else {
    $titre = 'Nexora';
}
$n = nbArticlesPanier();
$flash = lireMessages();
$page = basename($_SERVER['PHP_SELF']);
?>
<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="/style/style.css">
    <title><?= e($titre) ?></title>
</head>

<body>
    <header>
        <a href="/" class="logo">Nexora</a>
        <nav>
            <ul>
                <?php if ($page != 'index.php'): ?>
                    <li><a href="/index.php">Accueil</a></li>
                <?php endif; ?>
                <?php if ($n > 0): ?>
                    <li><a href="/panier.php">Panier <?= e('(' . $n . ')') ?></a></li>
                <?php endif; ?>

                <?php if (estConnecte()): ?>
                    <li><a href="/compte.php">Mon compte</a></li>
                    <?php if (estAdmin()): ?>
                        <li><a href="/admin/">Admin</a></li>
                    <?php endif; ?>
                    <li>
                        <form method='POST' action="/deconnexion.php">
                            <button>Déconnexion</button>
                            <?= champCsrf() ?>
                        </form>
                    </li>
                <?php else: ?>
                    <li><a href="/connexion.php">Connexion</a></li>
                <?php endif; ?>
            </ul>
        </nav>
    </header>

    <?php if ($flash): ?>
        <p class="flash <?= e($flash['type']) ?>"><?= e($flash['message']) ?></p>
    <?php endif; ?>

    <main>