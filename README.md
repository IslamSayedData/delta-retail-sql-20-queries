# Delta Retail — SQL Analysis Project

**مشروع تدريبي للبورتفوليو — بيانات تجريبية مولّدة للتعلّم (مش بيانات شركة حقيقية).**
**Portfolio training project — synthetic dataset created for learning, not real company data.**

---

## المشروع / The project

Delta Retail: شركة تجزئة مصرية افتراضية بتبيع إلكترونيات وأجهزة منزلية وأثاث عبر ٣ قنوات (Online, Retail Store, Wholesale).

A fictional Egyptian retailer of electronics, home appliances and furniture selling through 3 channels.

| Table | Rows | Contents |
|---|---|---|
| customers | 300 | customer_id, name, city, governorate, segment, join_date |
| products | 41 | product_id, name, category, sub_category, unit_cost, list_price |
| orders | 898 | order_id, order_date, customer_id, channel |
| order_items | 1,712 | line items: quantity, unit_price, discount, sales, cost, profit |

الفترة: يناير ٢٠٢٤ – نوفمبر ٢٠٢٥. المبالغ بالجنيه المصري (EGP).

## التشغيل / How to run

### بالعربي
1. نزّل **DB Browser for SQLite** (مجاني): https://sqlitebrowser.org
2. افتح ملف `delta_retail.db` منه.
3. افتح تاب **Execute SQL**، افتح ملف `queries.sql`، ونفّذ أي استعلام بالزرار.
4. لو حابب تبني القاعدة بنفسك: نفّذ `schema.sql` الأول، وبعدين استورد ملفات CSV من فولدر البيانات.

### English
1. Install the free **DB Browser for SQLite**: https://sqlitebrowser.org
2. Open `delta_retail.db`.
3. Open the **Execute SQL** tab, load `queries.sql`, and run any query.
4. To rebuild from scratch: run `schema.sql`, then import the CSV data files.

## ما الذي يثبته المشروع / What this project demonstrates

- Joins across a 4-table relational model
- Aggregation with GROUP BY / HAVING
- Subqueries (nested, correlated)
- CTEs and window functions: `LAG`, `ROW_NUMBER`, `RANK`, `NTILE`, running totals
- Business analysis: monthly trends, YoY growth, Pareto (80/20), RFM customer segmentation, discount-margin trade-off, seasonality, channel economics

## الاستعلامات / The 20 queries

| # | Question | Technique |
|---|---|---|
| Q1–Q3 | Explore data; filter by channel/date; premium products | SELECT, WHERE, ORDER BY |
| Q4–Q7 | Category P&L; top governorates; basket size; discount vs margin | GROUP BY, HAVING |
| Q8–Q10 | Top customers (LTV); above-average products; price vs category average | Joins, subqueries |
| Q11–Q15 | MoM growth; running total; top-3 per category; Pareto; RFM segmentation | CTEs, window functions |
| Q16–Q20 | Channel AOV & growth; segment value; category seasonality; discount volume; YoY by month | Business analysis |

## أهم النتائج / Key findings (from this dataset)

- Electronics drives ~54% of revenue; Furniture has the highest margin.
- November is the peak sales month in both years (11.11 / Black Friday effect).
- Discounts at 15–20% cut margin roughly from 29–30% to ~17% — discounting buys volume, not profit.
- "Champions" customers (RFM) are ~18% of the customer base but hold the highest lifetime value.

---

Part of my data analytics portfolio: https://islam-abed.pages.dev
