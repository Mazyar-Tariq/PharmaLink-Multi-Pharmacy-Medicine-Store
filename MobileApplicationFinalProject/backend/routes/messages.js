// Message Routes
const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { authenticate, requireRole } = require('../middleware/auth');

// Create or find thread
router.post('/threads', authenticate, requireRole(['customer']), async (req, res) => {
  try {
    const { pharmacyId } = req.body;

    // Check if thread exists
    let thread = await pool.query(
      'SELECT * FROM message_threads WHERE pharmacy_id = $1 AND customer_id = $2',
      [pharmacyId, req.user.id]
    );

    if (thread.rows.length > 0) {
      return res.json({ thread: thread.rows[0] });
    }

    // Create new thread
    const result = await pool.query(
      'INSERT INTO message_threads (pharmacy_id, customer_id) VALUES ($1, $2) RETURNING *',
      [pharmacyId, req.user.id]
    );

    res.status(201).json({ thread: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get my threads (customer)
router.get('/threads/my', authenticate, requireRole(['customer']), async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT t.*, p.name as pharmacy_name, p.logo_url as pharmacy_logo
       FROM message_threads t
       LEFT JOIN pharmacies p ON t.pharmacy_id = p.id
       WHERE t.customer_id = $1
       ORDER BY t.last_message_at DESC NULLS LAST`,
      [req.user.id]
    );

    res.json({ threads: result.rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get pharmacy threads (owner)
router.get('/threads/pharmacy', authenticate, requireRole(['pharmacyOwner']), async (req, res) => {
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
      `SELECT t.*, u.name as customer_name, u.email as customer_email
       FROM message_threads t
       LEFT JOIN users u ON t.customer_id = u.id
       WHERE t.pharmacy_id = $1
       ORDER BY t.last_message_at DESC NULLS LAST`,
      [pharmacyId]
    );

    res.json({ threads: result.rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get thread messages
router.get('/threads/:id/messages', authenticate, async (req, res) => {
  try {
    // Verify access
    const thread = await pool.query('SELECT * FROM message_threads WHERE id = $1', [req.params.id]);
    if (thread.rows.length === 0) {
      return res.status(404).json({ message: 'Thread not found' });
    }

    // Check if user has access
    if (req.user.role === 'customer' && thread.rows[0].customer_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    if (req.user.role === 'pharmacyOwner') {
      const pharmacy = await pool.query(
        'SELECT * FROM pharmacies WHERE id = $1 AND owner_id = $2',
        [thread.rows[0].pharmacy_id, req.user.id]
      );
      if (pharmacy.rows.length === 0) {
        return res.status(403).json({ message: 'Not authorized' });
      }
    }

    const result = await pool.query(
      'SELECT * FROM messages WHERE thread_id = $1 ORDER BY created_at ASC',
      [req.params.id]
    );

    res.json({ messages: result.rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Send message
router.post('/threads/:id/messages', authenticate, async (req, res) => {
  try {
    const { text } = req.body;

    // Verify access
    const thread = await pool.query('SELECT * FROM message_threads WHERE id = $1', [req.params.id]);
    if (thread.rows.length === 0) {
      return res.status(404).json({ message: 'Thread not found' });
    }

    // Check if user has access
    if (req.user.role === 'customer' && thread.rows[0].customer_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    if (req.user.role === 'pharmacyOwner') {
      const pharmacy = await pool.query(
        'SELECT * FROM pharmacies WHERE id = $1 AND owner_id = $2',
        [thread.rows[0].pharmacy_id, req.user.id]
      );
      if (pharmacy.rows.length === 0) {
        return res.status(403).json({ message: 'Not authorized' });
      }
    }

    // Create message
    const result = await pool.query(
      'INSERT INTO messages (thread_id, sender_role, text) VALUES ($1, $2, $3) RETURNING *',
      [req.params.id, req.user.role, text]
    );

    // Update thread last_message_at
    await pool.query(
      'UPDATE message_threads SET last_message_at = NOW() WHERE id = $1',
      [req.params.id]
    );

    res.status(201).json({ message: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

module.exports = router;

