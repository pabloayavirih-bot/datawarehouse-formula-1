-- ==================================================
-- VISTAS AUXILIARES PARA LA CAPA GOLD
-- Proyecto Formula 1 (1950-2024)
-- Base de datos: dw_formula_1
-- ==================================================

-- 1. Calendario

CREATE OR ALTER VIEW silver.v_gold_calendar
AS
WITH Digitos AS (
    SELECT n
    FROM (VALUES
        (0),(1),(2),(3),(4),
        (5),(6),(7),(8),(9)
    ) AS d(n)
),
Numeros AS (
    SELECT
        a.n + b.n * 10 + c.n * 100
        + d.n * 1000 + e.n * 10000 AS n
    FROM Digitos a
    CROSS JOIN Digitos b
    CROSS JOIN Digitos c
    CROSS JOIN Digitos d
    CROSS JOIN Digitos e
)
SELECT DATEADD(
    DAY, n, CONVERT(DATE, '19500101', 112)
) AS full_date
FROM Numeros
WHERE n <= DATEDIFF(
    DAY, '19500101', '20241231'
);
GO

-- 2. Resultados de carreras

CREATE OR ALTER VIEW gold.v_fact_race_results_source
AS
SELECT
    r.resultId AS result_id,
    dr.race_sk,
    dt.date_sk,
    dd.driver_sk,
    dc.constructor_sk,
    ci.circuit_sk,
    ds.status_sk,

    r.grid AS grid_position,
    r.position AS final_position,
    r.positionOrder AS position_order,

    CAST(r.points AS DECIMAL(6,2)) AS points,
    r.laps AS laps_completed,
    r.milliseconds AS race_time_ms,

    TRY_CONVERT(INT,
        TRY_CONVERT(INT,
            LEFT(r.fastestLapTime,
                NULLIF(CHARINDEX(':', r.fastestLapTime), 0) - 1)
        ) * 60000
        +
        TRY_CONVERT(DECIMAL(10,3),
            SUBSTRING(r.fastestLapTime,
                CHARINDEX(':', r.fastestLapTime) + 1, 50)
        ) * 1000
    ) AS fastest_lap_ms,

    CAST(r.fastestLapSpeed AS DECIMAL(6,3))
        AS fastest_lap_speed_kph,

    CAST(CASE
        WHEN r.position = 1 THEN 1
        ELSE 0
    END AS TINYINT) AS is_win,

    CAST(CASE
        WHEN r.position BETWEEN 1 AND 3 THEN 1
        ELSE 0
    END AS TINYINT) AS is_podium,

    CAST(CASE
        WHEN ds.is_finished_flag = 0
         AND r.statusId NOT IN (2,54,77,81,89,92,96,97)
         AND (
            r.laps > 0
            OR ds.status_category IN ('Mechanical','Accident')
            OR r.statusId IN (31,66,90,137,138)
         )
        THEN 1
        ELSE 0
    END AS TINYINT) AS is_dnf,

    CAST(CASE
        WHEN r.grid > 0 AND r.position IS NOT NULL
        THEN r.grid - r.position
        ELSE NULL
    END AS SMALLINT) AS positions_gained,

    CAST(
        DATEDIFF(DAY, dd.dob, sr.[date]) / 365.2425
        AS DECIMAL(4,1)
    ) AS driver_age_at_race

FROM silver.results r

LEFT JOIN silver.races sr
    ON r.raceId = sr.raceId

LEFT JOIN gold.dim_race dr
    ON r.raceId = dr.race_id

LEFT JOIN gold.dim_date dt
    ON sr.[date] = dt.full_date

LEFT JOIN gold.dim_driver dd
    ON r.driverId = dd.driver_id

LEFT JOIN gold.dim_constructor dc
    ON r.constructorId = dc.constructor_id

LEFT JOIN gold.dim_circuit ci
    ON sr.circuitId = ci.circuit_id

LEFT JOIN gold.dim_status ds
    ON r.statusId = ds.status_id;
GO

-- 3. Paradas en boxes

CREATE OR ALTER VIEW gold.v_fact_pit_stops_source
AS
WITH Asociaciones AS (
    SELECT
        raceId,
        driverId,
        MIN(constructorId) AS constructorId
    FROM silver.results
    GROUP BY raceId, driverId
    HAVING COUNT(DISTINCT constructorId) = 1
)
SELECT
    dr.race_sk,
    dt.date_sk,
    dd.driver_sk,
    dc.constructor_sk,
    ci.circuit_sk,

    p.stop AS stop_number,
    p.lap AS lap_number,
    p.milliseconds AS duration_ms,

    CAST(
        p.milliseconds / 1000.0
        AS DECIMAL(8,3)
    ) AS duration_sec

FROM silver.pit_stops p

INNER JOIN Asociaciones a
    ON p.raceId = a.raceId
   AND p.driverId = a.driverId

LEFT JOIN silver.races sr
    ON p.raceId = sr.raceId

LEFT JOIN gold.dim_race dr
    ON p.raceId = dr.race_id

LEFT JOIN gold.dim_date dt
    ON sr.[date] = dt.full_date

LEFT JOIN gold.dim_driver dd
    ON p.driverId = dd.driver_id

LEFT JOIN gold.dim_constructor dc
    ON a.constructorId = dc.constructor_id

LEFT JOIN gold.dim_circuit ci
    ON sr.circuitId = ci.circuit_id;
GO
