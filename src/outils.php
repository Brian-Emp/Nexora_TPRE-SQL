<?php
function e($texte) {
    return htmlspecialchars($texte ?? '', ENT_QUOTES, 'UTF-8');
}

function prix($montant) {
    return number_format($montant, 2, ',', "\u{A0}") . "\u{A0}€";
}

//somme des quantitée du paniers, 2 fois meme artcile = +2
function nbArticlesPanier() {
    return isset($_SESSION['panier']) ? array_sum($_SESSION['panier']) : 0;
}

function ajouterMessage($type, $texte) {
    if ($type !== 'succes' && $type !== 'erreur') {
        throw new InvalidArgumentException('Type de message invalide. Utilisez "succes" ou "erreur".');
    }
    $_SESSION['flash'] = ['type' => $type,'message' => $texte];
}

// renvoie le message flash (puis le supprime) ou null ; affichage dans header.php
function lireMessages() {
    $flash = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $flash;
}
