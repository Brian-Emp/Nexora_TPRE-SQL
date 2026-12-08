<?php
class Database
{
    // conn crée au premier appel, puis reutilisée
    private static array $pdo = [];

    private const COMPTES = [
        'client' => ['user' => 'nexora_client', 'env' => 'DB_CLIENT_PASSWORD'],
        'admin'  => ['user' => 'nexora_admin',  'env' => 'DB_ADMIN_PASSWORD'],
    ];

    public static function get(string $compte = 'client'): PDO
    {
        if (!isset(self::COMPTES[$compte])) {
            throw new InvalidArgumentException("Compte inconnu : $compte");
        }

        if (!isset(self::$pdo[$compte])) {
            $dsn = sprintf(
                'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
                getenv('DB_HOST'), getenv('DB_PORT'), getenv('DB_NAME')
            );
            self::$pdo[$compte] = new PDO(
                $dsn,
                self::COMPTES[$compte]['user'],
                getenv(self::COMPTES[$compte]['env']),
                [
                    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                    PDO::ATTR_EMULATE_PREPARES   => false,
                ]
            );
        }
        return self::$pdo[$compte];
    }
}