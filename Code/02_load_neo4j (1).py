from neo4j import GraphDatabase
import csv

URI = "bolt://localhost:7687"
USERNAME = "neo4j"
PASSWORD = "ucb_mids_w205"
CSV_PATH = "data/copurchase_edges.csv"

def main():
    driver = GraphDatabase.driver(URI, auth=(USERNAME, PASSWORD))

    with driver.session() as session:
        session.run("MATCH (n) DETACH DELETE n")

        with open(CSV_PATH, newline="", encoding="utf-8") as f:
            reader = csv.DictReader(f)

            for row in reader:
                product_a_id = int(row["product_a_id"])
                product_a = row["product_a"]
                product_b_id = int(row["product_b_id"])
                product_b = row["product_b"]
                weight = int(row["weight"])

                session.run("""
                    MERGE (a:Product {product_id: $product_a_id})
                    SET a.product_name = $product_a
                    MERGE (b:Product {product_id: $product_b_id})
                    SET b.product_name = $product_b
                    MERGE (a)-[r:BOUGHT_WITH]->(b)
                    SET r.weight = $weight
                    MERGE (b)-[r2:BOUGHT_WITH]->(a)
                    SET r2.weight = $weight
                """, {
                    "product_a_id": product_a_id,
                    "product_a": product_a,
                    "product_b_id": product_b_id,
                    "product_b": product_b,
                    "weight": weight
                })

        result = session.run("""
            MATCH (p:Product)
            RETURN count(p) AS product_count
        """)
        print("Products:", result.single()["product_count"])

        result = session.run("""
            MATCH ()-[r:BOUGHT_WITH]->()
            RETURN count(r) AS relationship_count
        """)
        print("Relationships:", result.single()["relationship_count"])

    driver.close()

if __name__ == "__main__":
    main()
