# E-Commerce Funnel Conversion Analytics

**SQL · BigQuery · Google Analytics 4 · Tableau Public**

An interactive conversion dashboard built on Google Analytics 4 data of the Google Merchandise Store. Event data is extracted and prepared in BigQuery with SQL, then turned into a single Tableau dashboard that combines key KPIs, a 7-step sales funnel, time patterns and landing page efficiency.

🔗 **[Open the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/hanna.khomenko/viz/Ecommerce_funnel_17958131143600/E-CommerceFunnelConversionAnalytics)**

> Training project (public dataset).

[![E-Commerce Funnel Conversion Analytics](images/dashboard.png)](images/dashboard.png)

---

## 🎯 Goal

Help a marketer or a head of traffic acquisition see where the store loses customers and where the growth points are:

- How many sessions turn into orders, and what is the conversion rate to purchase?
- At which funnel step does the biggest drop-off happen?
- Which devices, channels, campaigns and countries convert best?
- When during the week and the day is conversion the highest?
- Which landing pages bring mass traffic, and which ones convert best?

---

## 🗂 Data

Public sample e-commerce dataset of the Google Merchandise Store (GA4 export in BigQuery), **November 2020 - January 2021**:

`bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

The dataset contains event-level data: sessions, device and traffic source attributes, landing pages and e-commerce events from session start to purchase.

---

## 🔧 Approach

### 1. SQL: one dataset for Tableau (BigQuery)

1. Built a `sessions_info` CTE from `session_start` events: session key `user_session_id` (`user_pseudo_id` + `ga_session_id`), session start time, country, source, medium, campaign, device category, language and operating system. Event parameters were read with `UNNEST(event_params)`
2. Extracted the **landing page** from `page_location` with a regular expression (path without domain and query string); an empty path means `homepage`
3. Built an `events` CTE with the 7 funnel events: `session_start`, `view_item`, `add_to_cart`, `begin_checkout`, `add_shipping_info`, `add_payment_info`, `purchase`, plus `transaction_id` and `purchase_revenue_in_usd` for purchases
4. Joined sessions and events with `LEFT JOIN` on `user_session_id`, so every session keeps all its funnel events
5. Cleaned the text fields with `LOWER`, `TRIM` and `COALESCE` (empty values became `not set`)
6. Created `landing_page_group` with `REGEXP_EXTRACT`, which groups landing pages by the first part of the path
7. Loaded the result into Tableau, where sessions, orders, sales and conversion rates are calculated

Final query: [`sql/ecommerce_funnel.sql`](sql/ecommerce_funnel.sql)

### 2. Tableau: calculated fields, filters and interactivity

- **Metrics:** Sessions, Orders, Sales, AOV, CR to Purchase, funnel step conversion
- **Top 10 + Other:** the top 10 values of countries and landing pages are shown separately, everything else is grouped into `Other`
- **Context vs. regular filters:** base slices (device, OS, dates, channels) are context filters, so the grouping and calculations stay correct when segments are switched
- **Dynamic leader highlight:** a table calculation finds the maximum and colors the best segment automatically for any selected breakdown
- **Breakdown selector:** one chart switches between device, country, channel and campaign
- **Dashboard actions:** clicking a bar or a bubble filters the whole dashboard

### 3. Dashboard (fixed canvas 1200×1000)

| Block                              | Content                                                                                                                                                     |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Header and filters**             | Analysis period and 6 global filters: Device Category, Operating System, Device Language, Source / Medium, Campaign, Landing Page                           |
| **KPI cards**                      | Sessions, Orders, Sales, AOV and the main metric, CR to Purchase, highlighted with a plum frame                                                             |
| **Funnel**                         | 7-step funnel from session start to purchase                                                                                                                |
| **CR by Breakdown**                | Conversion by segment with a dynamic selector; the leader is highlighted automatically. The chart also works as a filter                                    |
| **Daily Sessions & Conversion Rate** | Daily sessions as bars and conversion rate as a line, with the average as a reference                                                                     |
| **Heatmap**                        | Conversion rate by day of week and hour of day                                                                                                              |
| **Landing Page Matrix**            | Bubble chart: sessions (x), conversion to purchase (y), number of orders (bubble size). Clicking a bubble filters the dashboard                            |

---

## 📈 Results

### Key findings

- **Store totals.** **354,857** sessions, **4,745** orders, sales above **$353K**, AOV **$74.40**.
- **Low overall conversion.** CR to purchase is **1.34%**, so **98.6%** of sessions end without a purchase.
- **The biggest drop-off is at the top of the funnel.** Only **21.21%** of sessions reach a product view, and **4.20%** add a product to the cart.
- **Checkout is not the problem.** There is no drop between Begin Checkout and Add Shipping Info (**3.06%** at both steps).
- **Mobile converts best, Desktop brings the most volume.** Mobile has the highest conversion among devices (**1.38%** vs. **1.31%** for Desktop and **1.28%** for Tablet), but Desktop has more sessions and more orders.
- **Seasonality.** Traffic and conversion peaked in the first half of December (pre-holiday sales) and fell after December 19. Average daily conversion is **1.27%**.
- **Best hours.** Conversion reaches up to **2.13%** on weekday evenings (**21:00-23:00**) and on Saturday night and morning hours.
- **Landing pages.** The Homepage brings mass traffic with conversion slightly above average (**1.70%**). The Basket page has small traffic but the highest conversion, around **6%**.

### Recommendations

1. **Work on the start of the funnel first.** Improving the step from the first session to a product view will give more extra orders than optimizing payment, which already works without losses.
2. **Grow mobile.** Mobile has the highest conversion but less traffic and fewer orders than Desktop, so improving the mobile interface and attracting more mobile traffic is a high-return move, while Desktop remains the volume base.
3. **Increase ad bids in the evening.** Weekday hours 21:00-23:00 have the highest conversion.
4. **Use the Homepage and Basket differently.** Homepage for scale, Basket for recovering users who are already close to purchase.

---

## 🖼 Screenshots

<!-- Add your screenshots to the images/ folder and update the file names if needed -->

**Funnel and CR by Breakdown**  
[![Funnel and CR by Breakdown](images/funnel-and-breakdown.png)](images/funnel-and-breakdown.png)

**Daily Sessions & Conversion Rate**  
[![Daily Sessions & Conversion Rate](images/daily-sessions-cr.png)](images/daily-sessions-cr.png)

**Heatmap and Landing Page Matrix**  
[![Heatmap and Landing Page Matrix](images/heatmap-landing-matrix.png)](images/heatmap-landing-matrix.png)

---

## ⚙️ Challenges and solutions

| Challenge                                                                                       | Solution                                                                                                                                      |
| ----------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Dozens of small countries and hundreds of landing page URLs turned charts into visual noise     | Top 10 + `Other` grouping, with filters split into context and regular, so calculations are not distorted when segments are switched          |
| The leader on the CR chart had to be highlighted automatically for any breakdown                | A table calculation checks the maximum and recolors the best value                                                                            |
| Bubble labels, size legend and default tooltips overlapped the charts on a fixed 1200×1000 canvas | Moved the bubble size explanation to the card subtitle, removed extra labels, built custom tooltips, moved the average line label to a free zone |

---

## 🛠 Skills demonstrated

| Area                      | Skills                                                                                           |
| ------------------------- | ------------------------------------------------------------------------------------------------ |
| **SQL**                   | BigQuery, CTEs, `UNNEST` of GA4 event parameters, `LEFT JOIN`, regular expressions, `COALESCE`, `NULLIF`, text cleaning |
| **Tableau**               | Calculated fields, table calculations, parameters, context filters, dashboard actions, custom tooltips |
| **E-commerce analytics**  | Sessions, orders, AOV, conversion rate, sales funnel, segment and landing page analysis          |
| **Dashboard design**      | Visual hierarchy, highlighting the key metric, reducing visual noise, interactivity              |
| **Business thinking**     | Finding growth points in the funnel, recommendations for traffic and budget planning             |

---

## 📁 Repository structure

```
ecommerce-funnel-tableau/
├── README.md
├── sql/
│   └── ecommerce_funnel.sql
└── images/
    ├── dashboard.png
    ├── funnel-and-breakdown.png
    ├── daily-sessions-cr.png
    └── heatmap-landing-matrix.png
```
