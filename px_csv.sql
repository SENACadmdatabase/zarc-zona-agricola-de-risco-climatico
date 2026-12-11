-- =====================================================================
-- Tábua de Risco - Safra 2016/2017  (MySQL 8.x)
-- Cria o banco, as tabelas, carrega o CSV com LOAD DATA INFILE e valida.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS tabua_risco CHARACTER SET utf8mb4;
USE tabua_risco;

-- 1) Pasta permitida para LOAD DATA INFILE (copie o CSV para lá)
SELECT @@secure_file_priv;

-- ---------------------------------------------------------------------
-- 2) Tabelas
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tabua_risco;
DROP TABLE IF EXISTS portaria;
DROP TABLE IF EXISTS municipio;
DROP TABLE IF EXISTS cultura;
DROP TABLE IF EXISTS stg_tabua_risco;

CREATE TABLE cultura (
    cod_cultura   VARCHAR(14) NOT NULL PRIMARY KEY,
    nome_cultura  VARCHAR(50) NOT NULL
);

CREATE TABLE municipio (
    geocodigo  CHAR(7)     NOT NULL PRIMARY KEY,   -- código IBGE
    municipio  VARCHAR(60) NOT NULL,
    uf         CHAR(2)     NOT NULL,
    cod_munic  CHAR(6)     NOT NULL,
    cod_meso   CHAR(2)     NOT NULL,
    cod_micro  CHAR(3)     NOT NULL,
    INDEX idx_municipio_uf (uf)
);

CREATE TABLE portaria (
    id_portaria INT AUTO_INCREMENT PRIMARY KEY,
    -- utf8mb4_bin: mantém 'Port.231...' e 'port.231...' como registros distintos
    portaria    VARCHAR(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL UNIQUE
);

CREATE TABLE tabua_risco (
    id_tabua_risco INT AUTO_INCREMENT PRIMARY KEY,
    safra_ini   SMALLINT    NOT NULL,
    safra_fin   SMALLINT    NOT NULL,
    cod_cultura VARCHAR(14) NOT NULL,
    cod_ciclo   SMALLINT    NOT NULL,
    cod_solo    SMALLINT    NOT NULL,
    geocodigo   CHAR(7)     NOT NULL,
    id_portaria INT         NOT NULL,
    dec1 SMALLINT NULL,
    dec2 SMALLINT NULL,
    dec3 SMALLINT NULL,
    dec4 SMALLINT NULL,
    dec5 SMALLINT NULL,
    dec6 SMALLINT NULL,
    dec7 SMALLINT NULL,
    dec8 SMALLINT NULL,
    dec9 SMALLINT NULL,
    dec10 SMALLINT NULL,
    dec11 SMALLINT NULL,
    dec12 SMALLINT NULL,
    dec13 SMALLINT NULL,
    dec14 SMALLINT NULL,
    dec15 SMALLINT NULL,
    dec16 SMALLINT NULL,
    dec17 SMALLINT NULL,
    dec18 SMALLINT NULL,
    dec19 SMALLINT NULL,
    dec20 SMALLINT NULL,
    dec21 SMALLINT NULL,
    dec22 SMALLINT NULL,
    dec23 SMALLINT NULL,
    dec24 SMALLINT NULL,
    dec25 SMALLINT NULL,
    dec26 SMALLINT NULL,
    dec27 SMALLINT NULL,
    dec28 SMALLINT NULL,
    dec29 SMALLINT NULL,
    dec30 SMALLINT NULL,
    dec31 SMALLINT NULL,
    dec32 SMALLINT NULL,
    dec33 SMALLINT NULL,
    dec34 SMALLINT NULL,
    dec35 SMALLINT NULL,
    dec36 SMALLINT NULL,
    INDEX idx_tr_cultura   (cod_cultura),
    INDEX idx_tr_municipio (geocodigo),
    CONSTRAINT fk_tr_cultura   FOREIGN KEY (cod_cultura) REFERENCES cultura (cod_cultura),
    CONSTRAINT fk_tr_municipio FOREIGN KEY (geocodigo)   REFERENCES municipio (geocodigo),
    CONSTRAINT fk_tr_portaria  FOREIGN KEY (id_portaria) REFERENCES portaria (id_portaria)
);

-- Tabela temporária (staging) que recebe o CSV como ele vem
CREATE TABLE stg_tabua_risco (
    nome_cultura VARCHAR(50),
    safra_ini    SMALLINT,
    safra_fin    SMALLINT,
    cod_cultura  VARCHAR(14),
    cod_ciclo    SMALLINT,
    cod_solo     SMALLINT,
    geocodigo    CHAR(7),
    uf           CHAR(2),
    municipio    VARCHAR(60),
    cod_munic    CHAR(6),
    cod_meso     CHAR(2),
    cod_micro    CHAR(3),
    portaria     VARCHAR(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
    dec1 SMALLINT NULL,
    dec2 SMALLINT NULL,
    dec3 SMALLINT NULL,
    dec4 SMALLINT NULL,
    dec5 SMALLINT NULL,
    dec6 SMALLINT NULL,
    dec7 SMALLINT NULL,
    dec8 SMALLINT NULL,
    dec9 SMALLINT NULL,
    dec10 SMALLINT NULL,
    dec11 SMALLINT NULL,
    dec12 SMALLINT NULL,
    dec13 SMALLINT NULL,
    dec14 SMALLINT NULL,
    dec15 SMALLINT NULL,
    dec16 SMALLINT NULL,
    dec17 SMALLINT NULL,
    dec18 SMALLINT NULL,
    dec19 SMALLINT NULL,
    dec20 SMALLINT NULL,
    dec21 SMALLINT NULL,
    dec22 SMALLINT NULL,
    dec23 SMALLINT NULL,
    dec24 SMALLINT NULL,
    dec25 SMALLINT NULL,
    dec26 SMALLINT NULL,
    dec27 SMALLINT NULL,
    dec28 SMALLINT NULL,
    dec29 SMALLINT NULL,
    dec30 SMALLINT NULL,
    dec31 SMALLINT NULL,
    dec32 SMALLINT NULL,
    dec33 SMALLINT NULL,
    dec34 SMALLINT NULL,
    dec35 SMALLINT NULL,
    dec36 SMALLINT NULL
);

-- ---------------------------------------------------------------------
-- 3) Carga do CSV (separador ';', quebra de linha CRLF, com cabeçalho)
--    As colunas 10 a 15 do CSV (Cod_Clima ... Cod_NM) são vazias: ignoradas.
-- ---------------------------------------------------------------------
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/dados-abertos-tabua-de-risco-safra-2016-2017.csv'
INTO TABLE stg_tabua_risco
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@nome, @ini, @fin, @cult, @ciclo, @solo, @geo, @uf, @mun,
 @ign1, @ign2, @ign3, @ign4, @ign5, @ign6,
 @munic, @meso, @micro, @port,
 @d1, @d2, @d3, @d4, @d5, @d6, @d7, @d8, @d9, @d10, @d11, @d12,
 @d13, @d14, @d15, @d16, @d17, @d18, @d19, @d20, @d21, @d22, @d23, @d24,
 @d25, @d26, @d27, @d28, @d29, @d30, @d31, @d32, @d33, @d34, @d35, @d36)
SET nome_cultura = TRIM(@nome),
    safra_ini    = NULLIF(TRIM(@ini), ''),
    safra_fin    = NULLIF(TRIM(@fin), ''),
    cod_cultura  = TRIM(@cult),
    cod_ciclo    = NULLIF(TRIM(@ciclo), ''),
    cod_solo     = NULLIF(TRIM(@solo), ''),
    geocodigo    = TRIM(@geo),
    uf           = TRIM(@uf),
    municipio    = TRIM(@mun),
    cod_munic    = TRIM(@munic),
    cod_meso     = TRIM(@meso),
    cod_micro    = TRIM(@micro),
    portaria     = TRIM(REPLACE(@port, CHAR(13), '')),
    dec1 = NULLIF(TRIM(@d1), ''),
    dec2 = NULLIF(TRIM(@d2), ''),
    dec3 = NULLIF(TRIM(@d3), ''),
    dec4 = NULLIF(TRIM(@d4), ''),
    dec5 = NULLIF(TRIM(@d5), ''),
    dec6 = NULLIF(TRIM(@d6), ''),
    dec7 = NULLIF(TRIM(@d7), ''),
    dec8 = NULLIF(TRIM(@d8), ''),
    dec9 = NULLIF(TRIM(@d9), ''),
    dec10 = NULLIF(TRIM(@d10), ''),
    dec11 = NULLIF(TRIM(@d11), ''),
    dec12 = NULLIF(TRIM(@d12), ''),
    dec13 = NULLIF(TRIM(@d13), ''),
    dec14 = NULLIF(TRIM(@d14), ''),
    dec15 = NULLIF(TRIM(@d15), ''),
    dec16 = NULLIF(TRIM(@d16), ''),
    dec17 = NULLIF(TRIM(@d17), ''),
    dec18 = NULLIF(TRIM(@d18), ''),
    dec19 = NULLIF(TRIM(@d19), ''),
    dec20 = NULLIF(TRIM(@d20), ''),
    dec21 = NULLIF(TRIM(@d21), ''),
    dec22 = NULLIF(TRIM(@d22), ''),
    dec23 = NULLIF(TRIM(@d23), ''),
    dec24 = NULLIF(TRIM(@d24), ''),
    dec25 = NULLIF(TRIM(@d25), ''),
    dec26 = NULLIF(TRIM(@d26), ''),
    dec27 = NULLIF(TRIM(@d27), ''),
    dec28 = NULLIF(TRIM(@d28), ''),
    dec29 = NULLIF(TRIM(@d29), ''),
    dec30 = NULLIF(TRIM(@d30), ''),
    dec31 = NULLIF(TRIM(@d31), ''),
    dec32 = NULLIF(TRIM(@d32), ''),
    dec33 = NULLIF(TRIM(@d33), ''),
    dec34 = NULLIF(TRIM(@d34), ''),
    dec35 = NULLIF(TRIM(@d35), ''),
    dec36 = NULLIF(TRIM(@d36), '');

SELECT COUNT(*) AS linhas_staging FROM stg_tabua_risco;   -- esperado: 53583
SELECT * FROM stg_tabua_risco LIMIT 10;

-- ---------------------------------------------------------------------
-- 4) Distribuição para as tabelas finais (DISTINCT remove as 45 duplicatas)
-- ---------------------------------------------------------------------
INSERT INTO cultura (cod_cultura, nome_cultura)
SELECT DISTINCT cod_cultura, nome_cultura FROM stg_tabua_risco;

INSERT INTO municipio (geocodigo, municipio, uf, cod_munic, cod_meso, cod_micro)
SELECT DISTINCT geocodigo, municipio, uf, cod_munic, cod_meso, cod_micro FROM stg_tabua_risco;

INSERT INTO portaria (portaria)
SELECT DISTINCT portaria FROM stg_tabua_risco ORDER BY portaria;

INSERT INTO tabua_risco
    (safra_ini, safra_fin, cod_cultura, cod_ciclo, cod_solo, geocodigo, id_portaria,
     dec1, dec2, dec3, dec4, dec5, dec6, dec7, dec8, dec9, dec10, dec11, dec12, dec13, dec14, dec15, dec16, dec17, dec18, dec19, dec20, dec21, dec22, dec23, dec24, dec25, dec26, dec27, dec28, dec29, dec30, dec31, dec32, dec33, dec34, dec35, dec36)
SELECT DISTINCT
     s.safra_ini, s.safra_fin, s.cod_cultura, s.cod_ciclo, s.cod_solo, s.geocodigo, p.id_portaria,
     s.dec1, s.dec2, s.dec3, s.dec4, s.dec5, s.dec6, s.dec7, s.dec8, s.dec9, s.dec10, s.dec11, s.dec12, s.dec13, s.dec14, s.dec15, s.dec16, s.dec17, s.dec18, s.dec19, s.dec20, s.dec21, s.dec22, s.dec23, s.dec24, s.dec25, s.dec26, s.dec27, s.dec28, s.dec29, s.dec30, s.dec31, s.dec32, s.dec33, s.dec34, s.dec35, s.dec36
FROM stg_tabua_risco s
JOIN portaria p ON p.portaria = s.portaria;

DROP TABLE stg_tabua_risco;

-- ---------------------------------------------------------------------
-- 5) Conferência
-- ---------------------------------------------------------------------
SELECT 'cultura'     AS tabela, COUNT(*) AS linhas FROM cultura      -- 5
UNION ALL SELECT 'municipio',   COUNT(*) FROM municipio              -- 3916
UNION ALL SELECT 'portaria',    COUNT(*) FROM portaria               -- 26
UNION ALL SELECT 'tabua_risco', COUNT(*) FROM tabua_risco;           -- 53538

SELECT * FROM tabua_risco LIMIT 10;

-- Exemplo de consulta com os joins
SELECT c.nome_cultura, m.uf, m.municipio, t.cod_ciclo, t.cod_solo,
       t.dec1, t.dec2, t.dec3, t.dec4, t.dec5, t.dec6
FROM tabua_risco t
JOIN cultura   c ON c.cod_cultura = t.cod_cultura
JOIN municipio m ON m.geocodigo   = t.geocodigo
WHERE m.uf = 'PR'
LIMIT 20;

-- Registros por cultura e UF
SELECT c.nome_cultura, m.uf, COUNT(*) AS registros
FROM tabua_risco t
JOIN cultura   c ON c.cod_cultura = t.cod_cultura
JOIN municipio m ON m.geocodigo   = t.geocodigo
GROUP BY c.nome_cultura, m.uf
ORDER BY c.nome_cultura, m.uf;
