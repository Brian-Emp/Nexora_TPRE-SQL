<?php
// inclure a chaque page: require __DIR__ . '/../src/init.php';

session_start();

require_once __DIR__ . '/Database.php';
require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/outils.php';
require_once __DIR__ . '/panier.php';