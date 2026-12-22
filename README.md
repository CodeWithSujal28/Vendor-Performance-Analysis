# 📊 End-to-End Vendor Performance Analysis Project

An end-to-end data analytics project using **PostgreSQL, Python, and Power BI** to evaluate vendor performance, sales, profitability, purchasing patterns, and inventory efficiency using 2024 retail and wholesale data.

The project transforms millions of raw transaction records into an analytical vendor-product dataset, investigates key business questions, and presents actionable findings through an interactive Power BI dashboard.

## 📌 Project Overview

Effective vendor and inventory management is essential for maintaining profitability and avoiding unnecessary stock costs. Businesses need to understand which vendors contribute the most to sales, which products generate better margins, whether larger purchases reduce unit costs, and where inventory is not moving efficiently.

This project analyses six source datasets containing sales, purchases, purchase prices, vendor invoices, opening inventory, and closing inventory.

The workflow combines SQL-based data preparation, Python-driven exploratory and statistical analysis, and Power BI visualisation to answer important business questions.

## 🎯 Business Objectives

- Identify products and brands that may benefit from promotional or pricing adjustments.
- Analyse top-performing vendors based on sales and purchase contribution.
- Evaluate the relationship between purchase order size and unit purchase cost.
- Identify vendors with low inventory turnover.
- Measure unsold inventory and capital tied up in stock.
- Compare profit margins across high-sales and low-sales products.
- Provide data-driven recommendations to improve purchasing and inventory decisions.

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| 🐘 PostgreSQL | Data storage, transformation, aggregation, and SQL analysis |
| 🐍 Python | Data cleaning, exploratory analysis, statistical testing, and visualisation |
| Pandas & NumPy | Data manipulation and numerical analysis |
| Matplotlib & Seaborn | Exploratory data visualisation |
| SciPy | Statistical hypothesis testing |
| SQLAlchemy | Connecting Python with PostgreSQL |
| 📊 Power BI | Interactive dashboard development |
| Jupyter Notebook | Python analysis environment |

## 📁 Project Structure

```text
End-to-End-Vendor-Performance-Analysis/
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
│
├── Vendor Performance Analysis Report.pdf
│
└── README.md
```

## ⚙️ Project Workflow

### 1️⃣ Data Preparation & SQL Analysis

The six raw datasets were imported into PostgreSQL to create a structured database for analysis.

Two SQL scripts were used:

- **Script 01 – Table Creation:** Created six tables with appropriate data types for the source datasets.
- **Script 02 – Exploratory Data Analysis:** Performed SQL queries covering data exploration, aggregation, joins, cleaning, derived metrics, and validation.

The purchase, sales, and freight data were aggregated and joined to create the final `vendor_sales_summary` table.

**Key operations:**

- Exploring source tables and transaction records.
- Aggregating purchase and sales information by vendor and product.
- Calculating vendor-level freight costs.
- Joining purchase, sales, and freight summaries.
- Retaining purchased products with no matching sales records.
- Handling missing values and inconsistent text fields.
- Creating calculated metrics such as gross profit, profit margin, stock turnover, and sales-to-purchase ratio.
- Validating the final table and identifying unsold products.

<badge color="success">SQL Output</badge>

**10,692 vendor-product records** across **18 columns**, covering 128 vendor names.

### 2️⃣ Python Analysis & Exploratory Data Analysis

After preparing the `vendor_sales_summary` table in PostgreSQL, the dataset was imported into Python using **SQLAlchemy and Pandas** for detailed exploratory data analysis and business-focused investigation.

The notebook uses Pandas, NumPy, Matplotlib, Seaborn, SciPy, and SQLAlchemy to examine data quality, understand distributions, identify business patterns, and perform statistical testing.

#### 🔹 Step 1: Database Connection & Data Loading

- Imported the required Python libraries for data manipulation, visualisation, and statistical analysis.
- Established a connection to PostgreSQL using SQLAlchemy.
- Loaded the `vendor_sales_summary` table into a Pandas DataFrame.
- Sorted the records by `totalpurchasedollars` in descending order.
- Included an alternative CSV-loading method for running the notebook without a database connection.

**Initial dataset:** 10,692 records and 18 columns.

#### 🔹 Step 2: Exploratory Data Analysis (EDA)

Performed an initial examination of the dataset to understand its structure, numerical distributions, and potential data-quality issues.

**Analysis included:**

- Inspected dataset dimensions and column names.
- Generated descriptive statistics using `df.describe()`.
- Examined numerical variables using histograms with KDE curves.
- Used box plots to identify extreme values and potential outliers.
- Investigated negative and zero values in important business metrics.

**Key observations:**

- Gross profit contained negative values, indicating products sold below their associated costs.
- Profit margin contained negative and undefined values, including negative infinity.
- Sales quantity and sales dollars contained zero values, indicating purchased products with no recorded sales.
- Purchase price, actual price, freight cost, and stock turnover showed considerable variation.

These observations helped identify records requiring further investigation before the main analysis.

#### 🔹 Step 3: Data Filtering & Preparation

After the initial EDA, the dataset was filtered to focus the subsequent profitability and performance analysis on products meeting the selected business conditions.

The following conditions were applied:

```python
df = df[
    (df["grossprofit"] > 0) &
    (df["profitmargin"] > 0) &
    (df["totalsalesquantity"] > 0)
].copy()
```

This excluded records with:
- Non-positive gross profit.
- Non-positive profit margin.
- Zero or negative sales quantity.

<badge color="success">Final filtered dataset</badge>

**8,564 records across 18 columns**, reduced from the original 10,692 records.

#### 🔹 Step 4: Post-Filtering Data Analysis

After filtering, the numerical distributions were examined again using histograms to understand the characteristics of the analytical dataset.

Categorical analysis was also performed using count plots to examine the most frequently occurring vendor names and product descriptions.

A correlation heatmap was generated to investigate relationships between numerical variables, including:

- Purchase price.
- Sales dollars.
- Gross profit.
- Profit margin.
- Purchase and sales quantities.
- Stock turnover.

This helped identify patterns and relationships between purchasing, sales, and profitability metrics.

#### 🔹 Step 5: Product Performance Analysis

Grouped product descriptions to evaluate sales performance and average profit margins.

The analysis identified products with:
- Sales in the bottom 15% of the distribution.
- Average profit margins in the top 15% of the distribution.

A scatter plot was created to compare sales against average profit margin, highlighting products that could be considered for promotional or pricing strategies.

#### 🔹 Step 6: Top Vendors & Products by Sales

Aggregated sales dollars to identify the top 10 vendors and top 10 product descriptions.

- Grouped sales by `vendor_name`.
- Grouped sales by `description`.
- Ranked both groups by total sales.
- Visualised the results using comparative bar charts.

This analysis highlighted the vendors and products contributing the highest sales revenue.

#### 🔹 Step 7: Vendor Purchase Contribution & Pareto Analysis

Aggregated purchase dollars, gross profit, and sales dollars by vendor to evaluate vendor contribution and purchasing dependency.

Calculated each vendor's percentage contribution to total procurement:

```python
vendor_performance["purchase_contribution%"] = (
    vendor_performance["totalpurchasedollars"] /
    vendor_performance["totalpurchasedollars"].sum()
) * 100
```

The analysis included:
- Ranking vendors by total purchase dollars.
- Calculating individual purchase contribution percentages.
- Identifying the top 10 vendors.
- Calculating cumulative purchase contribution.
- Creating a Pareto chart and donut chart to visualise vendor dependency.

#### 🔹 Step 8: Bulk Purchasing & Unit Cost Analysis

Investigated whether larger purchase quantities were associated with lower unit purchase costs.

Calculated unit purchase price:

```python
df["unitpurchaseprice"] = (
    df["totalpurchasedollars"] /
    df["totalpurchasequantity"]
)
```

Divided purchase quantities into three groups using `pd.qcut()`:

- Small
- Medium
- Large

Calculated average unit purchase price for each group and visualised the distribution using a box plot.

This analysis helped investigate the relationship between purchase volume and unit cost rather than assuming that larger orders automatically provide discounts.

#### 🔹 Step 9: Inventory Turnover Analysis

Examined inventory turnover to identify vendors associated with slower-moving products.

- Selected records with stock turnover below 1.
- Grouped the records by vendor.
- Calculated average stock turnover for each vendor.
- Sorted vendors in ascending order to identify the lowest turnover values.

This analysis helped highlight potential inventory management issues and vendors requiring further review.

#### 🔹 Step 10: Unsold Inventory & Capital Analysis

Calculated the estimated value of unsold inventory using the difference between purchased and sold quantities multiplied by purchase price.

```python
df["unsoldinventoryvalue"] = (
    df["totalpurchasequantity"] -
    df["totalsalesquantity"]
) * df["purchase_price"]
```

Then:

- Calculated the total unsold inventory value.
- Aggregated unsold inventory value by vendor.
- Ranked vendors based on the estimated capital tied up in unsold stock.
- Identified vendors contributing the most to the calculated inventory value.

#### 🔹 Step 11: Confidence Interval Analysis

Compared profit margins between high-sales and low-sales product records.

Defined the groups using sales-dollar quartiles:

- Top-sales group: records at or above the 75th percentile.
- Low-sales group: records at or below the 25th percentile.

Calculated the mean profit margin and 95% confidence interval for each group using the t-distribution.

Histograms were also used to visualise the margin distributions and compare the two groups.

#### 🔹 Step 12: Statistical Hypothesis Testing

Performed Welch's two-sample t-test to determine whether the mean profit margins differed significantly between the high-sales and low-sales groups.

**Hypotheses:**

- **Null Hypothesis (H₀):** There is no significant difference in mean profit margins between the two groups.
- **Alternative Hypothesis (H₁):** There is a significant difference in mean profit margins between the two groups.

Used SciPy's `ttest_ind()` with `equal_var=False` to perform Welch's t-test.

The analysis evaluated the resulting t-statistic and p-value using a 5% significance level.

A statistically significant difference was observed, with a p-value below 0.001.

#### 🔹 Step 13: Exporting the Final Analytical Dataset

After completing the analysis, the filtered DataFrame was exported to CSV for use in Power BI.

```python
df.to_csv("vendor_sales_summary_final.csv", index=False)
```

**Final output:** `vendor_sales_summary_final.csv`

This file contains the 8,564 filtered records and 18 columns used as the basis for the Power BI dashboard.

**Python Analysis Outcome:** The Python workflow covered exploratory data analysis, data filtering, product and vendor performance, procurement contribution, purchasing behaviour, inventory analysis, and statistical testing. The final exported dataset provided the input for interactive Power BI visualisation.

### 3️⃣ Power BI Dashboard Development

An interactive Power BI dashboard was developed to present the key findings and help explore vendor performance, profitability, and inventory-related metrics.

**Dashboard highlights:**

- KPI cards for Total Sales, Total Purchase, Gross Profit, Profit Margin, and Unsold Capital.
- Top vendors by sales.
- Top brands by sales.
- Vendor sales versus gross profit.
- Unsold capital by brand.
- Lowest inventory turnover vendors.
- Bulk buying versus unit cost analysis.
- Filters for exploring vendor, brand, and promotional opportunities.

The dashboard uses the filtered dataset of 8,564 profitable vendor-product records. Therefore, its figures should be distinguished from the full-data totals used in the broader inventory analysis.

## 📈 Key Business Findings

### 💰 1. Overall Business Performance

The analysis of the filtered dashboard dataset revealed:

| Metric | Value |
|---|---:|
| Analytical Records | 8,564 |
| Total Sales | $441.41M |
| Total Purchases | $307.34M |
| Gross Profit | $134.07M |
| Average Product Profit Margin | 38.7% |
| Total Profit Margin | 30.4% |
| Unsold Capital | $2.71M |

The average product margin and total profit margin represent different calculations. The 38.7% figure is the simple average of product margins, while 30.4% is calculated using total gross profit divided by total sales.

### 🏷️ 2. Brands for Promotional or Pricing Adjustments

Products were evaluated using sales performance and profit margin.

- 198 products met the criteria of being in the bottom 15% of sales and top 15% of average margin.
- Together, these products generated approximately $55.9K in sales.
- A more focused shortlist identified 37 products with sales between $5K and $50K, at least 50% margin on units sold, and at least 80% sell-through.
- These shortlisted products generated approximately $715K in sales.

Examples included Cline Cashmere Red, Frontera Chardonnay, Sebastiani Chardonnay, 13 Celsius Sauvignon Blanc, and True Myth Cabernet.

**💡 Business implication:** A focused promotional strategy may be more useful than promoting every low-sales, high-margin product.

### 🏢 3. Top Vendors & Purchase Contribution

The following vendors generated the highest sales in the full dataset:

| Vendor | Sales |
|---|---:|
| Diageo North America | $68.7M |
| Martignetti Companies | $41.0M |
| Pernod Ricard USA | $32.3M |
| Jim Beam Brands | $31.9M |
| Bacardi USA | $25.0M |
| Constellation Brands | $24.5M |
| E & J Gallo Winery | $18.6M |
| Brown-Forman | $18.5M |
| Ultra Beverage | $17.8M |
| M S Walker | $15.4M |

**Top 5 brands by sales:**

1. Jack Daniels No 7 – $7.96M
2. Tito's – $7.40M
3. Grey Goose – $7.21M
4. Captain Morgan Spiced – $6.36M
5. Absolut 80 – $6.24M

**📌 Vendor dependency finding:**

- The top 10 vendors accounted for 65.3% of total purchases.
- The remaining 118 vendors accounted for 34.7%.
- Diageo North America alone represented 15.8% of purchases.

**💡 Business implication:** The business has a considerable purchasing dependency on a relatively small group of vendors. Diversifying supply and reviewing vendor agreements could help reduce supply and pricing risks.

### 📦 4. Impact of Bulk Purchasing on Unit Cost

The relationship between purchase order size and unit purchase cost was analysed.

| Order Size Group | Average Unit Cost |
|---|---:|
| Smallest Quarter | $33.31 |
| Second Quarter | $15.84 |
| Third Quarter | $13.54 |
| Largest Quarter | $9.04 |

Although average unit cost decreased as order size increased, further investigation showed that 5,316 products with at least 10 purchase orders of different sizes maintained the same unit price across their orders.

**🔎 Key finding:** The lower average cost for larger orders is explained by product mix rather than proven bulk purchasing discounts.

**💡 Business implication:** Businesses should evaluate vendor pricing at the individual product level before assuming that larger purchase quantities automatically result in lower unit costs.

### 🔄 5. Inventory Turnover Analysis

Inventory turnover was examined to identify vendors whose supplied products were not selling as quickly as expected.

- 101 out of 128 vendors sold fewer units than they supplied during 2024.
- Among vendors with more than $100K in purchases, the following had the lowest turnover:

| Vendor | Inventory Turnover |
|---|---:|
| Bully Boy Distillers | 0.83 |
| Duggans Distilled Products | 0.84 |
| Sea Breeze Cellars | 0.84 |
| Sea Hagg Distillery | 0.85 |
| Stoli Group (USA) | 0.87 |

The turnover figures represent units sold divided by units purchased.

**💡 Business implication:** Vendors with consistently low turnover should be reviewed to identify slow-moving products and improve future purchasing decisions.

### 🏦 6. Unsold Inventory & Capital Analysis

Inventory analysis revealed a significant amount of capital tied up in products that were purchased in greater quantities than they were sold.

- Closing inventory at cost increased from $46.9M to $55.4M.
- This represents an increase of approximately $8.5M, or 18%.
- Surplus purchases across products totalled approximately $15.6M.
- 178 products were purchased but never sold, representing approximately $282K in purchases.

**Vendors with the highest surplus purchases:**

| Vendor | Surplus Purchases |
|---|---:|
| Martignetti Companies | $1.93M |
| Diageo North America | $1.66M |
| Ultra Beverage | $1.48M |
| Jim Beam Brands | $1.14M |
| Perfecta Wines | $0.92M |

**Brands with the largest surplus purchases:**

- Smirnoff Traveler – approximately $170K.
- Johnnie Walker Black Label – approximately $149K.
- Maker's Mark – approximately $130K.

**💡 Business implication:** Reviewing reorder quantities and identifying slow-moving inventory can help reduce excess stock and release working capital.

### 📊 7. Profit Margin Comparison

Profit margins were compared between low-sales and high-sales products using the filtered dataset.

| Group | Average Profit Margin | 95% Confidence Interval |
|---|---:|---:|
| Low-sales products | 41.6% | 40.5%–42.6% |
| Top-sales products | 31.2% | 30.7%–31.6% |

Low-sales products showed a higher average margin than top-sales products in this comparison.

However, the comparison uses sales minus purchases and excludes loss-making products. It should not be interpreted as proof that low-selling products are generally more profitable.

### 🧪 8. Statistical Validation

Statistical tests were conducted to evaluate whether the observed margin differences were meaningful.

**Welch's Two-Sample t-test**

- Test statistic: -17.67
- p-value: less than 0.001
- Result: A statistically significant difference in mean profit margins was observed between the low-sales and top-sales groups in the filtered dataset.

**Mann–Whitney U Test**

The analysis was also repeated on all sold products using margins calculated on units sold.

- Median margin for top-sales products: 31.7%.
- Median margin for low-sales products: 32.9%.
- Sample size: 2,629 products in each group.
- p-value: less than 0.001.

Although the difference was statistically detectable, the median margins were relatively close.

**Conclusion:** The statistical results suggest that the difference in average margins depends on the calculation and filtering method. Higher-margin low-sales products exist, but the results do not establish a reliable general pattern that low-selling products are more profitable.

## 🖥️ Power BI Dashboard

The dashboard brings the major business findings together in an interactive view.

![Vendor Performance Analysis Dashboard](dashboard_image/dashboard_img.png)

**The dashboard helps users explore:**

- Overall sales, purchase, and profitability performance.
- Vendor contribution and sales rankings.
- Brand-level sales performance.
- Unsold capital across products.
- Vendors with low inventory turnover.
- The relationship between purchase quantity and unit cost.
- Products that may require promotional or pricing attention.

## 🚀 Final Business Recommendations

Based on the analysis, the following actions could help improve business performance:

| Priority | Recommendation | Supporting Finding |
|---|---|---|
| 1 | Improve inventory and reorder planning | $15.6M in surplus purchases and an 18% increase in closing stock |
| 2 | Review vendor pricing and volume agreements | Larger order groups had lower average unit costs, but individual product prices remained unchanged across order sizes |
| 3 | Reduce vendor dependency | Top 10 vendors accounted for 65.3% of purchases |
| 4 | Review below-cost product pricing | 104 products were sold below purchase cost, resulting in approximately $0.27M in losses |
| 5 | Test targeted promotions | 37 shortlisted products generated approximately $715K in sales |
| 6 | Identify and clear dead stock | 178 products were purchased but never sold, representing approximately $282K |
| 7 | Standardise reporting measures | Dashboard and full-dataset figures use different filters and margin calculations |

## 📦 Project Deliverables

- PostgreSQL table creation and analysis scripts.
- Python Jupyter Notebook containing data exploration, analysis, and statistical testing.
- SQL vendor-product summary dataset.
- Filtered analytical dataset used for the dashboard.
- Interactive Power BI dashboard file.
- Dashboard screenshot.
- Detailed Vendor Performance Analysis Report.

## 🧠 Skills Demonstrated

- Data cleaning and preparation.
- SQL querying, joins, aggregation, and calculated metrics.
- Exploratory Data Analysis.
- Business and vendor performance analysis.
- Inventory and profitability analysis.
- Data visualisation and dashboard development.
- Statistical hypothesis testing.
- Translating analytical findings into business recommendations.

## 🏁 Conclusion

This project demonstrates how raw transaction data can be transformed into meaningful business insights through an end-to-end analytics workflow.

The analysis highlights strong sales and profitability, but also reveals opportunities to improve inventory planning, manage vendor dependency, and review purchasing decisions. By combining PostgreSQL, Python, and Power BI, the project provides a structured approach to understanding vendor performance and supporting data-driven business decisions.

## 👨‍💻 Author

**Sujal Mondal**

- 🐙 GitHub: [CodeWithSujal28](https://github.com/CodeWithSujal28)
- 💼 LinkedIn: [Connect with me](https://www.linkedin.com/in/sujal-mondal/)

If you find this project useful, feel free to explore the repository and share your feedback.

⭐ If you like this project, consider giving the repository a star!
