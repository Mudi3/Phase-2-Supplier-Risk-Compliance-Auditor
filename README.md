# Karoo Organics Supplier Risk & Compliance Auditor

This repository contains an automated auditor for Karoo Organics. The auditor identifies suppliers that are at risk of failing certification or engagement standards and updates their status in the database.

## Components

1. **`test_data.sql`**: Contains DDL to set up the `Suppliers`, `Orders`, and `Harvests` tables, and inserts sample data covering various edge cases (valid suppliers, expired/expiring certifications, low order volumes, and declining yields).
2. **`auditor_views.sql`**: Contains the SQL definition for the `v_supplier_health` monitoring view and the risk-flagging query used to identify at-risk suppliers.
3. **`audit_suppliers.py`**: A Python script using `psycopg2` that connects to a PostgreSQL database, runs the risk-flagging query, updates the status of flagged suppliers using a parameterized query, and handles transaction commits/rollbacks.

## Risk Logic

The auditor identifies suppliers needing review based on three distinct risk factors:

1. **Certification Expiry**:
   - `Expiring Soon`: Certification expiry is <= 30 days from today.
   - `Expired`: Certification expiry has passed.
   - Any supplier in these states is flagged for review.

2. **Engagement & Order Volume**:
   - `orders_90d = 0`: If a supplier has not had any orders in the last 90 days, they are flagged. This mitigates the risk of maintaining relationships with inactive suppliers.

3. **Yield Decline**:
   - The latest yield for a supplier is compared against a 3-harvest rolling average (the current harvest and the two preceding ones).
   - If the `latest_yield` falls below 80% of this `rolling_avg_yield`, it indicates a potential issue with supplier reliability or product availability, and the supplier is flagged.

## Compliance Considerations

- **Data Integrity**: The Python script uses a transactional model. The parameterized `UPDATE` statement protects against SQL injection, and any failure during the query execution triggers a `rollback()` to ensure no partial or corrupted updates happen in the database.
- **Traceability**: Along with changing the `status` to 'Review', the `last_audit` field is updated with `CURRENT_DATE`, ensuring an audit trail of when the system modified a supplier's status.

## Setup and Usage

1. Create a PostgreSQL database (e.g., `karoo_db`).
2. Run `test_data.sql` to initialize tables and insert test scenarios.
   ```bash
   psql -U postgres -d karoo_db -f test_data.sql
   ```
3. Run `auditor_views.sql` to create the view.
   ```bash
   psql -U postgres -d karoo_db -f auditor_views.sql
   ```
4. Install the required Python dependency:
   ```bash
   pip install psycopg2
   ```
5. Update the `db_params` dictionary in `audit_suppliers.py` with your database credentials.
6. Run the audit script:
   ```bash
   python audit_suppliers.py
   ```
