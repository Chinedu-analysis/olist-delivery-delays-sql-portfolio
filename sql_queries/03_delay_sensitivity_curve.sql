WITH dedup_reviews AS (
    -- Collapse multiple review rows per order down to one score per order_id
    SELECT
        order_id,
        AVG(review_score::numeric) AS avg_order_review_score
    FROM order_reviews
    GROUP BY order_id
)
SELECT
	CASE
		WHEN order_delivered_customer_date::date - order_estimated_delivery_date::date < 0 THEN 'Early'
		WHEN order_delivered_customer_date::date - order_estimated_delivery_date::date = 0 THEN 'On Estimate'
		WHEN order_delivered_customer_date::date - order_estimated_delivery_date::date BETWEEN 1 AND 3 THEN '1-3 Days Late'
		ELSE '4+ Days Late'	
		END AS delay_group,
	COUNT(*),
	ROUND(AVG(avg_order_review_score), 2) AS avg_order_review_score
FROM orders o
INNER JOIN dedup_reviews dr ON o.order_id = dr.order_id
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
GROUP BY delay_group