--- Query 1 : Count records and see sample rows of each table 

SELECT COUNT(*) AS count FROM purchases;
SELECT * FROM purchases LIMIT 5;

SELECT COUNT(*) AS count FROM purchase_prices;
SELECT * FROM purchase_prices LIMIT 5;

SELECT COUNT(*) AS count FROM vendor_invoice;
SELECT * FROM vendor_invoice LIMIT 5;

SELECT COUNT(*) AS count FROM begin_inventory;
SELECT * FROM begin_inventory LIMIT 5;

SELECT COUNT(*) AS count FROM end_inventory;
SELECT * FROM end_inventory LIMIT 5;

SELECT COUNT(*) AS count FROM sales;
SELECT * FROM sales LIMIT 5;

/* My observation : begin_inventory and end_inventory only show stock
   at the start and end of the year. They do not tell me about vendor
   behaviour, so I leave them out. */

--- Query 2 : Study one vendor (388) in purchases

SELECT * FROM purchases WHERE vendor_number = 388;

--- Query 3 : Same vendor (388) in purchase_prices

SELECT * FROM purchase_prices WHERE vendor_number = 388;

--- Query 4 : Same vendor (388) in vendor_invoice

SELECT * FROM vendor_invoice WHERE vendor_number = 4466;

--- Query 5 : Same vendor (388) in sales

SELECT * FROM sales WHERE vendor_no = 388;

--- Query 6 : Purchases by brand and price

SELECT brand, purchase_price,
       SUM(quantity) AS quantity,
       SUM(dollars)  AS dollars
FROM purchases
WHERE vendor_number = 388
GROUP BY brand, purchase_price
ORDER BY brand, purchase_price;

--- Query 7 : Purchases by PO number

SELECT po_number,
       SUM(quantity) AS quantity,
       SUM(dollars)  AS dollars
FROM purchases
WHERE vendor_number = 388
GROUP BY po_number
ORDER BY po_number;

--- Query 8 : Sales by brand

SELECT brand,
       SUM(sales_quantity) AS salesquantity,
       SUM(sales_dollars)  AS salesdollars,
       SUM(sales_price)    AS salesprice,
       SUM(excise_tax)     AS excisetax
FROM sales
WHERE vendor_no = 4466
GROUP BY brand
ORDER BY brand;

/* My observations :
   - purchases has the real purchase transactions.
   - purchase_prices has one price per product (vendor + brand).
   - vendor_invoice is purchases summed per PO, plus freight.
   - sales has the real sales transactions.
   The data is spread over several tables, so I need one summary
   table with purchases, sales, freight and actual price.           */

--- Query 9 : Freight summary

SELECT vendor_number, SUM(freight) AS freightcost
FROM vendor_invoice
GROUP BY vendor_number
ORDER BY vendor_number;

--- Query 10 : Purchase summary

SELECT p.vendor_number, p.vendor_name, p.brand, p.description,
       p.purchase_price,
       pp.price  AS actualprice,
       pp.volume,
       SUM(p.quantity) AS totalpurchasequantity,
       SUM(p.dollars)  AS totalpurchasedollars
FROM purchases p
JOIN purchase_prices pp ON p.brand = pp.brand
WHERE p.purchase_price > 0
GROUP BY p.vendor_number, p.vendor_name, p.brand, p.description,
         p.purchase_price, pp.price, pp.volume
ORDER BY totalpurchasedollars;

--- Query 11 : Sales summary

SELECT vendor_no, brand,
       SUM(sales_quantity) AS totalsalesquantity,
       SUM(sales_dollars)  AS totalsalesdollars,
       SUM(sales_price)    AS totalsalesprice,
       SUM(excise_tax)     AS totalexcisetax
FROM sales
GROUP BY vendor_no, brand
ORDER BY vendor_no, brand;

--- Query 12 : Saved Freight summary as table so I can join it later with Purchase_summary & Sales_summary

DROP TABLE IF EXISTS freight_summary;

CREATE TABLE freight_summary AS
SELECT vendor_number, SUM(freight) AS freightcost
FROM vendor_invoice
GROUP BY vendor_number;

SELECT * FROM freight_summary;

--- Query 13 : Saved Purchase summary as table so I can join it later with Freight_summary & Sales_summary

DROP TABLE IF EXISTS purchase_summary;

CREATE TABLE purchase_summary AS
SELECT p.vendor_number, p.vendor_name, p.brand, p.description,
       p.purchase_price,
       pp.price AS actualprice,
       pp.volume,
       SUM(p.quantity) AS totalpurchasequantity,
       SUM(p.dollars)  AS totalpurchasedollars
FROM purchases p
JOIN purchase_prices pp ON p.brand = pp.brand
WHERE p.purchase_price > 0
GROUP BY p.vendor_number, p.vendor_name, p.brand, p.description,
         p.purchase_price, pp.price, pp.volume;

SELECT * FROM purchase_summary;

--- Query 14 : Saved Sales summary as table so I can join it later with Freight_summary & Purchase_summary

DROP TABLE IF EXISTS sales_summary;

CREATE TABLE sales_summary AS
SELECT vendor_no, brand,
       SUM(sales_quantity) AS totalsalesquantity,
       SUM(sales_dollars)  AS totalsalesdollars,
       SUM(sales_price)    AS totalsalesprice,
       SUM(excise_tax)     AS totalexcisetax
FROM sales
GROUP BY vendor_no, brand;

SELECT * FROM sales_summary;

/* Query 15 : Joined Purchase, Sales and Freight tables to have everything in one place. LEFT JOIN keeps
              products that were bought but never sold.                                                   */

DROP TABLE IF EXISTS joined_summary;

CREATE TABLE joined_summary AS
SELECT ps.*,
       ss.totalsalesquantity,
       ss.totalsalesdollars,
       ss.totalsalesprice,
       ss.totalexcisetax,
       fs.freightcost
FROM purchase_summary ps
LEFT JOIN sales_summary ss
       ON ps.vendor_number = ss.vendor_no AND ps.brand = ss.brand
LEFT JOIN freight_summary fs
       ON ps.vendor_number = fs.vendor_number;

SELECT * FROM joined_summary;

--- Query 16 : Made a copy of joined summary for backup 

DROP TABLE IF EXISTS clean_summary;

CREATE TABLE clean_summary AS
SELECT * FROM joined_summary;

SELECT * FROM joined_summary;

--- Query 17 : Remove extra spaces from vendor_name and description

UPDATE clean_summary
SET vendor_name  = TRIM(vendor_name),
    description = TRIM(description);

--- Query 18 : Changed the data type of volume to number

ALTER TABLE clean_summary
ALTER COLUMN volume TYPE numeric USING volume::numeric;

--- Query 19 : Filled empty sales values, put 0 where sales values are empty (NULL), these products were never sold

UPDATE clean_summary
SET totalsalesquantity = 0,
    totalsalesdollars  = 0,
    totalsalesprice    = 0,
    totalexcisetax     = 0
WHERE totalsalesquantity IS NULL;

--- Query 20 : Filled other empty values, put 0 in empty volume and freight.

UPDATE clean_summary SET volume = 0 WHERE volume IS NULL;
UPDATE clean_summary SET freightcost = 0 WHERE freightcost IS NULL;

--- Query 21 : Added 4 new columns grossprofit, profitmargin, stockturnover, salestopurchaseratio and saved the final table

DROP TABLE IF EXISTS vendor_sales_summary;

CREATE TABLE vendor_sales_summary AS
SELECT *,
       CASE WHEN totalsalesquantity = 0 THEN 0
            ELSE totalsalesdollars - totalpurchasedollars
       END AS grossprofit,
       CASE WHEN totalsalesdollars = 0 THEN 0
            ELSE (totalsalesdollars - totalpurchasedollars)::numeric
                 / totalsalesdollars::numeric * 100
       END AS profitmargin,
       CASE WHEN totalpurchasequantity = 0 THEN 0
            ELSE totalsalesquantity::numeric
                 / totalpurchasequantity::numeric
       END AS stockturnover,
       CASE WHEN totalpurchasedollars = 0 THEN 0
            ELSE totalsalesdollars::numeric
                 / totalpurchasedollars::numeric
       END AS salestopurchaseratio
FROM clean_summary;

SELECT * FROM vendor_sales_summary;

--- Query 22 : Checking column data types

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'vendor_sales_summary'
ORDER BY ordinal_position;

--- Query 23 : Checking missing values

SELECT COUNT(*) AS unsold_products
FROM vendor_sales_summary
WHERE totalsalesquantity = 0;

--- Query 24 : Checking volume and vendor names

SELECT DISTINCT volume FROM vendor_sales_summary ORDER BY volume;

SELECT DISTINCT vendor_name FROM vendor_sales_summary ORDER BY vendor_name;

--- Query 25 : View the final table

SELECT * FROM vendor_sales_summary;