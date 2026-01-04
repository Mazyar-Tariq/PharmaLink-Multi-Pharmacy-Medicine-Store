// Order Routes
const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { authenticate, requireRole } = require('../middleware/auth');

// Create order (customer only)
router.post('/', authenticate, requireRole(['customer']), async (req, res) => {
  try {
    const { pharmacyId, items, deliveryAddressText, deliveryLat, deliveryLng, notes } = req.body;

    if (!pharmacyId || !items || items.length === 0) {
      return res.status(400).json({ message: 'Missing required fields' });
    }

    // Calculate total
    let totalPrice = 0;
    for (const item of items) {
      totalPrice += item.priceSnapshot * item.qty;
    }

    // Create order
    const orderResult = await pool.query(
      `INSERT INTO orders (pharmacy_id, customer_id, status, total_price, delivery_address_text, delivery_lat, delivery_lng, notes)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
       RETURNING *`,
      [pharmacyId, req.user.id, 'Pending', totalPrice, deliveryAddressText, deliveryLat, deliveryLng, notes || null]
    );

    const order = orderResult.rows[0];

    // Create order items
    for (const item of items) {
      await pool.query(
        `INSERT INTO order_items (order_id, medicine_id, name_snapshot, price_snapshot, qty)
         VALUES ($1, $2, $3, $4, $5)`,
        [order.id, item.medicineId, item.nameSnapshot, item.priceSnapshot, item.qty]
      );
    }

    // Get order with items
    const itemsResult = await pool.query(
      'SELECT * FROM order_items WHERE order_id = $1',
      [order.id]
    );

    res.status(201).json({
      order: {
        ...order,
        items: itemsResult.rows,
      },
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get my orders (customer)
router.get('/my', authenticate, requireRole(['customer']), async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT o.*, p.name as pharmacy_name, p.logo_url as pharmacy_logo
       FROM orders o
       LEFT JOIN pharmacies p ON o.pharmacy_id = p.id
       WHERE o.customer_id = $1
       ORDER BY o.created_at DESC`,
      [req.user.id]
    );

    const orders = await Promise.all(
      result.rows.map(async (order) => {
        const items = await pool.query(
          'SELECT * FROM order_items WHERE order_id = $1',
          [order.id]
        );
        return { ...order, items: items.rows };
      })
    );

    res.json({ orders });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get pharmacy orders (owner)
router.get('/pharmacy', authenticate, requireRole(['pharmacyOwner']), async (req, res) => {
  try {
    // Get pharmacy owned by user
    const pharmacy = await pool.query(
      'SELECT id FROM pharmacies WHERE owner_id = $1',
      [req.user.id]
    );

    if (pharmacy.rows.length === 0) {
      return res.status(404).json({ message: 'Pharmacy not found' });
    }

    const pharmacyId = pharmacy.rows[0].id;

    const result = await pool.query(
      `SELECT o.*, u.name as customer_name, u.email as customer_email
       FROM orders o
       LEFT JOIN users u ON o.customer_id = u.id
       WHERE o.pharmacy_id = $1
       ORDER BY o.created_at DESC`,
      [pharmacyId]
    );

    const orders = await Promise.all(
      result.rows.map(async (order) => {
        const items = await pool.query(
          'SELECT * FROM order_items WHERE order_id = $1',
          [order.id]
        );
        return { ...order, items: items.rows };
      })
    );

    res.json({ orders });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Update order status (owner only)
router.patch('/:id/status', authenticate, requireRole(['pharmacyOwner']), async (req, res) => {
  try {
    const { status } = req.body;
    const validStatuses = ['Pending', 'Accepted', 'Preparing', 'OutForDelivery', 'Delivered', 'Cancelled'];

    if (!validStatuses.includes(status)) {
      return res.status(400).json({ message: 'Invalid status' });
    }

    // Verify ownership
    const order = await pool.query('SELECT * FROM orders WHERE id = $1', [req.params.id]);
    if (order.rows.length === 0) {
      return res.status(404).json({ message: 'Order not found' });
    }

    const pharmacy = await pool.query(
      'SELECT * FROM pharmacies WHERE id = $1',
      [order.rows[0].pharmacy_id]
    );
    if (pharmacy.rows[0].owner_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    const result = await pool.query(
      'UPDATE orders SET status = $1 WHERE id = $2 RETURNING *',
      [status, req.params.id]
    );

    res.json({ order: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

module.exports = router;

