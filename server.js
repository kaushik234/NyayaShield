const express = require('express');
const session = require('express-session');
const bodyParser = require('body-parser');
const bcrypt = require('bcrypt');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const PDFDocument = require('pdfkit');
const { nanoid } = require('nanoid');

// simple JSON "database" helpers
const dbFile = path.join(__dirname, 'db.json');
function readDB() {
  try {
    return JSON.parse(fs.readFileSync(dbFile, 'utf8'));
  } catch (e) {
    return { users: [], incidents: [] };
  }
}
function writeDB(data) {
  fs.writeFileSync(dbFile, JSON.stringify(data, null, 2));
}
let dbData = readDB();

const app = express();
app.set('view engine', 'ejs');
app.use(express.static('public'));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
app.use(bodyParser.urlencoded({ extended: false }));
app.use(session({ secret: 'nyaya-secret', resave: false, saveUninitialized: false }));

// file upload config
const uploadDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir);
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uid = req.session.userId || 'anonymous';
    const userDir = path.join(uploadDir, uid);
    if (!fs.existsSync(userDir)) fs.mkdirSync(userDir, { recursive: true });
    cb(null, userDir);
  },
  filename: (req, file, cb) => cb(null, `${Date.now()}-${file.originalname}`)
});
const upload = multer({ storage });

// authentication middleware
function requireLogin(req, res, next) {
  if (!req.session.userId) {
    return res.redirect('/login');
  }
  next();
}

app.get('/', requireLogin, (req, res) => {
  const uid = req.session.userId;
  const incidents = dbData.incidents.filter(i => i.ownerId === uid);
  res.render('timeline', { incidents, user: req.session.user });
});

app.get('/login', (req, res) => res.render('login', { error: null, user: null }));
app.post('/login', async (req, res) => {
  const { email, password } = req.body;
  const user = dbData.users.find(u => u.email === email);
  if (!user) return res.render('login', { error: 'Invalid credentials', user: null });
  const ok = await bcrypt.compare(password, user.hash);
  if (!ok) return res.render('login', { error: 'Invalid credentials', user: null });
  req.session.userId = user.id;
  req.session.user = { email: user.email };
  res.redirect('/');
});

app.get('/register', (req, res) => res.render('register', { error: null, user: null }));
app.post('/register', async (req, res) => {
  const { email, password } = req.body;
  if (dbData.users.some(u => u.email === email)) {
    return res.render('register', { error: 'Email already registered', user: null });
  }
  const hash = await bcrypt.hash(password, 10);
  const newUser = { id: nanoid(), email, hash };
  dbData.users.push(newUser);
  writeDB(dbData);
  res.redirect('/login');
});

app.get('/logout', (req, res) => {
  req.session.destroy();
  res.redirect('/login');
});

app.get('/incident/new', requireLogin, (req, res) => {
  res.render('new_incident', { user: req.session.user });
});
app.post('/incident/new', requireLogin, upload.array('files'), async (req, res) => {
  const uid = req.session.userId;
  const description = req.body.description;
  const attachments = (req.files || []).map(f => path.relative(__dirname, f.path));
  const incident = { id: nanoid(), ownerId: uid, description, timestamp: Date.now(), attachments };
  dbData.incidents.push(incident);
  writeDB(dbData);
  res.redirect('/');
});

app.get('/incident/:id', requireLogin, (req, res) => {
  const inc = dbData.incidents.find(i => i.id === req.params.id);
  if (!inc) return res.status(404).send('Not found');
  res.render('incident', { incident: inc, user: req.session.user });
});

// simple analysis endpoints (keyword-based rules for demo)
app.post('/analyze', requireLogin, (req, res) => {
  const { text, incidentId } = req.body;

  // very naive keyword matching to simulate policy/legal violations
  const lower = text.toLowerCase();
  const violations = [];
  const actions = [];
  let type = 'none';
  let score = 0.0;

  if (/harass|abuse|insult/.test(lower)) {
    type = 'harassment';
    score = 0.85;
    violations.push('Workplace harassment policy');
    actions.push('Issue warning', 'Provide training');
  }
  if (/threat|kill|hurt/.test(lower)) {
    type = 'threat';
    score = Math.max(score, 0.9);
    violations.push('Zero tolerance threat policy');
    actions.push('Escalate to security');
  }
  if (/confidential|secret/.test(lower)) {
    violations.push('Data confidentiality policy');
    actions.push('Review NDA, restrict access');
  }
  if (violations.length === 0) {
    actions.push('No policy violation detected');
  }

  const result = { type, score, violations, actions, suggestions: violations };
  // persist on the incident if id provided
  if (incidentId) {
    const inc = dbData.incidents.find(i => i.id === incidentId);
    if (inc) {
      inc.analysis = result;
      writeDB(dbData);
    }
  }

  res.json(result);
});

app.get('/templates', requireLogin, (req, res) => {
  const raw = fs.readFileSync(path.join(__dirname, 'backend/functions/templates.json'), 'utf8');
  const templates = JSON.parse(raw);
  res.render('templates', { templates, user: req.session.user });
});

app.get('/incident/:id/pdf', requireLogin, (req, res) => {
  const inc = dbData.incidents.find(i => i.id === req.params.id);
  if (!inc) return res.status(404).send('Not found');
  const doc = new PDFDocument();
  res.setHeader('Content-Type', 'application/pdf');
  doc.pipe(res);
  doc.fontSize(20).text('Incident Report', { align: 'center' });
  doc.moveDown();
  doc.fontSize(14).text(`Description: ${inc.description}`);
  doc.moveDown();
  doc.text(`Timestamp: ${new Date(inc.timestamp).toLocaleString()}`);
  doc.end();
});

// start server
app.listen(3000, () => console.log('Server running on http://localhost:3000'));