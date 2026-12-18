# Olist Delivery Delays & Review Impact — SQL Portfolio

## Executive Summary

This portfolio analyzes e-commerce fulfillment and review data across **95,824 unique delivered orders** (6,381 late orders; **6.66% baseline late rate**) from the Brazilian Olist marketplace to quantify how delivery delays erode ratings, pinpoint geographic and threshold cliffs, and isolate the operational stage driving late shipments.

**Three headline findings emerged:**

1. **Late deliveries trigger a 2.02-star rating collapse.** On-time orders average **4.29 stars** (62.27% 5-star; 6.58% 1-star, n=89,443), whereas late orders drop to **2.27 stars** (16.53% 5-star; 53.69% 1-star, n=6,381).
2. **Review sensitivity steepens sharply past 3 days late.** Orders arriving early average **4.29 stars** (n=88,163), on-estimate orders average **4.04 stars** (n=1,280), **1–3 days late** falls to **3.29 stars** (n=1,852), and **4+ days late** plunges to **1.86 stars** (n=4,529—over 70% of all late orders).
3. **Carrier transit is the primary root cause.** Using median (`PERCENTILE_CONT(0.5)`) as the primary metric, median carrier transit jumps from **7.00 days** (On-Time) to **26.00 days** (Late, **+19.00 days**), while purchase-to-carrier handoff shifts modestly from **2.00** to **4.00 days** (**+2.00 days**) and handoff vs. shipping limit stays ahead of deadline (**-2.00** vs. **-3.00 days**).

All analysis was conducted in **PostgreSQL 17 (pgAdmin)**, with exported charts generated in **Python (Pandas, Matplotlib)** — PNGs included in `/visualizations`. This project demonstrates the analytical rigor, data hygiene, and business communication skills required for Marketing Data Analyst and Business Intelligence Analyst roles.

---

## Overview

This project analyzes order fulfillment, seller locations, delivery timing, and customer review scores for the Olist e-commerce dataset. The analysis translates core post-purchase experience questions into modular PostgreSQL queries, deduplicated grains, and actionable logistics recommendations.

**Data Source:** Kaggle — *Brazilian E-Commerce Public Dataset by Olist* (`orders`, `order_items`, `order_reviews`, and seller-state mapping tables).

**Scope & Target Metrics:** 95,824 deduplicated delivered orders (`order_status = 'delivered'`, non-null delivery dates), evaluated using late delivery rate (%), average review score, 1-star/5-star share (%), delay-bucket review curves, and median stage durations (`PERCENTILE_CONT(0.5)`).

---

## Business Questions

1. **Late Delivery Review Impact:** How do average review scores and 1-star vs. 5-star distributions differ between on-time and late deliveries?
2. **Seller State Performance:** Which seller states have the highest late delivery rates and steepest review score drops—and how do volume leaders compare to rate outliers?
3. **Delay Sensitivity Curve:** How do average review scores and order volumes behave across four calendar-day buckets (`Early`, `On Estimate`, `1-3 Days Late`, `4+ Days Late`)?
4. **Root-Cause Timing Gaps:** Between seller handoff and carrier transit, which stage drives late deliveries based on median day gaps?

---

## Analysis Approach

### 1. Late Delivery Review Impact

**Methodology:** Deduplicated `order_reviews` to 1 row per `order_id` (`AVG(review_score::numeric)`), classified delivered orders as `On-Time` or `Late` using calendar-date casting (`::date`), and computed order counts, share (%), average score, and 1-star/5-star percentages.

**Visualization:**
![Impact of Late Deliveries on Customer Review Scores](visualizations/01_late_delivery_review_impact.png)

**Key Findings:**
- **On-Time orders** average **4.29 stars** across **89,443 orders** (93.34%), with **62.27%** 5-star and only **6.58%** 1-star reviews.
- **Late orders** average **2.27 stars** across **6,381 orders** (6.66%), flipping the distribution to **53.69%** 1-star and **16.53%** 5-star reviews.

**Business Insight:**
Even though late deliveries represent 6.66% of volume, the majority-1-star flip drags down overall marketplace ratings and inflates support escalations.

---

### 2. Seller State Performance

**Methodology:** Joined deduplicated delivered orders and reviews to seller-state attributes to calculate total orders, late orders, late rate (%), on-time vs. late average scores, and review score drop by `seller_state`.

**Visualization:**
![Late Delivery Rate vs. Review Score Drop by Seller State](visualizations/02_late_delivery_by_seller_state.png)

**Key Findings:**
- **Rate outlier:** **`MA`** posts the highest late delivery rate at **18.44%** (71 / 385; rating drop **2.09** from 4.40 to 2.31).
- **Volume driver:** **`SP`** accounts for the bulk of late shipments at **7.21%** (4,913 / 68,167; rating drop **1.99** from 4.27 to 2.28), alongside **`PR`** (**5.21%**, 389 / 7,461, drop **2.28**) and **`MG`** (**4.63%**, 356 / 7,681, drop **1.85**).
- **Severity spread:** Smaller cohorts show sharp swings, such as **`MT`** (late avg **1.80**, drop **2.50**, n=5 late) versus **`ES`** (late avg **3.17**, drop **1.04**, n=18 late).

**Business Insight:**
Fixing `SP`, `PR`, and `MG` moves the largest absolute number of unhappy customers, while targeted audits in `MA` address an outsized regional failure rate.

---

### 3. Delay Sensitivity Curve

**Methodology:** Bucketed `order_delivered_customer_date::date - order_estimated_delivery_date::date` into `Early`, `On Estimate`, `1-3 Days Late`, and `4+ Days Late`, computing order counts and average review scores.

**Visualization:**
![Review Score Sensitivity Across Delivery Delay Buckets](visualizations/03_delay_sensitivity_curve.png)

**Key Findings:**
- **`Early`** (88,163 orders; **4.29 stars**) outperforms **`On Estimate`** (1,280 orders; **4.04 stars**) by **0.25 stars**.
- **`1-3 Days Late`** (1,852 orders) drops to **3.29 stars** (-0.75 vs. on estimate).
- **`4+ Days Late`** (4,529 orders) collapses to **1.86 stars** (-2.18 vs. on estimate).

**Business Insight:**
Estimated delivery dates have almost zero cushion once missed—even a 1–3 day slip hurts ratings, and 4+ day delays represent the primary rating cliff.

---

### 4. Root-Cause Timing Gaps

**Methodology:** Joined `orders` to `order_items` (`order_delivered_carrier_date IS NOT NULL`) and evaluated median durations (`PERCENTILE_CONT(0.5)`) across carrier transit, purchase-to-carrier handoff, and carrier handoff vs. shipping limit (`Late` vs. `On-Time`).

**Visualization:**
![Root-Cause Timing Gaps (Median Days): Late vs. On-Time](visualizations/04_delay_root_cause_transit_vs_handoff.png)

**Key Findings:**
- **Carrier transit** jumps from **7.00 days** (On-Time) to **26.00 days** (Late), a **+19.00-day** median shift.
- **Purchase-to-carrier handoff** shifts from **2.00** to **4.00 days** (**+2.00 days**).
- **Carrier vs. shipping limit** stays ahead of the deadline for both groups (**-3.00** On-Time vs. **-2.00** Late; **+1.00-day** shift).

**Business Insight:**
Late deliveries are primarily a post-handoff carrier transit problem rather than sellers missing their shipping limits.

---

## Cross-Cutting Observation

Across all four analyses, **volume vs. rate context (`n` vs. `%`)** and **outlier-resistant metrics** are essential before changing SLA rules. Small state/delay slices can exaggerate percentages, and right-skewed delivery durations can distort averages—so median is used as the primary timing metric (with `AVG` checked separately only to spot tail skew, such as `6.24` vs. `4.00` median days on late seller handoffs).

---

## Strategic Recommendations

- **Prioritize carrier & linehaul SLAs:** Focus operational interventions on the **+19.00-day** transit bottleneck and tighter estimated delivery windows for long-haul lanes.
- **Target high-impact geographies:** Pair volume-weighted initiatives in `SP`, `PR`, and `MG` with regional diagnostics in `MA`.
- **Use median + volume guardrails in BI reporting:** Display order counts (`n`) alongside percentages and lead with median transit times when tracking fulfillment health.

---

## Technical Details

| Category | Details |
| :--- | :--- |
| Analysis Tool | PostgreSQL 17 (`pgAdmin`) |
| Visualization | Python (Pandas, Matplotlib) — exported PNGs only |
| Key Metrics | Late Rate (%), Avg Review Score, 1-Star/5-Star Share, Median Stage Days |
| Dataset | Olist E-Commerce (`orders`, `order_items`, `order_reviews`, seller states) |
| Records Analyzed | 95,824 deduplicated delivered orders across 4 structured SQL analyses |

---

## SQL Code Structure

All analysis queries are organized into modular SQL files inside `/sql_files`:

- `sql_files/01_late_delivery_review_impact.sql` — On-time vs. late review scores and rating distributions
- `sql_files/02_late_delivery_by_seller_state.sql` — Late delivery rates and rating drops by seller state
- `sql_files/03_delay_sensitivity_curve.sql` — Review score decay across delay buckets
- `sql_files/04_delay_root_cause_transit_vs_handoff.sql` — Median timing gaps across handoff and transit stages

Each SQL file includes:
- Business question statement
- Methodology and bucketing/deduplication logic
- Key assumptions documented
- Results interpretation

---

## Methodology Note

**Date Casting:** Timestamps were cast to calendar dates (`::date`) before subtraction so day-differences represent whole calendar days.

**Deduplication:** Reviews were collapsed to 1 row per `order_id` via a `dedup_reviews` CTE (`AVG(review_score::numeric)`) to prevent multi-review fan-out.

**Primary Metric Choice:** Median (`PERCENTILE_CONT(0.5)`) serves as the primary metric for delivery durations to resist right-tail outliers.

---

## Appropriate Use

This project is intended for:
- Post-purchase CX diagnostics and SLA benchmarking
- Regional fulfillment prioritization in marketplace operations
- SQL data analytics portfolio demonstration

This project is **not** intended for:
- Causal carrier-fault attribution without contract/routing logs
- Real-time checkout ETA overrides without model validation
- Individual seller or customer account actions

---

## Visualizations

All 4 visualizations are available in the `/visualizations` directory:

| Chart | File Name |
| :--- | :--- |
| Late Delivery Review Impact | `01_late_delivery_review_impact.png` |
| Late Delivery by Seller State | `02_late_delivery_by_seller_state.png` |
| Delay Sensitivity Curve | `03_delay_sensitivity_curve.png` |
| Delay Root Cause (Transit vs. Handoff) | `04_delay_root_cause_transit_vs_handoff.png` |

---

*Built with PostgreSQL 17, with exported charts generated in Python (Pandas, Matplotlib) — PNGs included in `/visualizations`. All findings are based on the Olist Brazilian E-Commerce dataset sourced from Kaggle and are intended for analytical benchmarking and portfolio demonstration.*

*Data source: Olist — "Brazilian E-Commerce Public Dataset by Olist" (Kaggle).*
