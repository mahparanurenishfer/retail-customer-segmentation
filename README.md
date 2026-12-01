# Online Retail: Customer Segmentation & Retention (SQL + Python)

**Who are this retailer's most valuable customers, who is slipping away, and where should marketing effort go?**

I analysed **1.07 million transactions** from a UK online gift retailer (Dec 2009 to Dec 2011) using **SQL (DuckDB)** for cleaning and modelling, and **Python (pandas, Matplotlib)** for analysis and charts.

![Customer segments](images/rfm_segments.png)

## Key findings
- **Champions are 25% of customers but 69% of revenue.** The top 20% of customers generate **77%** of all sales.
- **349 "can't lose them" customers** used to order often (median 6 orders, £1,765 spend) but have been silent for about 11 months. Together they represent **£1.07M** in past spend, the clearest win-back opportunity.
- **Repeat buying is weak.** Only about **1 in 5** new customers buys again in any given later month.
- **Sales are strongly seasonal.** Revenue roughly doubles from September to November, peaking at **£1.45M in Nov 2011**.
- **13% of revenue comes from guest checkouts**, and **7.4%** of sales value is later cancelled.

## Recommendations
| Finding | Action |
|---|---|
| Champions drive 69% of revenue | Loyalty tier and early access to the autumn range; monitor key-account order frequency monthly |
| £1.07M "can't lose them" segment | Personalised win-back campaign in August, before the autumn peak |
| About 20% repeat rate after the first order | Second-order incentive plus a 30-day follow-up email for new customers |
| September to November peak | Plan stock, staffing and campaign budget around Q4 |
| 13% guest revenue | Encourage account creation so these buyers can be segmented too |

## Charts
| Monthly revenue | Revenue concentration |
|---|---|
| ![Monthly revenue](images/monthly_revenue.png) | ![Pareto](images/pareto.png) |

![Cohort retention](images/cohort_retention.png)

## How it works
| Step | File | What it does |
|---|---|---|
| 1 | [`sql/01_clean.sql`](sql/01_clean.sql) | Removes 34K duplicate lines, separates cancellations, and drops zero-price lines and non-product codes (postage, fees, adjustments) |
| 2 | [`sql/02_rfm.sql`](sql/02_rfm.sql) | Scores each customer 1 to 5 on Recency, Frequency and Monetary value with `NTILE`, then maps the scores to 7 segments |
| 3 | [`sql/03_cohorts.sql`](sql/03_cohorts.sql) | Groups customers by first-purchase month and measures how many return each month after |
| 4 | [`sql/04_kpis.sql`](sql/04_kpis.sql) | Monthly revenue, orders and AOV, the Pareto share, and top countries |
| 5 | [`notebooks/customer_segmentation.ipynb`](notebooks/customer_segmentation.ipynb) | Runs the SQL, builds the charts and writes up the findings |

**SQL techniques:** CTEs, window functions (`NTILE`, `PERCENT_RANK`, `SUM() OVER`), `CASE` logic, date functions, joins and aggregation.

## Run it yourself
```bash
pip install -r requirements.txt
python src/download_data.py          # downloads the data from UCI (about 45 MB)
jupyter notebook notebooks/customer_segmentation.ipynb
```

## Data and limitations
- **Source:** [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), UCI Machine Learning Repository (Chen, 2019), licensed CC BY 4.0.
- Many customers are wholesalers, so order values are higher than typical consumer retail.
- Segment thresholds are rule-based. The Dec 2009 cohort is excluded from the retention view because it includes pre-existing customers, and Dec 2011 is a partial month.

## Skills shown
SQL · data cleaning · customer segmentation (RFM) · cohort analysis · Python (pandas, Matplotlib) · data visualisation · turning analysis into business recommendations
