-- test_data.sql
-- Create schema for Karoo Organics Supplier Risk & Compliance Auditor

DROP TABLE IF EXISTS Harvests;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Suppliers;

CREATE TABLE Suppliers (
    supplier_id INT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    cert_expiry_date DATE,
    status VARCHAR(50) DEFAULT 'Active',
    last_audit DATE
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    supplier_id INT,
    order_date DATE,
    amount NUMERIC,
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

CREATE TABLE Harvests (
    harvest_id INT PRIMARY KEY,
    supplier_id INT,
    harvest_date DATE,
    yield_kg NUMERIC,
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

-- Insert Sample Data
-- Case 1: Valid Supplier (Recent orders, good yield, valid cert)
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date) VALUES 
(1, 'Green Farm', CURRENT_DATE + INTERVAL '100 days');

INSERT INTO Orders (order_id, supplier_id, order_date, amount) VALUES
(101, 1, CURRENT_DATE - INTERVAL '10 days', 5000);

INSERT INTO Harvests (harvest_id, supplier_id, harvest_date, yield_kg) VALUES
(1001, 1, CURRENT_DATE - INTERVAL '100 days', 1000),
(1002, 1, CURRENT_DATE - INTERVAL '60 days', 1100),
(1003, 1, CURRENT_DATE - INTERVAL '20 days', 1050);


-- Case 2: Expired Certification Supplier
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date) VALUES 
(2, 'Old Roots', CURRENT_DATE - INTERVAL '5 days');

INSERT INTO Orders (order_id, supplier_id, order_date, amount) VALUES
(102, 2, CURRENT_DATE - INTERVAL '15 days', 3000);

INSERT INTO Harvests (harvest_id, supplier_id, harvest_date, yield_kg) VALUES
(1004, 2, CURRENT_DATE - INTERVAL '100 days', 800),
(1005, 2, CURRENT_DATE - INTERVAL '60 days', 850),
(1006, 2, CURRENT_DATE - INTERVAL '20 days', 820);


-- Case 3: Expiring Soon Certification Supplier
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date) VALUES 
(3, 'Sunset Valley', CURRENT_DATE + INTERVAL '15 days');

INSERT INTO Orders (order_id, supplier_id, order_date, amount) VALUES
(103, 3, CURRENT_DATE - INTERVAL '20 days', 4000);

INSERT INTO Harvests (harvest_id, supplier_id, harvest_date, yield_kg) VALUES
(1007, 3, CURRENT_DATE - INTERVAL '100 days', 1200),
(1008, 3, CURRENT_DATE - INTERVAL '60 days', 1250),
(1009, 3, CURRENT_DATE - INTERVAL '20 days', 1220);


-- Case 4: No Orders in 90 Days Supplier
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date) VALUES 
(4, 'Lost Spring', CURRENT_DATE + INTERVAL '100 days');

INSERT INTO Orders (order_id, supplier_id, order_date, amount) VALUES
(104, 4, CURRENT_DATE - INTERVAL '100 days', 5000); -- older than 90 days

INSERT INTO Harvests (harvest_id, supplier_id, harvest_date, yield_kg) VALUES
(1010, 4, CURRENT_DATE - INTERVAL '100 days', 900),
(1011, 4, CURRENT_DATE - INTERVAL '60 days', 950),
(1012, 4, CURRENT_DATE - INTERVAL '20 days', 920);


-- Case 5: Low Yield Supplier (latest yield < 80% of 3-harvest rolling average)
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date) VALUES 
(5, 'Dry River', CURRENT_DATE + INTERVAL '100 days');

INSERT INTO Orders (order_id, supplier_id, order_date, amount) VALUES
(105, 5, CURRENT_DATE - INTERVAL '10 days', 2000);

INSERT INTO Harvests (harvest_id, supplier_id, harvest_date, yield_kg) VALUES
(1013, 5, CURRENT_DATE - INTERVAL '120 days', 1000),
(1014, 5, CURRENT_DATE - INTERVAL '70 days', 1000),
(1015, 5, CURRENT_DATE - INTERVAL '20 days', 500); -- 500 is < 80% of (1000+1000+500)/3 = 833.33 * 0.8 = 666.66
