# 📊 Vendor Performance Analysis | SQL • Python • Power BI

An end-to-end data analytics project focused on vendor performance, purchasing patterns, product profitability and inventory efficiency in a retail/wholesale business. The project uses **PostgreSQL** to combine and aggregate transactional data, **Python** to explore and analyse the resulting vendor–product dataset, and **Power BI** to present the business findings in an interactive dashboard.

> **Project objective:** Turn millions of sales and purchasing records into actionable insights that help a business understand which vendors and products drive sales, where purchasing is concentrated, whether larger orders are associated with lower unit costs, and where inventory capital may be tied up.

---

## 🧰 Tools & Technologies

| Tool | How it was used |
|---|---|
| PostgreSQL | Data storage, table creation, joins, aggregation, validation and SQL-based transformation |
| pgAdmin | Database management and execution of SQL scripts |
| Python | Exploratory data analysis, data cleaning, feature engineering and statistical analysis |
| pandas & NumPy | Data manipulation, aggregation and numerical calculations |
| Matplotlib & Seaborn | Exploratory visualisations and analytical charts |
| SciPy | Welch's independent two-sample t-test and statistical calculations |
| SQLAlchemy | Python-to-PostgreSQL connection |
| Power BI | Interactive dashboard, KPI cards, comparisons and business-focused visuals |
| Jupyter Notebook | Reproducible Python analysis workflow |

---

## 🏢 Business Problem

Retail and wholesale businesses need to balance sales performance, procurement costs and inventory levels. Poor pricing decisions, slow-moving products, high vendor dependency and excess purchasing can reduce profitability and tie up working capital.

This project addresses the following business questions:

1. Which products or brands have relatively low sales but strong margins and may merit targeted promotion or pricing review?
2. Which vendors and brands generate the highest sales, and how concentrated is purchasing among the largest vendors?
3. Do larger purchase quantities correspond to lower unit costs, and does the available data support a bulk-discount conclusion?
4. Which vendors show low inventory turnover, and where is unsold inventory value concentrated?
5. How do profit margins differ between high-sales and low-sales products?
6. Is the observed difference in profit margins statistically significant?

---

## 🗂️ Project Structure

```text
Vendor Performance Analysis/
│
├── data/
│   ├── begin_inventory.csv
│   ├── end_inventory.csv
│   ├── purchases.csv
│   ├── purchase_prices.csv
│   ├── sales.csv
│   └── vendor_invoice.csv
│
├── SQL/
│   ├── 01_vendor_db_table_creation.sql
│   └── 02_vendor_db_exploratory_data_analysis.sql
│
├── notebook/
│   ├── vendor_db_vendor_performance_analysis.ipynb
│   ├── vendor_sales_summary.csv
│   └── vendor_sales_summary_final.csv
│
├── dashboard/
│   └── vendor_performance_dashboard.pbix
│
├── dashboard_image/
│   └── dashboard_img.png
│
├── dashboard_icons/
│   └── KPI and dashboard icon assets
│
├── Vendor Performance Analysis Report.pdf
└── README.md
```

*The structure above reflects the supplied project ZIP. The raw CSV files are included in the project source archive; the GitHub repository may omit large source files because of repository size limits.*

---

## 🔄 End-to-End Workflow

### 1. Data understanding and preparation

The project uses six 2024 source files:

- `sales.csv` — sales transactions
- `purchases.csv` — purchase transactions
- `purchase_prices.csv` — product purchase and list-price information
- `vendor_invoice.csv` — purchase-order invoice and freight information
- `begin_inventory.csv` — opening inventory
- `end_inventory.csv` — closing inventory

The source data contains approximately **12.8 million sales rows** and **2.37 million purchase rows**. The six files were loaded into PostgreSQL for structured analysis.

### 2. SQL analysis in PostgreSQL

The SQL work is organised into two scripts:

- **`01_vendor_db_table_creation.sql`** creates six typed tables for the source files.
- **`02_vendor_db_exploratory_data_analysis.sql`** explores the tables, checks their relationships, aggregates purchases and sales, incorporates vendor freight, joins the summaries and validates the resulting dataset.

The SQL workflow builds a `vendor_sales_summary` table at vendor–brand–purchase-price level. It includes purchase and sales quantities and dollars, product pricing, freight, gross profit, profit margin, stock turnover and sales-to-purchase ratio.

Key SQL validation results:

- Final SQL summary: **10,692 rows and 18 columns**.
- Covers **128 vendor names** (representing 126 vendor numbers because two vendors appear under alternate name spellings).
- Total purchase dollars in the summary: **$321,900,765.53**, matching the raw purchases total.
- Sales total in the summary: approximately **$451.62M**. Approximately **$0.44M** of sales associated with vendor–brand combinations without a matching purchase row are not carried into this purchase-led summary.
- **178 products** were purchased but had no recorded sales.

**Important data treatment:** freight is a vendor-level amount repeated across that vendor's product rows. It should not be summed across product rows as though each row represented a separate freight charge. Opening and closing inventory are used for inventory-level checks and are not joined into the vendor–product summary.

### 3. Python analysis and data preparation

The Jupyter Notebook connects to PostgreSQL using SQLAlchemy and loads the SQL summary into pandas. The analysis includes:

- Dataset shape, column and descriptive-statistics checks.
- Histograms and boxplots to inspect distributions and outliers.
- Review of zero/negative sales, gross profit and margin values.
- Correlation analysis across numerical variables.
- Vendor and brand sales rankings.
- Vendor purchase contribution and cumulative contribution analysis.
- Purchase quantity and unit purchase cost comparisons.
- Vendor inventory-turnover analysis.
- Unsold inventory value calculations.
- 95% confidence intervals and Welch's two-sample t-test for high-sales and low-sales product groups.

For the dashboard dataset, rows with `grossprofit <= 0`, `profitmargin <= 0` or `totalsalesquantity = 0` are excluded. This leaves **8,564 rows**, or approximately **80.1%** of the original 10,692-row SQL summary.

### 4. Power BI dashboard

The Power BI report presents the filtered vendor–product data through KPI cards, vendor and brand comparisons, inventory analysis and purchasing visuals. It includes measures and visuals for:

- Total Sales
- Total Purchase
- Gross Profit
- Profit Margin
- Unsold Capital
- Top vendors and brands by sales
- Vendor sales versus gross profit
- Purchase contribution by vendor
- Bulk buying versus unit cost
- Lowest inventory-turnover vendors
- Unsold capital by brand

The dashboard uses a clean light layout with navy/blue visuals and gold highlights. Slicers allow users to explore the available vendor and product dimensions.

### 📸 Dashboard Preview

![Vendor Performance Power BI Dashboard](dashboard_image/dashboard_img.png)

The interactive Power BI file is available at `dashboard/vendor_performance_dashboard.pbix`.

---

## 📈 Key Findings

### 💰 Overall performance

The dashboard is based on **8,564 profitable vendor–product rows**. Its main KPI values are:

| KPI | Dashboard result |
|---|---:|
| Total Sales | **$441.41M** |
| Total Purchase | **$307.34M** |
| Gross Profit | **$134.07M** |
| Average product Profit Margin | **38.7%** |
| Total profit ÷ total sales | **30.4%** |
| Unsold Capital (filtered dashboard calculation) | **$2.71M** |

The average of individual product margins (38.7%) is different from the overall margin calculated as total gross profit divided by total sales (30.4%). These are different calculations and should not be treated as interchangeable.

### 🏆 Vendor and brand performance

The leading vendors by sales in the full-data analysis are:

| Vendor | Sales |
|---|---:|
| Diageo North America | **$68.7M** |
| Martignetti Companies | **$41.0M** |
| Pernod Ricard USA | **$32.3M** |
| Jim Beam Brands | **$31.9M** |
| Bacardi USA | **$25.0M** |

Top five brands by sales:

| Brand | Sales |
|---|---:|
| Jack Daniels No 7 | **$7.96M** |
| Tito's | **$7.40M** |
| Grey Goose | **$7.21M** |
| Captain Morgan Spiced | **$6.36M** |
| Absolut 80 | **$6.24M** |

The top ten vendors account for **65.3% of total purchases** in the full-data analysis (65.7% in the filtered dashboard view). This concentration is worth monitoring because a disruption or pricing change among major suppliers could affect a substantial share of procurement.

### 🎯 Products for promotional or pricing review

A broad screen using the bottom 15% of sales and top 15% of average margin identifies 198 products. However, their combined sales are only about **$55.9K**, limiting the likely impact of promoting the entire group.

A more selective shortlist contains **37 products** with sales between $5K and $50K, at least 50% margin on units sold and at least 80% of purchased units sold. Together, these products generated approximately **$715K** in sales. They offer a more focused starting point for commercial review.

Examples include Cline Cashmere Red, Frontera Chardonnay, Sebastiani Chardonnay, 13 Celsius Sauvignon Blanc and True Myth Cabernet.

### 📦 Bulk purchasing and unit cost

The analysis shows lower average unit costs in larger purchase-quantity groups. In the report's four-group comparison, average unit cost ranges from **$33.31** in the smallest group to **$9.04** in the largest group. The dashboard displays a similar downward pattern (approximately $28, $14, $12 and $9 across its order-size bands).

**This is not evidence of a bulk discount.** The price validation found that each of the 5,316 products with sufficient purchase-order observations had one unit price across its orders. The lower average cost in larger-quantity groups is therefore explained by product mix: lower-cost products tend to be purchased in larger quantities. The data does not establish that ordering more units of the same product reduced its price.

### 🔄 Inventory turnover and working capital

In the full-data analysis, **101 of 128 vendors** sold fewer units than they supplied during 2024. Among vendors with more than $100K in purchases, the lowest turnover values include:

| Vendor | Turnover |
|---|---:|
| Bully Boy Distillers | **0.83** |
| Duggans Distilled Products | **0.84** |
| Sea Breeze Cellars | **0.84** |
| Sea Hagg Distillery | **0.85** |
| Stoli Group (USA) | **0.87** |

Turnover here is units sold divided by units bought. These values indicate that more units were supplied than sold during the year; they do not by themselves establish the age or condition of remaining stock.

The inventory-level review found that closing inventory at cost increased from **$46.9M to $55.4M**, an increase of approximately **$8.5M (18%)**. Products where purchases exceeded sales represented approximately **$15.6M** of surplus purchases at cost, while other products drew down older inventory. These two figures describe different views and should not be added together.

The largest surplus-purchase values by vendor include Martignetti Companies ($1.93M), Diageo North America ($1.66M), Ultra Beverage ($1.48M), Jim Beam Brands ($1.14M) and Perfecta Wines ($0.92M).

The largest brand-level surpluses include Smirnoff Traveler (about $170K), Johnnie Walker Black Label (about $149K) and Maker's Mark (about $130K). A further **178 products** were purchased but never sold, with a combined purchase value of approximately **$282K**.

The dashboard's **$2.71M unsold-capital KPI** is calculated on the filtered 8,564-row dataset. It is not the full-data surplus-purchases figure of $15.6M or the change in closing inventory of $8.5M.

### 📊 Profit-margin comparison and statistical test

Within the filtered profitable-product dataset, products in the bottom sales quartile have a higher average margin than products in the top sales quartile:

| Group | Mean margin | 95% confidence interval |
|---|---:|---:|
| Top-sales quartile | **31.18%** | **30.74%–31.61%** |
| Low-sales quartile | **41.57%** | **40.50%–42.64%** |

Welch's independent two-sample t-test gives **t = −17.6695** and **p < 0.001**, indicating a statistically significant difference in mean margins between these two filtered product groups.

This result should be interpreted carefully: the comparison is based on product-level rows in the filtered dataset, not a vendor-level experiment. The higher margin among low-sales products does not necessarily mean they generate more profit dollars or that low sales cause higher margins. The report also notes that when margins are examined on units sold across all sold products, the typical margins are much closer (median 31.7% for top sellers and 32.9% for low sellers).

---

## 💡 Business Recommendations

1. **Prioritise targeted promotions.** Review the 37-product shortlist first rather than promoting every low-sales/high-margin product. Test focused promotions and track incremental sales and margin.
2. **Monitor supplier concentration.** Review the dependency on the top ten vendors and maintain contingency suppliers for strategically important products.
3. **Avoid assuming bulk discounts.** Negotiate and validate price breaks at the same product/SKU level. Compare like-for-like unit prices across order sizes before changing purchasing policy.
4. **Investigate slow-moving inventory.** Review vendors and brands with low turnover or high surplus-purchase values. Consider replenishment changes, transfers, targeted promotions or markdowns where commercially appropriate.
5. **Separate margin from profit contribution.** High-margin products with low sales may still contribute fewer gross-profit dollars. Evaluate sales volume, margin and inventory together.
6. **Track inventory with both transaction and stock data.** Use purchases-versus-sales as a movement indicator and opening/closing inventory to monitor the actual change in stock value.

---

## 📄 Project Report

The detailed report, **`Vendor Performance Analysis Report.pdf`**, documents the business problem, data preparation, SQL workflow, Python analysis, key findings, dashboard and recommendations.

---

## 👨‍💻 Author

**Sujal Mondal**  
GitHub : [@CodeWithSujal28](https://github.com/CodeWithSujal28)  
LinkedIn : [Sujal Mondal](https://www.linkedin.com/in/sujal-mondal/)

---

⭐ If you find this project useful, feel free to explore the repository and share your feedback.