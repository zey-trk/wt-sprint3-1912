CREATE OR REPLACE VIEW `course16.gwz_sales_margin` AS
SELECT
  s.date_date,
  s.orders_id,
  s.products_id,
  s.qty,
  s.turnover,
  p.purchase_price,
  s.qty * p.purchase_price              AS purchase_cost,
  s.turnover - s.qty * p.purchase_price AS margin
FROM `course16.gwz_sales` s
LEFT JOIN `course16.gwz_product` p
  USING (products_id);

CREATE OR REPLACE VIEW `course16.gwz_orders` AS
SELECT
  orders_id,
  date_date,
  SUM(qty)            AS qty,
  SUM(turnover)       AS turnover,
  SUM(purchase_cost)  AS purchase_cost,
  SUM(margin)         AS margin
FROM `course16.gwz_sales_margin`
GROUP BY orders_id, date_date;

CREATE OR REPLACE VIEW `course16.gwz_orders_operational` AS
SELECT
  o.*,
  sh.shipping_fee,
  sh.log_cost,
  sh.ship_cost,
  o.margin + sh.shipping_fee - (sh.log_cost + sh.ship_cost) AS operational_margin
FROM `course16.gwz_orders` o
LEFT JOIN `course16.gwz_ship` sh
  USING (orders_id);

CREATE OR REPLACE VIEW `course16.gwz_finance_day` AS
SELECT
  date_date,
  COUNT(orders_id)                   AS nb_transaction,
  SUM(qty)                           AS qty,
  SUM(turnover)                      AS turnover,
  SUM(turnover) / COUNT(orders_id)   AS average_basket,
  SUM(purchase_cost)                 AS purchase_cost,
  SUM(margin)                        AS margin,
  SUM(shipping_fee)                  AS shipping_fee,
  SUM(log_cost)                      AS log_cost,
  SUM(ship_cost)                     AS ship_cost,
  SUM(operational_margin)            AS operational_margin
FROM `course16.gwz_orders_operational`
GROUP BY date_date;