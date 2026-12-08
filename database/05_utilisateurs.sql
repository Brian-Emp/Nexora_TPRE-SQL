-- Comptes MySQL utilisés par l'application PHP

CREATE USER 'nexora_client'@'%' IDENTIFIED BY 'NexoraClient2026!';
CREATE USER 'nexora_admin'@'%'  IDENTIFIED BY 'NexoraAdmin2026!';

GRANT client         TO 'nexora_client'@'%';
GRANT administrateur TO 'nexora_admin'@'%';

SET DEFAULT ROLE client         TO 'nexora_client'@'%';
SET DEFAULT ROLE administrateur TO 'nexora_admin'@'%';
