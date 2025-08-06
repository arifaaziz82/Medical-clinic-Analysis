--1-Retrieve all columns from the Appointments table;
CREATE database SQL5;
USE SQL5;
SELECT * FROM VPA;
--2List the first 10 appointments where the patient is older than 60;
SELECT Patientid,Age 
FROM VPA 
WHERE AGE>60
LIMIT 10; 

--3Show the unique neighborhoods from which patients came;
select Neighbourhood
from vpa
group by Neighbourhood;

--4Find all female patients who received an SMS reminder. Give count of them;

select gender,count(gender),SMS_received
from vpa
group by gender,SMS_received
having gender='Female' and SMS_received=1  ;

--5Display all appointments scheduled on or after '2023-05-01' and before '2023-06-01';
Select Patientid,newAppointmentDay
FROM VPA
WHERE newAppointmentDay between '2023-05-01' and '2023-06-01';
--ADDITIONAL QUERIES TO RUN ABOVE QUERY--
START TRANSACTION;
ALTER TABLE VPA
ADD newAppointmentDay date after AppointmentDay;
select* from vpa;
set sql_safe_updates = 0;
update vpa
set newAppointmentDay=str_to_date(AppointmentDay,'%m/%d/%Y');
ALTER TABLE VPA
DROP AppointmentDay;
commit;

---6-Update the 'Showed_up' status to 'Yes' where it is null or empty;
--CHECK--
Select Showed_up,count(Showed_up) from vpa
group by Showed_up ;
--Required Query--
set sql_safe_updates = 0;
UPDATE VPA
SET Showed_up='Yes'
where Showed_up='';

--7. Add a new column AppointmentStatus using a CASE statement-----
-- 'No Show' if Showed_up = 'No'-----
-- 'Attended' otherwise;----

ALTER TABLE vpa
Add  AppointmentStatus varchar(10);

select AppointmentStatus from vpa;
Update vpa
Set AppointmentStatus = Case
                             When Showed_up = 'No' Then 'No Show'  
                             When Showed_up = 'Yes' Then 'Attended' 
                             end ; 
 select   showed_up,AppointmentStatus,count(AppointmentStatus) from vpa 
 group by AppointmentStatus, showed_up;
 select * from vpa;
 -- 8. Filter appointments for diabetic patients with hypertension;
 select COUNT(PatientId),Hypertension,Diabetes
 from vpa
 Group By Hypertension,Diabetes
 Having Hypertension=1 AND Diabetes=1 ; 

 --9. Order the records by Age in descending order and show only the top 5 oldest patients;
 SELECT Patientid,Age
 from vpa
 order by age desc
 Limit 5;
 
 10. Limit results to the first 5 appointments for patients under age 18;
 
 SELECT Patientid,Age
 from vpa
 order by age 
 Limit 5;
--11. Find the average age of patients for each gender;

SELECT gender,avg(age)
from vpa
group by gender;

---12. Count how many patients received SMS reminders, grouped by Showed_up status--
select* from vpa; 
select count(SMS_received),Showed_up
from vpa
group by Showed_up,SMS_received
having SMS_received=1 ;
--13. Count no-show appointments in each neighborhood using GROUP BY;
Select Count(Showed_up),Neighbourhood
From vpa
Group by Showed_up,Neighbourhood
Having Showed_up='No';
--14. Show neighborhoods with more than 100 total appointments (HAVING clause);
Select Count(PatientId),Neighbourhood
From vpa
Group by Neighbourhood
Having Count(PatientId)>100
Order by Count(PatientId) ;

--15. Use CASE to calculate the total number of:
-- children (Age < 12)
-- adults (Age BETWEEN 12 AND 60)
-- seniors (Age > 60)
;
Select count(Patientid),	
                       Case	
                            when Age<'12' Then 'children'	
                            when Age Between 12 and 60 Then 'Adult'	
                            when Age>60 Then 'Senior'	
                            end as AR	
From vpa	
Group by AR;   
--16. Tracks how appointments accumulate over time in each neighbourhood. (Running Total of
Appointments per Day) In simple words: How many appointments were there each day and how
do the total appointments keep adding up over time in each neighborhood? ;

Select Neighbourhood,newAppointmentDay,
count(newAppointmentDay)as Appointmentperday,
sum(count(*)) over( partition by Neighbourhood order by newAppointmentDay  ) 
as neighborhoodtotaloverdays  from vpa
Group by Neighbourhood,newAppointmentDay
order by Neighbourhood,newAppointmentDay;
 
17. Use Dense_Rank() to rank patients by age within each gender group;
select gender,age,count(gender),
dense_rank() over (partition by gender order by age)as DR
from vpa 
group by gender,age;

18. How many days have passed since the last appointment in the same neighborhood? (Hint:
DATEDIFF and Lag) (This helps to see how frequently appointments are happening in each
neighborhood);

Select Neighbourhood,newAppointmentDay, 
Lag(newAppointmentDay) over( partition by Neighbourhood order by newAppointmentDay)as LDATE,
datediff(newAppointmentDay,Lag(newAppointmentDay) over( partition by Neighbourhood order by newAppointmentDay))
AS DDIFF from vpa
order by newAppointmentDay;
 
--19. Which neighborhoods have the highest number of missed appointments? Use DENSE_RANK()
to rank neighborhoods based on the number of no-show appointments; 
select* from vpa;

WITH MN AS (select Neighbourhood,count(AppointmentStatus),
dense_rank() over (order by count(AppointmentStatus )DESC)MA from vpa
WHERE AppointmentStatus='NO SHOW' 
group by Neighbourhood)
SELECT * FROM MN
WHERE MA=1;

--20. Are patients more likely to miss appointments on certain days of the week?
Steps to follow for question # 20
• (Use the AppointmentDay column in function dayname() to extract the day name (like
Monday, Tuesday, etc.)--;
SELECT * FROM VPA;
SELECT newAppointmentDay,DAYNAME(newAppointmentDay)
FROM VPA;
Count how many appointments were scheduled, how many showed up (showed_up =
"yes") and how many were missed (Showed_up = 'No') on each day;

select count(newAppointmentDay) from vpa;


SELECT COUNT(showed_up),showed_up,DAYNAME(newAppointmentDay),count(newAppointmentDay) 
FROM VPA
GROUP BY showed_up,DAYNAME(newAppointmentDay)
 ; 
Calculate the percentage of shows and no-shows for better comparison between days.
• Formula: (count of Showed_up = 'yes' / total appointment count ) * 100, Use round
function to show upto two decimal points;
select DAYNAME(newAppointmentDay),
sum(case when showed_up='yes' then 1 else 0 end)showedup,
sum(case when showed_up='no' then 1 else 0 end)noshow,
round (sum(case when showed_up='no' then 1 else 0 end)/(select count(*) from vpa) *100,2)percentnoshow,
round (sum(case when showed_up='yes' then 1 else 0 end)/(select count(*) from vpa)*100,2)percentshowedup
from vpa
group by DAYNAME(newAppointmentDay);
--final query----
Select 
DAYNAME(newAppointmentDay)ADAY, 
sum(case when showed_up='no' then 1 else 0 end)no_show,
sum(case when showed_up='yes' then 1 else 0 end)showedup,
round (sum(case when showed_up='no' then 1 else 0 end)/(select count(*) from vpa) *100,2)percentnoshow,
round (sum(case when showed_up='yes' then 1 else 0 end)/(select count(*) from vpa)*100,2)percentshowedup
from vpa
group by DAYNAME(newAppointmentDay)
order by percentnoshow Desc ;

