-- Create the initial database for Oakland 311 call data
CREATE DATABASE Oakland_311;
GO

-- now "use" the Oakland 311 database
USE Oakland_311;
GO

-- the code below 
-- initializes an (empty) copy of the Oakland 311 Call table 
-- and creates it INSIDE the Oakland 311 database

CREATE TABLE Raw_311_Data (
	requestid INT PRIMARY KEY,
	datetimeinit DATETIME2,
	[source] VARCHAR(100),
	reqcategory VARCHAR(100),
	[description] VARCHAR(MAX),
	[status] VARCHAR(50),
	agency VARCHAR(255)
);
GO

-- We need to alter the table
-- apparently the Oakland 311 Table has no 'agency' column
-- in its API currently
USE Oakland_311;
GO

ALTER TABLE Raw_311_Data DROP COLUMN agency;	-- drops 'agency' column
ALTER TABLE Raw_311_Data ADD zipcode VARCHAR(10); -- adds the 'zipcode' column
GO


-- some sample queries from the newly inserted table
USE Oakland_311;

SELECT TOP 20 * 
FROM Raw_311_Data
ORDER BY datetimeinit DESC;

-- count requests grouped by category, order desc, top5
WITH reqID_by_category AS (
	SELECT COUNT(requestid) AS num_requests, 
	reqcategory
	FROM Raw_311_Data
	GROUP BY reqcategory
)

SELECT TOP 5 *
FROM reqID_by_category
ORDER BY num_requests DESC;

-- find the Top 3 Zip Codes that have 
-- the most "Abandoned_Auto" requests
-- first, we need to count only 'abandoned_auto' records
-- group the aggregate (count) by zipcode
-- then order by count, selecting only top 3

WITH auto_zipcodes AS (
	SELECT COUNT(*) AS num_auto_reqs, 
		zipcode
	FROM Raw_311_Data
	WHERE reqcategory = 'ABANDONED AUTO'
	GROUP BY zipcode
)

SELECT TOP 3 *
FROM auto_zipcodes
ORDER BY num_auto_reqs DESC;

-- let's find the zipcodes and description where 'status' is unfunded
-- what's the most common description for unfunded status?
WITH unfunded_status AS (
	SELECT COUNT(status) AS unfunded_claims,
	[description]
	FROM Raw_311_Data
	WHERE [status]='UNFUNDED'
	GROUP BY [description]
)

SELECT TOP 3 *
FROM unfunded_status
ORDER BY unfunded_claims DESC;



