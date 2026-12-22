
-- ==========================================
-- VENDOR PERFORMANCE ANALYSIS
-- DATABASE TABLE CREATION
-- ==========================================

-- 1. Opening Inventory

DROP TABLE IF EXISTS begin_inventory;

CREATE TABLE begin_inventory (
    inventory_id TEXT,
    store INTEGER,
    city TEXT,
    brand INTEGER,
    description TEXT,
    size TEXT,
    on_hand INTEGER,
    price NUMERIC(12,2),
    start_date DATE
);

-- 2. Closing Inventory

DROP TABLE IF EXISTS end_inventory;

CREATE TABLE end_inventory (
    inventory_id TEXT,
    store INTEGER,
    city TEXT,
    brand INTEGER,
    description TEXT,
    size TEXT,
    on_hand INTEGER,
    price NUMERIC(12,2),
    end_date DATE
);

-- 3. Purchase Transactions

DROP TABLE IF EXISTS purchases;

CREATE TABLE purchases (
    inventory_id TEXT,
    store INTEGER,
    brand INTEGER,
    description TEXT,
    size TEXT,
    vendor_number INTEGER,
    vendor_name TEXT,
    po_number BIGINT,
    po_date DATE,
    receiving_date DATE,
    invoice_date DATE,
    pay_date DATE,
    purchase_price NUMERIC(14,2),
    quantity NUMERIC(14,2),
    dollars NUMERIC(16,2),
    classification INTEGER
);


-- 4. PRODUCT PURCHASE PRICES

DROP TABLE IF EXISTS public.purchase_prices;

CREATE TABLE public.purchase_prices (
    brand INTEGER,
    description TEXT,
    price NUMERIC(14,2),
    size TEXT,
    volume TEXT,
    classification INTEGER,
    purchase_price NUMERIC(14,2),
    vendor_number INTEGER,
    vendor_name TEXT
);


-- 5. Sales Transactions

DROP TABLE IF EXISTS sales;

CREATE TABLE sales (
    inventory_id TEXT,
    store INTEGER,
    brand INTEGER,
    description TEXT,
    size TEXT,
    sales_quantity NUMERIC(14,2),
    sales_dollars NUMERIC(16,2),
    sales_price NUMERIC(14,2),
    sales_date DATE,
    volume NUMERIC(14,2),
    classification INTEGER,
    excise_tax NUMERIC(14,2),
    vendor_no INTEGER,
    vendor_name TEXT
);

-- 6. Vendor Invoices

DROP TABLE IF EXISTS vendor_invoice;

CREATE TABLE vendor_invoice (
    vendor_number INTEGER,
    vendor_name TEXT,
    invoice_date DATE,
    po_number BIGINT,
    po_date DATE,
    pay_date DATE,
    quantity NUMERIC(14,2),
    dollars NUMERIC(16,2),
    freight NUMERIC(14,2),
    approval TEXT
);
