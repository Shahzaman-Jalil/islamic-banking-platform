import csv
import random
from datetime import date, timedelta

FIRST_NAMES = ["Ali", "Ahmed", "Fatima", "Ayesha", "Bilal", "Sana"]
LAST_NAMES = ["Khan", "Shaikh", "Memon", "Soomro", "Qureshi"]
CITIES = ["Karachi", "Lahore", "Sukkur", "Khairpur", "Islamabad"]
REF_DATE = date(2026, 12, 1)


def generate_customers(n, seed=42):
    rng = random.Random(seed)
    customers = []
    for customer_id in range(1, n + 1):
        dob = REF_DATE - timedelta(days=rng.randint(23 * 366, 65 * 365))
        joined = REF_DATE - timedelta(days=rng.randint(0, 5 * 365))
        segment = rng.choices(
            ["Retail","SME"],
            weights=[80,20]
        )[0]
        customers.append({
            "customer_id": customer_id,
            "full_name": f"{rng.choice(FIRST_NAMES)} {rng.choice(LAST_NAMES)}",
            "date_of_birth": dob,
            "city": rng.choice(CITIES),
            "segment": segment,
            "created_at": joined,
            "updated_at": joined,
        })
    return customers


def write_csv(rows, path):
    with open(path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    write_csv(generate_customers(1000), "data/customers.csv")
    print("data/customers.csv ready")