--liquibase formatted sql

-- Schema changelog: applies the changesets below to the application database, top to bottom.
--
-- To add a change, add a new changeset below, after anything it depends on
-- (usual order: sequences, tables, indexes, views, procedures, triggers).
-- Each applied changeset is recorded in DATABASECHANGELOG and skipped on later runs,
-- so keep applied changesets in this file and don't edit them.
-- Exception: those marked runOnChange:true can be edited in place and will run again.
-- SQL changelogs don't support include. 
-- Only XML, YAML and JSON changelogs can point to other files.

--changeset rkkoranteng:create-table-customers
--comment: Sample table of customers
CREATE TABLE customers (
    customer_id bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email       text        NOT NULL UNIQUE,
    full_name   text        NOT NULL,
    created_at  timestamptz NOT NULL DEFAULT now(),
    updated_at  timestamptz NOT NULL DEFAULT now()
);
--rollback DROP TABLE customers;

--changeset rkkoranteng:create-table-orders
--comment: Sample table of orders placed by customers
CREATE TABLE orders (
    order_id     bigint        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id  bigint        NOT NULL REFERENCES customers (customer_id),
    status       text          NOT NULL DEFAULT 'pending'
                               CHECK (status IN ('pending', 'paid', 'shipped', 'cancelled')),
    total_amount numeric(10,2) NOT NULL CHECK (total_amount >= 0),
    created_at   timestamptz   NOT NULL DEFAULT now(),
    updated_at   timestamptz   NOT NULL DEFAULT now()
);
--rollback DROP TABLE orders;

--changeset rkkoranteng:create-index-orders-customer-id runInTransaction:false
--comment: Foreign keys are not indexed automatically in Postgres; speeds up joins and lookups by customer
-- CONCURRENTLY builds the index without blocking writes, and cannot run inside a transaction.
CREATE INDEX CONCURRENTLY idx_orders_customer_id ON orders (customer_id);
--rollback DROP INDEX CONCURRENTLY idx_orders_customer_id;

--changeset rkkoranteng:create-index-orders-status-created-at runInTransaction:false
--comment: Supports queries that list orders by status, newest first
-- CONCURRENTLY builds the index without blocking writes, and cannot run inside a transaction.
CREATE INDEX CONCURRENTLY idx_orders_status_created_at ON orders (status, created_at DESC);
--rollback DROP INDEX CONCURRENTLY idx_orders_status_created_at;

--changeset rkkoranteng:create-view-customer-order-summary runOnChange:true
--comment: One row per customer with order count, lifetime value and last order date
-- runOnChange: edit this file in place and Liquibase reapplies it on the next update.
CREATE OR REPLACE VIEW customer_order_summary AS
SELECT
    c.customer_id,
    c.email,
    count(o.order_id)                AS order_count,
    coalesce(sum(o.total_amount), 0) AS lifetime_value,
    max(o.created_at)                AS last_order_at
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.email;
--rollback DROP VIEW customer_order_summary;

--changeset rkkoranteng:create-procedure-place-order runOnChange:true splitStatements:false
--comment: Creates a pending order for an existing customer
-- splitStatements:false keeps the semicolons inside the plpgsql body from splitting the statement.
CREATE OR REPLACE PROCEDURE place_order(p_customer_id bigint, p_total_amount numeric)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        RAISE EXCEPTION 'customer % does not exist', p_customer_id;
    END IF;

    INSERT INTO orders (customer_id, total_amount)
    VALUES (p_customer_id, p_total_amount);
END;
$$;
--rollback DROP PROCEDURE place_order(bigint, numeric);

--changeset rkkoranteng:create-function-set-updated-at runOnChange:true splitStatements:false
--comment: Trigger function that stamps updated_at on every row update
-- splitStatements:false keeps the semicolons inside the plpgsql body from splitting the statement.
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;
--rollback DROP FUNCTION set_updated_at();

--changeset rkkoranteng:create-trigger-customers-updated-at runOnChange:true
--comment: Stamps customers.updated_at on every update
-- CREATE OR REPLACE TRIGGER needs Postgres 14+.
CREATE OR REPLACE TRIGGER trg_customers_updated_at
    BEFORE UPDATE ON customers
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
--rollback DROP TRIGGER trg_customers_updated_at ON customers;

--changeset rkkoranteng:create-trigger-orders-updated-at runOnChange:true
--comment: Stamps orders.updated_at on every update
-- CREATE OR REPLACE TRIGGER needs Postgres 14+.
CREATE OR REPLACE TRIGGER trg_orders_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
--rollback DROP TRIGGER trg_orders_updated_at ON orders;
