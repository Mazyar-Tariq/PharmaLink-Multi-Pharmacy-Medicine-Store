// Seed Script - Populate database with sample data
const pool = require('../config/database');
const bcrypt = require('bcryptjs');

async function seed() {
  try {
    console.log('Starting seed...');

    // Create sample users
    const customerPassword = await bcrypt.hash('password123', 10);
    const ownerPassword = await bcrypt.hash('password123', 10);

    // Customer
    const customerResult = await pool.query(
      `INSERT INTO users (name, email, password, phone, role)
       VALUES ($1, $2, $3, $4, $5)
       ON CONFLICT (email) DO NOTHING
       RETURNING id`,
      ['John Doe', 'customer@example.com', customerPassword, '1234567890', 'customer']
    );

    // Pharmacy Owner
    const ownerResult = await pool.query(
      `INSERT INTO users (name, email, password, phone, role)
       VALUES ($1, $2, $3, $4, $5)
       ON CONFLICT (email) DO NOTHING
       RETURNING id`,
      ['Pharmacy Owner', 'owner@example.com', ownerPassword, '0987654321', 'pharmacyOwner']
    );

    const ownerId = ownerResult.rows[0]?.id;

    if (ownerId) {
      // Create sample pharmacy
      const pharmacyResult = await pool.query(
        `INSERT INTO pharmacies (owner_id, name, address, lat, lng, phone, hours, is_featured)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         ON CONFLICT DO NOTHING
         RETURNING id`,
        [
          ownerId,
          'City Pharmacy',
          '123 Main Street, City',
          40.7128,
          -74.0060,
          '1234567890',
          JSON.stringify({
            monday: '9:00-18:00',
            tuesday: '9:00-18:00',
            wednesday: '9:00-18:00',
            thursday: '9:00-18:00',
            friday: '9:00-18:00',
            saturday: '10:00-16:00',
            sunday: 'Closed',
          }),
          true,
        ]
      );

      const pharmacyId = pharmacyResult.rows[0]?.id;

      if (pharmacyId) {
        // Create sample medicines
        const medicines = [
          {
            name: 'Paracetamol 500mg',
            category: 'Pain Relief',
            description: 'Effective pain reliever',
            dosage: '1-2 tablets every 4-6 hours',
            price: 5.99,
            stockQty: 100,
          },
          {
            name: 'Ibuprofen 200mg',
            category: 'Pain Relief',
            description: 'Anti-inflammatory pain reliever',
            dosage: '1 tablet every 6-8 hours',
            price: 7.99,
            stockQty: 80,
          },
          {
            name: 'Vitamin D3 1000IU',
            category: 'Vitamins',
            description: 'Essential vitamin supplement',
            dosage: '1 capsule daily',
            price: 12.99,
            stockQty: 50,
          },
        ];

        for (const medicine of medicines) {
          await pool.query(
            `INSERT INTO medicines (pharmacy_id, name, category, description, dosage, price, stock_qty, image_urls)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
             ON CONFLICT DO NOTHING`,
            [
              pharmacyId,
              medicine.name,
              medicine.category,
              medicine.description,
              medicine.dosage,
              medicine.price,
              medicine.stockQty,
              JSON.stringify([]),
            ]
          );
        }
      }
    }

    console.log('Seed completed successfully!');
    console.log('Test credentials:');
    console.log('Customer: customer@example.com / password123');
    console.log('Owner: owner@example.com / password123');
  } catch (error) {
    console.error('Seed error:', error);
  } finally {
    await pool.end();
  }
}

seed();

