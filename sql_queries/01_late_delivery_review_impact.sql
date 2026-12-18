WITH dedup_reviews AS (
    SELECT
        order_id,
        AVG(review_score::numeric) AS avg_order_review_score
    FROM order_reviews
    GROUP BY order_id
),
order_buckets AS (
    SELECT
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date THEN 'Late'
            ELSE 'On-Time'
        END AS delivery_status,
        dr.avg_order_review_score
    FROM orders o
    INNER JOIN dedup_reviews dr
        ON o.order_id = dr.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
),
bucket_summary AS (
    SELECT
        delivery_status,
        COUNT(*) AS order_count,
        AVG(avg_order_review_score) AS avg_review_score,
        COUNT(*) FILTER (WHERE ROUND(avg_order_review_score) = 1) AS one_star_orders,
        COUNT(*) FILTER (WHERE ROUND(avg_order_review_score) = 5) AS five_star_orders
    FROM order_buckets
    GROUP BY delivery_status
)
SELECT
    delivery_status,
    order_count,
    ROUND(order_count * 100.0 / NULLIF(SUM(order_count) OVER (), 0),
 2
    ) AS pct_of_orders,
    ROUND(avg_review_score, 2) AS avg_review_score,
    ROUND(
        one_star_orders * 100.0 / NULLIF(order_count, 0),
        2
    ) AS pct_1_star,
    ROUND(
        five_star_orders * 100.0 / NULLIF(order_count, 0),
        2
    ) AS pct_5_star
FROM bucket_summary
ORDER BY delivery_status;