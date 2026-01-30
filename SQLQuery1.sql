create database AccidentDB;
use AccidentDB;

select * from States;
select * from UTs;
select * from Cities;

-- Q1 : List the top 5 States with the highest total traffic deaths.

select top 5 
    State_UT_City,
    Total_Traffic_Accidents_Died as Total_Deaths
from States
where State_UT_City <> 'Total (States)'
order by Total_Traffic_Accidents_Died desc;

-- Q2 : Find UTs where road accidents cases are less than 500.

select 
    State_UT_City,
    Road_Accidents_Cases
from UTs
where State_UT_City not in ('Total (UTs)','Total (All India)')
  and Road_Accidents_Cases < 500
order by Road_Accidents_Cases;

-- Q3 : Show 10 Cities with the maximum number of total traffic accident cases.

select top 10 
    State_UT_City,
    Total_Traffic_Accidents_Cases
from Cities
where State_UT_City <> 'Total (Cities)'
order by Total_Traffic_Accidents_Cases desc;

-- Q4 : Calculate the percentage of deaths among total cases for each State. Sort by highest percentage.

select 
    State_UT_City,
    Total_Traffic_Accidents_Died as Total_Deaths,
    Total_Traffic_Accidents_Cases as Total_Cases,
    cast(
        (Total_Traffic_Accidents_Died * 100.0) / nullif(Total_Traffic_Accidents_Cases, 0) 
        as decimal(5,2)
    ) as Death_Percentage
from States
where State_UT_City <> 'Total (States)'
order by Death_Percentage desc;

-- Q5 : Find States where Railway accidents (cases) are greater than Railway Crossing accidents (cases).

select 
    State_UT_City
from States
where State_UT_City <> 'Total (States)'
  and Railway_Accidents_Cases > Railway_Crossing_Accidents_Cases;

-- Q6 : Get the total traffic accident deaths for each UT, ordered from highest to lowest.

select 
    State_UT_City,
    Total_Traffic_Accidents_Died
from UTs
where State_UT_City not in ('Total (UTs)','Total (All India)')
order by Total_Traffic_Accidents_Died desc;


-- Q7 : Compare Road Accidents Injured vs Road Accidents Deaths for Cities 
-- and show those with more deaths than injured (data anomaly check).

select 
    State_UT_City as City,
    Road_Accidents_Died as Died,
    Road_Accidents_Injured as Injured,
    case 
        when Road_Accidents_Died > Road_Accidents_Injured * 5 then 'Extremely unlikely, clear anomaly'
        when Road_Accidents_Died > Road_Accidents_Injured * 2 then 'Very unusual — deaths >> injuries'
        when Road_Accidents_Died > Road_Accidents_Injured then 'Deaths > injuries — suspicious'
        when Road_Accidents_Died = Road_Accidents_Injured then 'Deaths = injuries'
        else 'Normal'
    end as Observation
from Cities
where State_UT_City <> 'Total (Cities)'
  and Road_Accidents_Died > Road_Accidents_Injured;


-- Q8 : Identify States where total traffic deaths are above the national average.

select 
    State_UT_City,
    Total_Traffic_Accidents_Died as Deaths
from States
where State_UT_City <> 'Total (States)'
  and Total_Traffic_Accidents_Died > (
        select avg(Total_Traffic_Accidents_Died) 
        from States
        where State_UT_City <> 'Total (States)'
      )
order by Deaths desc;


-- Q8 (UTs) : Identify UTs where total traffic deaths are above the national average.

select 
    State_UT_City,
    Total_Traffic_Accidents_Died as Deaths
from UTs
where State_UT_City not in ('Total (UTs)','Total (All India)')
  and Total_Traffic_Accidents_Died > (
        select avg(Total_Traffic_Accidents_Died) 
        from UTs
        where State_UT_City not in ('Total (UTs)','Total (All India)')
      )
order by Deaths desc;


-- Q9 : Classify each State into High, Medium, or Low risk based on accident deaths
-- and show only the Medium category.

select *
from (
    select 
        State_UT_City,
        Total_Traffic_Accidents_Died as Total_Deaths,
        case
            when Total_Traffic_Accidents_Died >= 20000 then 'High'
            when Total_Traffic_Accidents_Died >= 10000 then 'Medium'
            else 'Low'
        end as Risk_category
    from States
    where State_UT_City <> 'Total (States)'
) as sub
where Risk_category = 'Medium';

-- Q9 (UTs) : Classify each UT into High, Medium, or Low risk based on accident deaths
-- and show only the Medium category.

select *
from (
    select 
        State_UT_City,
        Total_Traffic_Accidents_Died AS Total_Deaths,
        case
            when Total_Traffic_Accidents_Died >= 1500 then 'High'
            when Total_Traffic_Accidents_Died >= 500 then 'Medium'
            else 'Low'
        end as Risk_category
    from UTs
    where State_UT_City NOT IN ('Total (UTs)','Total (All India)')
) as sub
where Risk_category = 'Medium';
