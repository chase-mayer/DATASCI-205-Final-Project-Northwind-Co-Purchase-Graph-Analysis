
//Algorithm calls on Neo4j graph

// Drop in-memory graph projection if it already exists
CALL gds.graph.drop('productGraph', false)
YIELD graphName;

//Call graph

CALL gds.graph.project(
  'productGraph',
  'Product',
  {
    BOUGHT_WITH: {
      type: 'BOUGHT_WITH',
      properties: 'weight'
    }
  }
);

// General graph visualization - top 15 of 77 co-purchase pairs by frequency

MATCH (a:Product)-[r:BOUGHT_WITH]->(b:Product)
WHERE a.product_id < b.product_id
RETURN a, r, b
ORDER BY r.weight DESC
LIMIT 15;

// General graph summary table - most frequently bought together pairs top 15 of 77
MATCH (a:Product)-[r:BOUGHT_WITH]->(b:Product)
WHERE a.product_id < b.product_id
RETURN a.product_name AS product_a, 
       b.product_name AS product_b, 
       r.weight AS times_bought_together
ORDER BY r.weight DESC
LIMIT 15;

//Degree Centrality Algorithm applied to Graph in general


CALL gds.degree.stream('productGraph')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).product_name AS product, score
ORDER BY score DESC
LIMIT 20;

//Page Rank Algorithm applied to Graph in general

CALL gds.pageRank.stream('productGraph')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).product_name AS product, score
ORDER BY score DESC
LIMIT 20;

//Louvain Algorithm applied to Graph in general by community and then products in each community 

CALL gds.louvain.stream('productGraph')
YIELD nodeId, communityId
RETURN communityId, count(*) AS size
ORDER BY size DESC;

CALL gds.louvain.stream('productGraph')
YIELD nodeId, communityId
RETURN gds.util.asNode(nodeId).product_name AS product, communityId
ORDER BY communityId, product;

//Update 3/31/2026
//Updated Algorithm calls to generate visuals for each algorithm, and run algorithm more specifically on product level
// Visualization query for Degree example: Camembert Pierrot

MATCH (p:Product {product_name: "Camembert Pierrot"})-[r:BOUGHT_WITH]-(other:Product)
WHERE r.weight >= 5
RETURN p, r, other
ORDER BY r.weight DESC
LIMIT 20;

// Visualization query for PageRank example: Jack's New England Clam Chowder

MATCH (p:Product {product_name: "Jack's New England Clam Chowder"})-[r:BOUGHT_WITH]-(other:Product)
WHERE r.weight >= 4
RETURN p, r, other
ORDER BY r.weight DESC
LIMIT 20;

// Visualization query for Louvain example: 5-product subset from Community 73

MATCH (p:Product)-[r:BOUGHT_WITH]-(other:Product)
WHERE p.product_name IN [
  "Chai",
  "Carnarvon Tigers",
  "Tarte au sucre",
  "Tourtière",
  "Inlagd Sill"
]
AND other.product_name IN [
  "Chai",
  "Carnarvon Tigers",
  "Tarte au sucre",
  "Tourtière",
  "Inlagd Sill"
]
RETURN p, r, other;

