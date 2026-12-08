#!/usr/bin/env bash
# =============================================================================
# Verifies EVERY SQL & DDL script in this repository against live PostgreSQL.
# Exits immediately on any error (`ON_ERROR_STOP=1`).
#
# Usage:
#   PGHOST=localhost PGUSER=root PGPASSWORD=root ./scripts/verify_all.sh
# =============================================================================
set -euo pipefail

PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-root}"
export PGPASSWORD="${PGPASSWORD:-root}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PSQL="psql -h $PGHOST -p $PGPORT -U $PGUSER -v ON_ERROR_STOP=1 -q"

echo "1/3 Testing standalone DDL scripts inside temporary DB (novamart_ddl_test)..."
$PSQL -d postgres -c "DROP DATABASE IF EXISTS novamart_ddl_test;"
$PSQL -d postgres -c "CREATE DATABASE novamart_ddl_test;"
$PSQL -d novamart_ddl_test -f "$ROOT_DIR/02_sql_basics/ddl/01_create_products_table_and_insert_data.ddl" >/dev/null
$PSQL -d novamart_ddl_test -f "$ROOT_DIR/02_sql_basics/ddl/02_create_customers_data_and_insert_data.ddl" >/dev/null
$PSQL -d novamart_ddl_test -f "$ROOT_DIR/03_advanced_sql/b1_create_products_and_categories_table.sql" >/dev/null
$PSQL -d postgres -c "DROP DATABASE novamart_ddl_test;"
echo "    PASS: All standalone DDL scripts executed cleanly."

echo "2/3 Seeding master database (novamart) via setup/01_novamart_full_setup.sql..."
$PSQL -d postgres -c "DROP DATABASE IF EXISTS novamart;"
$PSQL -d postgres -c "CREATE DATABASE novamart;"
$PSQL -d novamart -f "$ROOT_DIR/setup/01_novamart_full_setup.sql" >/dev/null
echo "    PASS: novamart seeded cleanly."

echo "3/3 Running all module, capstone & exercise solution scripts against novamart..."
for script in \
  "02_sql_for_beginners/commands.sql" \
  "02_sql_for_beginners/02_nulls_functions_and_case.sql" \
  "03_advanced_sql/a1_constraints_and_identity.sql" \
  "03_advanced_sql/b2_joins_and_set_operations.sql" \
  "03_advanced_sql/c1_subqueries_and_ctes.sql" \
  "03_advanced_sql/d1_window_functions.sql" \
  "03_advanced_sql/e1_production_sql.sql" \
  "04_capstone_project/capstone_solutions.sql" \
  "05_practice_and_cheatsheet/solutions.sql"; do
  echo "    -> $script"
  $PSQL -d novamart -f "$ROOT_DIR/$script" >/dev/null
done

echo ""
echo "Checking post-run data integrity on novamart..."
$PSQL -d novamart -c "
SELECT table_name, row_count
FROM (
    SELECT 'categories'      AS table_name, COUNT(*) AS row_count, 1 AS o FROM categories
    UNION ALL SELECT 'products',        COUNT(*), 2 FROM products
    UNION ALL SELECT 'customers',       COUNT(*), 3 FROM customers
    UNION ALL SELECT 'employees',       COUNT(*), 4 FROM employees
    UNION ALL SELECT 'orders',          COUNT(*), 5 FROM orders
    UNION ALL SELECT 'order_items',     COUNT(*), 6 FROM order_items
    UNION ALL SELECT 'product_reviews', COUNT(*), 7 FROM product_reviews
) t ORDER BY o;
"

echo "ALL SQL SCRIPTS VERIFIED SUCCESSFULLY!"
