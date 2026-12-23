# Household Segmentation and Churn Analysis for a Grocery Retailer

## Project Overview

This project segments 2,500 grocery households by how recently, how often and how much they shop (RFM), flags the households that have gone quiet, and presents the results in a Power BI dashboard. It uses 2.6 million transaction lines from dunnhumby's The Complete Journey dataset. SQL Server prepares the data, Python builds the scores, segments and churn flag, and Power BI answers six business questions that were written into a requirements document before any analysis began.

| | |
|---|---|
| Households | 2,500 |
| Shopping trips (baskets) | 275,892 |
| Transaction lines after cleaning | 2,581,304 |
| Period covered | 711 days |
| Revenue | $8.06M |
| Segments | 6 |
| Churn flag | No purchase in 45 or more days, tested on a hold-out window |

---

## Business Problem

A grocery retailer with a loyalty programme has no structured view of which households drive its revenue or which are shopping less. Without one, retention and marketing effort cannot be ranked by customer value or by risk of loss.

Grocery shoppers visit often. The median household in this data makes a trip about every 9 days, so a churn rule borrowed from occasional-purchase retail, such as 90 days without a purchase, would flag a household long after it had gone. The inactivity threshold here is set from the data instead.

---

## Business Questions Answered

The analysis answers six questions, written up in the [business requirements document](docs/Business_Requirements_Document.docx).

| Question | Answer |
|---|---|
| 1. Which segments generate the most revenue, and how concentrated is revenue among households? | Champions are 21% of households and 47.9% of revenue. Champions and Loyal together are 46.5% of households and 73.7% of revenue. |
| 2. Which households have been inactive for 45 or more days, and how much past revenue do they represent? | 345 households (13.8%), all in At Risk (60) or Lost (285). They account for $393K, 4.9% of revenue. |
| 3. How do revenue and active households trend over the two years? | The household base stays nearly full: 84% to 94% of households shop in any given calendar month. Revenue per month is lower in the first five months of data than afterwards, and the data does not show why. Dates are derived, so the charts are not read as seasonality. |
| 4. What do the segments buy? | Overall, GROCERY is 50.8% of revenue and appears in 78% of baskets, and the top five departments hold 84.4%. The category table and chart respond to the Segment slicer, so each segment's mix can be read directly. |
| 5. Do high-value segments win through more trips or larger baskets? | More trips. Champions make about 240 trips per household against 110 overall, while average spend per trip stays between about $28 and $34 in every segment. |
| 6. What action should the business take for each segment? | See the recommendations section. |

---

## Key Findings

| Segment | Households | Share of households | Revenue | Share of revenue | Revenue per household |
|---|---|---|---|---|---|
| Champions | 536 | 21.4% | $3.86M | 47.9% | $7,202 |
| Loyal | 627 | 25.1% | $2.08M | 25.8% | $3,318 |
| At Risk | 329 | 13.2% | $1.08M | 13.4% | $3,283 |
| Lost | 646 | 25.8% | $0.58M | 7.1% | $892 |
| Promising | 213 | 8.5% | $0.26M | 3.3% | $1,242 |
| Needs Attention | 149 | 6.0% | $0.20M | 2.4% | $1,316 |

| Finding | Evidence |
|---|---|
| A fifth of households produce almost half of revenue. | Each Champions household averages $7,202, 2.2 times the $3,223 overall average. |
| The largest segment by headcount is among the smallest by revenue. | Lost holds 25.8% of households and 7.1% of revenue, at $892 per household. |
| Frequency drives value more than basket size. | The segments with the largest baskets (Needs Attention, Promising, Lost, at about $31 to $34) make the fewest trips, about 30 to 40 per household. |
| Inactive households hold little revenue. | 13.8% of households hold 4.9% of revenue. A churned At Risk household averaged $3,370 in past spend, close to the overall average. A churned Lost household averaged $669. |
| A 90-day rule would have missed most households that stopped shopping. | In the hold-out test, 92.9% of households bought again. A 90-day rule would have caught only about 40% of those that did not. |
| Recency alone overstates loss. | 277 of the 646 Lost households bought within the previous 30 days. Only 145 have been silent for more than 90 days. |
| Revenue sits in a few departments. | The top five hold 84.4%. DRUG GM lists 31,385 products and earns 13.1% of revenue. Fuel (KIOSK-GAS) is 6.8% of revenue from 16 products. |
| Nearly every household buys the main departments. | Dividing each department's revenue by its revenue per household gives about 2,500 households for GROCERY, 2,490 for DRUG GM and 2,460 for PRODUCE. Fuel reaches about 1,370, roughly 55%. |

---

## Dashboard Structure

The dashboard has a home page and two analysis pages. Every page has slicers for month, quarter, year, category, segment and churn status, a Clear all slicers button and a back button.


** Page 1 - Home: ** Headline numbers, navigation to the two pages, a glossary of Churned, Recency, Frequency, Monetary and revenue per household 

![Home page](powerbi/images/01_home.png)

** Page 2 - Business Overview: ** Cards for revenue, households, churned % and revenue per household. A toggle switches between a Households view (households by segment, churned households by segment) and a Revenue view (revenue by segment, share of revenue by segment). Month, quarter and year line charts sit underneath.

![Buisness Overview Revenue](powerbi/images/02_overview_revenue.png)

![Buisness Overview Household](powerbi/images/03_overview_household.png)

** Page 3 - Segment & Product Performance: ** A toggle switches between a Segments view (segment summary table, scatter of trips per household against average spend per trip) and a Category view (category summary table, top five categories by revenue per household). Churned % by month, quarter and year sit underneath.

![Segment performance](powerbi/images/04_segment_performance.png)

![Category performance](powerbi/images/05_category_performance.png)

The category chart divides revenue by the households that bought in that category, not by all 2,500. The churned % charts show the share of households active in each period that are flagged at the end of the data, so periods near the end read low by construction. They are not a churn trend.

---

## My Thinking Process

I wrote the requirements document first and tied every chart to one of its six questions. The unit of analysis is the household, because the loyalty ID may cover several shoppers, so I use the word household throughout.

I kept the raw data untouched. The CSV loaded as text because typed columns caused import errors, and a separate step converted it. That step found 63 values (29 in sales value and 34 in retail discount) that failed a direct conversion. They were floating-point residue in scientific notation, such as 5.55E-17, so I rounded them to cents and kept the rows.

For the zero-value rows I compared three options. Keeping them in a separate table added a table to maintain. Removing only the 592 baskets made entirely of such rows kept more coupon data. Removing every zero-quantity, zero-sales row was the simplest rule to explain, and promotion analysis was outside my scope, so I chose it and recorded its cost: the removed rows held about 24% of all coupon discount. I put the rule in SQL so that Python and Power BI read identical data.

My first instinct for churn was a fixed number of days. The data argued against it. The typical household shops every 6 days, and pooling all gaps lets heavy shoppers dominate the distribution. So I flagged households as of day 622, checked who returned in the last 89 days of data, and compared thresholds. Precision improved only a little past 45 days while more leavers were missed, so I used 45, and described the flag as a risk signal because two thirds of flagged households came back.

I kept the churn flag out of the segment rules. If segments depended on it, a chart of churn by segment would only restate the rules. Recency also builds the segments, so households with recent purchases can never be flagged. That is why churned households appear only in At Risk and Lost.

I checked what each score means before building segments. Many households last shopped within two days, so the top Recency score covers days 1 to 2 and holds 629 households, and the bottom score covers days 29 to 658. Later, a check of each segment's score ranges against the rules caught a mislabelled branch in my segment function. I kept the name Lost, but treat it as a relative label (low frequency, not recent), because many of those households were still shopping.

In Power BI I joined the household table to the transaction table by relationship, not by copying scores onto 2.6 million lines. Baskets are counted with a distinct count, since each row is a product line.

I left out promotion analysis and demographics. Demographics exist for only 801 of the 2,500 households, so any finding would describe a third of the base.

---

## Data Source

The Complete Journey, published by dunnhumby ([Kaggle copy](https://www.kaggle.com/datasets/frtgnn/dunnhumby-the-complete-journey)). It holds the grocery purchases of 2,500 frequent-shopper households.

I used the transaction file (2,595,732 rows) and the product file. The demographic, campaign, coupon and display files are not used. Raw files are not in this repository because of their size and the source's terms.

Dates are anonymised. Transactions carry a day number (1 to 711) and a week number. For charting, day 1 is mapped to an assumed start of 2021-08-01, which puts day 711 on 2023-07-12. These are not the real calendar dates.

"Nature's Basket" in the dashboard is a presentation label with no affiliation to any retailer of that name.

---

## Tools and technology

| Stage | Tool |
|---|---|
| Data preparation | SQL Server |
| Scoring, segmentation and churn flag | Python 3, pandas, SQLAlchemy, pyodbc, Jupyter Notebook |
| Dashboard | Power BI (Power Query, DAX) |
| Documentation | Business requirements document |

---

## Scoring and Segments

Each measure is split into five equal-count groups and scored 1 to 5, with 5 best. Recency is scored in reverse so the most recent shoppers score 5. Many households last shopped within two days, so the top Recency score covers days 1 to 2 (629 households), and the lowest covers days 29 to 658.

Segments come from the scores alone.

| Segment | Rule |
|---|---|
| Champions | R, F and M all 4 or above |
| Loyal | R and F both 3 or above (not Champions) |
| At Risk | R 2 or below, F 3 or above |
| Promising | R 4 or above, F 2 or below |
| Needs Attention | R equal to 3, F 2 or below |
| Lost | R 2 or below, F 2 or below |

"Lost" is a relative label meaning low frequency and not recent compared with other households. It is not a confirmed departure.

The churn flag is separate: Recency above 45 days. It is calculated independently of the segment rules, so churned households can be counted inside each segment.

---

## Project Workflow

```
transaction_data.csv
   -> raw.transaction_data          2,595,732 rows, all text
   -> clean.transaction_typed       2,595,732 rows, typed
   -> clean.transaction_clean       2,581,304 rows, empty lines removed
   -> pandas: 275,892 baskets
   -> household table (R, F, M) -> scores -> segments + churn flag
   -> clean.household_rfm           2,500 rows, written back to SQL Server
   -> Power BI: household_rfm + transaction_clean + product + date_dim
```

1. Write the business requirements document and six business questions.
2. Load the CSV into SQL Server as text and check the row count against the file.
3. Convert the types, investigate the values that fail, and build the typed table.
4. Check IDs, negative values, duplicates and zero-value rows, then build the clean table.
5. Read the clean table into Python and reconcile rows, households and total sales with SQL.
6. Group to baskets, then to households, and calculate recency, frequency and monetary values.
7. Score each measure from 1 to 5 and assign segments by rule.
8. Calibrate the churn threshold on a hold-out window.
9. Write the household table back to SQL Server.
10. Build the Power BI model (relationships, a date table, distinct-count measures) and the dashboard.
11. Check that every dashboard total reconciles with the earlier stages.

---

## Recommendations

The recommendations follow from the descriptive findings above. None has been tested.

| Segment | Action |
|---|---|
| Champions | Protect visit frequency with loyalty rewards, and watch for any fall in trips. |
| Loyal | Encourage more frequent visits, since frequency is what separates them from Champions. |
| At Risk | First priority for win-back. These households are worth about as much as the average household, and 60 of them are already past 45 days. |
| Promising | Build visit frequency while these households are still shopping recently. |
| Needs Attention | Send low-cost reminders. |
| Lost | Use automated, low-cost outreach only, and check recent activity first, because 43% shopped within the last 30 days. |

---

## Validation

Reconciliation checks run at every stage. The Python table matches SQL on rows (2,581,304), households (2,500) and total sales ($8,057,463.08), and the Power BI cards show the same totals. A check of each segment's score ranges against the rules caught a labelling error in the segment function, which was fixed before the dashboard was built.

The 45-day threshold was tested on a hold-out window. Taking day 622 as "today", households silent for more than N days were flagged, and the last 89 days of data (623 to 711) showed who bought again. Overall, 92.9% of the 2,499 tested households returned.

| Days silent (N) | Households flagged | Share of flagged that returned |
|---|---|---|
| 14 | 790 | 80.9% |
| 21 | 585 | 76.9% |
| 30 | 447 | 72.3% |
| 45 | 313 | 66.5% |
| 60 | 252 | 63.9% |
| 90 | 183 | 61.7% |

At 45 days, about a third of flagged households did not return, against about 7% of all households. Past 45 days the share of true leavers among the flagged rises by only two to three points per step, while the number of leavers caught keeps falling. A 90-day rule would have caught only about 40% of the households that stopped shopping. Even at 45 days most flagged households came back, so the flag is a risk signal and not proof that a household has left.

---

## Limitations

- Dates are derived from an assumed start, so trends are relative. The time charts group by calendar month, quarter and year across a 23-month window, so each month name appears twice and the first and last years are partial. They are not read as seasonality.
- The churned % charts fall toward the end of the data by construction, because households that bought in the final 45 days cannot be flagged.
- Scores are relative rankings. They show how a household compares with the others, not how long it has been silent.
- The churn flag is one snapshot at the end of the data, and it is a risk signal. At 45 days, two thirds of the flagged households in the hold-out test bought again.
- Fuel and other non-merchandise departments (about 8% of revenue) count toward frequency and spend. Trips made only of fuel were not separated, so heavy fuel buyers may look more loyal to grocery than they are.
- A household may contain several shoppers.
- The removed zero-value rows held $10,328.53 of coupon discount, about 24% of the total. This does not affect RFM or churn, but any coupon analysis should start from `clean.transaction_typed`.
- The analysis is descriptive. It does not show why households behave as they do.

---

## Repo structure

```
├── README.md
├── docs/
│   ├── Business_Requirements_Document.docx
├── sql/
│   ├── 01_setup_and_raw_import.sql
│   ├── 02_typecast_and_typed_table.sql
│   ├── 03_quality_checks_and_clean_table.sql
├── notebooks/
│   └── rfm_segmentation_churn.ipynb
├── powerbi/
    ├── grocery-rfm_dashboard.pbix
    ├── images/
    ├── 01_home.png
    ├── 02_overview_revenue.png
    ├── 03_overview_households.png
    ├── 04_segment_performance.png
    └── 05_category_performance.png

```
---

## Credits
Data: The Complete Journey, dunnhumby. "Nature's Basket" appears in the dashboard branding as a presentation label only, with no affiliation to any retailer of that name.

## Author

Aditi Shaktawat | [LinkedIn](https://www.linkedin.com/in/aditi-shaktawat/)
*Independent portfolio project using a public dataset. Not affiliated with Nature's Basket.*