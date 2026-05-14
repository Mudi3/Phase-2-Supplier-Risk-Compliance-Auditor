import psycopg2
import sys

def run_audit(conn_params):
    """
    Connects to the database, identifies at-risk suppliers,
    and updates their status to 'Review'.
    """
    conn = None
    try:
        # Establish connection to the database
        conn = psycopg2.connect(**conn_params)
        cur = conn.cursor()

        # 1. Execute the risk-flagging query
        risk_query = """
            SELECT supplier_id
            FROM v_supplier_health
            WHERE 
                cert_status IN ('Expired', 'Expiring Soon')
                OR orders_90d = 0
                OR latest_yield < 0.8 * rolling_avg_yield;
        """
        cur.execute(risk_query)
        at_risk_records = cur.fetchall()
        
        at_risk_ids = [record[0] for record in at_risk_records]

        if not at_risk_ids:
            print("Audit complete. 0 suppliers require review.")
            return

        # 2. Parameterised UPDATE to set status = 'Review'
        update_query = """
            UPDATE Suppliers 
            SET status = %s, last_audit = CURRENT_DATE 
            WHERE supplier_id = %s
        """
        
        # We prepare the list of tuples for executemany
        update_data = [('Review', sid) for sid in at_risk_ids]
        
        cur.executemany(update_query, update_data)
        
        # 3. Commit changes permanently
        conn.commit()
        
        # 4. Print summary
        print(f"Audit complete. {len(at_risk_ids)} suppliers require review.")

    except psycopg2.Error as e:
        # Handle connection failures and query errors gracefully
        print(f"Database error occurred: {e}")
        if conn:
            # Ensure no partial updates
            conn.rollback()
            print("Transaction rolled back.")
        sys.exit(1)
    except Exception as e:
        print(f"An unexpected error occurred: {e}")
        if conn:
            conn.rollback()
        sys.exit(1)
    finally:
        # Close cursor and connection
        if conn:
            cur.close()
            conn.close()

if __name__ == "__main__":
    # Replace these parameters with your actual database credentials
    db_params = {
        "host": "localhost",
        "database": "karoo_db",
        "user": "postgres",
        "password": "password",
        "port": "5432"
    }
    
    print("Starting Supplier Risk & Compliance Audit...")
    run_audit(db_params)
