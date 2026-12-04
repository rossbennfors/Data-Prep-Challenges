SELECT
    *
FROM sales AS s
    INNER JOIN menu AS m
        USING(product_id) 
;
// 1. What is the total amount each customer spent at the restaurant?
SELECT
    customer_id
    ,SUM(price) AS total_spend
FROM sales AS s
    INNER JOIN menu AS m
        USING(product_id)
GROUP BY customer_id
;
// 2. How many days has each customer visited the restaurant?
SELECT
    customer_id
    ,COUNT(DISTINCT order_date) AS days_visited
FROM sales AS s
    INNER JOIN menu AS m
        USING(product_id) 
GROUP BY customer_id
;
// 3. What was the first item from the menu purchased by each customer?
// (Note: you can choose to return all items for their first order or pick 1 of the items from their first order, I'll accept either)
WITH ranked_orders AS (    
    SELECT
        customer_id
        ,product_name
        ,order_date
        ,DENSE_RANK() OVER (
            PARTITION BY customer_id
            ORDER BY order_date ASC
        ) AS row_num
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id) 
)
SELECT
    customer_id
    ,product_name
    ,order_date
FROM ranked_orders
WHERE row_num = 1
;
// 4. What is the most purchased item on the menu and how many times was it purchased by all customers?
WITH times_ordered AS (
    SELECT
        product_id
        ,COUNT(product_id) AS num_orders
        ,ROW_NUMBER() OVER (ORDER BY num_orders DESC) AS most_ordered
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id)
    GROUP BY product_id
)

SELECT
    customer_id
    ,product_name
    ,num_orders AS overall_orders
    ,COUNT(product_name) AS customer_orders
FROM sales AS s
    INNER JOIN menu AS m
        USING(product_id)
    INNER JOIN times_ordered AS tor
        USING(product_id)
WHERE most_ordered = 1
GROUP BY customer_id, product_name, num_orders
;
// 5. Which item was the most popular for each customer?
WITH times_ordered AS (
    SELECT
        customer_id
        ,product_name
        ,COUNT(product_id) AS num_orders
        ,ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY num_orders DESC) AS most_ordered
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id)
    GROUP BY customer_id, product_name
)
SELECT
    customer_id
    ,product_name
    ,num_orders
FROM times_ordered
WHERE most_ordered = 1
;

// 6. Which item was purchased first by the customer after they became a member?
//(Note: you can choose to return all or 1 of the items that meet this condition, I'll accept either)
WITH member_orders AS (
    SELECT
        customer_id
        ,product_name
        ,order_date
        ,ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date ASC) AS first_order
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id) 
        INNER JOIN members AS mem
            USING(s.customer_id)   
    WHERE s.order_date >= mem.join_date
)
SELECT
     customer_id
     ,product_name
     ,order_date
FROM member_orders
WHERE first_order = 1
;
// 7. Which item was purchased just before the customer became a member?
// (Note: you can choose to return all or 1 of the items that meet this condition, I'll accept either)
WITH member_orders AS (
    SELECT
        customer_id
        ,product_name
        ,order_date
        ,ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS nearest_order
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id) 
        INNER JOIN members AS mem
            USING(s.customer_id)   
    WHERE s.order_date < mem.join_date
)
SELECT
     customer_id
     ,product_name
     ,order_date
FROM member_orders
WHERE nearest_order = 1
;
// 8. What is the total items and amount spent for each member before they became a member?
WITH member_orders AS (
    SELECT
        *
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id) 
        INNER JOIN members AS mem
            USING(s.customer_id)   
    WHERE s.order_date < mem.join_date
)
SELECT
     customer_id
     ,SUM(price) AS cust_spend
     ,COUNT(product_id) AS total_items
FROM member_orders
GROUP BY customer_id
;
// 9. If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
WITH points AS (
    SELECT
        *
        ,IFF(product_name = 'sushi', price*20, price*10) AS points
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id) 
)
SELECT
    customer_id
    ,SUM(points) AS total_points
FROM points
GROUP BY customer_id
;
// 10. In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customers A and B have at the end of January?
WITH points AS (
    SELECT
        *
        ,IFF(product_name = 'sushi' OR order_date < DATEADD('day',7,join_date), price*20,price*10) AS points
    FROM sales AS s
        INNER JOIN menu AS m
            USING(product_id) 
        INNER JOIN members AS mem
            USING(s.customer_id)   
    WHERE s.order_date >= mem.join_date
        AND s.order_date < '2021-02-01'::DATE
)
SELECT
     customer_id
     ,SUM(points)
FROM points
GROUP BY customer_id
;
