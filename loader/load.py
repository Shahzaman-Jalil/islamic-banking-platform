import psycopg

TABLES = ["customers", "accounts", "transactions", "financing"]  # parent pehle


def main():
    # password PGPASSWORD environment variable se aata hai, code mein nahi
    with psycopg.connect("host=localhost dbname=islamic_banking user=postgres") as conn:
        with conn.cursor() as cur:
            cur.execute("TRUNCATE transactions, financing, accounts, customers")
            for table in TABLES:
                with open(f"data/{table}.csv", encoding="utf-8") as f:
                    with cur.copy(f"COPY {table} FROM STDIN WITH (FORMAT csv, HEADER true)") as copy:
                        copy.write(f.read())
                cur.execute(f"SELECT COUNT(*) FROM {table}")
                print(table, cur.fetchone()[0])


if __name__ == "__main__":
    main()