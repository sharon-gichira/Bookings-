create schema hotel_bookings;

set search_path to hotel_bookings;
create table tembo_hotel(
	booking_id text,
	guest_name text,
	guest_phone text,
	guest_city text,
	guest_nationality text,
	room_no text,
	room_type text,
	room_rate text,
	check_in_date text,
	check_out_date text,
	nights_stayed text,
	staff_name text,
	staff_department text,
	staff_salary text,
	payment_method text,
	booking_status text,
	total_amount text,
	service_used text,
	service_price text,
	guest_rating text);
	
copy tembo_hotel
from 'C:\Users\Public\tembo_hotel_dirty.csv' ---copy path to public where postgresql is allowed
delimiter ','
csv header;

select*from tembo_hotel;

----1)-Auditing booking column
select 
booking_id, count(*) from tembo_hotel
group by booking_id having count(*) > 1;

-----checking the item identifier to decide which one to be deleted
select ctid, booking_id from tembo_hotel where booking_id = 'BK0006';
---cleaning booking column
delete from tembo_hotel
where ctid = '(0,10)';

---select count(*) from tembo_hotel;


select * from tembo_hotel;

--2)-Auditing guest_name column
select distinct guest_name from tembo_hotel;

--cleaning guest_name column by removing spaces and proper casing the names
update tembo_hotel
set guest_name = initcap(trim(guest_name));


---3)-Auditing guest phone numbers
select guest_name, count(*) from tembo_hotel 
where guest_phone is null or trim(guest_phone) = ''
group by guest_name;

---cleaning the phone number columns
update tembo_hotel
set guest_phone=
	coalesce(
	regexp_replace(
		regexp_replace(guest_phone,'[^0-9]', '','g'), 
		'^254', '0'), 
		'Unknown');

select*from tembo_hotel;

select length(guest_phone) from tembo_hotel;

---5)Auditing the City column
select distinct guest_city from tembo_hotel;

--cleaning guest city column using trim and coalesce(replacing null),
update tembo_hotel
set guest_city = 
case 
	when trim(guest_city) ='Thikax' then 'Thika' 
	else initcap(trim(coalesce(guest_city, 'Unknown')))
end;

---confirming the cleaned columns
select booking_id, guest_name, guest_city from tembo_hotel;

---6) Auditing the  nationality column
select distinct guest_nationality from tembo_hotel;

---cleaning the nationlity column by proper case and removing spaces
update tembo_hotel
set guest_nationality =  initcap(trim(guest_nationality));

--7)Auditing the room_type column
select room_type, count(*) from tembo_hotel group by room_type;

--cleaning the room_type column
update tembo_hotel
set room_type = 
case
	when room_type = 'std' then 'Standard' 
	when room_type = 'DLX' then 'Deluxe' 
	when room_type =  'Std' then 'Standard'
	else initcap(Trim(room_type))
end;

select*from tembo_hotel;

---8)Auditing the room rate column
select distinct trim(room_rate) as room_rate from tembo_hotel; ---doesn't need cleaning

---9)Auditing the date columns
select distinct check_in_date, check_out_date from tembo_hotel;

---cleaning the date columns
update tembo_hotel
set check_in_date =  
case 
	when trim(check_in_date) ~ '^\d{4}-\d{2}-\d{2}$' then 
		cast(trim(check_in_date) as date)
	when trim(check_in_date) ~ '^\d{1,2}/\d{1,2}/\d{4}$' then
		case
			when split_part(trim(check_in_date), '/', 1)::int >12
				then to_date(trim(check_in_date), 'DD/MM/YYYY')
			else to_date(trim(check_in_date), 'MM/DD/YYYY')
		end
	when trim(check_in_date) ~ '^\d{1,2}-\d{1,2}-\d{4}$' then 
		case 
			when split_part(trim(check_in_date), '-', 1)::int>12 
				then to_date(trim(check_in_date), 'DD-MM-YYYY')
			else to_date(trim(check_in_date), 'MM-DD-YYYY')
		END
	when trim(check_in_date)~ '^\d{4}/\d{2}/\d{2}$' 
		then to_date(trim(check_in_date), 'YYYY/MM/DD')
	when trim(check_in_date)~'^\d{1,2}/\d{1,2}/\d{2}$' 
		then to_date(trim(check_in_date), 'DD/MM/YY')
		else NULL
	end;

---cleaning the check out date column
update tembo_hotel
set check_out_date =  
case 
	when trim(check_out_date) ~ '^\d{4}-\d{2}-\d{2}$' then 
		cast(trim(check_out_date) as date)
	when trim(check_out_date) ~ '^\d{1,2}/\d{1,2}/\d{4}$' then
		case
			when split_part(trim(check_out_date), '/', 1)::int >12
				then to_date(trim(check_out_date), 'DD/MM/YYYY')
			else to_date(trim(check_out_date), 'MM/DD/YYYY')
		end
	when trim(check_out_date) ~ '^\d{1,2}-\d{1,2}-\d{4}$' then 
		case 
			when split_part(trim(check_out_date), '-', 1)::int>12 
				then to_date(trim(check_out_date), 'DD-MM-YYYY')
			else to_date(trim(check_out_date), 'MM-DD-YYYY')
		END
	when trim(check_out_date)~ '^\d{4}/\d{2}/\d{2}$' 
		then to_date(trim(check_out_date), 'YYYY/MM/DD')
	when trim(check_out_date)~'^\d{1,2}/\d{1,2}/\d{2}$' 
		then to_date(trim(check_out_date), 'DD/MM/YY')
		else NULL
	end;

--update tembo_hotel
--set check_in_date = coalesce(check_in_date, 'Unknown');

--update tembo_hotel
--set check_out_date = coalesce(check_out_date, 'Unknown');


--10) Auditing the nights_stayed column
select distinct nights_stayed, count(*) from tembo_hotel group by nights_stayed;

---cleaning the nights_stayed column
update tembo_hotel
set nights_stayed =  regexp_replace(nights_stayed, '-', '');

---11)Auditing the staff name
select distinct staff_name, count(*) from tembo_hotel group by staff_name;

---cleaning the staff department
select distinct staff_department, count(*) from tembo_hotel group by staff_department;

--12)Auditing the staff_salary
select distinct staff_name, staff_department, staff_salary from tembo_hotel;

---Cleaning the staff salary by filling the null values
update tembo_hotel
set staff_salary =  case
	when staff_name = 'Tony Karanja' then '32000'
	when staff_name = 'Moses Kipchoge' then '35000'
	when staff_name = 'Peter Ngugi' then '30000'
	else trim(regexp_replace(staff_salary, '[^0-9]', '', 'g'))
end
where staff_salary is not null;

---13)Auditing the payment_method column
select distinct payment_method, count(*) from tembo_hotel group by payment_method;

---Cleaning the payment methods column
update tembo_hotel
set payment_method =  trim(regexp_replace(payment_method, 'mpesa', 'M-Pesa'));

---14)Auditing the booking status column
select distinct booking_status, count(*) from tembo_hotel group by booking_status;

----Trimming and using proper case the booking status column
update tembo_hotel
set booking_status = trim(initcap(booking_status));

---15) Checking rows with the null values
select distinct total_amount, count(*) from tembo_hotel group by total_amount;
select room_type, room_rate, nights_stayed, total_amount, service_used, service_price from tembo_hotel;

---Filling the null values in the service used column with None
update tembo_hotel
set service_used =  coalesce(service_used, 'None');  

---Filling the null values using the column service used
update tembo_hotel
set service_price = 0 where service_used ='None';

---filling in the null values in the total amount column
update tembo_hotel
set total_amount = case
	when service_used = 'None' then (coalesce((room_rate::int * nights_stayed::int)::text))
else (coalesce(room_rate::int * nights_stayed::int) + service_price ::int)::text
end;

---removing commas, kes and spaces in the total amount column
update tembo_hotel
set total_amount= trim(regexp_replace(regexp_replace(regexp_replace(total_amount, '%,%', ''), 'KES', ''), ',', ''));

--Auditing the guest ratings column
select distinct guest_rating, count(*) from tembo_hotel group by guest_rating;

---removing spaces in the ratings column
update tembo_hotel
set guest_rating =  trim(guest_rating);

select room_type, total_amount, service_price, guest_rating from tembo_hotel;
select guest_rating, count(*) from tembo_hotel group by guest_rating order by guest_rating;
select guest_name, guest_rating, count(*) from tembo_hotel group by guest_name, guest_rating order by guest_rating;
select guest_name, count(*) from tembo_hotel where guest_name = 'Grace Wanjiru' group by guest_name;

select*from tembo_hotel;

copy tembo_hotel
to 'C:\Users\Public\tembo_hotel.csv'
with (format csv, header);

----transferring the data
create table v_clean_bookings(
	booking_id varchar(10) primary key,
	guest_name varchar(100),
	guest_phone char(10),
	guest_city varchar(100),
	guest_nationality varchar(10),
	room_no int,
	room_type varchar(50),
	room_rate int,
	check_in_date date,
	check_out_date date,
	nights_stayed int,
	staff_name varchar(100),
	staff_department varchar(100),
	staff_salary int,
	payment_method varchar(50),
	booking_status varchar(50),
	total_amount int,
	service_used varchar(50),
	service_price int,
	guest_rating int
	);



copy v_clean_bookings
from 'C:\Users\Public\tembo_hotel.csv'
delimiter ','
csv header;

select*from v_clean_bookings;

show datestyle;

---total revenue 
select sum(total_amount) as total_revenue from v_clean_bookings;
select distinct booking_status from v_clean_bookings;

--total_revenue by each room type
select 
	room_type, sum(total_amount) as total_revenue 
	from v_clean_bookings group by rollup(room_type) order by total_revenue asc;

---total amount paid from the diff payment methods
select 
	payment_method, sum(total_amount) as total_revenue 
	from v_clean_bookings group by rollup(payment_method) order by total_revenue asc;


--total amount paid in different months
select 
	extract(month from check_out_date) as booking_month, sum(total_amount) as total_revenue 
	from v_clean_bookings group by booking_month order by booking_month asc; ---(Oct, nov and dec are the peak mons)


---which rooms are booked the most?
select
	room_type, count(*) as total_bookings, round(avg(nights_stayed)) as avg_nights
	from v_clean_bookings group by room_type order by total_bookings desc;
---(Standard and Deluxe rooms are booked the most but all rooms had an average rate of 3 nights)


----which staff handled the most bookings
select
	staff_name, count(*) as total_bookings_handled
	from v_clean_bookings group by staff_name order by total_bookings_handled desc limit 1;
---(Kevin Omondi handled the most bookings)

---cancellations rate per room
select 
	room_type, count(*) as total_cancellations
	from v_clean_bookings
	where booking_status = 'Cancelled'
	group by room_type
	order by total_cancellations desc;
	---(standard has the highest number of cancellations)

----What are the top 10 cities where guests come from?
select 
	guest_city, count(*) as top_guest_cities
	from v_clean_bookings
	group by guest_city 
	order by top_guest_cities desc limit 10;
--(Nairobi,Kisumu, Eld, Msa,...)

---which department generates most revenue
select
	staff_department, sum(total_amount) as total_revenue
	from v_clean_bookings
	group by staff_department 
	order by total_revenue desc limit 1;
---(Front desk generates the most revenue)

--Busiest and quietest months
select 
	extract(month from check_in_date) as booking_month,
	count(*) as total_bookings
	from v_clean_bookings
	group by booking_month
	order by total_bookings desc;
---(Dec and oct followed by nov are the busiest months while Jan and April are abit slow)


CREATE OR REPLACE VIEW revenue_summary AS
SELECT 
    staff_department,
    SUM(total_amount) AS total_revenue,
    COUNT(booking_id) AS total_transactions
FROM v_clean_bookings
WHERE total_amount > 0
GROUP BY staff_department;



CREATE VIEW room_occupancy AS
SELECT 
    room_no,
    COUNT(booking_id) AS times_booked,
    MIN(check_in_date) AS earliest_check_in,
    MAX(check_out_date) AS latest_check_out
FROM v_clean_bookings vcb
GROUP BY room_no;


CREATE OR REPLACE VIEW guest_demographics AS
SELECT 
    guest_city,
    COUNT(DISTINCT guest_name) AS unique_guests_count,
    COUNT(booking_id) AS total_bookings
FROM v_clean_bookings
GROUP BY guest_city;



CREATE OR REPLACE VIEW staff_performance AS
SELECT 
    staff_name,
    staff_department,
    COUNT(booking_id) AS bookings_handled,
    SUM(total_amount) AS total_sales_handled
FROM v_clean_bookings
GROUP BY staff_name, staff_department;



SELECT * FROM v_room_occupancy;




