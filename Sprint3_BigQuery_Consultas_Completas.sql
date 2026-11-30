-- =============================================
-- SPRINT 3 - NIVEL 1
-- INGESTA EN CAPA BRONZE
-- =============================================

-- 1. CREACIÓN DE TRANSACTIONS_RAW

CREATE EXTERNAL TABLE IF NOT EXISTS
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`
-- Configuro las propiedades del archivo externo
OPTIONS (
    -- Indico que el archivo tiene formato CSV
    format = 'CSV',
    -- Indico la ubicación del archivo en Google Cloud Storage
    uris = ['gs://bootcamp-data-analytics-public/ERP/transactions.csv'],
    -- Indico que las columnas están separadas por punto y coma
    field_delimiter = ';',
    -- Ignoro la primera fila, suponiendo que contiene la cabecera
    skip_leading_rows = 1
);

-- Verifico que los datos se leen correctamente
SELECT *
FROM `sprint3-analytics-denys.sprint3_bronze.transactions_raw` 
LIMIT 10;

-- 2. CREACIÓN DE COMPANIES_RAW
-- Ignorar la primera fila del CSV, porque contiene la cabecera.
-- Definir manualmente el esquema de la tabla, porque todos los datos son de tipo texto.

CREATE EXTERNAL TABLE IF NOT EXISTS
    `sprint3-analytics-denys.sprint3_bronze.companies_raw`

-- Defino manualmente el esquema de la tabla. Todas las columnas son de tipo texto (STRING)
(
    company_id STRING,
    company_name STRING,
    phone STRING,
    email STRING,
    country STRING,
    website STRING
)
OPTIONS (
    -- Indico que el archivo tiene formato CSV
    format = 'CSV',
    -- Indico la ubicación del archivo en Google Cloud Storage
    uris = ['gs://bootcamp-data-analytics-public/ERP/companies.csv'],
    -- Indico que las columnas están separadas por comas
    field_delimiter = ',',
    -- Ignoro la primera fila correspondiente a la cabecera
    skip_leading_rows = 1
);

-- Verifico que los datos se leen correctamente
SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.companies_raw`
LIMIT 10;

-- 3. CREACIÓN DE AMERICAN_USERS_RAW

CREATE EXTERNAL TABLE IF NOT EXISTS
    `sprint3-analytics-denys.sprint3_bronze.american_users_raw`
OPTIONS (
    format = 'CSV',
    uris = ['gs://bootcamp-data-analytics-public/CRM/american_users.csv'],
    field_delimiter = ',',
    skip_leading_rows = 1
);

-- Verifico que los datos se leen correctamente
SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.american_users_raw`
LIMIT 10;

-- 4. CREACIÓN DE EUROPEAN_USERS_RAW

-- Creo la tabla externa de usuarios europeos en el dataset Bronze
CREATE EXTERNAL TABLE IF NOT EXISTS
    `sprint3-analytics-denys.sprint3_bronze.european_users_raw`

-- Configuro las propiedades del archivo externo
OPTIONS (
    format = 'CSV',
    uris = ['gs://bootcamp-data-analytics-public/CRM/european_users.csv'],
    field_delimiter = ',',
    skip_leading_rows = 1
);

-- Verifico que los datos se leen correctamente
SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.european_users_raw`
LIMIT 10;

-- 5. CREACIÓN DE CREDIT_CARDS_RAW

-- Creo la tabla externa de tarjetas de crédito en el dataset Bronze
CREATE EXTERNAL TABLE IF NOT EXISTS
    `sprint3-analytics-denys.sprint3_bronze.credit_cards_raw`

-- Configuro las propiedades del archivo externo
OPTIONS (
    format = 'CSV',
    uris = ['gs://bootcamp-data-analytics-public/CRM/credit_cards.csv'],
    field_delimiter = ',',
    skip_leading_rows = 1
);

-- Verifico que los datos se leen correctamente
SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.credit_cards_raw`
LIMIT 10;

-- =====================================================
-- SPRINT 3 - NIVEL 1 - EJERCICIO 3
-- CARGA DE DATOS LOCALES (UPLOAD)
-- =====================================================

-- 1. VERIFICACIÓN DE LOS DATOS

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.products_raw`
LIMIT 10;


-- 2. VERIFICACIÓN DEL NÚMERO DE REGISTROS (resultado: 100 registros)

SELECT
    COUNT(*) AS total_products
FROM
    `sprint3-analytics-denys.sprint3_bronze.products_raw`;


-- 3. VERIFICACIÓN DEL ESQUEMA DE LA TABLA
-- Selecciono el nombre, tipo y posición de las columnas
SELECT
    column_name,
    data_type,
    ordinal_position,
    is_nullable
-- Consulto los metadatos de las columnas del dataset Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`
-- Filtro únicamente por la tabla de productos
WHERE
    table_name = 'products_raw'
-- Ordeno las columnas según su posición en la tabla
ORDER BY
    ordinal_position;


-- 4. VERIFICACIÓN DEL TIPO DE TABLAS
SELECT
    table_name,
    table_type
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.TABLES`
ORDER BY
    table_name;

-- =====================================================
-- SPRINT 3 - NIVEL 1 - EJERCICIO 4
-- ARQUITECTURA
-- =====================================================

-- A. MATERIALIZACION DE DATOS

-- Crea o reemplaza la tabla nativa 'transactions_raw_native' en el dataset 'sprint3_bronze'
CREATE OR REPLACE TABLE `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native`
AS
-- Selecciona todas las columnas y filas de la tabla externa original
SELECT *
FROM `sprint3-analytics-denys.sprint3_bronze.transactions_raw`;


-- B. AUDITORÍA DE COSTES

-- 1. CONSULTA SOBRE LA TABLA EXTERNA

-- Selecciono únicamente la columna id
SELECT
    id
-- Consulto la tabla externa de transacciones
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`;


-- 2. CONSULTA SOBRE LA TABLA NATIVA

-- Selecciono únicamente la columna id
SELECT
    id
-- Consulto la tabla nativa de transacciones
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native`;


-- C. EL PELIGRO DEL LIMIT

-- PRUEBA 1: Consulto todas las columnas de la tabla nativa: Bytes estimados: 10.87 MB

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native`;


-- PRUEBA 2: Consulto todas las columnas, limitando el resultado a 10 registros: Bytes estimados: 10.87 MB

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native`
LIMIT 10;


-- PRUEBA 3: Consulto únicamente la columna id de la tabla nativa: Bytes estimados: 3.62 MB

SELECT
    id
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native`;


-- PRUEBA 4: Consulto todas las columnas de la tabla externa, limitando el resultado a 10 registros: Bytes estimados: 0 B

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`
LIMIT 10;

-- =====================================================
-- SPRINT 3 - NIVEL 1 - EJERCICIO 5
-- ADAPTACIÓN DE SINTAXIS (REPORTING)
-- =====================================================

-- 1. COMPROBACIÓN DE LOS TIPOS DE DATOS

-- Selecciono el nombre y el tipo de dato de las columnas
SELECT
    column_name,
    data_type
-- Consulto los metadatos de las columnas del dataset Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`
-- Filtro por la tabla nativa de transacciones
WHERE
    table_name = 'transactions_raw_native'
-- Selecciono únicamente las columnas que necesito
    AND column_name IN ('timestamp', 'amount', 'declined');

-- 2. TOP 5 DÍAS CON MAYORES INGRESOS DEL AÑO 2021

-- Extraigo la fecha sin la hora y sumo los importes
SELECT
    DATE(timestamp) AS fecha,
    ROUND(SUM(amount), 2) AS ingresos_totales
-- Consulto la tabla nativa de transacciones
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native`
-- Filtro únicamente las transacciones del año 2021
WHERE
    EXTRACT(YEAR FROM timestamp) = 2021
-- Excluyo las transacciones rechazadas
    AND declined = 0
-- Agrupo las transacciones por día
GROUP BY
    fecha
-- Ordeno los ingresos de mayor a menor
ORDER BY
    ingresos_totales DESC,
    fecha ASC
-- Muestro los cinco días con mayores ingresos
LIMIT 5;


-- =====================================================
-- SPRINT 3 - NIVEL 1 - EJERCICIO 6
-- CONSULTAS COMPLEJAS
-- =====================================================

SELECT
    c.company_name AS empresa,
    c.country AS pais,
    DATE(t.timestamp) AS fecha,
    t.amount AS importe
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw_native` AS t
INNER JOIN
    `sprint3-analytics-denys.sprint3_bronze.companies_raw` AS c
    ON t.business_id = c.company_id
WHERE
    t.amount BETWEEN 100 AND 200
    AND DATE(t.timestamp) IN (
        DATE '2015-04-29',
        DATE '2018-07-20',
        DATE '2024-03-13'
    )
ORDER BY
    fecha ASC,
    empresa ASC;


-- =====================================================
-- SPRINT 3 - NIVEL 2 - EJERCICIO 1
-- LIMPIEZA DE PRODUCTOS (DATA QUALITY)
-- =====================================================

-- 1. COMPROBACIÓN DEL ESQUEMA ORIGINAL

-- Selecciono el nombre y el tipo de dato de las columnas
SELECT
    column_name,
    data_type
-- Consulto los metadatos de las columnas del dataset Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`
-- Filtro únicamente por la tabla de productos
WHERE
    table_name = 'products_raw'
-- Ordeno las columnas según su posición original
ORDER BY
    ordinal_position;

-- Compruebo los datos originales antes de transformarlos
SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.products_raw`
LIMIT 10;


-- 2. CREACIÓN DE LA TABLA LIMPIA PRODUCTS_CLEAN

-- Creo una nueva tabla nativa en el dataset Silver
CREATE OR REPLACE TABLE
    `sprint3-analytics-denys.sprint3_silver.products_clean`
-- Creo la tabla a partir del resultado de una consulta
AS
SELECT
    -- Renombro el identificador del producto
    id AS product_id,
    -- Simplifico el nombre de la columna del producto
    product_name AS name,
    -- Garantizo que el precio sea de tipo FLOAT64
    CAST(price AS FLOAT64) AS price,
    -- Conservo el color original
    colour,
    -- Conservo el peso sin modificaciones
    weight,
    -- Elimino el prefijo WH- y convierto el ID en entero
    CAST(REPLACE(warehouse_id, 'WH-', '') AS INT64) AS warehouse_id,
    -- Conservo las demás columnas originales
    category,
    brand,
    cost,
    launch_date
-- Obtengo los datos originales de la capa Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.products_raw`;


-- 3. VERIFICACIÓN DE LOS DATOS LIMPIOS

-- Selecciono todas las columnas de la tabla limpia
SELECT *
-- Consulto los datos transformados de la capa Silver
FROM
    `sprint3-analytics-denys.sprint3_silver.products_clean`
-- Muestro una muestra de 10 registros
LIMIT 10;

-- 4. VERIFICACIÓN DEL ESQUEMA DE LA TABLA LIMPIA

-- Selecciono los nombres y tipos de datos de las columnas
SELECT
    column_name,
    data_type
-- Consulto los metadatos del dataset Silver
FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.COLUMNS`
-- Filtro únicamente por la tabla limpia de productos
WHERE
    table_name = 'products_clean'
-- Ordeno las columnas según su posición en la tabla
ORDER BY
    ordinal_position;

-- 5. COMPARACIÓN DEL NÚMERO DE REGISTROS

-- Cuento los registros de la tabla original de Bronze
SELECT
    'Bronze' AS capa,
    COUNT(*) AS total_productos
FROM
    `sprint3-analytics-denys.sprint3_bronze.products_raw`
-- Uno verticalmente los resultados de las dos consultas
UNION ALL
-- Cuento los registros de la tabla limpia de Silver
SELECT
    'Silver' AS capa,
    COUNT(*) AS total_productos
FROM
    `sprint3-analytics-denys.sprint3_silver.products_clean`;


-- =====================================================
-- SPRINT 3 - NIVEL 2 - EJERCICIO 2
-- LIMPIEZA Y TRANSFORMACIÓN DE TRANSACCIONES
-- =====================================================

-- 1. COMPROBACIÓN DEL ESQUEMA ORIGINAL

-- Selecciono los nombres y tipos de datos de las columnas
SELECT
    column_name,
    data_type
-- Consulto los metadatos del dataset Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`
-- Filtro únicamente por la tabla original de transacciones
WHERE
    table_name = 'transactions_raw'
-- Ordeno las columnas según su posición original
ORDER BY
    ordinal_position;

-- 2. VISUALIZACIÓN DE LOS DATOS ORIGINALES

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`
LIMIT 10;

-- 3. COMPROBACIÓN DE IDENTIFICADORES DE PRODUCTOS INCORRECTOS

-- Muestro las transacciones con identificadores no convertibles
SELECT
    id,
    product_ids,
    producto
-- Consulto la tabla original de Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`
-- Separo los identificadores de productos en filas individuales
CROSS JOIN
    UNNEST(SPLIT(product_ids, ',')) AS producto
-- Detecto los identificadores que no se pueden convertir en enteros
WHERE
    SAFE_CAST(TRIM(producto) AS INT64) IS NULL;



-- 4. CREACIÓN DE LA TABLA LIMPIA TRANSACTIONS_CLEAN

-- Creo una nueva tabla nativa en el dataset Silver
CREATE OR REPLACE TABLE
    `sprint3-analytics-denys.sprint3_silver.transactions_clean`
-- Creo la tabla a partir del resultado de una consulta
AS
SELECT
    -- Renombro el identificador de la transacción
    id AS transaction_id,
    -- Conservo el identificador de la tarjeta
    card_id,
    -- Conservo el identificador de la empresa
    business_id,
    -- Garantizo que la fecha sea de tipo TIMESTAMP
    CAST(timestamp AS TIMESTAMP) AS timestamp,
    -- Convierto el importe de forma segura
    -- Si la conversión falla o es NULL, lo sustituyo por 0
    IFNULL(SAFE_CAST(amount AS FLOAT64), 0) AS amount,
    -- Conservo el estado de la transacción
    declined,
    -- Transformo la cadena de productos en un ARRAY de enteros
    ARRAY(
        SELECT CAST(TRIM(producto) AS INT64)
        FROM UNNEST(SPLIT(product_ids, ',')) AS producto
        WITH OFFSET AS posicion
        ORDER BY posicion
    ) AS product_ids,
    -- Conservo el identificador del usuario
    user_id,
    -- Convierto la latitud de forma segura
    SAFE_CAST(lat AS FLOAT64) AS lat,
    -- Convierto la longitud de forma segura
    SAFE_CAST(longitude AS FLOAT64) AS longitude
-- Obtengo los datos originales de la capa Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`;



-- 5. VERIFICACIÓN DE LOS DATOS LIMPIOS

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_silver.transactions_clean`
LIMIT 10;


-- 6. VERIFICACIÓN DEL ESQUEMA DE LA TABLA LIMPIA

SELECT
    column_name,
    data_type
FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'transactions_clean'
ORDER BY
    ordinal_position;


-- 7. COMPARACIÓN DEL NÚMERO DE REGISTROS

SELECT
    'Bronze' AS capa,
    COUNT(*) AS total_transacciones
FROM
    `sprint3-analytics-denys.sprint3_bronze.transactions_raw`

UNION ALL
SELECT
    'Silver' AS capa,
    COUNT(*) AS total_transacciones

FROM
    `sprint3-analytics-denys.sprint3_silver.transactions_clean`;


-- 8. COMPROBACIÓN DE VALORES NULOS EN AMOUNT

SELECT
    COUNT(*) AS importes_nulos
FROM
    `sprint3-analytics-denys.sprint3_silver.transactions_clean`
WHERE
    amount IS NULL;


-- =====================================================
-- SPRINT 3 - NIVEL 2 - EJERCICIO 3
-- UNIFICACIÓN DE USUARIOS (UNION)
-- =====================================================

-- 1. COMPROBACIÓN DEL ESQUEMA ORIGINAL

SELECT
    table_name,
    column_name,
    data_type,
    ordinal_position
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name IN (
        'american_users_raw',
        'european_users_raw'
    )
ORDER BY
    table_name,
    ordinal_position;

-- 2. RECUENTO DE LOS USUARIOS ORIGINALES


SELECT
    'USA' AS origin,
    COUNT(*) AS total_usuarios
FROM
    `sprint3-analytics-denys.sprint3_bronze.american_users_raw`
UNION ALL
SELECT
    'Europe' AS origin,
    COUNT(*) AS total_usuarios
FROM
    `sprint3-analytics-denys.sprint3_bronze.european_users_raw`;



-- 3. COMPROBACIÓN DE LA COMPATIBILIDAD DE LAS TABLAS

SELECT
    ordinal_position,
    table_name,
    column_name,
    data_type
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name IN (
        'american_users_raw',
        'european_users_raw'
    )
ORDER BY
    ordinal_position,
    table_name;


-- 4. CREACIÓN DE LA TABLA USERS_COMBINED

CREATE OR REPLACE TABLE
    `sprint3-analytics-denys.sprint3_silver.users_combined`
AS
SELECT
    id AS user_id, -- Conservo las columnas originales
    name,
    surname,
    phone,
    email,
    birth_date,
    country,
    city,
    postal_code,
    address,
    'USA' AS origin -- Creo una columna que identifica el origen
FROM
    `sprint3-analytics-denys.sprint3_bronze.american_users_raw`
UNION ALL
SELECT
    id AS user_id, -- Conservo las columnas originales
    name,
    surname,
    phone,
    email,
    birth_date,
    country,
    city,
    postal_code,
    address,
    'Europe' AS origin
FROM
    `sprint3-analytics-denys.sprint3_bronze.european_users_raw`;



-- 5. VERIFICACIÓN DE LOS DATOS UNIFICADOS

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_silver.users_combined`
LIMIT 10;


-- 6. VERIFICACIÓN DEL ESQUEMA DE LA TABLA UNIFICADA

SELECT
    column_name,
    data_type
FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'users_combined'
ORDER BY
    ordinal_position;


-- 7. RECUENTO DE USUARIOS POR ORIGEN

SELECT
    origin,
    COUNT(*) AS total_usuarios
FROM
    `sprint3-analytics-denys.sprint3_silver.users_combined`
GROUP BY
    origin
ORDER BY
    total_usuarios DESC;



-- 8. COMPROBACIÓN DE IDENTIFICADORES DUPLICADOS

SELECT
    user_id,
    COUNT(*) AS total_apariciones
FROM
    `sprint3-analytics-denys.sprint3_silver.users_combined`
GROUP BY
    user_id
HAVING
    COUNT(*) > 1
ORDER BY
    total_apariciones DESC;


-- =====================================================
-- SPRINT 3 - NIVEL 2 - EJERCICIO 4
-- MATERIALIZACIÓN DE COMPAÑÍAS Y TARJETAS DE CRÉDITO
-- =====================================================

-- 1. COMPROBACIÓN DEL ESQUEMA ORIGINAL

-- Selecciono el nombre de la tabla, columna y tipo de dato
SELECT
    table_name,
    column_name,
    data_type,
    ordinal_position

-- Consulto los metadatos del dataset Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.COLUMNS`

-- Filtro únicamente las tablas de empresas y tarjetas
WHERE
    table_name IN (
        'companies_raw',
        'credit_cards_raw'
    )

-- Ordeno los resultados por tabla y posición de columna
ORDER BY
    table_name,
    ordinal_position;

-- 2. COMPROBACIÓN DEL TIPO DE LAS TABLAS ORIGINALES

-- Selecciono el nombre y el tipo de tabla
SELECT
    table_name,
    table_type
-- Consulto los metadatos de las tablas de Bronze
FROM
    `sprint3-analytics-denys.sprint3_bronze.INFORMATION_SCHEMA.TABLES`
-- Filtro únicamente las tablas que voy a materializar
WHERE
    table_name IN (
        'companies_raw',
        'credit_cards_raw'
    )
-- Ordeno los resultados por nombre de tabla
ORDER BY
    table_name;

-- 3. RECUENTO DE LOS REGISTROS ORIGINALES

-- Cuento los registros de la tabla de empresas
SELECT
    'Compañías' AS tabla,
    COUNT(*) AS total_registros
FROM
    `sprint3-analytics-denys.sprint3_bronze.companies_raw`
-- Combino verticalmente los resultados
UNION ALL
-- Cuento los registros de la tabla de tarjetas
SELECT
    'Tarjetas de crédito' AS tabla,
    COUNT(*) AS total_registros
FROM
    `sprint3-analytics-denys.sprint3_bronze.credit_cards_raw`;


-- 4. CREACIÓN DE LA TABLA COMPANIES_CLEAN

CREATE OR REPLACE TABLE
    `sprint3-analytics-denys.sprint3_silver.companies_clean`
AS
SELECT *
FROM
    `sprint3-analytics-denys.sprint3_bronze.companies_raw`;


-- 5. CREACIÓN DE LA TABLA CREDIT_CARDS_CLEAN

CREATE OR REPLACE TABLE
    `sprint3-analytics-denys.sprint3_silver.credit_cards_clean`
AS
SELECT
    id AS card_id,
    user_id,
    iban,
    pan,
    pin,
    cvv,
    track1,
    track2,
    expiring_date
FROM
    `sprint3-analytics-denys.sprint3_bronze.credit_cards_raw`;



-- 6. VERIFICACIÓN DEL ESQUEMA DE LAS TABLAS LIMPIAS

SELECT
    table_name,
    column_name,
    data_type,
    ordinal_position
FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name IN (
        'companies_clean',
        'credit_cards_clean'
    )
ORDER BY
    table_name,
    ordinal_position;


-- 7. VERIFICACIÓN DEL TIPO DE LAS TABLAS MATERIALIZADAS

SELECT
    table_name,
    table_type

FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.TABLES`
WHERE
    table_name IN (
        'companies_clean',
        'credit_cards_clean'
    )
ORDER BY
    table_name;


-- 8. COMPARACIÓN DEL NÚMERO DE REGISTROS

SELECT
    'Compañías' AS tabla,
    'Bronze' AS capa,
    COUNT(*) AS total_registros
FROM
    `sprint3-analytics-denys.sprint3_bronze.companies_raw`
UNION ALL
SELECT
    'Compañías' AS tabla,
    'Silver' AS capa,
    COUNT(*) AS total_registros
FROM
    `sprint3-analytics-denys.sprint3_silver.companies_clean`
UNION ALL
SELECT
    'Tarjetas de crédito' AS tabla,
    'Bronze' AS capa,
    COUNT(*) AS total_registros
FROM
    `sprint3-analytics-denys.sprint3_bronze.credit_cards_raw`
UNION ALL
SELECT
    'Tarjetas de crédito' AS tabla,
    'Silver' AS capa,
    COUNT(*) AS total_registros
FROM
    `sprint3-analytics-denys.sprint3_silver.credit_cards_clean`
ORDER BY
    tabla,
    capa;


-- =====================================================
-- SPRINT 3 - NIVEL 3 - EJERCICIO 1
-- VISTA DE MARKETING (LÓGICA DE NEGOCIO)
-- =====================================================

-- 1. COMPROBACIÓN DEL ESQUEMA ORIGINAL

-- Selecciono el nombre de la tabla, columna y tipo de dato
SELECT
    table_name,
    column_name,
    data_type,
    ordinal_position

-- Consulto los metadatos del dataset Silver
FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.COLUMNS`

-- Filtro las dos tablas necesarias para el ejercicio
WHERE
    table_name IN (
        'companies_clean',
        'transactions_clean'
    )

-- Ordeno por tabla y posición de columna
ORDER BY
    table_name,
    ordinal_position;


-- 2. PRUEBA DE LA LÓGICA DE NEGOCIO

SELECT
    c.company_name,
    c.phone,
    c.country,
    AVG(t.amount) AS avg_purchase,
    CASE
        WHEN AVG(t.amount) > 260 THEN 'Premium'
        ELSE 'Standard'
    END AS client_tier
FROM
    `sprint3-analytics-denys.sprint3_silver.companies_clean` AS c
INNER JOIN
    `sprint3-analytics-denys.sprint3_silver.transactions_clean` AS t
    ON c.company_id = t.business_id
GROUP BY
    c.company_id,
    c.company_name,
    c.phone,
    c.country

-- Ordeno primero los clientes Premium
-- y después por importe medio de mayor a menor
ORDER BY
    client_tier ASC,
    avg_purchase DESC;


-- 3. CREACIÓN DE LA VISTA DE MARKETING

-- Creo una nueva vista en el dataset Gold
CREATE OR REPLACE VIEW
    `sprint3-analytics-denys.sprint3_gold.v_marketing_kpis`

-- Defino la consulta SQL que almacenará la vista
AS
SELECT
    -- Selecciono el nombre de la compañía
    c.company_name,
    -- Selecciono el teléfono de contacto
    c.phone,
    -- Selecciono el país de la compañía
    c.country,
    -- Calculo el importe medio de compra
    ROUND(AVG(t.amount), 2) AS avg_purchase,
    -- Clasifico las compañías según su media de compra
    CASE
        WHEN AVG(t.amount) > 260 THEN 'Premium'
        ELSE 'Standard'
    END AS client_tier
-- Consulto la tabla de compañías de Silver
FROM
    `sprint3-analytics-denys.sprint3_silver.companies_clean` AS c
-- Relaciono las compañías con sus transacciones
INNER JOIN
    `sprint3-analytics-denys.sprint3_silver.transactions_clean` AS t
    ON c.company_id = t.business_id
-- Agrupo las transacciones por compañía
GROUP BY
    c.company_id,
    c.company_name,
    c.phone,
    c.country;


-- 4. VERIFICACIÓN DEL TIPO DE OBJETO

-- Selecciono el nombre y el tipo de objeto
SELECT
    table_name,
    table_type

-- Consulto los metadatos del dataset Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.INFORMATION_SCHEMA.TABLES`

-- Filtro únicamente por la vista de Marketing
WHERE
    table_name = 'v_marketing_kpis';


-- 5. CONSULTA FINAL DE LA VISTA DE MARKETING

SELECT *
FROM
    `sprint3-analytics-denys.sprint3_gold.v_marketing_kpis`

-- Establezco el orden según la prioridad comercial
-- Primero Premium y después Standard
-- Dentro de cada categoría, ordeno por media de compra
-- de mayor a menor
ORDER BY
    CASE client_tier
        WHEN 'Premium' THEN 1
        ELSE 2
    END ASC,
    avg_purchase DESC;


-- 6. RECUENTO DE COMPAÑÍAS POR CLASIFICACIÓN

-- Selecciono la categoría del cliente
SELECT
    client_tier,
    -- Cuento las compañías de cada categoría
    COUNT(*) AS total_companias,
    -- Obtengo la media de compra más baja de cada categoría
    ROUND(MIN(avg_purchase), 2) AS media_minima,
    -- Obtengo la media de compra más alta de cada categoría
    ROUND(MAX(avg_purchase), 2) AS media_maxima
-- Consulto la vista de Marketing
FROM
    `sprint3-analytics-denys.sprint3_gold.v_marketing_kpis`
-- Agrupo las compañías según su clasificación
GROUP BY
    client_tier
-- Muestro primero los clientes Premium
ORDER BY
    client_tier ASC;



-- 7. VERIFICACIÓN DE ERRORES DE CLASIFICACIÓN
-- Selecciono las compañías y su clasificación
SELECT
    company_name,
    avg_purchase,
    client_tier
-- Consulto la vista de Marketing
FROM
    `sprint3-analytics-denys.sprint3_gold.v_marketing_kpis`
-- Busco clientes Premium que no cumplen la condición
WHERE
    (client_tier = 'Premium' AND avg_purchase <= 260)
-- Busco clientes Standard que deberían ser Premium
    OR (client_tier = 'Standard' AND avg_purchase > 260)
-- Detecto posibles medias o clasificaciones nulas
    OR avg_purchase IS NULL
    OR client_tier IS NULL
-- Detecto categorías no contempladas en el negocio
    OR client_tier NOT IN ('Premium', 'Standard');


-- =====================================================
-- SPRINT 3 - NIVEL 3 - EJERCICIO 2
-- RANKING DE PRODUCTOS (LA POTENCIA DE LOS ARRAYS)
-- =====================================================

-- 1. COMPROBACIÓN DEL ESQUEMA ORIGINAL

-- Selecciono el nombre de la tabla, columna y tipo de dato
SELECT
    table_name,
    column_name,
    data_type,
    ordinal_position
-- Consulto los metadatos del dataset Silver
FROM
    `sprint3-analytics-denys.sprint3_silver.INFORMATION_SCHEMA.COLUMNS`

-- Filtro las dos tablas necesarias para el ejercicio
WHERE
    table_name IN (
        'products_clean',
        'transactions_clean'
    )
-- Ordeno por tabla y posición de columna
ORDER BY
    table_name,
    ordinal_position;


-- 2. DESCOMPOSICIÓN DEL ARRAY DE PRODUCTOS
-- Selecciono el identificador de la transacción
-- y cada identificador individual de producto
SELECT
    t.transaction_id,
    t.product_ids,
    producto_id
-- Consulto la tabla limpia de transacciones
FROM
    `sprint3-analytics-denys.sprint3_silver.transactions_clean` AS t
-- Descompongo el ARRAY en filas individuales
CROSS JOIN
    UNNEST(t.product_ids) AS producto_id
-- Muestro una muestra de los resultados
LIMIT 20;


-- 3. RECUENTO DE LAS APARICIONES DE CADA PRODUCTO
-- Selecciono el identificador individual del producto
SELECT
    producto_id AS product_id,
    -- Cuento cuántas veces aparece cada producto
    COUNT(*) AS total_sold
-- Consulto la tabla limpia de transacciones
FROM
    `sprint3-analytics-denys.sprint3_silver.transactions_clean` AS t
-- Descompongo el ARRAY de productos en filas individuales
CROSS JOIN
    UNNEST(t.product_ids) AS producto_id
-- Agrupo los registros por identificador de producto
GROUP BY
    producto_id
-- Ordeno los productos de mayor a menor número de ventas
ORDER BY
    total_sold DESC;



-- 4. PRUEBA DEL RANKING COMPLETO DE PRODUCTOS
-- Creo una consulta temporal con las ventas por producto
WITH ventas_por_producto AS (
    SELECT
        producto_id AS product_id,
        -- Cuento las apariciones de cada producto
        COUNT(*) AS total_sold
    -- Consulto la tabla de transacciones de Silver
    FROM
        `sprint3-analytics-denys.sprint3_silver.transactions_clean` AS t
    -- Descompongo el ARRAY en productos individuales
    CROSS JOIN
        UNNEST(t.product_ids) AS producto_id
    -- Agrupo las apariciones por producto
    GROUP BY
        producto_id
)
-- Selecciono la información del catálogo de productos
SELECT
    p.product_id,
    p.name,
    p.price,
    p.colour AS color,
    -- Si el producto no tiene ventas, asigno un 0
    IFNULL(v.total_sold, 0) AS total_sold
-- Parto del catálogo completo de productos
FROM
    `sprint3-analytics-denys.sprint3_silver.products_clean` AS p
-- Relaciono el catálogo con las ventas calculadas
LEFT JOIN
    ventas_por_producto AS v
-- Establezco la condición de unión
    ON p.product_id = v.product_id
-- Ordeno los productos de mayor a menor número de ventas
ORDER BY
    total_sold DESC,
    p.product_id ASC;



-- 5. CREACIÓN DE LA TABLA PRODUCT_SALES_RANKING

-- Creo una nueva tabla nativa en el dataset Gold
CREATE OR REPLACE TABLE
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking`
-- Creo la tabla a partir del resultado de una consulta
AS
-- Defino una CTE con las ventas por producto
WITH ventas_por_producto AS (
    SELECT
        producto_id AS product_id,
        -- Cuento las apariciones de cada producto
        COUNT(*) AS total_sold
    -- Consulto la tabla de transacciones de Silver
    FROM
        `sprint3-analytics-denys.sprint3_silver.transactions_clean` AS t
    -- Descompongo el ARRAY de productos
    CROSS JOIN
        UNNEST(t.product_ids) AS producto_id
    -- Agrupo las apariciones por identificador
    GROUP BY
        producto_id
)
-- Selecciono la información del catálogo
SELECT
    p.product_id,
    p.name,
    p.price,
    -- Adapto el nombre de la columna al enunciado
    p.colour AS color,
    -- Sustituyo los posibles valores nulos por cero
    IFNULL(v.total_sold, 0) AS total_sold
-- Parto del catálogo completo de productos
FROM
    `sprint3-analytics-denys.sprint3_silver.products_clean` AS p
-- Relaciono el catálogo con las ventas agrupadas
LEFT JOIN
    ventas_por_producto AS v
-- Establezco la condición de unión
    ON p.product_id = v.product_id;


-- 6. VERIFICACIÓN DEL ESQUEMA DE LA TABLA

-- Selecciono los nombres y tipos de datos de las columnas
SELECT
    column_name,
    data_type,
    ordinal_position
-- Consulto los metadatos del dataset Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.INFORMATION_SCHEMA.COLUMNS`
-- Filtro únicamente por la tabla del ranking
WHERE
    table_name = 'product_sales_ranking'
-- Ordeno las columnas según su posición
ORDER BY
    ordinal_position;


-- 7. VERIFICACIÓN DEL TIPO DE OBJETO

-- Selecciono el nombre y el tipo de objeto
SELECT
    table_name,
    table_type
-- Consulto los metadatos del dataset Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.INFORMATION_SCHEMA.TABLES`
-- Filtro únicamente por la tabla del ranking
WHERE
    table_name = 'product_sales_ranking';


-- 8. COMPARACIÓN DEL NÚMERO DE PRODUCTOS

-- Cuento los productos originales de Silver
SELECT
    'Silver' AS capa,
    COUNT(*) AS total_productos
FROM
    `sprint3-analytics-denys.sprint3_silver.products_clean`

-- Combino verticalmente los resultados
UNION ALL

-- Cuento los productos del ranking de Gold
SELECT
    'Gold' AS capa,
    COUNT(*) AS total_productos
FROM
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking`;


-- 9. IDENTIFICACIÓN DE PRODUCTOS SIN VENTAS

-- Selecciono la información de los productos
SELECT
    product_id,
    name,
    price,
    color,
    total_sold

-- Consulto la tabla del ranking de Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking`

-- Filtro únicamente los productos sin ventas
WHERE
    total_sold = 0

-- Ordeno los productos por identificador
ORDER BY
    product_id ASC;



-- 10. COMPROBACIÓN DE IDENTIFICADORES DUPLICADOS

-- Selecciono el identificador y cuento sus apariciones
SELECT
    product_id,
    COUNT(*) AS total_apariciones
-- Consulto la tabla del ranking de Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking`
-- Agrupo los registros por identificador
GROUP BY
    product_id
-- Detecto identificadores repetidos
HAVING
    COUNT(*) > 1
-- Ordeno los resultados de mayor a menor
ORDER BY
    total_apariciones DESC;


-- 11. COMPROBACIÓN DE PRODUCTOS AUSENTES

-- Selecciono los identificadores y nombres originales
SELECT
    p.product_id,
    p.name
-- Parto del catálogo completo de Silver
FROM
    `sprint3-analytics-denys.sprint3_silver.products_clean` AS p
-- Relaciono el catálogo con el ranking de Gold
LEFT JOIN
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking` AS r
-- Relaciono ambas tablas por el identificador
    ON p.product_id = r.product_id
-- Detecto productos que no tienen coincidencia en Gold
WHERE
    r.product_id IS NULL;


-- 12. CONSULTA FINAL DEL RANKING DE PRODUCTOS

-- Selecciono todas las columnas del informe
SELECT *
-- Consulto la tabla preparada en Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking`
-- Ordeno los productos de mayor a menor número de ventas
-- En caso de empate, ordeno por identificador
ORDER BY
    total_sold DESC,
    product_id ASC;


-- =====================================================
-- SPRINT 3 - NIVEL 3 - EJERCICIO 3
-- EXPORTACIÓN DE RESULTADOS
-- =====================================================

-- 1. PREPARACIÓN DE LOS DATOS PARA LA EXPORTACIÓN

-- Selecciono todas las columnas del ranking
SELECT *

-- Consulto la tabla preparada en la capa Gold
FROM
    `sprint3-analytics-denys.sprint3_gold.product_sales_ranking`

-- Ordeno los productos de mayor a menor número de ventas
-- En caso de empate, ordeno por identificador
ORDER BY
    total_sold DESC,
    product_id ASC;

