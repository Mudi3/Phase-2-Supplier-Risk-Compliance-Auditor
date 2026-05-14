-- auditor_views.sql

-- 1. Monitoring View
CREATE OR REPLACE VIEW v_supplier_health AS
WITH SupplierYields AS (
    SELECT 
        supplier_id,
        harvest_date,
        yield_kg,
        AVG(yield_kg) OVER (
            PARTITION BY supplier_id 
            ORDER BY harvest_date 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_avg_yield,
        ROW_NUMBER() OVER (
            PARTITION BY supplier_id
            ORDER BY harvest_date DESC
        ) as rn
    FROM Harvests
),
LatestYields AS (
    SELECT 
        supplier_id,
        yield_kg AS latest_yield,
        rolling_avg_yield
    FROM SupplierYields
    WHERE rn = 1
),
SupplierOrders AS (
    SELECT
        supplier_id,
        COUNT(order_id) FILTER (WHERE order_date >= CURRENT_DATE - INTERVAL '90 days') AS orders_90d
    FROM Orders
    GROUP BY supplier_id
)
SELECT 
    s.supplier_id,
    s.name,
    s.cert_expiry_date,
    CASE 
        WHEN s.cert_expiry_date IS NULL THEN 'Unknown'
        WHEN s.cert_expiry_date < CURRENT_DATE THEN 'Expired'
        WHEN s.cert_expiry_date <= CURRENT_DATE + INTERVAL '30 days' THEN 'Expiring Soon'
        ELSE 'Valid'
    END AS cert_status,
    COALESCE(o.orders_90d, 0) AS orders_90d,
    y.latest_yield,
    y.rolling_avg_yield
FROM Suppliers s
LEFT JOIN SupplierOrders o ON s.supplier_id = o.supplier_id
LEFT JOIN LatestYields y ON s.supplier_id = y.supplier_id;


-- 2. Risk-Flagging Query
-- This query identifies suppliers needing review based on the criteria.
SELECT 
    supplier_id
FROM 
    v_supplier_health
WHERE 
    cert_status IN ('Expired', 'Expiring Soon')
    OR orders_90d = 0
    OR latest_yield < 0.8 * rolling_avg_yield;
