// ============================================================================
// AKart — Multi-Brand E-Commerce Sales Intelligence DAX Semantic Model
// ============================================================================

Total Revenue =
CALCULATE(
SUM(fact_sales\[net_revenue_inr\]),
fact_sales\[order_status\] <> "Returned"
)

Total Profit =
SUM(fact_sales\[profit_inr\])

Profit Margin % =
DIVIDE(\[Total Profit\], \[Total Revenue\], 0)

Total Orders =
DISTINCTCOUNT(fact_sales\[order_id\])

Units Sold =
CALCULATE(
SUM(fact_sales\[quantity\]),
fact_sales\[order_status\] <> "Returned"
)

Average Order Value =
DIVIDE(
\[Total Revenue\],
CALCULATE(
DISTINCTCOUNT(fact_sales\[order_id\]),
fact_sales\[order_status\] <> "Returned"
),
0
)

Return Rate % =
DIVIDE(
CALCULATE(
DISTINCTCOUNT(fact_sales\[order_id\]),
fact_sales\[order_status\] = "Returned"
),
\[Total Orders\],
0
)

Avg Discount % =
AVERAGE(fact_sales\[discount_pct\])

// Dynamic Budget & Target Variance Measures
Revenue Target =
\[Total Orders\] \* 74500

Revenue Variance vs Target % =
DIVIDE(\[Total Revenue\] - \[Revenue Target\], \[Revenue Target\], 0)

// Dynamic Brand Leaderboard Ranking
Brand Revenue Rank =
RANKX(
ALL(dim_products\[brand\]),
\[Total Revenue\],
,
DESC,
DENSE
)