SELECT *
FROM PD2023_WK04_OCTOBER
;
WITH all_months AS (
    SELECT 1 AS month_num, id, joining_day, demographic, value FROM PD2023_WK04_JANUARY
    UNION ALL
    SELECT 2, id, joining_day, demographic, value FROM PD2023_WK04_FEBRUARY
    UNION ALL
    SELECT 3, id, joining_day, demographic, value FROM PD2023_WK04_MARCH
    UNION ALL
    SELECT 4, id, joining_day, demographic, value FROM PD2023_WK04_APRIL
    UNION ALL
    SELECT 5, id, joining_day, demographic, value FROM PD2023_WK04_MAY
    UNION ALL
    SELECT 6, id, joining_day, demographic, value FROM PD2023_WK04_JUNE
    UNION ALL
    SELECT 7, id, joining_day, demographic, value FROM PD2023_WK04_JULY
    UNION ALL
    SELECT 8, id, joining_day, demographiic, value FROM PD2023_WK04_AUGUST
    UNION ALL
    SELECT 9, id, joining_day, demographic, value FROM PD2023_WK04_SEPTEMBER
    UNION ALL
    SELECT 10, id, joining_day, demagraphic, value FROM PD2023_WK04_OCTOBER
    UNION ALL
    SELECT 11, id, joining_day, demographic, value FROM PD2023_WK04_NOVEMBER
    UNION ALL
    SELECT 12, id, joining_day, demographic, value FROM PD2023_WK04_DECEMBER
)
SELECT
    id
    ,DATE_FROM_PARTS(2023, month_num, joining_day) AS joining_date
    ,"'Ethnicity'" AS ethnicity
    ,"'Account Type'" AS account_type
    ,"'Date of Birth'"::DATE AS date_of_birth
FROM all_months
PIVOT (
    MAX(value) FOR demographic IN ('Ethnicity', 'Account Type', 'Date of Birth')
)
;