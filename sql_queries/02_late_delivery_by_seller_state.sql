WITH dedup_reviews AS (
    SELECT
        order_id,
        AVG(review_score::numeric) AS avg_order_review_score
    FROM order_reviews
    GROUP BY order_id
),
order_seller_states AS(
	SELECT DISTINCT
		oi.order_id, 
		s.seller_state
	FROM order_items oi
	INNER JOIN sellers s ON oi.seller_id = s.seller_id
),
order_state_status AS(
	SELECT 
		oss.seller_state,
		CASE
            WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date THEN 'Late'
            ELSE 'On-Time'
        END AS delivery_status,
		dr.avg_order_review_score
	FROM orders o
	INNER JOIN order_seller_states oss
		ON o.order_id = oss.order_id
	INNER JOIN dedup_reviews dr
		ON o.order_id = dr.order_id
	WHERE o.order_status = 'delivered' 
	AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    seller_state,
    COUNT(*)AS total_orders,
    COUNT(*) FILTER (WHERE delivery_status = 'Late') AS late_orders,
    ROUND(COUNT(*) FILTER (WHERE delivery_status = 'Late') * 100.0 / NULLIF(COUNT(*), 0), 2) AS late_rate_pct,
    ROUND(AVG(avg_order_review_score) FILTER (WHERE delivery_status = 'On-Time'), 2) AS on_time_avg_score,
    ROUND(AVG(avg_order_review_score) FILTER (WHERE delivery_status = 'Late'), 2) AS late_avg_score,
    ROUND(
		AVG(avg_order_review_score) FILTER (WHERE delivery_status = 'On-Time')
        - AVG(avg_order_review_score) FILTER (WHERE delivery_status = 'Late'),
        2
    ) AS review_score_drop
FROM order_state_status
GROUP BY seller_state
HAVING COUNT(*) >= 100
ORDER BY late_rate_pct DESC;