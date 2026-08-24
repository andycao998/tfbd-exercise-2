/*
EASY QUESTIONS (1-3)
*/
-- Question 1:
SELECT first_name, last_name, email
FROM customer
ORDER BY last_name;

-- Question 2:
SELECT name, unit_price
FROM track
WHERE unit_price > 0.99
ORDER BY unit_price DESC;

-- Question 3:
SELECT COUNT(*) AS num_tracks
FROM track;


/*
MEDIUM QUESTIONS (4-8)
*/
-- Question 4:
SELECT c.first_name || ' ' || c.last_name AS full_name, COUNT(i.customer_id) AS num_invoices 
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
GROUP BY i.customer_id, c.first_name, c.last_name
HAVING COUNT(i.customer_id) > 3
ORDER BY COUNT(i.customer_id) DESC;

-- Question 5:
SELECT t.name AS track_name, SUM(i.quantity) AS quantity_sold
FROM track t
JOIN invoice_line i ON t.track_id = i.track_id
GROUP BY i.quantity, t.name
ORDER BY SUM(i.quantity) DESC
LIMIT 5;

-- Question 6:
SELECT al.title AS album, ar.name AS artist, COUNT(t.album_id) AS num_tracks
FROM album al
JOIN artist ar ON al.artist_id = ar.artist_id
JOIN track t ON al.album_id = t.album_id
GROUP BY t.album_id, al.title, ar.name
ORDER BY COUNT(t.album_id) DESC;

-- Question 7:
SELECT c.first_name || ' ' || c.last_name AS customer_name, 
	   e.first_name || ' ' || e.last_name AS rep_name, 
	   c.country
FROM customer c
JOIN employee e ON c.support_rep_id = e.employee_id
WHERE c.country = e.country;

-- Question 8:
SELECT g.name AS genre_name, SUM(i.unit_price * i.quantity) AS revenue
FROM genre g
JOIN track t ON g.genre_id = t.genre_id
JOIN invoice_line i ON t.track_id = i.track_id
GROUP BY g.name, i.unit_price, i.quantity
ORDER BY revenue DESC;


/*
HARD QUESTIONS (9-12)
*/
-- Question 9:
SELECT DATE_PART('month', i.invoice_date) AS month_num, 
	   TO_CHAR(i.invoice_date, 'Month') AS month_name, 
	   SUM(il.unit_price * il.quantity) AS revenue
FROM invoice_line il
JOIN invoice i ON il.invoice_id = i.invoice_id
WHERE DATE_PART('year', i.invoice_date) = 2021
GROUP BY DATE_PART('month', i.invoice_date), 
	   	 TO_CHAR(i.invoice_date, 'Month'), 
		 il.unit_price, 
		 il.quantity;

-- Question 10:
SELECT DISTINCT c.first_name || ' ' || c.last_name AS full_name, c.email
FROM customer c
LEFT JOIN ( -- Left join to keep customers with no matching Rock invoice
	-- Subquery to get all of the invoices that include any Rock track and all of the customers listed for that invoice
	SELECT DISTINCT i.customer_id
    FROM invoice i
    JOIN invoice_line il ON i.invoice_id = il.invoice_id
    JOIN track t ON il.track_id = t.track_id
    JOIN genre g ON t.genre_id = g.genre_id
    WHERE g.name = 'Rock'
) AS rock_customers ON c.customer_id = rock_customers.customer_id
WHERE rock_customers.customer_id IS NULL;

-- Question 11:
SELECT ranking.country, ranking.full_name, ranking.total_spent
FROM (
	-- Subquery using ROW_NUMBER() window function to assign rankings to the country partitions based on spending
	SELECT spending.country,
		   spending.full_name,
		   ROW_NUMBER() OVER (PARTITION BY spending.country ORDER BY total_spent DESC) AS ranked,
		   spending.total_spent
	FROM (
		-- Subquery to first calculate total spending with SUM() in window function
		SELECT c.country, 
			   c.first_name || ' ' || c.last_name AS full_name,
			   SUM(il.unit_price * il.quantity) OVER (PARTITION BY c.customer_id) AS total_spent
		FROM customer c
		JOIN invoice i ON c.customer_id = i.customer_id
		JOIN invoice_line il ON i.invoice_id = il.invoice_id
	) AS spending
) AS ranking
WHERE ranking.ranked = 1;

-- Question 12:
SELECT t.track_id, t.name AS track_name, al.title AS album_title, ar.name AS artist
FROM track t
LEFT JOIN invoice_line il ON il.track_id = t.track_id
JOIN album al ON t.album_id = al.album_id
JOIN artist ar ON al.artist_id = ar.artist_id
WHERE il.track_id IS NULL;
