import random
from datetime import timedelta

from generator.customers import REF_DATE, generate_customers, write_csv


def generate_accounts(customers, seed=43):
    rng = random.Random(seed)
    accounts = []
    account_id = 1
    for c in customers:  # har customer pe loop, is liye FK hamesha valid
        for _ in range(rng.choices([1, 2], weights=[70, 30])[0]):
            days_since_join = (REF_DATE - c["created_at"]).days
            opened = c["created_at"] + timedelta(days=rng.randint(0, days_since_join))
            accounts.append({
                "account_id": account_id,
                "customer_id": c["customer_id"],  # FK
                "account_type": rng.choice(["Current", "Savings"]),
                "status": rng.choices(["Active", "Closed"], weights=[90, 10])[0],
                "opened_at": opened,
                "updated_at": opened,
            })
            account_id += 1
    return accounts


if __name__ == "__main__":
    write_csv(generate_accounts(generate_customers(1000)), "data/accounts.csv")
    print("data/accounts.csv ready")