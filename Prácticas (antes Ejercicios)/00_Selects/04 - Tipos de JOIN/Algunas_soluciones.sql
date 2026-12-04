USE sakila;
/* Con dos LEFT JOIN, muestra las películas PG-13 de al menos 90 minutos cuyas copias de
la tienda 1 sumaron menos de cinco alquileres en mayo de 2005. Incluye las películas
con cero alquileres, también si tienen cero copias en esa tienda. Cuenta cada copia de
la tienda 1 una sola vez, se haya alquilado o no en mayo. */

-- [x] muestra las películas PG-13 -> film.rating LIKE 'PG-13' 
-- [x] al menos 90 minutos -> film.length >= 90
-- [x] cuyas copias de la tienda 1 -> inventory.store_id = 1
-- [x] en mayo de 2005 -> MONTH(rental_date) = 05 AND YEAR(rental_date) = 2005

-- [x] menos de 5 alquileres -> COUNT(rental_id) < 5 -> HAVING

-- [x] cero alquileres

SELECT f.film_id, count(inventory_id)
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 1
WHERE f.rating LIKE 'PG-13' AND f.length >= 90
GROUP BY film_id; -- 161 RESULTADOS -> 125 CON COPIAS EN LA 1, LAS 7 SIN COPIAS Y 29 CON COPIAS solo EN LA TIENDA 2.

SELECT f.film_id, count(inventory_id)
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id 
WHERE f.rating LIKE 'PG-13' AND f.length >= 90 AND (store_id = 1  OR store_id IS NULL)
GROUP BY film_id; -- 132 RESULTADOS -> 125 CON COPIAS EN LA 1 Y 7 SIN COPIAS

SELECT f.film_id, count(inventory_id)
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id 
WHERE f.rating LIKE 'PG-13' AND f.length >= 90 AND store_id = 1
GROUP BY film_id; -- 125 RESULTADOS

-- ELEGIMOS LA 1ª:

SELECT f.film_id, count(inventory_id)
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 1
WHERE f.rating LIKE 'PG-13' AND f.length >= 90
GROUP BY film_id; -- 161 RESULTADOS -> 125 CON COPIAS EN LA 1, LAS 7 SIN COPIAS Y 29 CON COPIAS solo EN LA TIENDA 2.

-- necesitamos rental

SELECT f.film_id, count(i.inventory_id), count(distinct i.inventory_id), count(rental_id), count(distinct rental_id)
FROM film f 
	LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 1
    LEFT JOIN rental r ON i.inventory_id = r.inventory_id AND MONTH(rental_date) = 05 AND YEAR(rental_date) = 2005 
    -- la fecha va aquí porque lo dice el enunciado "alquiladas o no en mayo". Si lo pongo en where, desaparecerán.
WHERE f.rating LIKE 'PG-13' AND f.length >= 90
GROUP BY film_id
HAVING  COUNT(rental_id) < 5; -- 161 RESULTADOS -> 125 CON COPIAS EN LA 1, LAS 7 SIN COPIAS Y 29 CON COPIAS solo EN LA TIENDA 2.

-- AHORA YA, CON TODO LISTO, REHAGO EL SELECT CON LO QUE IMPORTA
-- Y EL ORDER

SELECT f.film_id, title, count(distinct i.inventory_id) AS num_ejemplares, count(rental_id) as num_alquileres
FROM film f 
	LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 1
    LEFT JOIN rental r ON i.inventory_id = r.inventory_id AND MONTH(rental_date) = 05 AND YEAR(rental_date) = 2005 
    -- la fecha va aquí porque lo dice el enunciado "alquiladas o no en mayo". Si lo pongo en where, desaparecerán.
WHERE f.rating LIKE 'PG-13' AND f.length >= 90
GROUP BY film_id
HAVING  COUNT(rental_id) < 5
ORDER BY num_alquileres ASC, title ASC; -- 161 RESULTADOS -> 125 CON COPIAS EN LA 1, LAS 7 SIN COPIAS Y 29 CON COPIAS solo EN LA TIENDA 2.

/*Usa tres LEFT JOIN para enlazar film, inventory, rental y payment.
Muestra las películas de clasificación R que duran al menos 120 minutos y cuyas copias
de la tienda 2 se alquilaron menos de tres veces en mayo de 2005. Incluye las películas
con cero alquileres, incluso si no tienen copias en esa tienda.
Cuenta cada alquiler una sola vez, con independencia de sus pagos (DISTINCT A RENTAL_ID). 

Para esos alquileres,cuenta y suma únicamente los pagos de importe igual o superior a 4,00. 

Si no hay pagos que cumplan ese mínimo, muestra cero en el recuento y en la suma -> FILTRO EN EL ON.

*/

-- películas de clasificación R  -> film.rating = 'R'
-- al menos 120 minutos -> film.length >= 120
-- inventory.store_id = 2
-- rental_date LIKE '2005-05-%'
-- menos de 3 veces -> HAVING COUNT(rental_id) < 3
-- cero alquieleres.

SELECT f.film_id,count(distinct r.rental_id), SUM(amount) 
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 2
	LEFT JOIN rental r ON i.inventory_id = r.inventory_id AND rental_date LIKE '2005-05-%'
    LEFT JOIN payment p ON p.rental_id = r.rental_id AND amount >= 4
WHERE f.length >= 120 AND f.rating = 'R' 
GROUP BY f.film_id
HAVING count(distinct r.rental_id) < 3;
 
-- ¿De dónde salen los nulos?

-- Por ejemplo:
SELECT f.film_id, i.inventory_id,r.rental_id,amount
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 2
	LEFT JOIN rental r ON i.inventory_id = r.inventory_id AND rental_date LIKE '2005-05-%'
    LEFT JOIN payment p ON p.rental_id = r.rental_id AND amount >= 4
WHERE f.length >= 120 AND f.rating = 'R' 
AND f.film_id = 40;
 
 
-- conclusión: hay que conseguir que ese SUM me de un 0 en lugar de un NULL.
SELECT f.film_id,count(distinct r.rental_id), IFNULL(SUM(amount) , 0)
FROM film f LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 2
	LEFT JOIN rental r ON i.inventory_id = r.inventory_id AND rental_date LIKE '2005-05-%'
    LEFT JOIN payment p ON p.rental_id = r.rental_id AND amount >= 4
WHERE f.length >= 120 AND f.rating = 'R' 
GROUP BY f.film_id
HAVING count(distinct r.rental_id) < 3;
 


/*lo mismo en subconsultas*/
WITH pelis_qmi AS		(SELECT * FROM film where film.length >= 120 AND film.rating = 'R'),
inventries_qmi AS 		(SELECT * FROM inventory where store_id = 2),
rental_qmi AS 			(select * from rental where rental_date LIKE '2005-05-%'),
payment_qmi AS 			(select * from payment where amount >=4)
SELECT film_id,count(rental_id) AS num_alquileres ,count(distinct rental_id) as num_alquileres,ifnull(sum(amount),0)
FROM pelis_qmi LEFT JOIN inventries_qmi USING(film_id)
		LEFT JOIN rental_qmi USING(inventory_id) 
		LEFT JOIN payment_qmi USING(rental_id)
GROUP BY film_id
HAVING num_alquileres < 3
ORDER BY num_alquileres DESC, film_id ASC;
	


-- 27: OJO PIOJO: ejercicio chulo para practicar.
WITH consulta_25 AS (
		SELECT f.film_id, title, i.inventory_id,rental_id
		FROM film f 
			LEFT JOIN inventory i ON f.film_id = i.film_id AND store_id = 1
			LEFT JOIN rental r ON i.inventory_id = r.inventory_id AND MONTH(rental_date) = 05 AND YEAR(rental_date) = 2005 
			-- la fecha va aquí porque lo dice el enunciado "alquiladas o no en mayo". Si lo pongo en where, desaparecerán.
		WHERE f.rating LIKE 'PG-13' AND f.length >= 90

		ORDER BY num_alquileres ASC, title ASC)
SELECT * FROM 
consulta_25 JOIN payment USING(rental_id) 
		GROUP BY film_id
		HAVING  COUNT(rental_id) < 5; 

