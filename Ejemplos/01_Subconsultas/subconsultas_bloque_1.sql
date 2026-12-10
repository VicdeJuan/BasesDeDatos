use sakila;
-- Bloque 1 de subconsultas

/*Obtén las películas que pertenezcan al menos a una categoría con 65 o más películas
distintas en el catálogo, tengan o no copias y alquileres. Muestra film_id, title y length.
Cada película debe aparecer una sola vez, aunque pertenezca a varias categorías que
cumplan la condición. No cuentes películas sin categoría para decidir qué categorías
cumplen. Ordena por title y, en caso de empate, por film_id.*/

-- 1) Categorías con más de 65 pelis

SELECT category_id
FROM film_category 
GROUP BY category_id
HAVING  count(distinct film_id) >= 65;

-- Ahora construyo la consulta grande.
SELECT 
    film_id, title, length
FROM
    film
		JOIN
	film_category USING(film_id)
WHERE
    category_id IN (SELECT 
            category_id
        FROM
            film_category
        GROUP BY category_id
        HAVING COUNT(DISTINCT film_id) >= 65)
ORDER BY title, film_id;


/*Obtén el detalle de todos los pagos de los clientes cuyo importe total pagado 
sea estrictamente superior a 180. La suma incluye todos sus pagos, 
incluso los que no estén vinculados a un alquiler. 
Muestra payment_id, customer_id, payment_date y amount, con una fila por pago. 
Los clientes sin pagos no aportan filas. Ordena por customer_id, payment_date
y payment_id*/

-- Clientes manirrotos:
SELECT customer_id
FROM payment 
GROUP BY customer_id
HAVING sum(amount) > 180;

SELECT 
    payment_id, customer_id, payment_date, amount
FROM
    payment
WHERE
    customer_id IN (SELECT 
            customer_id
        FROM
            payment
        GROUP BY customer_id
        HAVING SUM(amount) > 180)
order by customer_id, payment_date, payment_id;


/*3 Construye la distribución de clientes según su número de alquileres: muestra numero_alquileres y numero_clientes. 
Debe haber una fila por cada cantidad de alquileres que tenga al menos un cliente. 
Incluye a todos los clientes registrados, asignando
cero a quienes no tengan alquileres. Cada alquiler se cuenta una vez, esté devuelto o
pendiente. Ordena por numero_alquileres ascendente.
*/

SELECT customer_id, count(rental_id) AS num_alquileres
	FROM rental
	GROUP BY customer_id;
    
SELECT num_alquileres, count(customer_id)
FROM 
	(SELECT customer_id, count(rental_id) AS num_alquileres
	FROM rental
	GROUP BY customer_id) AS num_alquileres_por_clientes
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;

WITH num_alquileres_por_clientes AS 
	(SELECT customer_id, count(rental_id) AS num_alquileres
	FROM rental
	GROUP BY customer_id)
SELECT  num_alquileres, count(customer_id)
FROM num_alquileres_por_clientes
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;


/*Para cada tienda registrada, muestra store_id, total_pagado_clientes y numero_copias.
total_pagado_clientes es la suma de todos los pagos de los clientes asignados a esa
tienda mediante customer.store_id, aunque el alquiler corresponda a otra tienda o
payment.rental_id sea nulo. 


numero_copias es el número de ejemplares físicos en el inventario de esa tienda, contando cada inventory_id una sola vez, haya sido alquilado o no. 
Incluye las tiendas sin clientes, sin pagos o sin inventario, con cero en la magnitud correspondiente. 
Debe haber una fila por tienda, ordenada por store_id*/


SELECT c.store_id, SUM(p.amount) AS total_pagado_clientes
FROM customer c JOIN payment p USING (customer_id)
GROUP BY c.store_id;

-- "aunque el alquiler corresponda a otra tienda o payment.rental_id sea nulo" Esto lo estoy teniendo en cuenta en el momento 
-- en el que no meto ninguna información de rental en esta consulta. Como solo uso `justo many payments`, 
-- no necesito tener ningún `outer join` ni nada por el estilo porque ya estoy ignorando el resto de condiciones. 

/*numero_copias es el número de ejemplares físicos en el inventario de esa tienda, contando cada inventory_id una sola vez, haya sido alquilado o no. 
Incluye las tiendas sin clientes, sin pagos o sin inventario, con cero en la magnitud correspondiente. 
Debe haber una fila por tienda, ordenada por store_id*/
SELECT store_id, count(distinct inventory_id)
FROM inventory
GROUP BY store_id;

-- solución 1:
WITH pagos AS (SELECT c.store_id, SUM(p.amount) AS total_pagado_clientes
	FROM customer c JOIN payment p USING (customer_id)
	GROUP BY c.store_id),
copias AS (SELECT store_id, count(distinct inventory_id) AS numero_copias
	FROM inventory
	GROUP BY store_id)
SELECT *
FROM pagos JOIN copias USING(store_id);


-- Solución 2:
SELECT * 
FROM  
		(SELECT c.store_id, SUM(p.amount) AS total_pagado_clientes
		FROM customer c JOIN payment p USING (customer_id)
		GROUP BY c.store_id) AS pagos 
	JOIN 
		(SELECT store_id, count(distinct inventory_id) AS numero_copias
		FROM inventory
		GROUP BY store_id) AS copias
USING (store_id);

-- Problema de Víctor

SELECT c.store_id, SUM(p.amount) AS total_pagado_clientes,count(distinct inventory_id) AS numero_copias
FROM customer c JOIN payment p USING (customer_id)
	JOIN rental USING(rental_id)
    JOIN inventory USING(inventory_id)
GROUP BY c.store_id;

SELECT count(*) FROM inventory;


SELECT i.store_id, SUM(p.amount) AS total_pagado_clientes,count(distinct inventory_id) AS numero_copias
FROM customer c JOIN payment p USING (customer_id)
	RIGHT JOIN rental USING(rental_id)
    RIGHT JOIN inventory i USING(inventory_id)
GROUP BY i.store_id;

SELECT i.store_id as inv_str_id,c.store_id as cust_str_id, SUM(p.amount) AS total_pagado_clientes,count(distinct inventory_id) AS numero_copias
FROM customer c JOIN payment p USING (customer_id)
	RIGHT JOIN rental USING(rental_id)
    RIGHT JOIN inventory i USING(inventory_id)
GROUP BY i.store_id,c.store_id;

-- otra no solución:

SELECT c.store_id, SUM(p.amount) AS total_pagado_clientes,count(distinct inventory_id) AS numero_copias
FROM customer c JOIN payment p USING (customer_id)
	JOIN store USING(store_id)
    JOIN inventory USING(store_id)
GROUP BY c.store_id;

--  #5:
/*Obtén las películas cuya duración sea estrictamente superior a la duración media del
catálogo completo. Muestra film_id, title y length, una vez por película, incluyendo
las que no tengan inventario ni alquileres. Para calcular la media ignora las duraciones
nulas y exclúyelas también del resultado; si no hay ninguna duración conocida, no debe
aparecer ninguna película. Ordena por length descendente y film_id ascendente*/
SELECT film_id,title,length
FROM film 
WHERE length > (SELECT AVG(length) FROM film)
ORDER BY length DESC, film_id ASC;

/* #6:Obtén los clientes cuyo importe total pagado sea estrictamente superior al importe
medio pagado por cliente registrado. 
Para esa referencia, reparte la suma de todos los pagos entre todos los clientes registrados, incluidos los que no tienen pagos. 
Incluye en las sumas los pagos sin alquiler asociado. 

Muestra customer_id, first_name, last_name y total_pagado; 
asigna total cero a los clientes sin pagos. Si no hay clientes, el resultado estará vacío. 
No redondees antes de comparar. 
Ordena por total_pagado descendente y customer_id ascendente.
*/

-- IMPORTE MEDIO PAGADO
SELECT AVG(amount) FROM payment; -- Incorrecto. 

SELECT 
	(SELECT SUM(amount) FROM payment)  -- Incluye en las sumas los pagos sin alquiler asociado. 
		/ 
	(SELECT COUNT(customer_id) FROM customer); --  incluidos los que no tienen pagos. 


-- consulta grande
SELECT  customer_id, first_name, last_name, SUM(amount) AS total_pagado
FROM customer JOIN payment USING(customer_id)
GROUP BY customer_id 
HAVING SUM(amount) > (SELECT SUM(amount) FROM payment) / (SELECT COUNT(customer_id) FROM customer)
ORDER BY total_pagado DESC, customer_id ASC;
   

/*Obtén las películas cuyo replacement_cost sea estrictamente superior al coste medio de
reposición de las películas con su misma clasificación por edades (rating). 

La película examinada participa también en su grupo de referencia. 
Incluye películas sin copias ni alquileres. 
Excluye del resultado las películas con rating o replacement_cost nulo; 
ignora los costes nulos al calcular cada media. 

Muestra film_id, title, rating y replacement_cost, una vez por película. 
Ordena por rating, replacement_cost descendente y film_id.*/
SELECT rating, AVG(replacement_cost) 
FROM film
GROUP BY rating;

SELECT film_id, title, rating, replacement_cost
FROM film AS fuera
WHERE replacement_cost > (SELECT AVG(replacement_cost) FROM film AS dentro WHERE fuera.rating=dentro.rating)
ORDER BY rating, replacement_cost DESC, film_id;

-- otra solucion
 WITH media_por_rating AS (SELECT rating, AVG(replacement_cost) AS media_subq
	FROM film
	GROUP BY rating)
SELECT film_id, title, rating, replacement_cost,media_por_rating.media_subq
FROM film JOIN media_por_rating USING(rating) -- ojo piojo.
WHERE replacement_cost > media_por_rating.media_subq
ORDER BY rating, replacement_cost DESC, film_id;

 -- soluciones de victor a la 4:


SELECT 
    store_id,
    (SELECT 
            SUM(amount)
        FROM
            payment) AS total_pagado_clientes,
    (SELECT 
            COUNT(DISTINCT inventory_id)
        FROM
            inventory) AS num_copias
FROM
    customer
GROUP BY store_id;
            
  -- Entonces lo que hemos hecho respecto de la solución inicial de Víctor es añadirle una condición a cada subconsulta para que el resultado de la subconsulta esté condicionado a la fila de la consulta principal que estamos resolviendo.      
SELECT 
    fuera.store_id,
    (SELECT 
            SUM(amount)
        FROM
            payment
				join 
			customer as dentro using(customer_id)
		where dentro.store_id = fuera.store_id) AS total_pagado_clientes,
    (SELECT 
            COUNT(DISTINCT inventory_id)
        FROM
            inventory
		where store_id = fuera.store_id) AS num_copias
FROM
    customer as fuera
GROUP BY store_id;

SELECT 
    fuera.store_id,
    (SELECT 
            SUM(amount)
        FROM
            payment
				join 
			customer as dentro using(customer_id)
		where fuera.store_id = dentro.store_id ) AS total_pagado_clientes,
    (SELECT 
            COUNT(DISTINCT inventory_id)
        FROM
            inventory) AS num_copias
FROM
    customer as fuera
GROUP BY store_id;



-- Segunda solución
with subconsulta as(
	select store_id, sum(amount) as total_pagado_clientes
	from payment p
	right join customer c on p.customer_id = c.customer_id
	group by store_id
)
select s.store_id, total_pagado_clientes, count(inventory_id) as num_copias
from rental r join subconsulta s on r.rental_id = s.rental_id
group by s.store_id;

-- Ejecuto primero la subconsulta pequeña para luego ver cómo integrarla. 
select store_id, sum(amount) as total_pagado_clientes
	from payment p
	right join customer c on p.customer_id = c.customer_id
	group by store_id;

-- Ejecuto todo. 
with subconsulta as(
	select store_id, sum(amount) as total_pagado_clientes
	from payment p
	right join customer c on p.customer_id = c.customer_id
	group by store_id
)
select s.store_id, total_pagado_clientes, count(inventory_id) as num_copias
from subconsulta s join inventory using(store_id)
group by s.store_id;

-- Esta solución es mejor que la que planteé yo porque me resulta más fácil de entender. 
-- Y sí que mantiene que el store ID que se utiliza es el de customer porque al utilizarlo en la subconsulta 
-- Al después hacer join con inventory, ¿cuál es store ID? En realidad el store ID que estoy utilizando para el resultado es el de la agrupación, 
-- que es el de custom, que es el que pide el usuario. 

select * from rental;


/**Obtén los clientes cuyo importe total pagado sea estrictamente superior al total pagado por cada uno de los demás clientes asignados a su misma tienda mediante
customer.store_id. Cuenta todos los pagos del cliente, incluidos los que carezcan de
alquiler asociado, y asigna total cero a los clientes sin pagos. Si dos o más clientes empatan en el mayor total de una tienda, no muestres ninguno de ellos. Una tienda con un
único cliente lo selecciona, aunque no tenga pagos; una tienda sin clientes no aporta
filas. Muestra store_id, customer_id, first_name, last_name y total_pagado, una vez por
cliente, ordenados por store_id y customer_id.
*/

-- Hoy que estoy un poco espeso, voy a coger el enunciado y voy a ir añadiéndole las palabras de las pistas que vamos viendo. 

/**
Obtén los clientes cuyo importe total pagado (sum(amount) sea estrictamente superior al total pagado ( having(sum(amount) > ????) 
por cada uno de los demás clientes (esto igual es chungo) asignados a su misma tienda mediante customer.store_id. 

(Tal vez sea correlacionada Para cada fila del customer que yo tengo, el cálculo que meten en el Havi para comparar depende del valor del store ID de la fila en la que estoy. Entonces yo necesito que esa subconsulta que yo meto dentro del Having utilice dos valores distintos o tres valores distintos según la fila en la que esté y utilice el store ID 1 o el 2 según la fila en la que estoy trabajando. 

Cuenta todos los pagos del cliente, incluidos los que carezcan de alquiler asociado (así que no hay que meter rental), 
y asigna total cero a los clientes sin pagos (outer join de customer para que salgan todos los customer)

LO IGNORO DE MOMENTO: Si dos o más clientes empatan en el mayor total de una tienda, no muestres ninguno de ellos.  (Whaaaaaat)

Una tienda con un único cliente lo selecciona, aunque no tenga pagos; 
una tienda sin clientes no aporta filas.

Muestra store_id, customer_id, first_name, last_name y total_pagado, una vez por cliente, ordenados por store_id y customer_id.
*/

-- Paso 1: ¿Cuánto ha pagado cada cliente? 
SELECT store_id, customer_id, first_name, last_name, sum(amount)
from customer c join payment p using(customer_id)
group by c.customer_id;


-- Paso 2: HAVING
SELECT store_id, customer_id, first_name, last_name, sum(amount)
from customer cfuera join payment p using(customer_id)
group by cfuera.customer_id
HAVING sum(amount) 
			< 
		(SELECT sum(amount) FROM payment join customer cdentro using(customer_id) where cdentro.store_id = cfuera.store_id); -- al total pagado por cada uno de los demás clientes de esa tienda
-- Cada fila de la consulta me va a necesitar un valor diferente en la comparativa de clave. 
-- Esa diferencia depende del campo `store_id` de la fila en la que estoy. 


-- Paso 3: Falta lo de excluir al customer en el cálculo del total pagado en esa tienda. 
-- Cada uno de los demás clientes significa que el cliente en el que estás, no hay que tenerlo en cuenta. 
-- Para no tenerlo en cuenta, es decir, para excluir algo, tengo que filtrar en el (probablmente) where. 
SELECT store_id, customer_id, first_name, last_name, sum(amount)
from customer cfuera join payment p using(customer_id)
group by cfuera.customer_id
HAVING sum(amount) 
			< 
		(SELECT sum(amount) 
        FROM payment 
			JOIN customer cdentro 
            using(customer_id) 
		WHERE cdentro.store_id = cfuera.store_id 
			AND cdentro.customer_id != cfuera.customer_id); -- al total pagado por cada uno de los demás clientes de esa tienda

-- Paso 4: Esta consulta no tiene ni pies ni cabeza porque un customer nunca va a pagar más que la suma de los customers de su tienda. 
-- Así que vamos a hablar de la denuncia a profundidad, a ver qué nos estamos dejando. 
SELECT store_id, customer_id, first_name, last_name, sum(amount)
from customer cfuera join payment p using(customer_id)
group by cfuera.customer_id
HAVING sum(amount) 
			< 
		MAX(SELECT sum(amount) 
        FROM payment 
			JOIN customer cdentro 
            using(customer_id) 
		WHERE cdentro.store_id = cfuera.store_id
			AND cdentro.customer_id != cfuera.customer_id
		group by cdentro.customer_id);


-- 
WITH listado_pagos_cliente_tienda AS (
SELECT sum(amount) as total_pagado_por_cliente
        FROM payment 
			JOIN customer cdentro 
            using(customer_id) 
		WHERE cdentro.store_id = 1
			AND cdentro.customer_id != 1
		group by cdentro.customer_id)
SELECT MAX(total_pagado_por_cliente) 
FROM listado_pagos_cliente_tienda;



-- CONJCLUSION:

SELECT store_id, customer_id, first_name, last_name, sum(amount)
from customer cfuera join payment p using(customer_id)
group by cfuera.customer_id
HAVING sum(amount) 
			> (SELECT MAX(total_pagado_por_cliente) FROM (SELECT sum(amount) as total_pagado_por_cliente
        FROM payment 
			JOIN customer cdentro 
            using(customer_id) 
		WHERE cdentro.store_id = cfuera.store_id
			AND cdentro.customer_id != cfuera.customer_id
		group by cdentro.customer_id) as total_por_cliente_en_cada_tienda);
        
		; -- al total pagado por cada uno de los demás clientes de esa tienda





