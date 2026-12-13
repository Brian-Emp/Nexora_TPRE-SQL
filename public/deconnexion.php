<?php
require_once __DIR__ . '/../src/init.php';

if (!($_SERVER['REQUEST_METHOD'] === 'POST')) {
    header('Location: /');
    exit;
}

verifierCsrf();
deconnecter();
session_start();
ajouterMessage('succes', 'Vous êtes déconnecté');
header('Location: /');
exit();