SELECT *
FROM az_de_pro.gold.fact_orders
LIMIT 10;

CREATE OR REPLACE VIEW az_de_pro.gold.vw_order_details AS

SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,

    o.order_status,
    o.order_date,

    d.year,
    d.month,
    d.month_name,
    d.year_month,

    o.delivery_days,
    o.is_delayed

FROM az_de_pro.gold.fact_orders o

LEFT JOIN az_de_pro.gold.dim_customers c
    ON o.customer_id = c.customer_id

LEFT JOIN az_de_pro.gold.dim_date d
    ON o.order_date = d.date;




    SELECT *
FROM az_de_pro.gold.vw_order_details
LIMIT 10;


---total orders by state--

SELECT
    customer_state,
    COUNT(DISTINCT order_id) AS total_orders
FROM az_de_pro.gold.vw_order_details
GROUP BY customer_state
ORDER BY total_orders DESC;


--monthly orders trends--

SELECT
    year_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM az_de_pro.gold.vw_order_details
GROUP BY year_month
ORDER BY year_month;


--order status distribution--

SELECT
    order_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM az_de_pro.gold.vw_order_details
GROUP BY order_status
ORDER BY total_orders DESC;


--creating view for sales analysis--

CREATE OR REPLACE VIEW az_de_pro.gold.vw_sales_analysis AS

SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    oi.order_date,
    d.year,
    d.month,
    d.month_name,
    d.year_month

FROM az_de_pro.gold.fact_order_items oi

LEFT JOIN az_de_pro.gold.dim_date d
    ON oi.order_date = d.date;



select * from az_de_pro.gold.vw_sales_analysis limit(10);



--total sales analysis--

SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(price) AS total_product_sales,
    SUM(freight_value) AS total_freight,
    SUM(total_item_value) AS total_sales_revenue,
    AVG(total_item_value) AS avg_item_value
FROM az_de_pro.gold.vw_sales_analysis;

--monthly sales analysis--

SELECT
    year_month,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(price) AS product_sales,
    SUM(freight_value) AS freight,
    SUM(total_item_value) AS total_revenue
FROM az_de_pro.gold.vw_sales_analysis
GROUP BY year_month
ORDER BY year_month;

---top 10 products by revenue---

WITH product_sales AS (
    SELECT
        product_id,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(price) AS product_revenue,
        SUM(freight_value) AS total_freight,
        SUM(total_item_value) AS total_revenue
    FROM az_de_pro.gold.vw_sales_analysis
    GROUP BY product_id
)

SELECT *
FROM product_sales
ORDER BY total_revenue DESC
LIMIT 10;

---rank products by revenue--

WITH product_sales AS (
    SELECT
        product_id,
        SUM(total_item_value) AS total_revenue
    FROM az_de_pro.gold.vw_sales_analysis
    GROUP BY product_id
),

ranked_products AS (
    SELECT
        product_id,
        total_revenue,
        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_sales
)

SELECT *
FROM ranked_products
WHERE revenue_rank <= 10
ORDER BY revenue_rank;


---month over month sales growth--

WITH monthly_sales AS (
    SELECT
        year_month,
        SUM(total_item_value) AS monthly_revenue
    FROM az_de_pro.gold.vw_sales_analysis
    where year_month is not null
    GROUP BY year_month
),

sales_comparison AS (
    SELECT
        year_month,
        monthly_revenue,

        LAG(monthly_revenue) OVER (
            ORDER BY year_month
        ) AS previous_month_revenue

    FROM monthly_sales
)

SELECT
    year_month,
    monthly_revenue,
    previous_month_revenue,

    monthly_revenue - previous_month_revenue AS revenue_difference,

    ROUND(
        (monthly_revenue - previous_month_revenue)
        / previous_month_revenue * 100,
        2
    ) AS growth_percentage

FROM sales_comparison
ORDER BY year_month;




--running total revenue--

WITH monthly_sales AS (
    SELECT
        year_month,
        SUM(total_item_value) AS monthly_revenue
    FROM az_de_pro.gold.vw_sales_analysis
    WHERE year_month IS NOT NULL
    GROUP BY year_month
)

SELECT
    year_month,
    monthly_revenue,

    SUM(monthly_revenue) OVER (
        ORDER BY year_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_revenue

FROM monthly_sales
ORDER BY year_month;


---creating pyments view--

CREATE OR REPLACE VIEW az_de_pro.gold.vw_payment_analysis AS

SELECT
    p.order_id,
    p.payment_sequential,
    p.payment_type,
    p.payment_installments,
    p.payment_value,
    o.customer_id,
    o.order_date,
    d.year,
    d.month,
    d.month_name,
    d.year_month

FROM az_de_pro.gold.fact_payments p

LEFT JOIN az_de_pro.gold.fact_orders o
    ON p.order_id = o.order_id

LEFT JOIN az_de_pro.gold.dim_date d
    ON o.order_date = d.date;


--payment type analysis--

SELECT
    payment_type,
    COUNT(*) AS total_payments,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(payment_value) AS total_payment_value,
    AVG(payment_value) AS avg_payment_value
FROM az_de_pro.gold.vw_payment_analysis
GROUP BY payment_type
ORDER BY total_payment_value DESC;



--payment type wise order_ranking--

WITH payment_ranking AS (
    SELECT
        order_id,
        payment_type,
        payment_value,

        RANK() OVER (
            PARTITION BY payment_type
            ORDER BY payment_value DESC
        ) AS payment_rank

    FROM az_de_pro.gold.vw_payment_analysis
)

SELECT *
FROM payment_ranking
WHERE payment_rank <= 5
ORDER BY payment_type, payment_rank;


---monthly payment analysis--

SELECT
    year_month,
    payment_type,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(payment_value) AS total_payment_value
FROM az_de_pro.gold.vw_payment_analysis
WHERE year_month IS NOT NULL
GROUP BY year_month, payment_type
ORDER BY year_month, total_payment_value DESC;

---payment installment analysis--

SELECT
    payment_installments,
    COUNT(*) AS total_payments,
    SUM(payment_value) AS total_payment_value,
    AVG(payment_value) AS avg_payment_value
FROM az_de_pro.gold.vw_payment_analysis
GROUP BY payment_installments
ORDER BY payment_installments;


--create view delivery analysis--

CREATE OR REPLACE VIEW az_de_pro.gold.vw_delivery_analysis AS

SELECT
    o.order_id,
    o.customer_id,
    c.customer_state,
    o.order_status,
    o.order_date,
    o.delivery_days,
    o.is_delayed,
    d.year,
    d.month,
    d.month_name,
    d.year_month

FROM az_de_pro.gold.fact_orders o

LEFT JOIN az_de_pro.gold.dim_customers c
    ON o.customer_id = c.customer_id

LEFT JOIN az_de_pro.gold.dim_date d
    ON o.order_date = d.date;

---overalll delivery performance--

SELECT
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN is_delayed = true THEN 1 END) AS delayed_orders,
    COUNT(CASE WHEN is_delayed = false THEN 1 END) AS on_time_orders,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(
        COUNT(CASE WHEN is_delayed = true THEN 1 END) * 100.0
        / COUNT(*), 2
    ) AS delayed_percentage
FROM az_de_pro.gold.vw_delivery_analysis;



--state wise delivery performance--

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    COUNT(CASE WHEN is_delayed = true THEN 1 END) AS delayed_orders,
    ROUND(
        COUNT(CASE WHEN is_delayed = true THEN 1 END) * 100.0
        / COUNT(*), 2
    ) AS delayed_percentage
FROM az_de_pro.gold.vw_delivery_analysis
GROUP BY customer_state
ORDER BY delayed_percentage DESC;

---monthly delivery trends--

SELECT
    year_month,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    COUNT(CASE WHEN is_delayed = true THEN 1 END) AS delayed_orders,
    ROUND(
        COUNT(CASE WHEN is_delayed = true THEN 1 END) * 100.0
        / COUNT(*), 2
    ) AS delayed_percentage
FROM az_de_pro.gold.vw_delivery_analysis
WHERE year_month IS NOT NULL
GROUP BY year_month
ORDER BY year_month;

---delivery performance ranking--

WITH state_delivery AS (
    SELECT
        customer_state,
        COUNT(*) AS total_orders,
        ROUND(AVG(delivery_days), 2) AS avg_delivery_days
    FROM az_de_pro.gold.vw_delivery_analysis
    GROUP BY customer_state
),

ranked_states AS (
    SELECT
        customer_state,
        total_orders,
        avg_delivery_days,
        DENSE_RANK() OVER (
            ORDER BY avg_delivery_days ASC
        ) AS delivery_rank
    FROM state_delivery
)

SELECT *
FROM ranked_states
ORDER BY delivery_rank;
 

---create view review analysis--

CREATE OR REPLACE VIEW az_de_pro.gold.vw_review_analysis AS

SELECT
    r.review_id,
    r.order_id,
    r.customer_id,
    c.customer_state,
    r.review_score,
    r.review_comment_title,
    r.review_creation_date,
    r.review_answer_timestamp,
    r.order_date,
    d.year,
    d.month,
    d.month_name,
    d.year_month

FROM az_de_pro.gold.fact_reviews r

LEFT JOIN az_de_pro.gold.dim_customers c
    ON r.customer_id = c.customer_id

LEFT JOIN az_de_pro.gold.dim_date d
    ON r.order_date = d.date;



--review analysis--

SELECT
    COUNT(*) AS total_reviews,
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS positive_reviews,
    COUNT(CASE WHEN review_score <= 2 THEN 1 END) AS negative_reviews,
    ROUND(
        COUNT(CASE WHEN review_score >= 4 THEN 1 END) * 100.0
        / COUNT(*), 2
    ) AS positive_review_percentage
FROM az_de_pro.gold.vw_review_analysis;



---statewise customer satisfaction--

SELECT
    customer_state,
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS avg_review_score,
    COUNT(CASE WHEN review_score <= 2 THEN 1 END) AS negative_reviews,
    ROUND(
        COUNT(CASE WHEN review_score <= 2 THEN 1 END) * 100.0
        / COUNT(*), 2
    ) AS negative_review_percentage
FROM az_de_pro.gold.vw_review_analysis
GROUP BY customer_state
ORDER BY avg_review_score ASC;






