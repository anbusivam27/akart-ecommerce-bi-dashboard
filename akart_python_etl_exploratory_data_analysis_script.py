"""
AKart — Multi-Brand E-Commerce Sales Intelligence Pipeline
Performs data validation, cleaning, feature engineering, and KPI auditing
across the 100-record transactional dataset and 20-SKU product catalogue.
"""

import pandas as pd


def run_akart_pipeline(
    sales_path: str = "akart_ecommerce_sales_100.csv",
    catalog_path: str = "akart_product_catalog_20.csv",
    output_path: str = "akart_ecommerce_sales_cleaned.csv",
) -> None:
    # 1. Load source tables
    sales_df = pd.read_csv(sales_path)
    catalog_df = pd.read_csv(catalog_path)

    # 2. Data Hygiene & Standardization
    sales_df.drop_duplicates(subset=["order_id"], inplace=True)
    sales_df["order_date"] = pd.to_datetime(sales_df["order_date"])
    sales_df["order_month"] = sales_df["order_date"].dt.to_period("M").astype(str)
    sales_df["city"] = sales_df["city"].str.strip()
    sales_df["brand"] = sales_df["brand"].str.strip()
    sales_df["order_status"] = sales_df["order_status"].str.strip()

    # Validate referential integrity against the 20-product catalogue
    valid_skus = set(catalog_df["product_id"])
    assert sales_df["product_id"].isin(valid_skus).all(), "Unmapped product_id detected!"

    # 3. Core Business KPI Calculations
    fulfilled = sales_df[sales_df["order_status"] != "Returned"]
    returned = sales_df[sales_df["order_status"] == "Returned"]

    total_revenue = fulfilled["net_revenue_inr"].sum()
    total_profit = sales_df["profit_inr"].sum()
    profit_margin_pct = (total_profit / total_revenue) * 100
    total_orders = sales_df["order_id"].nunique()
    units_sold = fulfilled["quantity"].sum()
    avg_order_value = total_revenue / fulfilled["order_id"].nunique()
    return_rate_pct = (returned["order_id"].nunique() / total_orders) * 100
    avg_discount_pct = sales_df["discount_pct"].mean()

    print("=" * 56)
    print("AKART MULTI-BRAND E-COMMERCE KPI AUDIT SUMMARY")
    print("=" * 56)
    print(f"Total Revenue:        ₹{total_revenue:,.2f}")
    print(f"Total Profit:         ₹{total_profit:,.2f}")
    print(f"Profit Margin %:      {profit_margin_pct:.2f}%")
    print(f"Total Orders:         {total_orders}")
    print(f"Units Sold:           {units_sold}")
    print(f"Average Order Value:  ₹{avg_order_value:,.2f}")
    print(f"Return Rate %:        {return_rate_pct:.2f}%")
    print(f"Average Discount %:   {avg_discount_pct:.2f}%")
    print("=" * 56)

    # 4. Brand-Wise Performance Summary
    brand_summary = (
        fulfilled.groupby("brand", as_index=False)
        .agg(
            orders=("order_id", "count"),
            units_sold=("quantity", "sum"),
            revenue_inr=("net_revenue_inr", "sum"),
            profit_inr=("profit_inr", "sum"),
        )
        .sort_values("revenue_inr", ascending=False)
    )
    print("\nTop Brands by Revenue (INR):")
    print(brand_summary.to_string(index=False))

    # 5. Export warehouse-ready dataset
    sales_df.to_csv(output_path, index=False)
    print(f"\nSaved cleaned warehouse file to: {output_path}")


if __name__ == "__main__":
    run_akart_pipeline()