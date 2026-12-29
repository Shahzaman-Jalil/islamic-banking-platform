from generator.customers import generate_customers


def test_row_count():
    assert len(generate_customers(50)) == 50


def test_ids_unique():
    ids = [c["customer_id"] for c in generate_customers(50)]
    assert len(ids) == len(set(ids))


def test_same_seed_same_data():
    assert generate_customers(10) == generate_customers(10)

def test_city_valid():
    cities = {c["city"] for c in generate_customers(500)}
    assert cities <= {"Karachi", "Lahore", "Sukkur", "Khairpur", "Islamabad"}

def test_segment_valid():
    segments = {c["segment"] for c in generate_customers(500)}
    assert segments == {"Retail", "SME"}