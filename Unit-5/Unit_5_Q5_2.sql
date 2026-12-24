-- Name: Riya Rani
-- Roll Number (ERP): RU-25-11190
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers
-- Run with psql:  psql -U postgres -d dbms_lab -a -f Unit_5_Q5_2.sql

DROP SCHEMA IF EXISTS q5_2 CASCADE;
CREATE SCHEMA q5_2;
SET search_path TO q5_2;

DROP ROLE IF EXISTS q52_admin, q52_manager, q52_auditor;
CREATE TABLE product (product_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL,
  price NUMERIC(10,2) NOT NULL CHECK (price > 0), stock INT NOT NULL CHECK (stock >= 0));
CREATE TABLE product_audit (audit_id SERIAL PRIMARY KEY, product_id INT, operation VARCHAR(10),
  old_price NUMERIC(10,2), new_price NUMERIC(10,2), old_stock INT, new_stock INT,
  changed_at TIMESTAMPTZ DEFAULT now(), db_user TEXT);

-- SECURITY DEFINER lets the trigger write audit rows that users cannot write directly.
-- session_user records who logged in (or SET SESSION AUTHORIZATION).
CREATE FUNCTION log_product() RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = q5_2 AS $$
BEGIN
  IF TG_OP = 'UPDATE' THEN
    INSERT INTO product_audit (product_id,operation,old_price,new_price,old_stock,new_stock,db_user)
    VALUES (OLD.product_id,TG_OP,OLD.price,NEW.price,OLD.stock,NEW.stock,session_user);
    RETURN NEW;
  ELSE
    INSERT INTO product_audit (product_id,operation,old_price,old_stock,db_user)
    VALUES (OLD.product_id,TG_OP,OLD.price,OLD.stock,session_user);
    RETURN OLD;
  END IF;
END $$;
CREATE TRIGGER trg_product_audit AFTER UPDATE OF price, stock OR DELETE ON product
FOR EACH ROW EXECUTE FUNCTION log_product();

INSERT INTO product VALUES (1,'Laptop',45000,10),(2,'Mouse',500,100),(3,'Pen',10,500);

CREATE ROLE q52_admin; CREATE ROLE q52_manager; CREATE ROLE q52_auditor;
GRANT USAGE ON SCHEMA q5_2 TO q52_admin, q52_manager, q52_auditor;
GRANT SELECT, INSERT, UPDATE, DELETE ON product TO q52_admin;
GRANT SELECT ON product_audit TO q52_admin;
GRANT SELECT, UPDATE (price, stock) ON product TO q52_manager;
GRANT SELECT ON product, product_audit TO q52_auditor;

SET SESSION AUTHORIZATION q52_manager;
UPDATE product SET stock = 8 WHERE product_id = 1;     -- allowed
DELETE FROM product WHERE product_id = 2;              -- denied
RESET SESSION AUTHORIZATION;

SET SESSION AUTHORIZATION q52_auditor;
UPDATE product SET price = 1 WHERE product_id = 1;     -- denied
SELECT * FROM product ORDER BY product_id;             -- allowed
RESET SESSION AUTHORIZATION;

SET SESSION AUTHORIZATION q52_admin;
UPDATE product SET price = 550 WHERE product_id = 2;   -- allowed
DELETE FROM product WHERE product_id = 3;              -- allowed
RESET SESSION AUTHORIZATION;

SELECT audit_id, product_id, operation, old_price, new_price, old_stock, new_stock, db_user, changed_at
FROM product_audit ORDER BY audit_id;
