"""
data_generator.py
-----------------
Generates a realistic sales dataset for the Sales Analytics Dashboard project.
Run this script once to produce: ../data/sales_data.csv
"""

import pandas as pd
import numpy as np
import random
from datetime import datetime, timedelta
import os

# ── Seed for reproducibility ──────────────────────────────────────────────────
np.random.seed(42)
random.seed(42)

# ── Reference data ────────────────────────────────────────────────────────────
REGIONS = ["North", "South", "East", "West"]

CATEGORIES = {
    "Electronics":  ["Laptop", "Smartphone", "Tablet", "Headphones", "Smartwatch",
                     "Monitor", "Keyboard", "Mouse", "Webcam", "SSD Drive"],
    "Clothing":     ["Running Shoes", "Denim Jeans", "Winter Jacket", "T-Shirt",
                     "Formal Shirt", "Sports Shorts", "Dress", "Hoodie"],
    "Furniture":    ["Office Chair", "Standing Desk", "Bookshelf", "Sofa",
                     "Dining Table", "Bed Frame", "Wardrobe", "Lamp"],
    "Food & Bev":   ["Coffee Beans", "Green Tea", "Protein Powder", "Olive Oil",
                     "Honey Jar", "Granola Bar", "Energy Drink", "Vitamin C"],
}

UNIT_PRICES = {
    "Laptop": 1200, "Smartphone": 850, "Tablet": 550, "Headphones": 180,
    "Smartwatch": 320, "Monitor": 400, "Keyboard": 90, "Mouse": 45,
    "Webcam": 75, "SSD Drive": 120,
    "Running Shoes": 110, "Denim Jeans": 65, "Winter Jacket": 150, "T-Shirt": 30,
    "Formal Shirt": 55, "Sports Shorts": 40, "Dress": 95, "Hoodie": 70,
    "Office Chair": 350, "Standing Desk": 620, "Bookshelf": 180, "Sofa": 950,
    "Dining Table": 720, "Bed Frame": 540, "Wardrobe": 680, "Lamp": 85,
    "Coffee Beans": 25, "Green Tea": 18, "Protein Powder": 55, "Olive Oil": 22,
    "Honey Jar": 15, "Granola Bar": 8, "Energy Drink": 12, "Vitamin C": 20,
}

CUSTOMERS = [
    ("C001", "Alpha Tech Corp"),    ("C002", "BlueSky Retail"),
    ("C003", "Crest Innovations"),  ("C004", "Delta Supplies"),
    ("C005", "Eagle Enterprises"),  ("C006", "FutureMart"),
    ("C007", "GlobalTrade Ltd"),    ("C008", "Horizon Goods"),
    ("C009", "InnoShop"),           ("C010", "JetLine Commerce"),
    ("C011", "KingsBay Trading"),   ("C012", "LuminaTech"),
    ("C013", "MetroMart"),          ("C014", "NovaBizz"),
    ("C015", "Oasis Wholesalers"),  ("C016", "PeakRetail"),
    ("C017", "QuantumSales"),       ("C018", "RapidBuy Inc"),
    ("C019", "SkyNet Stores"),      ("C020", "TechVault"),
]

# ── Date helpers ──────────────────────────────────────────────────────────────
START_DATE = datetime(2022, 1, 1)
END_DATE   = datetime(2024, 12, 31)
DATE_RANGE = (END_DATE - START_DATE).days


def random_date():
    """Return a random date with realistic seasonality bias (Q4 boosted)."""
    base = START_DATE + timedelta(days=random.randint(0, DATE_RANGE))
    # Boost Q4 (Oct-Dec) by occasionally picking a fresh Q4 date in the same year
    if random.random() < 0.25:
        month = random.choice([10, 11, 12])
        # Pick a safe day (1-28 works for all months)
        day = random.randint(1, 28)
        try:
            base = base.replace(month=month, day=day)
        except ValueError:
            pass  # keep original date if replacement fails
    return base


# ── Generate records ──────────────────────────────────────────────────────────
N_ROWS = 5000
records = []

for i in range(1, N_ROWS + 1):
    order_id  = f"ORD-{i:05d}"
    date      = random_date()
    customer  = random.choice(CUSTOMERS)
    region    = random.choice(REGIONS)
    category  = random.choice(list(CATEGORIES.keys()))
    product   = random.choice(CATEGORIES[category])
    qty       = random.randint(1, 10)
    unit_price = UNIT_PRICES[product] * random.uniform(0.90, 1.10)  # slight variation
    discount  = round(random.choice([0, 0, 0, 5, 10, 15, 20]) / 100, 2)
    revenue   = round(unit_price * qty * (1 - discount), 2)
    # Cost is 50–75% of base price depending on category
    cost_pct  = {"Electronics": 0.68, "Clothing": 0.50, "Furniture": 0.60, "Food & Bev": 0.45}[category]
    profit    = round(revenue - (unit_price * qty * cost_pct), 2)

    records.append({
        "OrderID":      order_id,
        "Date":         date.strftime("%Y-%m-%d"),
        "CustomerID":   customer[0],
        "CustomerName": customer[1],
        "Region":       region,
        "Category":     category,
        "Product":      product,
        "Quantity":     qty,
        "UnitPrice":    round(unit_price, 2),
        "Discount":     discount,
        "Revenue":      revenue,
        "Profit":       profit,
    })

df = pd.DataFrame(records)
df["Date"] = pd.to_datetime(df["Date"])
df.sort_values("Date", inplace=True)
df.reset_index(drop=True, inplace=True)

# ── Save ──────────────────────────────────────────────────────────────────────
out_path = os.path.join(os.path.dirname(__file__), "..", "data", "sales_data.csv")
out_path = os.path.normpath(out_path)
df.to_csv(out_path, index=False)

print(f"✅ Dataset created: {out_path}")
print(f"   Rows      : {len(df):,}")
print(f"   Date range: {df['Date'].min().date()} → {df['Date'].max().date()}")
print(f"   Revenue   : ${df['Revenue'].sum():,.2f}")
print(f"   Profit    : ${df['Profit'].sum():,.2f}")
