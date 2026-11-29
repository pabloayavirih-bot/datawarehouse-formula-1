
-- ============================================================================
-- CAPA SILVER - FORMULA 1
-- Limpieza, estandarizacion e integridad referencial
-- ============================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'dw_formula_1'
    THROW 50001, 'Base de datos incorrecta.', 1;

BEGIN TRANSACTION;

-- ============================================================================
-- 1. ESQUEMA SILVER
-- ============================================================================

IF SCHEMA_ID(N'silver') IS NULL
    EXEC(N'CREATE SCHEMA silver');

-- ============================================================================
-- 2. CIRCUITS
-- ============================================================================

IF OBJECT_ID(N'silver.circuits', N'U') IS NULL
BEGIN
    CREATE TABLE silver.circuits (
        circuitId  INT NOT NULL PRIMARY KEY,
        circuitRef NVARCHAR(60) NOT NULL,
        name       NVARCHAR(120) NOT NULL,
        location   NVARCHAR(80) NOT NULL,
        country    NVARCHAR(60) NOT NULL,
        lat        DECIMAL(9,6) NULL,
        lng        DECIMAL(9,6) NULL,
        alt        INT NULL,
        url        NVARCHAR(500) NULL
    );
END;

-- ============================================================================
-- 3. CONSTRUCTORS
-- ============================================================================

IF OBJECT_ID(N'silver.constructors', N'U') IS NULL
BEGIN
    CREATE TABLE silver.constructors (
        constructorId  INT NOT NULL PRIMARY KEY,
        constructorRef NVARCHAR(60) NOT NULL,
        name           NVARCHAR(100) NOT NULL,
        nationality    NVARCHAR(60) NOT NULL,
        url            NVARCHAR(500) NULL
    );
END;

-- ============================================================================
-- 4. DRIVERS
-- ============================================================================

IF OBJECT_ID(N'silver.drivers', N'U') IS NULL
BEGIN
    CREATE TABLE silver.drivers (
        driverId    INT NOT NULL PRIMARY KEY,
        driverRef   NVARCHAR(60) NOT NULL,
        number      SMALLINT NULL,
        code        NVARCHAR(3) NULL,
        forename    NVARCHAR(60) NOT NULL,
        surname     NVARCHAR(60) NOT NULL,
        dob         DATE NULL,
        nationality NVARCHAR(60) NOT NULL,
        url         NVARCHAR(500) NULL
    );
END;

-- ============================================================================
-- 5. RACES
-- ============================================================================

IF OBJECT_ID(N'silver.races', N'U') IS NULL
BEGIN
    CREATE TABLE silver.races (
        raceId      INT NOT NULL PRIMARY KEY,
        [year]      SMALLINT NOT NULL,
        [round]     TINYINT NOT NULL,
        circuitId   INT NOT NULL,
        name        NVARCHAR(120) NOT NULL,
        [date]      DATE NOT NULL,
        [time]      NVARCHAR(50) NULL,
        url         NVARCHAR(500) NULL,
        fp1_date    NVARCHAR(50) NULL,
        fp1_time    NVARCHAR(50) NULL,
        fp2_date    NVARCHAR(50) NULL,
        fp2_time    NVARCHAR(50) NULL,
        fp3_date    NVARCHAR(50) NULL,
        fp3_time    NVARCHAR(50) NULL,
        quali_date  NVARCHAR(50) NULL,
        quali_time  NVARCHAR(50) NULL,
        sprint_date NVARCHAR(50) NULL,
        sprint_time NVARCHAR(50) NULL,

        CONSTRAINT FK_silver_races_circuit
            FOREIGN KEY (circuitId)
            REFERENCES silver.circuits(circuitId)
    );
END;

-- ============================================================================
-- 6. STATUS
-- ============================================================================

IF OBJECT_ID(N'silver.status', N'U') IS NULL
BEGIN
    CREATE TABLE silver.status (
        statusId INT NOT NULL PRIMARY KEY,
        status   NVARCHAR(80) NOT NULL
    );
END;

-- ============================================================================
-- 7. RESULTS
-- ============================================================================

IF OBJECT_ID(N'silver.results', N'U') IS NULL
BEGIN
    CREATE TABLE silver.results (
        resultId        INT NOT NULL PRIMARY KEY,
        raceId          INT NOT NULL,
        driverId        INT NOT NULL,
        constructorId   INT NOT NULL,
        number          SMALLINT NULL,
        grid            SMALLINT NOT NULL,
        position        SMALLINT NULL,
        positionText    NVARCHAR(20) NULL,
        positionOrder   SMALLINT NOT NULL,
        points          DECIMAL(12,6) NOT NULL,
        laps            SMALLINT NOT NULL,
        [time]          NVARCHAR(50) NULL,
        milliseconds    BIGINT NULL,
        fastestLap      INT NULL,
        [rank]          SMALLINT NULL,
        fastestLapTime  NVARCHAR(30) NULL,
        fastestLapSpeed DECIMAL(9,3) NULL,
        statusId        INT NOT NULL,

        CONSTRAINT CK_silver_results_points
            CHECK (points >= 0),

        CONSTRAINT CK_silver_results_grid
            CHECK (grid >= 0),

        CONSTRAINT CK_silver_results_laps
            CHECK (laps >= 0),

        CONSTRAINT FK_silver_results_race
            FOREIGN KEY (raceId)
            REFERENCES silver.races(raceId),

        CONSTRAINT FK_silver_results_driver
            FOREIGN KEY (driverId)
            REFERENCES silver.drivers(driverId),

        CONSTRAINT FK_silver_results_constructor
            FOREIGN KEY (constructorId)
            REFERENCES silver.constructors(constructorId),

        CONSTRAINT FK_silver_results_status
            FOREIGN KEY (statusId)
            REFERENCES silver.status(statusId)
    );
END;

-- ============================================================================
-- 8. PIT STOPS
-- ============================================================================

IF OBJECT_ID(N'silver.pit_stops', N'U') IS NULL
BEGIN
    CREATE TABLE silver.pit_stops (
        raceId       INT NOT NULL,
        driverId     INT NOT NULL,
        stop         TINYINT NOT NULL,
        lap          SMALLINT NOT NULL,
        [time]       NVARCHAR(50) NULL,
        duration     NVARCHAR(30) NULL,
        milliseconds INT NOT NULL,

        CONSTRAINT PK_silver_pit_stops
            PRIMARY KEY (raceId, driverId, stop),

        CONSTRAINT CK_silver_pit_stop
            CHECK (stop >= 1),

        CONSTRAINT CK_silver_pit_lap
            CHECK (lap >= 1),

        CONSTRAINT CK_silver_pit_duration
            CHECK (milliseconds > 0),

        CONSTRAINT FK_silver_pit_race
            FOREIGN KEY (raceId)
            REFERENCES silver.races(raceId),

        CONSTRAINT FK_silver_pit_driver
            FOREIGN KEY (driverId)
            REFERENCES silver.drivers(driverId)
    );
END;

-- ============================================================================
-- 9. CUARENTENA DE RESULTS
-- Estructura proporcionada en capa_gold_parte1.sql
-- ============================================================================

IF OBJECT_ID(N'silver.quarantine_results', N'U') IS NULL
BEGIN
    CREATE TABLE silver.quarantine_results (
        quarantine_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        raw_result_id VARCHAR(50) NULL,
        raw_race_id VARCHAR(50) NULL,
        raw_driver_id VARCHAR(50) NULL,
        raw_constructor_id VARCHAR(50) NULL,
        raw_points VARCHAR(50) NULL,
        quarantine_reason VARCHAR(120) NOT NULL,
        _source_file VARCHAR(255) NOT NULL,
        _rejected_at DATETIME2(0) NOT NULL
            DEFAULT SYSUTCDATETIME()
    );
END;

COMMIT TRANSACTION;

-- ============================================================================
-- 10. VERIFICACION DE TABLAS CREADAS
-- ============================================================================

SELECT
    TABLE_SCHEMA AS Esquema,
    TABLE_NAME AS Tabla
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'silver'
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

