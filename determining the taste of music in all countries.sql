--Q1: WHO IS THE SENIOR MOST EMPLOYEE BASED ON JOB TITEL ?

select * from employee 
order by levels desc
limit 1

--Q2: Which countries have thebmost invoices?

select count(*) as number_of_invoices,billing_country from invoice
group by billing_country
order by number_of_invoices desc
limit 1

--Q3: what are the top 3 values of total invoices?

select total from invoice
order by total desc
limit 3

--Q4: Which city has the best customers? We would like to throw a promostional music festival in the city we made the 
--most money. Write a query that returns only city that has the higest sum of invoice totals.Return both the city name 
--and sum of all invoice totals.

select billing_city as city , sum(total) as sum_totals from invoice
group by city
order by sum_totals desc
limit 1

--Q5: Who is the best customer?The customer who has spent the most money will be declared as the best customer.
--Write a query that returns the person who has spent the most money.

select c.first_name,c.last_name, sum(i.total) as money_spent 
from invoice as i
join customer as c on c.customer_id = i.customer_id
group by c.first_name,c.last_name
order by money_spent desc
limit 1

--Q6: Write a query to return the email,first name,last name,& genre of all rock music listeners.Return your list ordered
--alphabetically by email starting with A.

select distinct c.email,c.first_name,c.last_name from customer as c
join invoice as inv on c.customer_id=inv.customer_id
join invoice_line as il on inv.invoice_id=il.invoice_id
where track_id in(select track_id  from track as ti
join genre as g on ti.genre_id=g.genre_id 
where g.name like 'Rock')
order by c.email;

--Q7: Let's invite the artists who have written the most rock music in our dataset. Write a query that returns the Artist 
--name and track count of the top 10 rock bands

select ar.artist_id,ar.name,count(ar.artist_id) as counts from artist as ar
join album as al on ar.artist_id=al.artist_id
join track as tr on al.album_id=tr.album_id
join genre as g on tr.genre_id=g.genre_id
where g.name like 'Rock'
group by ar.artist_id
order by counts desc
limit 10

--Q8: Return the songs name longer than the average song length. Return the name and milisecond for the each track.order  
--by the song length with the longest song listed first.


select name , milliseconds   from track 
where milliseconds > (select avg(milliseconds) as avr from track)
order by name desc;

--Q9: find how much acmount spent by each customer on artists? Write a querry to ruturn each customer name ,artist name 
--and total spent.

SELECT 
    c.First_Name || ' ' || c.Last_Name AS CustomerName,
    ar.Name AS ArtistName,
    SUM(il.Unit_Price * il.Quantity) AS TotalSpent
FROM Customer c
JOIN Invoice i ON c.Customer_Id = i.Customer_Id
JOIN Invoice_Line il ON i.Invoice_Id = il.Invoice_Id
JOIN Track t ON il.Track_Id = t.Track_Id
JOIN Album al ON t.Album_Id = al.Album_Id
JOIN Artist ar ON al.Artist_Id = ar.Artist_Id
GROUP BY c.Customer_Id, ar.Artist_Id
ORDER BY CustomerName, TotalSpent DESC;

--Q10: we want to find out the most popular music genre for each country.we determine the most populular genre as the 
--genre with the higest amount of purchases.for counrtries where the most number of purchases is shared return all 
--geners.

with x as (select  g.name as genre , c.country ,count(il.quantity) as total_purchase 
from genre as g
join track as tr on tr.genre_id=g.genre_id
join invoice_line as il on tr.track_id=il.track_id
join invoice as i on il.invoice_id=i.invoice_id
join customer as c on i.customer_id=c.customer_id
group by 1,2
order by 2,3 desc),
y as(select *,row_number() over(partition by x.country order by x.total_purchase desc) as rankno
from x
group by x.genre,x.country,3 )
select y.genre,y.country,y.total_purchase from y
where rankno =1

--Q11: Write a query that determines the customer that has spent the most on music for each country.Write a query that
--returns the country along with the top customers and how much they spent. For countries where the top amount 
--spent is shared, Provide all customers who spent this amount.

with x as (select c.first_name ,  c.last_name  , c.country , sum(i.total) as total_by_person from invoice as i
join customer as c on c.customer_id=i.customer_id
group by 1,2,3
order by 4 desc),
y as (select *,row_number() over(partition by x.country order by x.total_by_person desc) as rankno 
from x
group by 1,2,3,4)
select * from y
where rankno=1
 
