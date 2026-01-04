-- Seed Data Script for Orders
-- Run this to insert test orders if database has no orders

-- First, check if we have users and pharmacies to reference
-- This script assumes you have at least one customer user and one pharmacy

-- Get a sample customer_id (role = 'customer')
-- Get a sample pharmacy_id

-- Insert sample orders with different statuses
-- Note: Update the UUIDs below with actual IDs from your database

-- Example: Insert orders if tables exist and have data
DO $$
DECLARE
    v_customer_id UUID;
    v_pharmacy_id UUID;
    v_medicine_id UUID;
    v_order_id UUID;
BEGIN
    -- Get first customer
    SELECT id INTO v_customer_id FROM users WHERE role = 'customer' LIMIT 1;
    
    -- Get first pharmacy
    SELECT id INTO v_pharmacy_id FROM pharmacies LIMIT 1;
    
    -- Get first medicine from that pharmacy
    SELECT id INTO v_medicine_id FROM medicines WHERE pharmacy_id = v_pharmacy_id LIMIT 1;
    
    -- Only proceed if we have all required data
    IF v_customer_id IS NOT NULL AND v_pharmacy_id IS NOT NULL THEN
        
        -- Insert a Pending order
        INSERT INTO orders (pharmacy_id, customer_id, status, total_price, delivery_address_text, delivery_lat, delivery_lng, notes)
        VALUES (v_pharmacy_id, v_customer_id, 'Pending', 25.99, '123 Main St, City', 36.1234, 44.5678, 'Please deliver quickly')
        RETURNING id INTO v_order_id;
        
        IF v_medicine_id IS NOT NULL THEN
            INSERT INTO order_items (order_id, medicine_id, name_snapshot, price_snapshot, qty)
            VALUES (v_order_id, v_medicine_id, 'Pain Relief', 12.99, 2);
        END IF;
        
        -- Insert an Accepted order
        INSERT INTO orders (pharmacy_id, customer_id, status, total_price, delivery_address_text, delivery_lat, delivery_lng)
        VALUES (v_pharmacy_id, v_customer_id, 'Accepted', 45.50, '456 Oak Ave, Town', 36.2345, 44.6789)
        RETURNING id INTO v_order_id;
        
        IF v_medicine_id IS NOT NULL THEN
            INSERT INTO order_items (order_id, medicine_id, name_snapshot, price_snapshot, qty)
            VALUES (v_order_id, v_medicine_id, 'Vitamins', 22.75, 2);
        END IF;
        
        -- Insert a Preparing order
        INSERT INTO orders (pharmacy_id, customer_id, status, total_price, delivery_address_text, delivery_lat, delivery_lng)
        VALUES (v_pharmacy_id, v_customer_id, 'Preparing', 18.75, '789 Elm St, Village', 36.3456, 44.7890)
        RETURNING id INTO v_order_id;
        
        IF v_medicine_id IS NOT NULL THEN
            INSERT INTO order_items (order_id, medicine_id, name_snapshot, price_snapshot, qty)
            VALUES (v_order_id, v_medicine_id, 'Cold Medicine', 18.75, 1);
        END IF;
        
        -- Insert a Delivered order
        INSERT INTO orders (pharmacy_id, customer_id, status, total_price, delivery_address_text, delivery_lat, delivery_lng)
        VALUES (v_pharmacy_id, v_customer_id, 'Delivered', 67.00, '321 Pine Rd, Area', 36.4567, 44.8901)
        RETURNING id INTO v_order_id;
        
        IF v_medicine_id IS NOT NULL THEN
            INSERT INTO order_items (order_id, medicine_id, name_snapshot, price_snapshot, qty)
            VALUES (v_order_id, v_medicine_id, 'Antibiotics', 33.50, 2);
        END IF;
        
        RAISE NOTICE 'Successfully created sample orders for customer % and pharmacy %', v_customer_id, v_pharmacy_id;
    ELSE
        RAISE NOTICE 'No customer or pharmacy found. Please create users and pharmacies first.';
    END IF;
END $$;

-- Verify orders were created
SELECT o.id, o.status, o.total_price, o.created_at, u.name as customer_name
FROM orders o
JOIN users u ON o.customer_id = u.id
ORDER BY o.created_at DESC;
