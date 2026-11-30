# Game Store DBMS

A relational database project for a video game store, built with Microsoft SQL Server 2019+. It models a game catalog, developers and publishers, platforms, genres, PEGI/ESRB age ratings, product stock and pricing, review scores, customers, sales orders, and order lines.

## Requirements

- Microsoft SQL Server 2019 or newer
- `sqlcmd` command line utility (or SQL Server Management Studio)

## Create and load the database

With SQL Server running, create an empty database and load the schema and sample data:

```sh
sqlcmd -S localhost -E -Q "CREATE DATABASE game_store;"
sqlcmd -S localhost -d game_store -E -b -i sql/setup.sql
```

For SQL Server authentication, replace `-E` with `-U username` and provide the password when prompted. Replace `localhost` with the SQL Server host as needed. Alternatively, create a database named `game_store` in SQL Server Management Studio, open `sql/setup.sql`, and execute it against that database.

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
JOIN games g ON g.game_id = pr.game_id
JOIN platforms p ON p.platform_id = pr.platform_id
ORDER BY g.title;

-- Customer order totals
SELECT so.sales_order_id, c.email, so.status,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM sales_orders so
JOIN customers c ON c.customer_id = so.customer_id
JOIN order_items oi ON oi.sales_order_id = so.sales_order_id
GROUP BY so.sales_order_id, c.email, so.status
ORDER BY so.sales_order_id;
```

## Validation

The repository has no pre-existing application or automated test suite. Run the setup script with SQL Server 2019+ using the commands above.
