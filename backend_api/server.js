const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = Number(process.env.PORT) || 3000;
const HOST = process.env.HOST || '0.0.0.0';
const DEFAULT_DATA_FILE = path.join(__dirname, 'menus.json');
const DATA_FILE = process.env.VERCEL
  ? path.join('/tmp', 'menus.json')
  : DEFAULT_DATA_FILE;
const CATEGORIES = ['Makanan', 'Minuman', 'Camilan'];

app.use(cors());
app.use(express.json());

function ensureDataFile() {
  if (process.env.VERCEL && !fs.existsSync(DATA_FILE)) {
    fs.copyFileSync(DEFAULT_DATA_FILE, DATA_FILE);
  }
}

function loadMenus() {
  try {
    ensureDataFile();
    const raw = fs.readFileSync(DATA_FILE, 'utf8');
    const parsed = JSON.parse(raw);

    if (!Array.isArray(parsed)) {
      throw new Error('Isi menus.json harus berupa array.');
    }

    return parsed.map(normalizeStoredMenu);
  } catch (error) {
    console.error(`[WARN] Gagal membaca menus.json: ${error.message}`);
    return [];
  }
}

function normalizeStoredMenu(menu) {
  return {
    id: String(menu.id),
    nama_menu: String(menu.nama_menu ?? menu.namaMenu ?? '').trim(),
    kategori: String(menu.kategori ?? 'Makanan'),
    harga: toNonNegativeInteger(menu.harga),
    stok: toNonNegativeInteger(menu.stok),
    deskripsi: String(menu.deskripsi ?? '').trim(),
  };
}

function toNonNegativeInteger(value) {
  const parsed = Number(value);
  if (!Number.isFinite(parsed) || parsed < 0) return 0;
  return Math.trunc(parsed);
}

function saveMenus() {
  const temporaryFile = `${DATA_FILE}.tmp`;
  fs.writeFileSync(
    temporaryFile,
    `${JSON.stringify(menus, null, 2)}\n`,
    'utf8',
  );
  fs.renameSync(temporaryFile, DATA_FILE);
}

function generateId() {
  const numericIds = menus
    .map((menu) => Number.parseInt(menu.id, 10))
    .filter((id) => Number.isFinite(id));

  const nextNumber = numericIds.length > 0 ? Math.max(...numericIds) + 1 : 1;
  return String(nextNumber);
}

function validateMenuPayload(body) {
  const errors = [];
  const payload = body ?? {};
  const namaMenu = String(payload.nama_menu ?? payload.namaMenu ?? '').trim();
  const kategori = String(payload.kategori ?? '').trim();
  const harga = Number(payload.harga);
  const stok = Number(payload.stok);
  const deskripsi = String(payload.deskripsi ?? '').trim();

  if (!namaMenu) {
    errors.push('nama_menu wajib diisi.');
  }

  if (!CATEGORIES.includes(kategori)) {
    errors.push(`kategori harus salah satu dari: ${CATEGORIES.join(', ')}.`);
  }

  if (!Number.isFinite(harga) || harga < 0) {
    errors.push('harga harus berupa angka valid dan tidak negatif.');
  }

  if (!Number.isFinite(stok) || stok < 0) {
    errors.push('stok harus berupa angka valid dan tidak negatif.');
  }

  return {
    errors,
    data: {
      nama_menu: namaMenu,
      kategori,
      harga: toNonNegativeInteger(harga),
      stok: toNonNegativeInteger(stok),
      deskripsi,
    },
  };
}

let menus = loadMenus();

app.get('/', (req, res) => {
  res.json({
    message: 'REST API Warkop Nusantara aktif.',
    endpoints: {
      list: 'GET /menus',
      detail: 'GET /menus/:id',
      create: 'POST /menus',
      update: 'PUT /menus/:id',
      delete: 'DELETE /menus/:id',
    },
  });
});

app.get('/menus', (req, res) => {
  res.json(menus);
});

app.get('/menus/:id', (req, res) => {
  const menu = menus.find((item) => item.id === req.params.id);

  if (!menu) {
    return res.status(404).json({ message: 'Menu tidak ditemukan.' });
  }

  return res.json(menu);
});

app.post('/menus', (req, res) => {
  const { errors, data } = validateMenuPayload(req.body);

  if (errors.length > 0) {
    return res.status(400).json({
      message: 'Data menu tidak valid.',
      errors,
    });
  }

  const newMenu = {
    id: generateId(),
    ...data,
  };

  menus.push(newMenu);
  saveMenus();

  return res.status(201).json(newMenu);
});

app.put('/menus/:id', (req, res) => {
  const index = menus.findIndex((item) => item.id === req.params.id);

  if (index === -1) {
    return res.status(404).json({ message: 'Menu tidak ditemukan.' });
  }

  const { errors, data } = validateMenuPayload(req.body);

  if (errors.length > 0) {
    return res.status(400).json({
      message: 'Data menu tidak valid.',
      errors,
    });
  }

  const updatedMenu = {
    id: menus[index].id,
    ...data,
  };

  menus[index] = updatedMenu;
  saveMenus();

  return res.json(updatedMenu);
});

app.delete('/menus/:id', (req, res) => {
  const index = menus.findIndex((item) => item.id === req.params.id);

  if (index === -1) {
    return res.status(404).json({ message: 'Menu tidak ditemukan.' });
  }

  const [deletedMenu] = menus.splice(index, 1);
  saveMenus();

  return res.json({
    message: 'Menu berhasil dihapus.',
    deleted: deletedMenu,
  });
});

app.use((req, res) => {
  res.status(404).json({
    message: `Endpoint ${req.method} ${req.originalUrl} tidak ditemukan.`,
  });
});

app.use((error, req, res, next) => {
  console.error('[ERROR]', error);
  res.status(500).json({
    message: 'Terjadi kesalahan pada server.',
    error: error.message,
  });
});

if (require.main === module) {
  app.listen(PORT, HOST, () => {
    console.log(`Server Warkop berjalan di http://localhost:${PORT}`);
    console.log(`Endpoint untuk Android Emulator: http://10.0.2.2:${PORT}/menus`);
    console.log(`Total menu awal: ${menus.length}`);
  });
}

module.exports = app;
