# Game Store DBMS

A relational database project for a video game store, built with PostgreSQL 14+. It models a game catalog, developers and publishers, platforms, genres, PEGI/ESRB age ratings, product stock and pricing, review scores, customers, sales orders, and order lines.

## Requirements

- PostgreSQL 14 or newer
- `psql` command line client (or a PostgreSQL GUI such as pgAdmin)

## Create and load the database

With PostgreSQL running:

```sh
createdb game_store
psql -d game_store -v ON_ERROR_STOP=1 -f sql/setup.sql
```

If your PostgreSQL account requires a username or host, add `-U username -h hostname` to both commands. Alternatively, create a database named `game_store` in pgAdmin, open `sql/setup.sql` in its query tool, and execute it.

The script creates exactly 16 tables and inserts sample records, including a sample customer order. It is designed for a new, empty database; create a fresh database before rerunning the full setup script.

## Tables

1. `games`
2. `developers`
3. `publishers`
4. `game_developers`
5. `game_publishers`
6. `platforms`
7. `genres`
8. `game_genres`
9. `rating_systems`
10. `age_ratings`
11. `game_age_ratings`
12. `products`
13. `game_scores`
14. `customers`
15. `sales_orders`
16. `order_items`

Payment data is intentionally outside the model. Each order item stores its sale price so later catalog price changes do not rewrite order history.

## Example queries

```sql
-- Products with game, platform, and current price
SELECT g.title, p.name AS platform, pr.edition, pr.unit_price, pr.stock_quantity
FROM products pr
JOIN games g USING (game_id)
JOIN platforms p USING (platform_id)
ORDER BY g.title;

-- Customer order totals
SELECT so.sales_order_id, c.email, so.status,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM sales_orders so
JOIN customers c USING (customer_id)
JOIN order_items oi USING (sales_order_id)
GROUP BY so.sales_order_id, c.email, so.status
ORDER BY so.sales_order_id;
```

## Validation

The repository has no pre-existing application or automated test suite. Run the setup script with PostgreSQL 14+ using the commands above.
