/* Obtén los actores que hayan participado en al menos una película alquilada 30 veces o
más en total. Cuenta cada rental_id una vez, en cualquier tienda y tanto si está devuelto
como si no. Muestra actor_id, first_name y last_name, una sola vez por actor aunque
varias de sus películas cumplan la condición. Las películas sin alquileres no cumplen.
Ordena por last_name, first_name y actor_id.
*/

SELECT film_id
FROM inventory JOIN rental USING(inventory_id)
GROUP BY film_id
HAVING count(rental_id) > 30;


SELECT DISTINCT actor_id, first_name, last_name
FROM actor JOIN film_actor USING(actor_id)
WHERE film_id IN (SELECT film_id
					FROM inventory JOIN rental USING(inventory_id)
					GROUP BY film_id
					HAVING count(rental_id) >= 30)
ORDER BY last_name, first_name, actor_id;

/* Obtén las copias físicas de películas en cuyo reparto participe al menos un actor cuya
filmografía tenga una duración media estrictamente superior a 130 minutos. 
Para calcular la media de un actor, cuenta cada uno de sus títulos una vez, aunque no tenga
copias ni alquileres, e ignora duraciones nulas; un actor sin duración conocida no cumple.
Muestra inventory_id, film_id y store_id, una fila por copia, aunque varios actores del
título cumplan la condición. Incluye las copias nunca alquiladas. Ordena por film_id,
store_id e inventory_id.
*/

-- Paso 1: Calculamos la filmografía de cada actor, sacando, para cada actor, cuál es la duración media que tienen sus películas. 
SELECT actor_id, avg(length) AS duracion_media_de_sus_pelis
FROM film_actor JOIN film USING(film_id)
GROUP BY actor_id
HAVING avg(length) > 130;

-- Paso 2: No quiero que aparezca la duración porque quiero el listado de IDs de actores para luego meterlo en un IN.
SELECT actor_id
FROM film_actor JOIN film USING(film_id)
GROUP BY actor_id
HAVING avg(length) > 130;

-- Paso 3: Vamos a la consulta completa. 
SELECT distinct inventory_id, film_id, store_id
FROM inventory JOIN film USING(film_id)
	JOIN film_actor USING(film_id)
WHERE actor_id IN (SELECT actor_id
						FROM film_actor JOIN film USING(film_id)
						GROUP BY actor_id
						HAVING avg(length) > 130)
ORDER BY film_id,store_id,inventory_id;

/*Para cada clasificación por edades (rating) presente en el catálogo, muestra rating,
minimo_actores, maximo_actores y numero_peliculas. Los dos primeros valores son el
menor y el mayor número de actores distintos en el reparto de una película de esa
clasificación; el último es su número de títulos. Cada película cuenta una vez, tenga o
no inventario o alquileres; las películas sin reparto tienen cero actores. Si hay películas
con rating nulo, reúne esas películas en una fila propia. No muestres clasificaciones sin
películas. Ordena primero la fila de valor nulo si existe y después las clasificaciones en el
orden de Sakila: G, PG, PG-13, R y NC-17.*/

SELECT rating, count(film_id)
FROM film
GROUP BY rating;

-- numero de actores por película
WITH num_actores_por_peli_en_rating AS (
	SELECT film_id,rating,count(actor_id) AS num_actores
	FROM film_actor RIGHT JOIN film USING(film_id)
    GROUP BY film_id)
SELECT film.rating, count(film_id), min(num_actores),max(num_actores)
FROM film LEFT JOIN num_actores_por_peli_en_rating USING(film_id)
GROUP BY rating;


SELECT film_id,rating,count(actor_id) AS num_actores
	FROM film_actor RIGHT JOIN film USING(film_id)
    WHERE rating='G'
    GROUP BY film_id
    HAVING num_actores = 0;



