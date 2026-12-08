-- =============================================================================
-- Module 2.1: Creating & Dropping Databases (PostgreSQL)
-- Run this while connected to the default `postgres` maintenance database.
-- =============================================================================

-- 1. Create a temporary practice database called test_db
CREATE DATABASE test_db;

-- 2. Drop the practice database
--    WARNING: Permanently deletes ALL schemas, tables, views, and data inside!
--    Note: PostgreSQL blocks DROP DATABASE if another session is connected to it
--    (SQL state 55006). Close any open Query Tool tabs on test_db first, or on
--    PostgreSQL 13+ append `WITH (FORCE)` in local dev environments.
DROP DATABASE IF EXISTS test_db;

-- Optional (PostgreSQL 13+, local dev only): force-close active connections first
-- DROP DATABASE IF EXISTS test_db WITH (FORCE);

-- 3. Create our main e-commerce course database called `novamart`
CREATE DATABASE novamart;

-- Next step: In pgAdmin 4, right-click `Databases` -> Refresh (F5),
-- then right-click `novamart` -> Query Tool so all table commands target `novamart`.
