import random
from datetime import timedelta

from generator.customers import REF_DATE, generate_customers, write_csv


def generate_financing(customers, seed=45):
    rng = random.Random(seed)
    contracts = []
    financing_id = 1
    for c in customers:
        if rng.random() > 0.25:  # sirf takreeban 25% customers
            continue
        contract_type = rng.choice(["Murabaha", "Ijarah"])
        cost = rng.randint(1, 50) * 100_000
        months = rng.choice([12, 24, 36, 60])
        profit = cost * 12 * months // (100 * 12)  # farzi 12% saalana
        start = c["created_at"] + timedelta(
            days=rng.randint(0, (REF_DATE - c["created_at"]).days))
        is_murabaha = contract_type == "Murabaha"
        contracts.append({
            "financing_id": financing_id,
            "customer_id": c["customer_id"],
            "contract_type": contract_type,
            "asset_type": rng.choice(["Car", "Home", "Equipment"]),
            "asset_cost": cost,
            "tenure_months": months,
            "profit_amount": profit if is_murabaha else None,
            "total_price": cost + profit if is_murabaha else None,
            "monthly_rental": None if is_murabaha else (cost + profit) // months,
            "start_date": start,
        })
        financing_id += 1
    return contracts


if __name__ == "__main__":
    write_csv(generate_financing(generate_customers(1000)), "data/financing.csv")
    print("data/financing.csv ready")