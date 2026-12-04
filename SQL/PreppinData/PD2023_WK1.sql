select 
    split_part(TRANSACTION_CODE,'-', 1) as BANK
    , sum(VALUE)
from PD2023_WK01
group by BANK
;

select
    split_part(TRANSACTION_CODE,'-', 1) as BANK
    , case ONLINE_OR_IN_PERSON
        when 1 then 'Online'
        when 2 then 'In-Person'
        end as ONLINE_OR_IN_PERSON
    , dayname(to_date(TRANSACTION_DATE, 'DD/MM/YYYY HH24:MI:SS')) as DAY_NAME
    , sum(VALUE) as VALUE
from PD2023_WK01
group by BANK, ONLINE_OR_IN_PERSON, DAY_NAME
;
select
    split_part(TRANSACTION_CODE,'-', 1) as BANK
    ,CUSTOMER_CODE
    , sum(VALUE) as VALUE
from PD2023_WK01
group by BANK, CUSTOMER_CODE
;

