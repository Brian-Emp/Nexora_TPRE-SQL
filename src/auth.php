<?php
function estConnecte() {
    return isset($_SESSION['id_utilisateur']);
}

function estAdmin() {
    return ($_SESSION['role'] ?? '') === 'admin';
}

function connecter($id, $role) {
    //protection contre fixation de session
    session_regenerate_id(true);
    $_SESSION['id_utilisateur'] = $id;
    $_SESSION['role'] = $role;
}

function deconnecter() {
    session_unset();
    session_destroy();
}

function exigerConnexion()	{
    if (!estConnecte()) {
        header('Location: /connexion.php');
        exit();
    }
}

function exigerAdmin() {
    exigerConnexion();
    if (!estAdmin()) {
        http_response_code(403);
        exit('Accès interdit : vous devez être administrateur pour accéder à cette page.');
    }
}

function jetonCsrf() {
    if (!isset($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function champCsrf() {
    $token = jetonCsrf();
    return '<input type="hidden" name="csrf_token" value="' . htmlspecialchars($token) . '">';
}

function verifierCsrf() {
    if (!isset($_POST['csrf_token']) || hash_equals(jetonCsrf(), $_POST['csrf_token']) === false) {
        http_response_code(400);
        exit('Erreur CSRF : jeton invalide.');
    }
}