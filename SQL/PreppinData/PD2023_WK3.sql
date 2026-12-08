WITH quarters AS (
    SELECT
        online_or_in_person
        , RIGHT(quarter,1)::INT AS quarter
        , value AS quarterly_targets
    FROM PD2023_WK03_TARGETS
        UNPIVOT(value FOR quarter IN (Q1,Q2,Q3,Q4))
),
transacs AS (
    SELECT
        SUM(value) AS value
        ,IFF(online_or_in_person = 1,'Online', 'In-Person') AS online_or_in_person
        ,QUARTER(TO_DATE(transaction_date, 'DD/MM/YYYY HH24:MI:SS')) AS quarter
    FROM PD2023_WK01
    WHERE transaction_code LIKE 'DSB%'
    GROUP BY online_or_in_person, quarter
)

SELECT 
    q.online_or_in_person
    ,q.quarter
    ,value
    ,quarterly_targets
    ,value - quarterly_targets AS vairance_to_target
FROM transacs AS t
    INNER JOIN quarters AS q
        ON t.quarter = q.quarter
        AND t.online_or_in_person = q.online_or_in_person
;