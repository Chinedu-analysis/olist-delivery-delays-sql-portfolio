SELECT
	CASE
		WHEN order_delivered_customer_date::date > order_estimated_delivery_date THEN 'Late'
		ELSE 'On-Time'
		END AS delivery_status,
	ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP 
		(ORDER BY order_delivered_customer_date::date - order_delivered_carrier_date::date))::numeric, 2) 
		AS median_carrier_transit_days,
	ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP 
		(ORDER BY order_delivered_carrier_date::date - order_purchase_timestamp::date))::numeric, 2) 
		AS median_purchase_to_carrier_days,
	ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP 
		(ORDER BY order_delivered_carrier_date::date - shipping_limit_date::date))::numeric, 2) 
		AS median_carrier_vs_limit_days
FROM orders
INNER JOIN order_items ON orders.order_id = order_items.order_id
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
	  AND order_delivered_carrier_date IS NOT NULL
GROUP BY delivery_status