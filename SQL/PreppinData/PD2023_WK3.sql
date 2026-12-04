select
    ONLINE_OR_IN_PERSON
    , QUARTER
    , VALUE
from PD2023_WK03_TARGETS
    unpivot(VALUE for QUARTER in (Q1,Q2,Q3,Q4))
;

select distinct
    *
from PD2023_WK04_JANUARY
    pivot(min(VALUE) for DEMOGRAPHIC in ('Ethnicity', 'Account Type', 'Date of Birth'))
;

select
    *
    , 'January' as MONTH
from PD2023_WK04_JANUARY
union all
select 
    *
    , 'Febuary' as MONTH
from PD2023_WK04_FEBRUARY

;
