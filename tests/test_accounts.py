from generator.accounts import generate_accounts
from generator.customers import generate_customers


def test_account_ids_unique():
    accounts = generate_accounts(generate_customers(100))
    ids = [a["account_id"] for a in accounts]
    assert len(ids) == len(set(ids))


def test_every_account_has_valid_customer():
    customers = generate_customers(100)
    customer_ids = {c["customer_id"] for c in customers}
    for a in generate_accounts(customers):
        assert a["customer_id"] in customer_ids


def test_opened_after_customer_joined():
    customers = generate_customers(100)
    joined = {c["customer_id"]: c["created_at"] for c in customers}
    for a in generate_accounts(customers):
        assert a["opened_at"] >= joined[a["customer_id"]]