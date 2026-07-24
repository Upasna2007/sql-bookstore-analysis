-- =============================================================================
-- Week 4 SQL Assessment 
-- Name : Upasna Bhostekar
-- =============================================================================

-- let's use database  first
USE bookmart;

-- let's see how many data is in tables 
SELECT COUNT(*) FROM bookmart.authors ;
SELECT COUNT(*) FROM bookmart.books ;
SELECT COUNT(*) FROM bookmart.sales ;



-- ========================================================================================
-- Section A - Theory 
-- Choose the correct option (a, b, c, or d) for each question. Write only the letter.
-- ========================================================================================

-- A1. Answer : b 
-- A2. Answer : c  
-- A3. Answer : c  
-- A4. Answer : b   
-- A5. Answer : b   
-- A6. Answer : c   
-- A7. Answer : b  
-- A8. Answer : b  





-- ===================================================================================================
-- Section B - Output Prediction 
-- For each query below, describe what it returns. Give the row count and specific values where asked. 
-- ===================================================================================================

-- B1. How many rows does this query return? 
SELECT * FROM books b 
INNER JOIN authors a ON b.author_id = a.author_id; 

-- op : Row Count = 25
-- every book has exactly one author
-- So INNER JOIN gives all 25 books as output  

-- ========================================================================================

-- B2. How many rows does this query return? 
SELECT a.name FROM authors a 
LEFT JOIN books b ON a.author_id = b.author_id 
WHERE b.book_id IS NULL; 

-- op : Row Count = 0 
-- LEFT JOIN returns all authors
-- filters authors who don't have any matching books 
-- but in dataset, each author has atleast 1 book 

-- ========================================================================================

-- B3. How many rows does this self-join return, and who are they? 
SELECT a.name AS author, m.name AS mentor 
FROM authors a 
JOIN authors m ON a.mentor_id = m.author_id;

-- op : Row Count = 3
-- Here JOIN returns only authors who have mentor id 
-- so only 3 authors have mentor id in dataset 

-- ========================================================================================

-- B4. How many rows does this UNION return? 
SELECT name FROM authors WHERE country = 'India' 
UNION 
SELECT a.name FROM authors a 
JOIN books b ON a.author_id = b.author_id 
WHERE b.genre = 'Mythology'; 

-- op : Row Count = 5
-- This returns all authors who are Indian
-- And the authors who have atleast 1 mythology genre book 
-- UNION operator removes duplicate authors, so we got 5 authors here 

-- ========================================================================================

-- B5. What single value does this query return? 
SELECT COUNT(*) FROM books 
WHERE price > (SELECT AVG(price) FROM books); 

-- op : Row Count = 13
-- here inner query calculates avg price of books 
-- and the outer query counts books which has price greater than avg price of books 
-- So there are total 13 books with price > avg_price 

-- ========================================================================================

-- B6. How many rows does this query return? 
SELECT * FROM books b 
WHERE NOT EXISTS ( 
SELECT 1 FROM sales s WHERE s.book_id = b.book_id 
);

-- op : Row Count = 15
-- Here, we are finding books that never sold 
-- SELECT 1 checks whether each book row is matching with rows in sales table or not 
-- So there are total 15 books that are not included in sales table 

-- ========================================================================================

-- B7. What is the total_qty of the top-selling book (first row)? 
SELECT b.title, SUM(s.quantity) AS total_qty 
FROM sales s JOIN books b ON s.book_id = b.book_id 
GROUP BY b.book_id 
ORDER BY total_qty DESC 
LIMIT 1; 

-- op : Total quantity = 30 
-- It finds quantity of each book sold 
-- And returns quantity of top selling book 
-- Result : Atomic habits = 30 

-- ========================================================================================

-- B8. What does this query output for Business genre books? 
SELECT title, price, 
RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS rank_in_genre 
FROM books WHERE genre = 'Business'; 

-- op : Row Count = 4 
/*   Talking to Strangers	549.00	1
	 Outliers	            449.00	2
     Blink	                399.00	3
	 Rich Dad Poor Dad	    299.00	4     */ 
-- it finds buisness genre books
-- ranks them and show in descending order 






-- =======================================================================================================
-- Section C -  Applied SQL  
-- Write the actual SQL query for each question. Formatting counts - uppercase for keywords, align clauses 
-- on new lines for complex queries.  
-- =======================================================================================================


-- ===================================================================================================
-- C1 - Basic Joins (INNER, LEFT, aggregate) 
-- ===================================================================================================

-- C1. Write a query using INNER JOIN to display each book's title alongside its author's name.

SELECT 
     b.title,
     a.name 
FROM books b 
INNER JOIN authors a
     ON b.author_id = a.author_id ;

-- here we are displaying all book titles along with their authors 


-- ===================================================================================================
-- C2. Write a LEFT JOIN query listing every author's name and every book they've written. 
-- Authors with no books should still appear (once) with NULL for book columns. 

SELECT 
     a.name,
     b.title
FROM authors a 
LEFT JOIN books b
     ON a.author_id = b.author_id ;
     
-- it displays each author and book writte by them
-- if no book present then keeps title NULL 


-- ===================================================================================================
-- C3. Write a query to compute total revenue (sum of quantity × price) per genre. Sort by 
-- revenue descending. 

SELECT 
     b.genre,
     SUM(s.quantity * b.price) AS revenue 
FROM sales s
INNER JOIN books b
     ON s.book_id = b.book_id 
GROUP BY b.genre
ORDER BY revenue DESC ;

-- here we found revenue for each genre books
-- and sorted them in descending order
-- highest revenue = 10470 of genre = Self-Help 


-- ===================================================================================================
-- C4. Write a query to find the single city that has generated the most revenue. 

SELECT 
     s.city,
     SUM(s.quantity * b.price) AS revenue 
FROM sales s
INNER JOIN books b
	 ON s.book_id = b.book_id 
GROUP BY s.city
ORDER BY revenue DESC LIMIT 1 ; 

-- op : city= Bengaluru,  revenue= 17950.00
-- We found the city with the most high revenue 




-- ===================================================================================================
-- C2 - Extended Joins (RIGHT, FULL OUTER, SELF)
-- ===================================================================================================

-- C5. Write a RIGHT JOIN query showing every book (via RIGHT JOIN from authors) alongside its 
-- author. Explain briefly why the result count matches INNER JOIN here. 

SELECT 
     b.title,
     a.name
FROM authors a
RIGHT JOIN books b
     ON a.author_id = a.author_id ;
     
-- every book has a author, so INNER JOIN counts matching author for book
-- as well as every book has matching row in authors table 
-- so RIGHT JOIN don't include extra rows 


-- ===================================================================================================
-- C6. Write a FULL OUTER JOIN of authors and books using the UNION trick (since MySQL doesn't 
-- support FULL OUTER directly). 

SELECT 
     b.title,
     a.name
FROM authors a
LEFT JOIN books b
     ON a.author_id = b.author_id 

UNION

SELECT 
     b.title,
     a.name
FROM authors a 
RIGHT JOIN books b
     ON a.author_id = b.author_id ;
     
-- the UNION combines both RIGHT & LEFT JOIN
-- it shows all books and authors 
-- FULL OUTER JOIN is not possible in MySQL, so we used RIGHT, LEFT JOIN & UNION together 


-- ===================================================================================================
-- C7. Write a SELF JOIN query showing the name of every mentored author alongside their 
-- mentor's name. 

SELECT 
     a.name AS author,
     m.name AS mentor 
FROM authors a
JOIN authors m
	 ON a.mentor_id = m.author_id ;
     
-- this displays every author and their mentor using SELF JOIN 
-- using two copies of authors table as 'a' and 'm' 




-- ===================================================================================================
-- C3 - Set Operations (CROSS, UNION, anti-join) 
-- ===================================================================================================

-- C8. Write a CROSS JOIN query generating every possible combination of city and customer_type 
-- from the sales table (use SELECT DISTINCT subqueries).

SELECT 
     c.city,
     ct.customer_type
FROM (
	 SELECT DISTINCT city
     FROM sales 
) c

CROSS JOIN
(
     SELECT DISTINCT customer_type 
     FROM sales 
) ct ;

-- here CROSS JOIN generates all possible combinations of city and customer_type 
-- using SELECT DISTINCT subqueries we got all possible results 


-- ===================================================================================================
-- C9. Write a UNION query combining: (a) all Indian authors, (b) all authors born after 1970. 
-- Result should be deduplicated. 

SELECT name
FROM authors 
WHERE country= 'India'

UNION

SELECT name
FROM authors 
WHERE born_year > 1970 ;

-- here UNION combines all Indian authors and authors who born after 1970
-- and UNION removes all duplicates or repeated authors, so results are deduplicated 
     

-- ===================================================================================================
-- C10. Write an anti-join query using LEFT JOIN + IS NULL to find all books that have NEVER been sold. 

SELECT b.title
FROM books b
LEFT JOIN sales s
	 ON b.book_id = s.book_id 
WHERE s.sale_id IS NULL ;

-- we found all books that have never sold with LEFT JOIN
-- performed Anti-JOIN for non matching rows 






-- ===================================================================================================
-- C4 - Subqueries (scalar, IN, ANY/ALL, correlated) 
-- ===================================================================================================

-- C11. Write a scalar subquery to find all books priced above the overall average book price. 

SELECT 
     title,
     price 
FROM books 
WHERE price > (
     SELECT AVG(price) 
     FROM books 
) ;

-- here we are printing books whose price is greater than avg price of book 
-- used scalar subquery to compare each book's price with avg price 


-- ===================================================================================================
-- C12. Write a query using IN with a subquery to show all sales of books whose genre is either 
-- 'History' or 'Mythology'. 

SELECT 
     sale_id,
     book_id
FROM sales 
WHERE book_id IN (
	 SELECT book_id
     FROM books
     WHERE genre IN ('History', 'Mythology')
) ;

-- showing sales of history and mythology books using IN query 
     

-- ===================================================================================================
-- C13. Write a query using > ALL to find books priced higher than every single Fiction book. 

SELECT 
     title,
     price
FROM books
WHERE price >ALL  (
     SELECT price
     FROM books
     WHERE genre= 'Fiction'
) ;

-- here we found all books and prices
-- who has greater prices than all ficional books using >ALL operator 


-- ===================================================================================================
-- C14. Write a correlated subquery to find books priced above their genre's average price. 

SELECT
     b.title,
     b.genre,
     b.price
FROM books b
WHERE b.price > (
     SELECT AVG(b2.price)
     FROM books b2
     WHERE b2.genre = b.genre 
) ;

-- it finds books whose price are greater than their genre's average price
-- using correlated subquery
-- which helps to compare each row book price with abg price of its own genre





-- ===================================================================================================
-- C5 - EXISTS / NOT EXISTS 
-- ===================================================================================================

-- C15. Write an EXISTS query to find all authors who have written at least one book published 
-- after 2018. 

SELECT a.name
FROM authors a
WHERE EXISTS  (
     SELECT 1
     FROM books b
     WHERE b.author_id = a.author_id
     AND
     published_year > 2018
) ;

-- we found 4 authors who have atleast 1 book
-- and also published after 2018 using EXISTS 


-- ===================================================================================================
-- C16. Write a NOT EXISTS query to find all authors who have never written a book in the 
-- 'Business' genre. 

SELECT a.name
FROM authors a 
WHERE NOT EXISTS  (
     SELECT 1
     FROM books b
     WHERE b.author_id = a.author_id
     AND
     b.genre ='Business' 
) ;

-- here we found all authors who never written a book in Business genre
-- using the NOT EXISTS 


-- ===================================================================================================
-- C17. Write a query using IN with a subquery to find all sales made for books written by Indian 
-- authors.

SELECT *
FROM sales
WHERE book_id IN  (
     SELECT b.book_id
	 FROM books b
     INNER JOIN authors a 
		  ON b.author_id = a.author_id 
	 WHERE a.country = 'India'
) ;

-- so we are displaying all sales made by authors
-- who are Indian using IN subquery 






-- ===================================================================================================
-- C6 - Window Functions (PARTITION, ROW_NUMBER, LAG, running total) 
-- ===================================================================================================

-- C18. Write a query showing every book alongside its genre's average price (using AVG OVER 
-- PARTITION BY) - all 25 rows should appear. 

SELECT
     title,
     genre,
     price,
     AVG(price) OVER  (
		 PARTITION BY genre 
     ) AS genre_avg_price 
FROM books ;

-- we displayed average price of books with their respective genre 
-- using AVG() OVER PARTITION BY()


-- ===================================================================================================
-- C19. Write a query using ROW_NUMBER to find the top 2 highest-priced books in each genre. 

SELECT * FROM (
     SELECT
          title,
          genre,
          price,
          ROW_NUMBER() OVER (
               PARTITION BY genre
               ORDER BY price DESC 
          ) AS rank_of_book
	 FROM books 
) t
WHERE rank_of_book <= 2 ; 

-- we found top 2 highest_price books from each genre 
-- using ROW_NUMBER() and PARTITION BY 
-- <=N means Bottom N in ascending order 


-- ===================================================================================================
-- C20. Using LAG, write a query showing each sale of book_id 115 (Atomic Habits) alongside the 
-- quantity of the previous sale (sorted by sale_date). The first sale should show NULL for previous 
-- quantity. 

SELECT 
     sale_id,
     sale_date,
     quantity,
     LAG(quantity) OVER (
          ORDER BY sale_date 
     ) AS previous_quantity 
FROM sales
WHERE book_id = 115 ;

-- this shows every sale od book_id = 115 which is 'Atomic Habits' 
-- including the previous quantity of book
-- using the LAG() Window function 


-- ===================================================================================================
-- C21. Write a query using SUM() OVER (ORDER BY sale_date) to compute a running total of 
-- quantity across all sales.

SELECT 
     sale_id,
     sale_date,
     quantity,
     SUM(quantity) OVER  (
         ORDER BY sale_date
	 ) AS running_total
FROM sales ;

-- it finds running total quantity across all the sales 
-- using SUM() OVER (ORDER BY sale_date)






-- ===================================================================================================
-- C7 - CTEs & Synthesis
-- ===================================================================================================

-- C22. Rewrite this query using a CTE (WITH clause) for readability. Compute total quantity sold 
-- per book, then join to book details showing title and total. 

WITH total_book_sales AS  (
    
	SELECT
         book_id,
         SUM(quantity) AS total_quantity
	FROM sales
    GROUP BY book_id 
)
SELECT 
     b.title,
     tbs.total_quantity
FROM  books b 
INNER JOIN   total_book_sales tbs 
ON   b.book_id = tbs.book_id  ;

-- CTE finds the total quantity sold for each book
-- after that joins it with books table to display title & total quantity togther 
-- I found that Highest quantity sold = 30 of Atomic Habits
--          and  Lowest quantity sold = 1  of The Room on the Roof 


-- ===================================================================================================
-- C23. Write a multi-CTE query: first CTE computes revenue per genre, second CTE ranks genres 
-- by revenue using RANK(). Final SELECT shows genre, revenue, and rank. 


WITH genre_revenue AS  (
	SELECT 
		 b.genre,
         SUM(s.quantity * b.price) AS revenue
	FROM sales s 
    INNER JOIN books b 
	     ON s.book_id = b.book_id 
	GROUP BY b.genre
),

genre_rank AS  (
	SELECT
         genre,
         revenue,
		 RANK() OVER (
			 ORDER BY revenue DESC 
         ) AS revenue_rank 
	FROM genre_revenue 
)

SELECT 
     genre,
     revenue,
     revenue_rank
FROM genre_rank  ;

-- here we used multiple CTEs to calculate each genre's revenue 
-- and ranked them using RANK() function
-- then we displayed genre, revenue and rank also 


-- ===================================================================================================
-- C24. Write a comprehensive query: for each genre, show the top-selling book (by total quantity 
-- sold), its author's name, its total quantity, and the genre's total revenue. Use CTEs + window 
-- functions + joins. Sort by genre revenue descending. 

WITH book_sales AS  (
    SELECT 
         book_id,
         SUM(quantity) AS total_quantity
	FROM sales
    GROUP BY book_id 
),

ranked_books AS  (
    SELECT 
		b.book_id,
		b.title,
        b.genre,
        a.name AS author_name,
        bs.total_quantity,
		ROW_NUMBER() OVER (
            PARTITION BY b.genre
            ORDER BY bs.total_quantity DESC
        ) AS  rn 
	FROM books b
    INNER JOIN book_sales bs 
		ON b.book_id = bs.book_id 
	INNER JOIN authors a 
        ON b.author_id = a.author_id 
),

genre_revenue AS (
    SELECT 
        b.genre,
        SUM(s.quantity * b.price) AS revenue 
	FROM sales s
    INNER JOIN books b 
        ON s.book_id = b.book_id 
    GROUP BY b.genre
    
)

SELECT
     rb.genre,
     rb.title,
     rb.author_name,
     rb.total_quantity,
     gr.revenue
FROM  ranked_books rb
INNER JOIN  genre_revenue gr 
     ON   rb.genre = gr.genre
WHERE  rn = 1 
ORDER BY  gr.revenue DESC  ; 

-- here we used multiple CTEs and calculated
-- 1.total quantity sold for each book
-- 2.ranked books from each genre
-- 3.calculated total revenue of each genre 
-- 4.displayed the top selling books with their author, quantity and revenue 


-- =======================================   	THANK YOU...    =============================================================
-- ---------------------------------------  BY UPASNA BHOSTEKAR  ------------------------------------------------------------

