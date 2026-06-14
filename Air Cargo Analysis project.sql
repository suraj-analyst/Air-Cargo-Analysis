create database AIRCARGO;
use aircargo;
/*
2.	Write a query to create a route_details table using suitable data types for the fields, 
such as route_id, flight_num, origin_airport, destination_airport, aircraft_id, and distance_miles.
 Implement the check constraint for the flight number and unique constraint for the route_id fields. 
 Also, make sure that the distance miles field is greater than 0. 
*/
create table route_details (
			route_id CHAR(10) Primary key,
            flight_num int NOT NULL check (flight_num >0),
            origin_airport VARCHAR(20) NOT NULL,
            destination_airport VARCHAR(20) NOT NULL,
            aircraft_id VARCHAR(20) NOT NULL,
            distance_miles decimal(8,2) NOT NULL check(distance_miles > 0)
            );

select * from route_details;


-- 3.	Write a query to display all the passengers (customers) who have travelled in routes 01 to 25. Take data from the passengers_on_flights table.

select * from passengers_on_flights where route_id between 1 and 25 order by route_id;

-- 4.	Write a query to identify the number of passengers and total revenue in business class from the ticket_details table.

SELECT 
    class_id,
    SUM(no_of_tickets) AS total_passengers,
    SUM(no_of_tickets * price_per_ticket) AS total_revenue
FROM ticket_details
WHERE class_id = 'Bussiness'
GROUP BY class_id;

-- 5.	Write a query to display the full name of the customer by extracting the first name and last name from the customer table.
select Customer_id, concat(First_name,' ',Last_name) Full_Name, Date_of_birth, Gender from customer;


-- 6.   Write a query to extract the customers who have registered and booked a ticket. Use data from the customer and ticket_details tables.

select distinct t.customer_id, c.first_name, c.last_name from customer c join ticket_details T on c.customer_id = t.customer_id;


select first_name, Last_name, customer_id from customer where customer_id in(select customer_id from ticket_details);

-- 7.	Write a query to identify the customer’s first name and last name based on their customer ID and brand (Emirates) from the ticket_details table.

select distinct t.customer_id, c.first_name, c.last_name, t.brand
                 from customer c join ticket_details T 
                 on c.customer_id = t.customer_id 
                 where t.brand = 'Emirates';
select * from customer;
select * from Ticket_details;
                 
-- 8.	Write a query to identify the customers who have travelled by Economy Plus class using Group By and Having clause on the passengers_on_flights table. 

select p.Customer_id, C.First_name,c.Last_name,p.class_id
       from customer c join passengers_on_flights p
       on c.customer_id = p.customer_id 
       group by p.Customer_id, C.First_name,c.Last_name,p.class_id
       having class_id = 'Economy Plus';
       
       
-- 9.	Write a query to identify whether the revenue has crossed 10000 using the IF clause on the ticket_details table.
       
SELECT
    SUM(no_of_tickets * price_per_ticket) AS revenue,
    IF(SUM(no_of_tickets * price_per_ticket) > 10000,
       'Yes',
       'No') AS revenue_crossed_10000
FROM ticket_details;

-- 10.	Write a query to create and grant access to a new user to perform operations on a database.

CREATE USER 'aircargo_user'@'localhost'
IDENTIFIED BY 'Password123';

GRANT ALL PRIVILEGES
ON aircargo.*
TO 'aircargo_user'@'localhost';

FLUSH PRIVILEGES;

-- 11.	Write a query to find the maximum ticket price for each class using window functions on the ticket_details table. 

select distinct class_id, max(price_per_ticket) over(partition by class_id )Max_price from ticket_details;


-- 12.	Write a query to extract the passengers whose route ID is 4 by improving the speed and performance of the passengers_on_flights table.

-- Improve performance
CREATE INDEX idx_route
ON passengers_on_flights(route_id);

-- Extract passengers for Route ID 4
SELECT *
FROM passengers_on_flights
WHERE route_id = 4;


-- 13.	 For the route ID 4, write a query to view the execution plan of the passengers_on_flights table.

EXPLAIN
SELECT *
FROM passengers_on_flights
WHERE route_id = 4;

-- 14.	Write a query to calculate the total price of all tickets booked by a customer across different aircraft IDs using rollup function. 

select customer_id, aircraft_id,sum(no_of_tickets * price_per_ticket) Total_price from ticket_details group by customer_id, aircraft_id with rollup;


-- 15.	Write a query to create a view with only business class customers along with the brand of airlines. 

CREATE VIEW Vw_BCLASS3 AS
SELECT
    p.customer_id,
    p.class_id,
    t.brand
FROM passengers_on_flights p
JOIN ticket_details t
ON p.customer_id = t.customer_id
WHERE p.class_id = 'Bussiness';

select * from Vw_BCLASS3;

/* 16.	Write a query to create a stored procedure to get the details of all passengers flying between 
         a range of routes defined in run time. Also, return an error message if the table doesn't exist.
*/

USE `aircargo`;
DROP procedure IF EXISTS `Getcustomerdetails`;

DELIMITER $$
USE `aircargo`$$
CREATE PROCEDURE Getcustomerdetails (r1 int, r2 int)
BEGIN
 IF EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'aircargo'
        AND table_name = 'passengers_on_flights'
    ) THEN
          SELECT *
		  FROM passengers_on_flights
          WHERE route_id BETWEEN R1 AND R2;

ELSE

        SELECT 'Error: passengers_on_flights table does not exist' AS Message;

    END IF;

END$$

DELIMITER ;


call Getcustomerdetails(10,25);	

-- 17.	Write a query to create a stored procedure that extracts all the details from the routes table where the travelled distance is more than 2000 miles.

USE `aircargo`;
DROP procedure IF EXISTS `getalldetails_more2000miles`;

DELIMITER $$
USE `aircargo`$$
CREATE PROCEDURE getalldetails_more2000miles ()
BEGIN
select * from routes where distance_miles > 2000;
END$$

DELIMITER ;

call getalldetails_more2000miles();


/*
18.	Write a query to create a stored procedure that groups the distance travelled by each flight into three categories. 
The categories are, short distance travel (SDT) for >=0 AND <= 2000 miles, 
intermediate distance travel (IDT) for >2000 AND <=6500, 
and long-distance travel (LDT) for >6500.
*/

USE `aircargo`;
DROP procedure IF EXISTS `dis_category`;

DELIMITER $$
USE `aircargo`$$
CREATE PROCEDURE dis_category ()
BEGIN
select Aircraft_id, distance_miles T_dis,
      case
       when distance_miles > 0 and distance_miles <= 2000
       then 'short distance travel (SDT)'
       when distance_miles >2000 and distance_miles <= 6500
       then 'intermediate distance travel'
       when distance_miles >6500 then 'long-distance travel (LDT)'
       end d_catogary from routes;

END$$

DELIMITER ;

call dis_category ();

/*
19.	Write a query to extract ticket purchase date, customer ID, class ID 
and specify if the complimentary services are provided for the specific class 
using a stored function in stored procedure on the ticket_details table. 
Condition: 
●	If the class is Business and Economy Plus, then complimentary services are given as Yes, else it is No

*/
USE `aircargo`;
DROP function IF EXISTS `complimentary_service`;

DELIMITER $$
USE `aircargo`$$
CREATE FUNCTION complimentary_service(class_name VARCHAR(30))
RETURNS VARCHAR(5)
DETERMINISTIC
BEGIN
 IF class_name IN ('Business', 'Economy Plus') THEN
        RETURN 'Yes';
    ELSE
        RETURN 'No';
    END IF;

END$$

DELIMITER $$

CREATE PROCEDURE get_ticket_details()
BEGIN

    SELECT
        p_date,
        customer_id,
        class_id,
        complimentary_service(class_id) AS complimentary_service
    FROM ticket_details;

END$$

DELIMITER ;


call get_ticket_details();

-- 20. Write a query to extract the first record of the customer whose last name ends with Scott using a cursor from the customer table.


