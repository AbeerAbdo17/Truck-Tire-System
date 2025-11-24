// server.js
require("dotenv").config();
const mysql = require("mysql2/promise");


const express = require('express');

const cors = require('cors');
const app = express();
app.use(cors());
app.use(express.json());

console.log("ENV CHECK:", {
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  pass: process.env.DB_PASSWORD,
  db: process.env.DB_NAME
});


// إعداد قاعدة البيانات (.env)
const db = mysql.createPool({
  host: process.env.DB_HOST || '',
  user: process.env.DB_USER || '',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || '',
  charset: 'utf8mb4',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});


// Helper: run query (promise)
async function query(sql, params = []) {
  const [rows] = await db.query(sql, params);
  return rows;
}

/**
 * Vehicles live search
 * q: query text
 */
app.get('/vehicles/search', async (req, res) => {
  try {
    const q = (req.query.q || '').trim();
    const sql = `
      SELECT v.id, v.truck_plate, v.trailer1_plate, v.trailer2_plate, v.name, v.current_odometer, d.id AS driver_id, d.name AS driver_name, d.driver_no
      FROM vehicle v
      LEFT JOIN driver d ON v.driver_id = d.id
      WHERE v.truck_plate LIKE ? OR v.name LIKE ?
      LIMIT 30
    `;
    const rows = await query(sql, [`%${q}%`, `%${q}%`]);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Server error' });
  }
});

/**
 * Drivers live search
 */
/**
 * Drivers live search
 */
app.get('/drivers/search', async (req, res) => {
  try {
    const q = (req.query.q || '').trim();
    const sql = `
      SELECT 
        d.id, 
        d.name, 
        d.driver_no, 
        v.id AS vehicle_id, 
        v.name AS truck_name,        -- هنا أضفنا اسم المركبة
        v.truck_plate, 
        v.trailer1_plate, 
        v.trailer2_plate,
        v.current_odometer          -- لو عندك العمود موجود
      FROM driver d
      LEFT JOIN vehicle v ON v.driver_id = d.id
      WHERE d.name LIKE ? OR d.driver_no LIKE ?
      LIMIT 30
    `;
    const rows = await query(sql, [`%${q}%`, `%${q}%`]);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Server error' });
  }
});


/**
 * Tires live search
 */
app.get('/tires/search', async (req, res) => {
  try {
    const q = (req.query.q || '').trim();
    const sql = `
   SELECT id, type_name, manufacturer, price
FROM tire
WHERE  type_name LIKE ? OR manufacturer LIKE ?
LIMIT 30

    `;
    const rows = await query(sql, [`%${q}%`, `%${q}%`, `%${q}%`]);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Server error' });
  }
});

/**
 * POST: save tire change
 * Expected body:
 * {
 *  tire_id, truck_plate, trailer_plate, driver_id, current_odometer,
 *  location, action (optional), notes (optional), serial_no (optional)
 * }
 */
/**
 * POST: save tire change
 * Expected body:
 * {
 *  tire_id, truck_plate, trailer_plate, driver_id, current_odometer,
 *  locations: { truck: "...", trailer1: "...", trailer2: "..." } (optional),
 *  action (optional), notes (optional)
 * }
 */
app.post('/tire-change', async (req, res) => {
  try {
    const {
      tires = {},       // e.g. { truck: {"أمامي يمين": 3}, trailer1:{...} }
      serials = {},     // e.g. { truck: {"أمامي يمين": "ABC123"} }
      locations = {},   // e.g. { truck: {"أمامي يمين": "أمامي يمين"} }
      truck_plate,
      trailer_plate,
      driver_id,
      current_odometer,
      action = 'تركيب',
      notes = ''
    } = req.body;

    if (!driver_id) {
      return res.status(400).json({ error: 'Driver is required' });
    }

    // loop for truck, trailer1, trailer2
    for (const part of ['truck', 'trailer1', 'trailer2']) {

      if (!tires[part]) continue; // skip if no tires submitted in this part

      // e.g. "أمامي يمين", "أمامي يسار"
      for (const locName of Object.keys(tires[part])) {

        const tireId = tires[part][locName];
        if (!tireId) continue;

        const serial = serials[part]?.[locName] || null;
        const finalLocation = locations[part]?.[locName] || locName;

        // INSERT one row for each tire
        await query(
          `INSERT INTO tire_change
            (tire_id, serial_no, locations, truck_plate, trailer_plate,
             driver_id, change_date, current_odometer, action, notes)
           VALUES (?, ?, ?, ?, ?, ?, NOW(), ?, ?, ?)`,
          [
            tireId,
            serial,
            finalLocation,
            truck_plate || null,
            trailer_plate || null,
            driver_id,
            current_odometer || 0,
            action,
            notes
          ]
        );
        await query(
          `UPDATE tire SET qnt = qnt - 1 WHERE id = ? AND qnt > 0`,
          [tireId]
        );

      }
    }

    // update odometer
    if (truck_plate) {
      await query(
        `UPDATE vehicle SET current_odometer = ? WHERE truck_plate = ?`,
        [current_odometer || 0, truck_plate]
      );
    }

    res.json({ success: true });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});






// GET locations
app.get('/locations', async (req, res) => {
  const { part, q } = req.query;
  try {
    let sql = 'SELECT location_name FROM tire_locations WHERE part = ?';
    const params = [part];
    if (q) {
      sql += ' AND location_name LIKE ?';
      params.push(`%${q}%`);
    }
    sql += ' ORDER BY id DESC LIMIT 10';

    const [rows] = await db.query(sql, params);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


// POST new location
app.post('/locations', async (req, res) => {
  const { part, location_name } = req.body;
  if (!part || !location_name) return res.status(400).json({ error: 'part and location_name required' });

  try {
    const [exists] = await db.query('SELECT id FROM tire_locations WHERE part=? AND location_name=?', [part, location_name]);
    if (exists.length > 0) return res.json({ success: true, message: 'Already exists' });

    await db.query('INSERT INTO tire_locations (part, location_name) VALUES (?, ?)', [part, location_name]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});



//

// ======================= DRIVER CRUD ==========================
app.get("/driver/list", async (req, res) => {
  const [rows] = await db.query("SELECT * FROM driver");
  res.json(rows);
});

app.post("/driver/add", async (req, res) => {
  const { driver_no, name } = req.body;
  await db.query("INSERT INTO driver (driver_no, name) VALUES (?,?)",
    [driver_no, name]);
  res.json({ message: "Driver added" });
});

app.post("/driver/update", async (req, res) => {
  const { id, driver_no, name } = req.body;
  await db.query("UPDATE driver SET driver_no=?, name=? WHERE id=?",
    [driver_no, name, id]);
  res.json({ message: "Driver updated" });
});


// ======================= TIRE CRUD ==========================
app.get("/tire/list", async (req, res) => {
  const [rows] = await db.query("SELECT * FROM tire");
  res.json(rows);
});

app.post("/tire/add", async (req, res) => {
  const {
    type_name, manufacturer, industry_type, price
  } = req.body;
  await db.query(
    `INSERT INTO tire (type_name, manufacturer, industry_type, price)
     VALUES (?,?,?,?)`,
    [type_name, manufacturer, industry_type, price]
  );
  res.json({ message: "Tire added" });
});

app.post("/tire/update", async (req, res) => {
  const { id, type_name, manufacturer, industry_type, price } = req.body;

  await db.query(
    `UPDATE tire SET type_name=?, manufacturer=?, industry_type=?, price=? WHERE id=?`,
    [type_name, manufacturer, industry_type, price, id]
  );

  res.json({ message: "Tire updated" });
});

app.post("/tire/delete", async (req, res) => {
  const { id } = req.body;

  try {
    await db.query("DELETE FROM tire WHERE id = ?", [id]);
    res.json({ success: true });
  } catch (e) {
    if (e.code === "ER_ROW_IS_REFERENCED_2") {
      // هناك سجلات مرتبطة
      return res.status(400).json({ message: "لا يمكن حذف الإطار لأنه مرتبط بمشتريات" });
    }
    console.error(e);
    res.status(500).json({ message: "خطأ في الخادم" });
  }
});


// ======================= VEHICLE CRUD ==========================
// ======================= VEHICLE CRUD ==========================
app.get("/vehicle/list", async (req, res) => {
  const [rows] = await db.query("SELECT * FROM vehicle");
  res.json(rows);
});

app.post("/vehicle/add", async (req, res) => {
  const { name, truck_plate, driver_id, trailer1_plate, trailer2_plate } = req.body;

  await db.query(
    `INSERT INTO vehicle (name, truck_plate, driver_id, trailer1_plate, trailer2_plate)
     VALUES (?,?,?,?,?)`,
    [
      name,
      truck_plate,
      driver_id,
      trailer1_plate || null,  // لو فاضي نخلي null
      trailer2_plate || null
    ]
  );

  res.json({ message: "Vehicle added" });
});

app.post("/vehicle/update", async (req, res) => {
  const { id, name, truck_plate, driver_id, trailer1_plate, trailer2_plate } = req.body;

  await db.query(
    `UPDATE vehicle SET name=?, truck_plate=?, driver_id=?, trailer1_plate=?, trailer2_plate=? WHERE id=?`,
    [
      name,
      truck_plate,
      driver_id,
      trailer1_plate || null,
      trailer2_plate || null,
      id
    ]
  );

  res.json({ message: "Vehicle updated" });
});

app.post("/driver/delete", async (req, res) => {
  const { id } = req.body;

  try {
    await db.query("DELETE FROM driver WHERE id = ?", [id]);
    res.json({ success: true });
  } catch (e) {
    if (e.code === "ER_ROW_IS_REFERENCED_2") {
      return res.status(400).json({ message: "لا يمكن حذف السائق لأنه مرتبط بسجلات تغييرات الإطارات" });
    }
    console.error(e);
    res.status(500).json({ message: "خطأ في الخادم" });
  }
});




// app.get("/vehicle/list", async (req, res) => {
//   const [rows] = await db.query("SELECT * FROM vehicle");
//   res.json(rows);
// });

// app.post("/vehicle/add", async (req, res) => {
//   const { name, truck_plate, driver_id } = req.body;

//   await db.query(
//     `INSERT INTO vehicle (name, truck_plate, driver_id) VALUES (?,?,?)`,
//     [name, truck_plate, driver_id]
//   );

//   res.json({ message: "Vehicle added" });
// });

// app.post("/vehicle/update", async (req, res) => {
//   const { id, name, truck_plate, driver_id } = req.body;

//   await db.query(
//     `UPDATE vehicle SET name=?, truck_plate=?, driver_id=? WHERE id=?`,
//     [name, truck_plate, driver_id, id]
//   );

//   res.json({ message: "Vehicle updated" });
// });

// app.post("/vehicle/delete", async (req, res) => {
//   const { id } = req.body;

//   await db.query("DELETE FROM vehicle WHERE id=?", [id]);
//   res.json({ message: "Vehicle deleted" });
// });


// ======================= PURCHASE ==========================
app.post("/purchase/add", async (req, res) => {
  const { purchase_date, notes, lines } = req.body;
  let total_price = 0;

  const connection = await db.getConnection();
  await connection.beginTransaction();

  try {
    // Insert purchase
    const [purchaseResult] = await connection.query(
      "INSERT INTO purchase (purchase_date, notes, total_price) VALUES (?, ?, 0)",
      [purchase_date, notes]
    );
    const purchase_id = purchaseResult.insertId;

    for (const line of lines) {
      const { tire_id, quantity, unit_price } = line;
      const subtotal = quantity * unit_price;
      total_price += subtotal;

      // Update tire qnt and price
      await connection.query(
        "UPDATE tire SET qnt = qnt + ?, price = ? WHERE id = ?",
        [quantity, unit_price, tire_id]
      );

      // Insert purchase_item
      await connection.query(
        "INSERT INTO purchase_item (purchase_id, tire_id, quantity, unit_price) VALUES (?, ?, ?, ?)",
        [purchase_id, tire_id, quantity, unit_price]
      );
    }

    // Update total_price in purchase
    await connection.query(
      "UPDATE purchase SET total_price = ? WHERE id = ?",
      [total_price, purchase_id]
    );

    await connection.commit();
    res.json({ message: "Purchase added" });
  } catch (err) {
    await connection.rollback();
    console.error(err);
    res.status(500).json({ error: "Failed to add purchase" });
  } finally {
    connection.release();
  }
});


// تقرير الجرد
app.get("/report/inventory", async (req, res) => {
  try {
    const sql = `
      SELECT 
          t.id,
          t.type_name AS item_name,
          IFNULL(SUM(pi.quantity), 0) AS total_purchases,
          (
              SELECT COUNT(*) 
              FROM tire_change tc 
              WHERE tc.tire_id = t.id AND tc.action='تركيب'
          ) AS total_sales,
          t.qnt AS current_quantity,
          t.price,
          (t.qnt * t.price) AS total_value
      FROM tire t
      LEFT JOIN purchase_item pi ON pi.tire_id = t.id
      GROUP BY t.id
    `;
    const rows = await query(sql);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error loading inventory report" });
  }
});



// تقرير الشاحنة
app.get("/report/truck", async (req, res) => {
  try {
    const { startDate, endDate } = req.query;

    // الجزء الأول من الاستعلام: جلب كل الشاحنات مع بياناتها الأساسية
    let sql = `
      SELECT 
          v.truck_plate,
          v.name AS truck_name,
          d.name AS driver_name,
          
          -- استخدام استعلام فرعي لحساب عدد التغييرات ضمن نطاق التاريخ
          (SELECT COUNT(*) 
           FROM tire_change tc 
           WHERE tc.truck_plate = v.truck_plate 
           ${startDate && endDate ? "AND tc.change_date BETWEEN ? AND ?" : ""}
          ) AS total_changes,

          -- استخدام استعلام فرعي لتجميع المواقع ضمن نطاق التاريخ
          (SELECT GROUP_CONCAT(DISTINCT tc.locations SEPARATOR ' | ') 
           FROM tire_change tc 
           WHERE tc.truck_plate = v.truck_plate 
           ${startDate && endDate ? "AND tc.change_date BETWEEN ? AND ?" : ""}
          ) AS all_locations,

          -- استخدام استعلام فرعي لتجميع الأرقام التسلسلية ضمن نطاق التاريخ
          (SELECT GROUP_CONCAT(DISTINCT tc.serial_no SEPARATOR ' | ') 
           FROM tire_change tc 
           WHERE tc.truck_plate = v.truck_plate 
           ${startDate && endDate ? "AND tc.change_date BETWEEN ? AND ?" : ""}
          ) AS all_serials

      FROM vehicle v
      LEFT JOIN driver d ON d.id = v.driver_id
    `;

    // بناء مصفوفة البارامترات
    const params = [];
    if (startDate && endDate) {
      // تتكرر البارامترات 3 مرات (لكل استعلام فرعي)
      params.push(startDate, endDate, startDate, endDate, startDate, endDate);
    }

    sql += " GROUP BY v.truck_plate;";

    const rows = await query(sql, params);
    res.json(rows);

  } catch (err) {
    console.error("Error in /report/truck:", err);
    res.status(500).json({ error: "Error loading truck report", details: err.message });
  }
});




// تقرير المقطورة
app.get("/report/trailer", async (req, res) => {
  try {
    const sql = `
      SELECT 
          t.trailer_plate,

          (SELECT COUNT(*) FROM tire_change tc WHERE tc.trailer_plate = t.trailer_plate) AS total_changes,

          GROUP_CONCAT(DISTINCT tc.locations SEPARATOR ' | ') AS all_locations,
          GROUP_CONCAT(DISTINCT tc.serial_no SEPARATOR ' | ') AS all_serials

      FROM trailer t
      LEFT JOIN tire_change tc ON tc.trailer_plate = t.trailer_plate
      GROUP BY t.trailer_plate;
    `;

    const rows = await query(sql);
    res.json(rows);

  } catch (err) {
    res.status(500).json({ error: "Error loading trailer report" });
  }
});




// تقرير السائق
// تقرير السائق (مُعدّل ليبدأ من tire_change)
app.get("/report/driver", async (req, res) => {
  try {
    const sql = `
      SELECT 
          d.name AS driver_name,
          d.driver_no,
          
          -- تجميع كل لوحات الشاحنات الفريدة التي أجرى السائق عليها تغييرات
          GROUP_CONCAT(DISTINCT tc.truck_plate SEPARATOR ', ') AS changed_trucks,
          
          -- حساب إجمالي عدد التغييرات (ببساطة عدد الصفوف المجمعة)
          COUNT(tc.id) AS total_tire_changes

      FROM tire_change tc -- <<<<<<< البدء من جدول التغييرات
      
      -- الربط مع جدول السائقين لجلب الاسم والرقم
      JOIN driver d ON tc.driver_id = d.id
      
      GROUP BY tc.driver_id, d.name, d.driver_no -- <<<<<<< التجميع حسب السائق
      ORDER BY total_tire_changes DESC; -- (اختياري) ترتيب السائقين حسب الأكثر نشاطاً
    `;
    const rows = await query(sql);
    res.json(rows);
  } catch (err) {
    console.error("Error in /report/driver:", err);
    res.status(500).json({ error: "Error loading driver report", details: err.message });
  }
});




// تقرير تغيير الإطارات
// في ملف server.js

// ... (بقية الكود)

app.get("/report/tire", async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    let sql = `
      SELECT
        v.truck_plate,
        v.name AS truck_name,
        d.name AS driver_name,
        t.type_name,
        tc.serial_no,
        tc.locations,
        tc.action,
        tc.current_odometer AS odometer,
        DATE_FORMAT(tc.change_date, '%Y-%m-%d') AS date,
        tc.trailer_plate
      FROM tire_change tc
      LEFT JOIN vehicle v ON v.truck_plate = tc.truck_plate
      LEFT JOIN driver d ON d.id = tc.driver_id
     LEFT JOIN tire t ON t.id = tc.tire_id
    `;
    const params = [];
    if (startDate && endDate) {
      if (startDate.trim() !== '' && endDate.trim() !== '') {
        sql += ' WHERE tc.change_date BETWEEN ? AND ?';
        params.push(startDate, endDate);
      }
    }
    sql += ' ORDER BY tc.change_date DESC, v.truck_plate;';
    const rows = await query(sql, params);
    res.json(rows);
  } catch (err) {
    console.error("Error in /report/tire:", err);
    res.status(500).json({ error: "Error loading tire change report", details: err.message });
  }
});

// ... (بقية الكود)











//=login route
app.post("/login", async (req, res) => {
  const { username, password } = req.body;

  try {
    const [rows] = await db.query(
      "SELECT * FROM users WHERE username = ? AND password = ?",
      [username, password]
    );

    if (rows.length > 0) {
      res.json({ success: true, message: "تم تسجيل الدخول بنجاح" });
    } else {
      res.status(401).json({ success: false, message: "اسم المستخدم أو كلمة المرور خاطئة" });
    }
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: "حدث خطأ في السيرفر" });
  }
});



app.get("/user", async (req, res) => {
  try {
    const [rows] = await db.query("SELECT username FROM users LIMIT 1");
    res.json(rows[0]);
  } catch (e) {
    console.error(e);
    res.status(500).json({ message: "خطأ في الخادم" });
  }
});

app.post("/user/update-username", async (req, res) => {
  const { username } = req.body;

  if (!username) {
    return res.status(400).json({ message: "اسم المستخدم مطلوب" });
  }

  try {
    await db.query("UPDATE users SET username = ? WHERE id = 1", [username]);
    res.json({ message: "تم تعديل اسم المستخدم" });
  } catch (e) {
    console.error(e);
    res.status(500).json({ message: "خطأ في الخادم" });
  }
});

app.post("/user/update-password", async (req, res) => {
  const { password } = req.body;

  if (!password) {
    return res.status(400).json({ message: "كلمة المرور مطلوبة" });
  }

  try {
    await db.query("UPDATE users SET password = ? WHERE id = 1", [password]);
    res.json({ message: "تم تعديل كلمة المرور" });
  } catch (e) {
    console.error(e);
    res.status(500).json({ message: "خطأ في الخادم" });
  }
});




// //company info route
// app.get("/company", async (req, res) => {
//   try {
//     const [rows] = await db.query("SELECT * FROM company LIMIT 1");
//     res.json(rows[0]);
//   } catch (err) {
//     res.status(500).json({ message: "Server error" });
//   }
// });


app.post("/company/update", async (req, res) => {
  const { name, location, phone } = req.body;

  try {
    await db.query(
      "UPDATE company SET name=?, location=?, phone=? WHERE id=1",
      [name, location, phone]
    );

    res.json({ message: "Company updated successfully" });
  } catch (err) {
    res.status(500).json({ message: "Failed to update company" });
  }
});

// ======================= COMPANY INFO ==========================
app.get("/api/company", async (req, res) => {
  try {
    // جلب أول صف من جدول الشركة
    const [rows] = await db.query("SELECT * FROM company LIMIT 1");
    if (rows.length > 0) {
      res.json(rows[0]); // إرجاع بيانات الشركة كـ JSON
    } else {
      res.status(404).json({ error: "Company info not found" });
    }
  } catch (err) {
    console.error("Error fetching company info:", err);
    res.status(500).json({ error: "Server error" });
  }
});

app.get('/company/info', async (req, res) => {
  try {
    const [row] = await db.query("SELECT name, location FROM company LIMIT 1");
    res.json(row);
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: "Server error" });
  }
});



const port = process.env.PORT || 3010;
app.listen(port, () => console.log(`API listening on ${port}`));
