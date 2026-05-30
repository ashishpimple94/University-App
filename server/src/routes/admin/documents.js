const express = require('express');
const path = require('path');
const fs = require('fs');
const multer = require('multer');
const pdfParse = require('pdf-parse').default || require('pdf-parse');
const { Document, Subject, Question } = require('../../models');
const { id } = require('../../utils/helpers');
const genId = id;
const { extractMcq } = require('../../utils/extractMcq');
const { authRequired, adminRequired } = require('../../middleware/auth');
const cache = require('../../utils/cache');

const router = express.Router();
router.use(authRequired, adminRequired);

const uploadDir = process.env.UPLOAD_DIR || path.join(__dirname, '..', '..', 'uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadDir),
  filename: (_req, file, cb) => {
    const safe = file.originalname.replace(/[^a-zA-Z0-9._-]/g, '_');
    cb(null, `${Date.now()}-${safe}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 25 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    if (file.mimetype === 'application/pdf' || file.originalname.endsWith('.pdf')) {
      cb(null, true);
    } else {
      cb(new Error('Only PDF files allowed'));
    }
  },
});

router.post('/bulk', upload.array('files', 50), async (req, res) => {
  const subjectId = req.body.subjectId || null;
  const docType = req.body.docType || 'notes';
  const isPremium = req.body.isPremium === 'true' || req.body.isPremium === true;
  const publish = req.body.publish === 'true' || req.body.publish === true;

  if (!req.files?.length) {
    return res.status(400).json({ error: 'No files uploaded. Use multipart field "files"' });
  }

  const created = [];
  for (const file of req.files) {
    const docId = id();
    const title = req.body.titlePrefix
      ? `${req.body.titlePrefix} ${file.originalname}`
      : file.originalname.replace(/\.pdf$/i, '');
    await Document.create({
      _id: docId,
      title,
      subjectId,
      docType,
      fileName: file.originalname,
      filePath: file.path,
      isPremium,
      published: publish,
    });
    created.push({ id: docId, title, fileName: file.originalname });
  }

  res.status(201).json({ count: created.length, documents: created });
});

router.get('/', async (_req, res) => {
  const rows = await Document.find().sort({ createdAt: -1 }).lean();
  const subjectIds = [...new Set(rows.map((d) => d.subjectId).filter(Boolean))];
  const subjects = await Subject.find({ _id: { $in: subjectIds } }).lean();
  const nameById = Object.fromEntries(subjects.map((s) => [s._id, s.name]));

  res.json({
    documents: rows.map((d) => ({
      id: d._id,
      title: d.title,
      subjectId: d.subjectId,
      subjectName: d.subjectId ? nameById[d.subjectId] : null,
      docType: d.docType,
      fileName: d.fileName,
      isPremium: d.isPremium,
      published: d.published,
      createdAt: d.createdAt,
    })),
  });
});

router.patch('/:docId/publish', async (req, res) => {
  const published = req.body.published !== false;
  const doc = await Document.findByIdAndUpdate(
    req.params.docId,
    { published },
    { new: true }
  );
  if (!doc) return res.status(404).json({ error: 'Document not found' });
  res.json({ ok: true, published: doc.published });
});

router.delete('/:docId', async (req, res) => {
  const doc = await Document.findById(req.params.docId);
  if (!doc) return res.status(404).json({ error: 'Document not found' });
  if (fs.existsSync(doc.filePath)) fs.unlinkSync(doc.filePath);
  await Document.findByIdAndDelete(req.params.docId);
  res.json({ ok: true });
});

// POST /admin/documents/:docId/extract-mcq
// Extract MCQ questions from a PDF and optionally save them to the question bank
router.post('/:docId/extract-mcq', async (req, res) => {
  try {
    const doc = await Document.findById(req.params.docId);
    if (!doc) return res.status(404).json({ error: 'Document not found' });
    if (!fs.existsSync(doc.filePath))
      return res.status(404).json({ error: 'PDF file missing on server' });

    const buffer = fs.readFileSync(doc.filePath);
    const parsed = await pdfParse(buffer);
    const extracted = extractMcq(parsed.text);

    if (extracted.length === 0) {
      return res.json({
        ok: false,
        message: 'No MCQ questions detected in this PDF. Make sure the PDF follows the standard format (numbered questions with A/B/C/D options).',
        questions: [],
      });
    }

    const { save = false, subject } = req.body;
    const qaCount  = extracted.filter((q) => q._qaFormat).length;
    const mcqCount = extracted.length - qaCount;

    let saved = 0;
    if (save) {
      const subjectLabel = subject || doc.subject || 'General';
      for (const q of extracted) {
        // Skip Q&A-only entries (no real options) unless they have a real answer
        const optionsFull = q.options.map(({ id, text }) => ({ id, text }));
        if (!optionsFull.length) continue;
        await Question.create({
          _id: genId(),
          prompt: q.prompt,
          options: optionsFull,
          correctOptionId: q.correctOptionId ?? optionsFull[0]?.id ?? 'a',
          subject: subjectLabel,
          source: `PDF: ${doc.originalName || doc.title}`,
        });
        saved++;
      }
      if (saved > 0) await cache.delPattern('admin:questions:*');
    }

    // Strip internal flag before sending to client
    const clientQuestions = extracted.map(({ _qaFormat, ...rest }) => rest);

    res.json({
      ok: true,
      total: extracted.length,
      mcqCount,
      qaCount,
      saved,
      questions: clientQuestions,
    });
  } catch (err) {
    console.error('extract-mcq error:', err);
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
