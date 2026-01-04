// Analytics Routes
const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { authenticate, requireRole } = require('../middleware/auth');

// Get pharmacy analytics
router.get('/pharmacy/analytics', authenticate, requireRole(['pharmacyOwner']), async (req, res) => {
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

    // Today's orders
    const todayOrders = await pool.query(
      `SELECT COUNT(*) as count FROM orders 
       WHERE pharmacy_id = $1 AND DATE(created_at) = CURRENT_DATE`,
      [pharmacyId]
    );

    // Total orders
    const totalOrders = await pool.query(
      'SELECT COUNT(*) as count FROM orders WHERE pharmacy_id = $1',
      [pharmacyId]
    );

    // Total revenue
    const totalRevenue = await pool.query(
      `SELECT COALESCE(SUM(total_price), 0) as revenue 
       FROM orders 
       WHERE pharmacy_id = $1 AND status = 'Delivered'`,
      [pharmacyId]
    );

    // Sales chart (last 7 days)
    const salesChart = await pool.query(
      `SELECT DATE(created_at) as date, COUNT(*) as orders, COALESCE(SUM(total_price), 0) as revenue
       FROM orders
       WHERE pharmacy_id = $1 AND created_at >= CURRENT_DATE - INTERVAL '7 days'
       GROUP BY DATE(created_at)
       ORDER BY date ASC`,
      [pharmacyId]
    );

    // Best selling medicines
    const bestSelling = await pool.query(
      `SELECT m.name, SUM(oi.qty) as total_qty
       FROM order_items oi
       JOIN orders o ON oi.order_id = o.id
       JOIN medicines m ON oi.medicine_id = m.id
       WHERE o.pharmacy_id = $1 AND o.status = 'Delivered'
       GROUP BY m.name
       ORDER BY total_qty DESC
       LIMIT 5`,
      [pharmacyId]
    );

    res.json({
      todayOrders: parseInt(todayOrders.rows[0].count),
      totalOrders: parseInt(totalOrders.rows[0].count),
      totalRevenue: parseFloat(totalRevenue.rows[0].revenue),
      salesChart: salesChart.rows,
      bestSellingMedicines: bestSelling.rows,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

module.exports = router;

