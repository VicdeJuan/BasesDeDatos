use sakila;
/* Con LEFT JOIN, muestra las películas PG o PG-13 que tienen menos de tres copias en la
tienda 1. Incluye las que tienen cero copias en esa tienda, aunque tengan copias en la
otra.*/

WITH pelis_pg AS (select * from film where rating IN ('PG','PG-13')),
	inventory_tienda_1 AS (select * from inventory where store_id = 1)
SELECT film_id,title,rating,count(inventory_id) AS num_copias
FROM pelis_pg LEFT JOIN inventory_tienda_1 USING(film_id)
GROUP BY film_id
ORDER BY num_copias ASC, title ASC;

-- EQUIVALENTE
SELECT f.film_id,title,rating,count(inventory_id) AS num_copias
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id 
									AND f.rating IN ('PG','PG-13') -- se ha ignorado porque....
									AND i.store_id = 1
GROUP BY film_id
ORDER BY num_copias ASC, title ASC;

-- versión correcta
SELECT f.film_id,title,rating,count(inventory_id) AS num_copias
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id 
									AND i.store_id = 1
WHERE f.rating IN ('PG','PG-13')
GROUP BY film_id
ORDER BY num_copias ASC, title ASC;


-- subconsulta sin with

SELECT p.film_id,title,rating,count(inventory_id) AS num_copias
FROM 
	(select * from film where rating IN ('PG','PG-13')) AS p
		LEFT JOIN 
    (select * from inventory where store_id = 1) AS inventory_con_copias_solo_de_la_tienda_1_y_ninguna_mas
		ON p.film_id = inventory_con_copias_solo_de_la_tienda_1_y_ninguna_mas.film_id
GROUP BY film_id
ORDER BY num_copias ASC, title ASC;




