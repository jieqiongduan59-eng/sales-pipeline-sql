import sqlite3
import csv
import random
import os

# ── RAW MESSY DATA ────────────────────────────────────────────────────────────
random.seed(42)

companies = [
    ("TechFlow Inc.",     "SaaS",           "West",    "Enterprise"),
    ("NovaPower Corp.",   "EV / Energy",    "East",    "Enterprise"),
    ("DataBridge Ltd.",   "Analytics",      "West",    "Mid-Market"),
    ("CloudNine Systems", "Cloud Infra",    "Central", "Enterprise"),
    ("Vertex Solutions",  "Manufacturing",  "East",    "Mid-Market"),
    ("AlphaGrid Energy",  "EV/Energy",      "West",    "Enterprise"),
    ("SkyTech Partners",  "saas",           "East",    "SMB"),
    ("Redstone Dynamics", "Industrial",     "Central", "Enterprise"),
    ("Lumina Analytics",  "Analytics",      "West",    "Mid-Market"),
    ("CoreLink Systems",  "Cloud Infra",    "East",    "Enterprise"),
    ("PrecisionMfg Co.",  "manufacturing",  "Central", "SMB"),
    ("FusionTech",        "SaaS",           "West",    "Mid-Market"),
    ("OmniPower Ltd.",    "EV / Energy",    "East",    "Mid-Market"),
    ("ClearVision AI",    "Analytics",      "West",    "Mid-Market"),
    ("Summit Industrial", "Industrial",     "Central", "Enterprise"),
    ("BlueSky Tech",      "SaaS",           "West",    "SMB"),
    ("Nexus Energy",      "EV/Energy",      "East",    "Mid-Market"),
    ("Ironclad Systems",  "Cloud Infra",    "Central", "Enterprise"),
    ("Apex Analytics",    "Analytics",      "West",    "Mid-Market"),
    ("PulseGrid Corp.",   "Industrial",     "East",    "Enterprise"),
]

owners = ["Anna D.", "Anna D.", "Anna D.", "Anna D.", "Anna D.",
          "Anna D.", "anna d.", "ANNA D.", "Anna D.", "Anna D.",
          "Anna D.", "Anna D.", "Anna D.", "Anna D.", "Anna D.",
          "Anna D.", "Anna D.", "Anna D.", "Anna D.", "Anna D."]

stages = ["Closed Won", "Closed Won", "Closed Lost", "Proposal",
          "Negotiation", "Closed Won", "Discovery", "Closed Won",
          "Proposal", "Negotiation", "Discovery", "Closed Won",
          "Proposal", "Closed Lost", "Negotiation", "Discovery",
          "Closed Won", "Negotiation", "Proposal", "Closed Won"]

# Deliberately messy deal values (some formatted as strings, some with $, some blanks)
deal_values_raw = [
    "280000", "$520,000", "95000", "410000", "175,000",
    "640000", "60000", "320000", "230000", "480,000",
    "", "195000", "310000", "145000", "260000",
    "55000", "385000", "510000", "215000", "420000"
]

close_dates_raw = [
    "2024-02-15", "2024/01/31", "30-03-2024", "2023-12-31", "2024-02-28",
    "2024-02-10", "2024-04-15", "2023-11-30", "2024-02-20", "2024-01-28",
    "2024-04-30", "2023-12-15", "2024-03-15", "2023-12-31", "2024-02-05",
    "2024-05-20", "2024-01-15", "2024-03-01", "2024-04-10", "2024-02-25"
]

# Probabilities — some as decimals, some as percentages, some missing
probs_raw = [
    "60", "80", "30", "100", "55",
    "75", "25", "100", "65", "85",
    "20", "100", "50", "0", "70",
    "15", "100", "80", "55", "100"
]

rows = []
for i, (comp, ind, reg, seg) in enumerate(companies):
    rows.append({
        "deal_id":       f"DEAL-{1001+i}",
        "account_name":  comp,
        "industry":      ind,
        "region":        reg,
        "segment":       seg,
        "stage":         stages[i],
        "deal_value":    deal_values_raw[i],
        "probability":   probs_raw[i],
        "close_date":    close_dates_raw[i],
        "owner":         owners[i],
        "product_count": random.choice([1, 1, 2, 2, 3, 4]) if stages[i] != "Discovery" else random.choice([1, 1, 2]),
        "nrr_estimate":  "" if random.random() < 0.2 else str(random.randint(105, 135)),
    })

# Add some duplicate rows
rows.append(rows[3].copy())   # duplicate of CloudNine
rows.append(rows[7].copy())   # duplicate of Redstone
rows[-2]["deal_id"] = "DEAL-1004-DUP"
rows[-1]["deal_id"] = "DEAL-1008-DUP"

# Write raw CSV
raw_path = "/home/claude/raw_sales_data.csv"
fields = ["deal_id","account_name","industry","region","segment","stage",
          "deal_value","probability","close_date","owner","product_count","nrr_estimate"]
with open(raw_path, "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=fields)
    w.writeheader()
    w.writerows(rows)

print(f"Raw CSV: {len(rows)} rows written to {raw_path}")
