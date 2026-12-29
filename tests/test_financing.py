from generator.customers import generate_customers
from generator.financing import generate_financing

contracts = generate_financing(generate_customers(500))


def test_murabaha_total():
    for f in contracts:
        if f["contract_type"] == "Murabaha":
            assert f["total_price"] == f["asset_cost"] + f["profit_amount"]
            assert f["monthly_rental"] is None


def test_ijarah_has_rental_only():
    for f in contracts:
        if f["contract_type"] == "Ijarah":
            assert f["monthly_rental"] > 0
            assert f["profit_amount"] is None