-- Data cleaning --

SELECT *
FROM raw_vehicle_data;

-- Create staging table
CREATE TABLE Cars
like raw_vehicle_data;

INSERT Cars
SELECT *
FROM raw_vehicle_data ;

SELECT * 
FROM cars;

-- 1. Removing duplicates

SELECT * 
FROM cars;

SELECT * ,
Row_Number() OVER(Partition by Vehicle_type, manufacturer, colour, country_of_manufacture,date_of_manufacture, engine_capacity, Number_of_doors, number_of_seats, units_sold) as No
FROM cars;

With duplicates as 
(SELECT * ,
Row_Number() OVER(Partition by Vehicle_type, manufacturer, colour, country_of_manufacture,date_of_manufacture, engine_capacity, Number_of_doors, number_of_seats, units_sold) as No
FROM cars)
SELECT *
FROM duplicates
WHERE No > 1;

-- To delete duplicates, we create another table cars2 since we cannot delete directly--

CREATE TABLE `cars2` (
  `vehicle_type` text,
  `manufacturer` text,
  `colour` text,
  `country_of_manufacture` text,
  `date_of_manufacture` text,
  `engine_capacity` text,
  `number_of_doors` text,
  `number_of_seats` int DEFAULT NULL,
  `units_sold` int DEFAULT NULL,
  `No` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM cars2;

INSERT INTO cars2
SELECT * ,
Row_Number() OVER(Partition by Vehicle_type, manufacturer, colour, country_of_manufacture,date_of_manufacture, engine_capacity, Number_of_doors, number_of_seats, units_sold) as No
FROM cars;

SELECT *
FROM cars2
WHERE No > 1;

DELETE 
FROM cars2
WHERE No > 1 ;

-- Standardizing data --(Finding issues & fixing)

SELECT DISTINCT vehicle_type
FROM cars2;

SELECT DISTINCT manufacturer
FROM cars2;

SELECT DISTINCT country_of_manufacture
FROM cars2;

SELECT *
FROM cars2;

-- Aligning country names eg UK and United Kingdom, US and united states

SELECT *
From Cars2
WHERE country_of_manufacture like 'USA' or 
      country_of_manufacture like '%states%';
      
 UPDATE Cars2
 SET Country_of_manufacture = 'USA'
 WHERE Country_of_manufacture like '%states%';
 
SELECT *
From Cars2
WHERE country_of_manufacture like 'UK' or 
      country_of_manufacture like '%kingdom%';
 
  UPDATE Cars2
 SET Country_of_manufacture = 'UK'
 WHERE Country_of_manufacture like '%kingdom%';
 
 -- Link manufacturer with country
 
SELECT *
FROM cars2;

SELECT DISTINCT manufacturer
FROM cars2;
 
UPDATE Cars2
SET Country_of_manufacture = 'Japan'
WHERE manufacturer = 'Honda' or manufacturer = 'Toyota' or manufacturer = 'Subaru' or manufacturer = 'Nissan';

UPDATE Cars2
SET Country_of_manufacture = 'USA'
WHERE manufacturer = 'Chevrolet' or manufacturer = 'Tesla' or manufacturer = 'Ford';
 
UPDATE Cars2
SET Country_of_manufacture = 'Germany'
WHERE manufacturer = 'BMW' or manufacturer = 'Volkswagen'; 

UPDATE Cars2
SET Country_of_manufacture = 'South Korea'
WHERE manufacturer = 'Hyundai' or manufacturer = 'Kia'; 

UPDATE Cars2
SET Country_of_manufacture = 'France'
WHERE manufacturer = 'Peugeot';                               -- Try writing these in one block

-- Match car doors and passenger with vehicle type

SELECT *
FROM cars2;

UPDATE Cars2
SET Vehicle_type = CASE 
     WHEN number_of_doors = 5 and number_of_seats = 7 THEN 'Truck'
	 WHEN number_of_doors = 2 and number_of_seats = 2 THEN 'Coupe'
     WHEN number_of_doors = 2 and number_of_seats = 7 THEN  'Van'
     WHEN number_of_doors = 5 and number_of_seats = 2 THEN 'Hatchback'
     WHEN number_of_doors = 5 and number_of_seats = 5 THEN 'SUV'
     WHEN number_of_doors = 5 and number_of_seats = 4 THEN 'SUV'
     WHEN number_of_doors = 2 and number_of_seats = 5 THEN 'Convertible'
     WHEN number_of_doors = 2 and number_of_seats = 4 THEN 'Convertible'
     WHEN number_of_doors = 3 and number_of_seats = 2 THEN 'Coupe'
     WHEN number_of_doors = 3 and number_of_seats = 4 THEN 'Sedan'
     WHEN number_of_doors = 3 and number_of_seats = 5 THEN 'Sedan'
	 WHEN number_of_doors = 3 and number_of_seats = 7 THEN 'Van'
	 WHEN number_of_doors = 4 and number_of_seats = 2 THEN 'Van'
     WHEN number_of_doors = 4 and number_of_seats = 4 THEN 'Sedan' 
     WHEN number_of_doors = 4 and number_of_seats = 5 THEN 'Sedan'
	 WHEN number_of_doors = 4 and number_of_seats = 7 THEN 'SUV'
END;

UPDATE Cars2
SET Manufacturer = CASE
      WHEN Country_of_manufacture = 'Germany' and Vehicle_type = 'coupe' then 'BMW'
      WHEN Country_of_manufacture = 'Germany' and Vehicle_type = 'convertible' then 'BMW'
      WHEN Country_of_manufacture = 'Germany' and Vehicle_type = 'Van' then 'Volkswagen'
      WHEN Country_of_manufacture = 'UK' and Vehicle_type = 'hatchback' then 'Chevrolet'
	  WHEN Country_of_manufacture = 'UK' and Vehicle_type = 'Sedan' then 'Ford'
      WHEN Country_of_manufacture = 'France' then 'Peugeot'
      WHEN Country_of_manufacture = 'Italy' and Vehicle_type = 'convertible' then 'Nissan'
      WHEN Vehicle_type = 'convertible' and colour = 'orange' then 'Nissan'
      WHEN Country_of_manufacture = 'Japan' and Vehicle_type = 'SUV' then 'Toyota'
      WHEN Country_of_manufacture = 'South Korea' and Vehicle_type = 'coupe' then 'Kia'
      WHEN country_of_manufacture = 'USA' and Vehicle_type = 'convertible' and colour = 'white' then 'Chevrolet'
END;      

-- Adjusting date from string to date -- REVISIT!!!!!!!!!!!!! how to change the various date formats etc eg from d/mm/yy to mm/d/yy

UPDATE cars2
SET date_of_manufacture = '20/04/2020'
WHERE date_of_manufacture = '20-14-2020';

SELECT DATE_FORMAT(date_of_manufacture, '%Y/%m/%d') AS formatted_date
FROM cars2;

SELECT `date_of_manufacture`,
str_to_date(`date_of_manufacture`,'%d/%m/%Y') as date
FROM cars2;

UPDATE cars2
SET `date_of_manufacture` = str_to_date(`date_of_manufacture`,'%d/%m/%Y');

UPDATE cars2
SET date_of_manufacture = '28/02/2019'
WHERE date_of_manufacture = '31/02/2019';

UPDATE cars2
SET `date_of_manufacture` = str_to_date(`date_of_manufacture`,'%d/%m/%Y');

-- ALTERING DATE FORMAT FROM 'TEXT' TO 'DATE' --

ALTER TABLE cars2
MODIFY COLUMN `date_of_manufacture` DATE; -- REVISIT!!

-- NULLS & BLANKS --

SELECT *
FROM cars2
WHERE manufacturer IS NULL;


-- Recursive CTEs--look up



 
 