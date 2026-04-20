import pandas as pd
import psycopg2

def main():
    conn = psycopg2.connect(
        host="localhost",
        port=5432,
        dbname="northwinds",
        user="postgres",
        password="ucb"
    )

    query = """
    SELECT
        od1.product_id AS product_a_id,
        p1.product_name AS product_a,
        od2.product_id AS product_b_id,
        p2.product_name AS product_b,
        COUNT(*) AS weight
    FROM order_details od1
    JOIN order_details od2
        ON od1.order_id = od2.order_id
       AND od1.product_id < od2.product_id
    JOIN products p1
        ON od1.product_id = p1.product_id
    JOIN products p2
        ON od2.product_id = p2.product_id
    GROUP BY
        od1.product_id, p1.product_name,
        od2.product_id, p2.product_name
    ORDER BY weight DESC, product_a, product_b;
    """

    edges = pd.read_sql(query, conn)

    print(edges.head(20))
    print(f"Rows: {len(edges)}")

    edges.to_csv("data/copurchase_edges.csv", index=False)
    print("Saved to data/copurchase_edges.csv")

    conn.close()

if __name__ == "__main__":
    main()
