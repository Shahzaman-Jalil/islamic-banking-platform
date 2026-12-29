from generator.accounts import generate_accounts
from generator.customers import generate_customers
from generator.transactions import generate_transactions

accounts = generate_accounts(generate_customers(100))
transactions = generate_transactions(accounts)


def test_valid_account_and_date():
    opened = {a["account_id"]: a["opened_at"] for a in accounts}
    for t in transactions:
        assert t["txn_at"].date() >= opened[t["account_id"]]


def test_balance_never_negative():
    balances = {}
    for t in transactions:
        sign = 1 if t["txn_type"] == "Deposit" else -1
        key = t["account_id"]
        balances[key] = balances.get(key, 0) + sign * t["amount"]
        assert balances[key] >= 0