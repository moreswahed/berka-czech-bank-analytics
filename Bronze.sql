select * from Bronze.account
-----------------------------------BRONZE---------------------------------
---------------------------------------------Nulls----------------------------------------------
select 
sum (case when ["account_id"] is null or ["account_id"]='' then 1 else 0 end ) as account_id,
sum (case when ["district_id"] is null or ["district_id"]='' then 1 else 0 end ) as ["district_id"],
sum (case when ["frequency"] is null or ["frequency"]='' then 1 else 0 end ) as ["frequency"],
sum (case when ["date"] is null or ["date"]='' then 1 else 0 end ) as ["date"]
from Bronze.account

select 
sum (case when ["card_id"] is null or ["card_id"]='' then 1 else 0 end ) as ["card_id"],
sum (case when ["disp_id"] is null or ["disp_id"]='' then 1 else 0 end ) as ["disp_id"],
sum (case when ["type"] is null or ["type"]='' then 1 else 0 end ) as ["type"],
sum (case when ["issued"] is null or ["issued"]='' then 1 else 0 end ) as ["issued"]
from [Bronze].[card]

select 
sum (case when ["client_id"] is null or ["client_id"]='' then 1 else 0 end ) as ["client_id"],
sum (case when ["birth_number"] is null or ["birth_number"]='' then 1 else 0 end ) as ["birth_number"],
sum (case when ["district_id"] is null or ["district_id"]='' then 1 else 0 end ) as ["district_id"]
from [Bronze].[client]

select
sum (case when k_symbol is null or k_symbol='' then 1 else 0 end ) as k_symbol
from [Bronze].[order]


select
sum (case when [bank] is null or [bank]='' then 1 else 0 end ) as [bank],
sum (case when [account] is null or [account]='' then 1 else 0 end ) as [account],
count(*) as cnt
from [Bronze].trans

---------------------------------------------Duplicates----------------------------------------------

select ["account_id"],
count(*) as cnt 
from [Bronze].[account]
group by ["account_id"]
having count(*)>1


select ["card_id"],
count(*) as cnt 
from [Bronze].[card]
group by ["card_id"]
having count(*)>1

select ["client_id"],
count(*) as cnt 
from [Bronze].[client]
group by ["client_id"]
having count(*)>1


select ["disp_id"],
count(*) as cnt 
from [Bronze].[disp]
group by ["disp_id"]
having count(*)>1





---------------------------------values that fail numeric conversion----------------------------------------------
select * from [Bronze].[account]
where try_cast(["account_id"] as int) is null

select * from [Bronze].[card]
where try_cast([card_id] as int) is null

select * from [Bronze].[client]
where try_cast(["client_id"] as int) is null

select * from [Bronze].[order]
where try_cast(["order_id"] as int) is null

select * from [Bronze].[trans]
where try_cast(["trans_id"] as int) is null

---------------------------------Inconsistent categorical values----------------------------------------------
select distinct [type] from
[Bronze].[card]


select distinct ["type"] from
[Bronze].[disp]

select distinct ["type"] from
[Bronze].[trans]


select distinct ["frequency"] from
[Bronze].[account]

select distinct [k_symbol] from
[Bronze].[order]


select distinct [type] from
[Bronze].trans


select distinct [operation] from
[Bronze].trans

select distinct [k_symbol] from
[Bronze].trans