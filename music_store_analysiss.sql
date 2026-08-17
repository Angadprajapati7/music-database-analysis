
select * from employee
--Q1: who is the senior most employee based on job title?
select *
from employee as e
order by levels desc
limit 1

--Q2 which country have the most invoices?
select count(*) as c, billing_country 
from invoice
group by billing_country
order by c desc

--Q3 what are the 3 top values of invoices
select total 
from invoice
order by total desc
limit 3

--Q4 which city has the best customer? we would like to throw a promotional music in the city we made the most money
--write a query that retuurns one city that has the highest sum of invoices total.return both the city namme and sum of tootal invoice
select sum(total) as total_invoice,billing_city as city_name
from invoice
group by city_name
order by total_invoice desc
limit 1

select * from invoice
--Q5 who is the best customer? the customer wo has spent more money will be declare the best customer
--write a query that return the person who has spent more money 
select c.customer_id, c.first_name,c.last_name,sum(i.total) as total
from customer c
join invoice i
on c.customer_id=i.customer_id
group by c.customer_id
order by total desc
limit 1

--set 2
--Q1 write a query that return the emal,first name,last name, & genre off all rock music listeners
--return your list ordered alphabetically by email starting with A
select distinct email,first_name, last_name
from customer
join invoice on customer.customer_id=invoice.customer_id
join invoice_line on invoice.invoice_id=invoice_line.invoice_id
where track_id in(
select track_id from track
join genre on track.genre_id=genre.genre_id
where genre.name like 'Rock'
)
order by email

--Q2 let's invite the artists who have written the rock music in our dataset.
--write a query that returns the artist name and total track count of the toop 10 rocks bounds
select a.artist_id,a.name,count(a.artist_id) as number_of_songs
from track t
join album ab on ab.album_id=t.album_id
join artist a on a.artist_id=ab.artist_id
join genre g on g.genre_id=t.genre_id
where g.name like 'Rock'
group by a.artist_id
order by number_of_songs desc
limit 10;


--Q3  return all the track names that have a song lentgh longer than the average song length
--return the name and milliseconds for eack track
--order by song length with the longest songs listed first

select name ,milliseconds
from track 
where milliseconds >(select avg(milliseconds)
                     from track
					 )
order by milliseconds desc


--SET 3 ADVANCE

--Q1 find how much amount spent by each customer on artist?
--write a query to returrn customer name, artist name and total spent
--Soln:- total spent =quantity * unitprice

with best_selling_artist AS(
select artist.artist_id as artist_id, artist.name as artist_name,
sum( invoice_line.unit_price*invoice_line.quantity) as total_sales
from invoice_line
join track on track.track_id=invoice_line.track_id
join album on album.album_id=track.album_id
join artist on artist.artist_id=album.artist_id
group by 1
order by  3 desc
limit 1
)
select c.customer_id, c.first_name, c.last_name,bsa.artist_name,
sum(il.unit_price*il.quantity) as amount_spent
from invoice as i 
join customer c on c.customer_id=i.customer_id
join invoice_line il on il.invoice_id=i.invoice_id
join track t on t.track_id=il.track_id
join album alb on alb.album_id=t.album_id
join best_selling_artist bsa on bsa.artist_id=alb.artist_id
group by 1,2,3,4
order by 5 desc


--Q2:: we want to find out the most popular music genre for each counntry,
--(we determine the most popular genre as the genre with the highest amount of purchases)
with popular_genre as(
select count(invoice_line.quantity) as purchases,customer.country,genre.name,
genre.genre_id,
ROW_NUMBER() OVER(PARTITION BY customer.country ORDER BY COUNT(invoice_line.quantity) DESC) AS RowNo
--ROW_NUMBER() SABHI COUNTRY SE 1 HI SABSE HIGHEST VALUE DEGA 
From invoice_line
join invoice on invoice.invoice_id=invoice_line.invoice_id
join customer on customer.customer_id=invoice.customer_id
join track on track.track_id=invoice_line.track_id
join genre on genre.genre_id=track.genre_id
group by 2,3,4
order by 2 asc, 1 desc
)
select * from popular_genre where RowNo <=1

--Q3:: Write a query that determines the customer that has spent the most on music for each country,
--write a query that returns the country along with the top customer and how they spent,
-- for country where the top amount spent is shared, provide all customers who spent this amount

with recursive 
     customer_with_country as(
select customer.customer_id,first_name,last_name,billing_country,sum(total) as total_spending
from invoice
join customer on customer.customer_id=invoice.customer_id
group by 1,2,3,4
order by 1,5 desc),

 country_max_spending AS(
select billing_country,max(total_spending) as max_spending
from customer_with_country
group by billing_country
 )

 select cc.billing_country,cc.total_spending,cc.first_name,cc.last_name,cc.customer_id
 from customer_with_country cc
 join country_max_spending ms
 on cc.billing_country=ms.billing_country
 where cc.total_spending=ms.max_spending
 order by 1;
	

