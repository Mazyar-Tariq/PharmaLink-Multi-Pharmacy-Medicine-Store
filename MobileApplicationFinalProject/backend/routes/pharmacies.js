// Pharmacy Routes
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

// Get all pharmacies
router.get('/', async (req, res) => {
  try {
    const { featured, nearby, search, lat, lng } = req.query;
    let query = 'SELECT * FROM pharmacies WHERE 1=1';
    const params = [];
    let paramCount = 1;

    if (featured === 'true') {
      query += ` AND is_featured = true`;
    }

    if (search) {
      query += ` AND (name ILIKE $${paramCount} OR address ILIKE $${paramCount})`;
      params.push(`%${search}%`);
      paramCount++;
    }

    query += ' ORDER BY name';

    const result = await pool.query(query, params);
    let pharmacies = result.rows;

    // Calculate distance if lat/lng provided
    if (nearby === 'true' && lat && lng) {
      pharmacies = pharmacies.map(pharmacy => {
        const distance = calculateDistance(
          parseFloat(lat),
          parseFloat(lng),
          pharmacy.lat,
          pharmacy.lng
        );
        return { ...pharmacy, distance };
      }).sort((a, b) => a.distance - b.distance);
    }

    res.json({ pharmacies });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get pharmacy by owner ID
router.get('/owner/:ownerId', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM pharmacies WHERE owner_id = $1',
      [req.params.ownerId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Pharmacy not found for this owner' });
    }
    res.json({ pharmacy: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Get pharmacy medicines
router.get('/:id/medicines', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM medicines WHERE pharmacy_id = $1 ORDER BY created_at DESC',
      [req.params.id]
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

// Get single pharmacy
router.get('/:id', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM pharmacies WHERE id = $1', [req.params.id]);
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Pharmacy not found' });
    }
    res.json({ pharmacy: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Create medicine for pharmacy (owner only)
router.post('/:id/medicines', authenticate, requireRole(['pharmacyOwner']), upload.array('images', 5), async (req, res) => {
  try {
    const { name, category, description, dosage, price, stockQty, expiryDate } = req.body;
    const pharmacyId = req.params.id;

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

// Update pharmacy (owner only)
router.put('/:id', authenticate, requireRole(['pharmacyOwner']), async (req, res) => {
  try {
    const { name, address, lat, lng, phone, hours, logoUrl } = req.body;
    
    // Verify ownership
    const pharmacy = await pool.query('SELECT * FROM pharmacies WHERE id = $1', [req.params.id]);
    if (pharmacy.rows.length === 0) {
      return res.status(404).json({ message: 'Pharmacy not found' });
    }
    if (pharmacy.rows[0].owner_id !== req.user.id) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    const result = await pool.query(
      `UPDATE pharmacies 
       SET name = COALESCE($1, name),
           address = COALESCE($2, address),
           lat = COALESCE($3, lat),
           lng = COALESCE($4, lng),
           phone = COALESCE($5, phone),
           hours = COALESCE($6, hours),
           logo_url = COALESCE($7, logo_url)
       WHERE id = $8
       RETURNING *`,
      [name, address, lat, lng, phone, hours ? JSON.stringify(hours) : null, logoUrl, req.params.id]
    );

    res.json({ pharmacy: result.rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
});

// Helper function to calculate distance
function calculateDistance(lat1, lon1, lat2, lon2) {
  const R = 6371; // Radius of the Earth in km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
    Math.sin(dLon / 2) * Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

module.exports = router;

