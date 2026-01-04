// Medicine Routes
const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const pool = require('../config/database');
const { authenticate, requireRole } = require('../middleware/auth');

// Configure multer for file uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = process.env.UPLOAD_DIR || './uploads';
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, 'medicine-' + uniqueSuffix + path.extname(file.originalname));
  },
});

const upload = multer({ storage: storage });

// Get all medicines
router.get('/', async (req, res) => {
  try {
    const { search, minPrice, maxPrice, inStock, pharmacyId, category } = req.query;
    let query = 'SELECT * FROM medicines WHERE 1=1';
    const params = [];
    let paramCount = 1;

    if (search) {
      query += ` AND (name ILIKE $${paramCount} OR description ILIKE $${paramCount})`;
      params.push(`%${search}%`);
      paramCount++;
    }

    if (minPrice) {
      query += ` AND price >= $${paramCount}`;
      params.push(parseFloat(minPrice));
      paramCount++;
    }

    if (maxPrice) {
      query += ` AND price <= $${paramCount}`;
      params.push(parseFloat(maxPrice));
      paramCount++;
    }

    if (inStock === 'true') {
      query += ` AND stock_qty > 0`;
    }

    if (pharmacyId) {
      query += ` AND pharmacy_id = $${paramCount}`;
      params.push(pharmacyId);
      paramCount++;
    }

    if (category) {
      query += ` AND category = $${paramCount}`;
      params.push(category);
      paramCount++;
    }

    query += ' ORDER BY created_at DESC';

    const result = await pool.query(query, params);
    // Parse image_urls if stored as string
    const medicines = result.rows.map(medicine => ({
      ...medicine,
      image_urls: typeof medicine.image_urls === 'string' 
        ? JSON.parse(medicine.image_urls) 
        : medicine.image_urls || []
    }));
    res.json({ medicines });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get pharmacy medicines (also accessible via pharmacies route)
router.get('/pharmacy/:pharmacyId', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM medicines WHERE pharmacy_id = $1 ORDER BY created_at DESC',
      [req.params.pharmacyId]
    );
    // Parse image_urls if stored as string
    const medicines = result.rows.map(medicine => ({
      ...medicine,
      image_urls: typeof medicine.image_urls === 'string' 
        ? JSON.parse(medicine.image_urls) 
        : medicine.image_urls || []
    }));
    res.json({ medicines });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Create medicine (owner only)
router.post('/pharmacy/:pharmacyId', authenticate, requireRole(['pharmacyOwner']), upload.array('images', 5), async (req, res) => {
  try {
    const { name, category, description, dosage, price, stockQty, expiryDate } = req.body;
    const pharmacyId = req.params.pharmacyId;

    // Verify ownership
    const pharmacy = await pool.query('SELECT * FROM pharmacies WHERE id = $1', [pharmacyId]);
    if (pharmacy.rows.length === 0) {
      return res.status(404).json({ message: 'Pharmacy not found' });
    }
    if (pharmacy.rows[0].owner_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    // Process uploaded images
    const imageUrls = req.files.map(file => `/uploads/${file.filename}`);

    const result = await pool.query(
      `INSERT INTO medicines (pharmacy_id, name, category, description, dosage, price, stock_qty, expiry_date, image_urls)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
       RETURNING *`,
      [
        pharmacyId,
        name,
        category,
        description || null,
        dosage || null,
        parseFloat(price),
        parseInt(stockQty),
        expiryDate || null,
        JSON.stringify(imageUrls),
      ]
    );

    res.status(201).json({ medicine: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Update medicine (owner only)
router.put('/:id', authenticate, requireRole(['pharmacyOwner']), upload.array('images', 5), async (req, res) => {
  try {
    const { name, category, description, dosage, price, stockQty, expiryDate } = req.body;

    // Verify ownership
    const medicine = await pool.query('SELECT * FROM medicines WHERE id = $1', [req.params.id]);
    if (medicine.rows.length === 0) {
      return res.status(404).json({ message: 'Medicine not found' });
    }

    const pharmacy = await pool.query('SELECT * FROM pharmacies WHERE id = $1', [medicine.rows[0].pharmacy_id]);
    if (pharmacy.rows[0].owner_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    // Process new images if uploaded
    let imageUrls = medicine.rows[0].image_urls ? JSON.parse(medicine.rows[0].image_urls) : [];
    if (req.files && req.files.length > 0) {
      const newUrls = req.files.map(file => `/uploads/${file.filename}`);
      imageUrls = [...imageUrls, ...newUrls];
    }

    const result = await pool.query(
      `UPDATE medicines 
       SET name = COALESCE($1, name),
           category = COALESCE($2, category),
           description = COALESCE($3, description),
           dosage = COALESCE($4, dosage),
           price = COALESCE($5::numeric, price),
           stock_qty = COALESCE($6::integer, stock_qty),
           expiry_date = COALESCE($7, expiry_date),
           image_urls = $8
       WHERE id = $9
       RETURNING *`,
      [
        name,
        category,
        description,
        dosage,
        price ? parseFloat(price) : null,
        stockQty ? parseInt(stockQty) : null,
        expiryDate || null,
        JSON.stringify(imageUrls),
        req.params.id,
      ]
    );

    res.json({ medicine: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Delete medicine (owner only)
router.delete('/:id', authenticate, requireRole(['pharmacyOwner']), async (req, res) => {
  try {
    // Verify ownership
    const medicine = await pool.query('SELECT * FROM medicines WHERE id = $1', [req.params.id]);
    if (medicine.rows.length === 0) {
      return res.status(404).json({ message: 'Medicine not found' });
    }

    const pharmacy = await pool.query('SELECT * FROM pharmacies WHERE id = $1', [medicine.rows[0].pharmacy_id]);
    if (pharmacy.rows[0].owner_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    await pool.query('DELETE FROM medicines WHERE id = $1', [req.params.id]);
    res.json({ message: 'Medicine deleted successfully' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

module.exports = router;

