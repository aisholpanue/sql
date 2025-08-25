create database customer_transaction;
update customer set Gender= NULL where Gender ='';
update customer set Age= NULL where Age ='';
Alter table customer modify Age int null;

select * from transactions;

create table transactions
(date_new date,
Id_check int,
ID_client int,
Count_products decimal (10,3),
Sum_payment decimal (10,2)
);

load data infile 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\transactions.csv'
into table transactions
fields terminated by ','
lines terminated by '\n'
ignore 1 rows;

show variables like 'secure_file_priv';

with filtered_transactions as (
select * from transactions
where date_new between '2015-06-01' and '2016-06-01'
),
months_per_client as (
select ID_client, count(distinct date_format(date_new, '%Y-%m')) as active_months
from filtered_transactions
group by ID_client
),
clients_full_year as (
select ID_client
from months_per_client
where active_months = 13
),
final_result as (
select 
ft.ID_client,
round(avg(ft.Sum_payment), 2) as avg_check,
round(sum(ft.Sum_payment)/13,2) as avg_monthly_sum,
count(*) as total_operations
from filtered_transactions ft
join clients_full_year cfu on ft.ID_client=cfu.ID_client
group by ft.ID_client
)
select * from final_result;

with filtered as (
select * from transactions
where date_new between '2015-06-01' and '2016-06-01'
),
monthly_stats as (
select 
date_format(t.date_new, '%Y-%m') as month,
round(avg(t.Sum_payment),2) as avg_check,
count(*) as total_operations,
count(distinct t.ID_client) as unique_clients,
sum(t.Sum_payment) as total_sum
from filtered t 
group by month ),
year_totals as (
select count(*) as total_operations_year,
sum(Sum_payment) as total_sum_year
from filtered
)
select 
ms.month,
ms.avg_check,
ms.total_operations,
ms.unique_clients,
round(ms.total_operations / yt.total_operations_year * 100,2) as operation_share_pct,
round(ms.total_sum / yt.total_sum_year *100,2) as payment_share_pct
from monthly_stats ms
cross join year_totals yt
order by ms.month;

with filtered as (
select t.*, c.Gender from transactions t 
join customer c on t.ID_client=c.Id_client
where t.date_new between '2015-06-01' and '2016-06-01'
),
gender_monthly as (
select 
date_format(date_new, '%Y-%m') as month,
Gender,
count(*) as operation_count,
sum(Sum_payment) as total_payment
from filtered
group by month, Gender
),
monthly_totals as (
select 
date_format(date_new, '%Y-%m') as month,
count(*) as total_ops,
sum(Sum_payment) as total_pay
from filtered
group by month
)
select 
gm.month,
gm.Gender,
gm.operation_count,
round(gm.operation_count /mt.total_ops *100,2) as operation_pct,
round(gm.total_payment / mt.total_pay *100,2 ) as payment_pct
from gender_monthly gm
join monthly_totals mt on gm.month = mt.month
order by gm.month, gm.Gender;


with joined as (
select t.*, c.Age from transactions t 
join customer c on t.ID_client = c.Id_client
where t.date_new between '2015-06-01' and '2016-06-01'
),
age_groups as (
select
case 
when Age is null then 'NA'
when Age < 10 then '0-9'
when Age between 10 and 19 then '10-19'
when Age between 20 and 29 then '20-29'
when Age between 30 and 39 then '30-39'
when Age between 40 and 49 then '40-49'
when Age between 50 and 59 then '50-59'
when Age between 60 and 69 then '60-69'
else '70+'
end as age_group,
count(*) as operation_count,
count(distinct ID_client) as client_count,
round(sum(Sum_payment),2) as total_payment 
from joined 
group by age_group
)
select * from age_groups
order by age_group;

with joined as (
select t.*, c.Age from transactions t 
join customer c on t.ID_client = c.Id_client
where t.date_new between '2015-06-01' and '2016-06-01'
),
quarterly as (
select
case 
when Age is null then 'NA'
when Age < 10 then '0-9'
when Age between 10 and 19 then '10-19'
when Age between 20 and 29 then '20-29'
when Age between 30 and 39 then '30-39'
when Age between 40 and 49 then '40-49'
when Age between 50 and 59 then '50-59'
when Age between 60 and 69 then '60-69'
else '70+'
end as age_group,
concat(year(date_new), '-Q', quarter(date_new)) as quarter,
count(*) AS operation_count,
round(sum(Sum_payment),2) as total_payment
from joined
group by age_group, quarter
)
select * from quarterly
order by age_group, quarter;

