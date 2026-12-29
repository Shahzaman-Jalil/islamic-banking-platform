import random
from datetime import datetime, time, timedelta

from generator.accounts import generate_accounts
from generator.customers import REF_DATE, generate_customers, write_csv


def generate_transactions(accounts, seed=44):
    rng = random.Random(seed)
    transactions = []
    txn_id = 1
    for a in accounts:
        if a["status"] != "Active":
            continue
        start = datetime.combine(a["opened_at"], time())
        seconds = (REF_DATE - a["opened_at"]).days * 86400
        # pehle times sort, taake balance sahi tarteeb se chale
        times = sorted(rng.randint(0, seconds) for _ in range(rng.randint(5, 20)))
        balance = 0
        for offset in times:
            amount = rng.randint(500, 50000)  # PKR, poore rupay
            txn_type = rng.choice(["Deposit", "Withdrawal"])
            if txn_type == "Withdrawal" and amount > balance:
                txn_type = "Deposit"
            balance += amount if txn_type == "Deposit" else -amount
            transactions.append({
                "transaction_id": txn_id,
                "account_id": a["account_id"],  # FK
                "txn_type": txn_type,
                "amount": amount,
                "channel": rng.choice(["ATM", "Branch", "Mobile"]),
                "txn_at": start + timedelta(seconds=offset),
            })
            txn_id += 1
    return transactions


if __name__ == "__main__":
    accounts = generate_accounts(generate_customers(1000))
    write_csv(generate_transactions(accounts), "data/transactions.csv")
    print("data/transactions.csv ready")