-- Optional local demo extension. Run once AFTER schema.sql and seed.sql.
-- Select sarawak_crafts_test in phpMyAdmin. Stop on errors. No stock or cart edits.
SET NAMES utf8mb4;
START TRANSACTION;
SET @expand = 0;
SET @expand = IF(BINARY DATABASE() = BINARY 'sarawak_crafts_test'
    AND (SELECT COUNT(*) FROM orders) = 80
    AND (SELECT COUNT(*) FROM orders WHERE order_number LIKE 'SM-QA-%') = 78
    AND (SELECT COUNT(*) FROM products WHERE product_id BETWEEN 1 AND 20) = 20
    AND (SELECT COUNT(*) FROM users WHERE user_id BETWEEN 1 AND 15 AND email LIKE '%@example.test') = 15
    AND (SELECT COUNT(*) FROM payments) = 80
    AND (SELECT COUNT(*) FROM order_items) = 160
    AND (SELECT COUNT(*) FROM orders o JOIN payments p ON p.order_id=o.order_id
         WHERE o.order_status='Completed' AND p.payment_status='Paid') = 32
    AND NOT EXISTS (SELECT 1 FROM payments WHERE transaction_ref LIKE 'DEMO-PLUS-%'), 1, 0);
SELECT IF(@expand, 'Adding 120 demo orders', 'SKIPPED: requires original local 80-order seed') AS result;

-- Generate a calendar of historical purchases with two different products each.
CREATE TEMPORARY TABLE sm_extra_orders (
    n INT PRIMARY KEY, ref VARCHAR(30) UNIQUE, buyer INT, placed DATETIME,
    stage VARCHAR(24), first_id INT, second_id INT, qty INT, fee INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
SET @anchor = NOW();
INSERT INTO sm_extra_orders
SELECT n, CONCAT('PLUS-', LPAD(n, 3, '0')),
    CASE MOD(n+FLOOR(n/6),6) WHEN 0 THEN 2 WHEN 1 THEN 3 WHEN 2 THEN 4 WHEN 3 THEN 9 WHEN 4 THEN 11 ELSE 13 END,
    TIMESTAMPADD(HOUR, -(MOD(n*37, 167)*24 + MOD(n*7, 20) + 4), @anchor),
    CASE WHEN n <= 90 THEN 'Completed'
         ELSE ELT(MOD(n,6)+1,'Confirmed','Processing','Shipped','Cancelled','Pending Payment','Failed') END,
    MOD(n*7,20)+1, MOD(n*7+5,20)+1, 1+MOD(n*13,3),
    ELT(MOD(n,3)+1,8,10,15)
FROM (
    SELECT a.i+10*b.i+60*c.i+1 AS n
    FROM (SELECT 0 i UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
          UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a
    CROSS JOIN (SELECT 0 i UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5) b
    CROSS JOIN (SELECT 0 i UNION ALL SELECT 1) c
) numbers WHERE @expand=1;

INSERT INTO orders (order_number,user_id,subtotal_amount,shipping_fee,total_amount,order_status,
    shipping_address,shipping_recipient,shipping_phone,shipping_carrier,tracking_number,inventory_state,created_at,updated_at)
SELECT x.ref,x.buyer,a.price*x.qty+b.price,x.fee,a.price*x.qty+b.price+x.fee,x.stage,
    CONCAT_WS(', ',u.address_line,u.postcode,u.city,u.state),u.full_name,u.contact_number,
    CASE x.fee WHEN 8 THEN 'Pos Laju' WHEN 10 THEN 'J&T Express' ELSE 'DHL eCommerce' END,
    IF(x.stage IN ('Completed','Shipped'),CONCAT('TEST-',x.ref),NULL),
    IF(x.stage IN ('Cancelled','Failed','Pending Payment'),'not_deducted','deducted'),
    x.placed,TIMESTAMPADD(HOUR,3,x.placed)
FROM sm_extra_orders x JOIN users u ON u.user_id=x.buyer
JOIN products a ON a.product_id=x.first_id JOIN products b ON b.product_id=x.second_id
ORDER BY x.placed;

INSERT INTO order_items (order_id,product_id,unit_price,quantity,line_total)
SELECT o.order_id,p.product_id,p.price,IF(p.product_id=x.first_id,x.qty,1),
    p.price*IF(p.product_id=x.first_id,x.qty,1)
FROM sm_extra_orders x JOIN orders o ON o.order_number=x.ref
JOIN products p ON p.product_id IN (x.first_id,x.second_id);

INSERT INTO payments (order_id,payment_method,payment_status,transaction_ref,paid_at)
SELECT o.order_id,ELT(MOD(FLOOR(x.n/3),3)+1,'Online banking (simulated)','Credit or debit card (simulated)','E-wallet (simulated)'),
    CASE WHEN x.stage='Pending Payment' THEN 'Pending' WHEN x.stage IN ('Cancelled','Failed') THEN 'Failed' ELSE 'Paid' END,
    CONCAT('DEMO-',x.ref),IF(x.stage IN ('Pending Payment','Cancelled','Failed'),NULL,x.placed)
FROM sm_extra_orders x JOIN orders o ON o.order_number=x.ref;

INSERT INTO notifications (order_id,user_id,event_type,created_at,read_at)
SELECT o.order_id,x.buyer,x.stage,o.updated_at,IF(MOD(x.n,4)=0,NULL,TIMESTAMPADD(MINUTE,15,o.updated_at))
FROM sm_extra_orders x JOIN orders o ON o.order_number=x.ref
WHERE x.stage NOT IN ('Pending Payment','Failed') ORDER BY o.updated_at;

INSERT INTO audit_logs (admin_id,action_type,target_table,target_id,old_value,new_value,created_at)
SELECT 1,'ORDER_STATUS_CHANGE','orders',o.order_id,
    CASE x.stage WHEN 'Completed' THEN 'Shipped' WHEN 'Shipped' THEN 'Processing'
         WHEN 'Processing' THEN 'Confirmed' ELSE 'Pending Payment' END,x.stage,o.updated_at
FROM sm_extra_orders x JOIN orders o ON o.order_number=x.ref
WHERE x.stage IN ('Processing','Shipped','Completed','Cancelled') ORDER BY o.updated_at;
DROP TEMPORARY TABLE sm_extra_orders;
COMMIT;

SELECT COUNT(*) AS total_orders, SUM(o.order_status='Completed' AND p.payment_status='Paid') AS completed,
    SUM(IF(o.order_status='Completed' AND p.payment_status='Paid',o.total_amount,0)) AS revenue
FROM orders o JOIN payments p ON p.order_id=o.order_id;

