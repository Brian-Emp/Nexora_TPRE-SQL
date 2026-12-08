-- Rôle admin
CREATE ROLE administrateur;

-- Rôle client
CREATE ROLE client;

-- Droits admin
GRANT ALL PRIVILEGES ON DATABASE "nexora" TO administrateur;

-- Droits client
GRANT SELECT,INSERT ON DATABASE "nexora" TO client;



