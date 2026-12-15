SET NAMES utf8mb4;
-- Comptes MySQL utilisés par l'application PHP

CREATE USER 'nexora_client'@'%' IDENTIFIED BY 'NexoraClient2026!';
CREATE USER 'nexora_admin'@'%'  IDENTIFIED BY 'NexoraAdmin2026!';

GRANT client         TO 'nexora_client'@'%';
GRANT administrateur TO 'nexora_admin'@'%';

SET DEFAULT ROLE client         TO 'nexora_client'@'%';
SET DEFAULT ROLE administrateur TO 'nexora_admin'@'%';

-- backup
CREATE USER 'nexora_backup'@'%' IDENTIFIED BY 'NexoraBackup2026!';
GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES ON nexora.* TO 'nexora_backup'@'%';
GRANT SHOW_ROUTINE ON *.* TO 'nexora_backup'@'%';