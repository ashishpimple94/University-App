const express = require('express');
const path = require('path');
const fs = require('fs');
const { Document } = require('../../models');
const { authRequired } = require('../../middleware/auth');

const router = express.Router();
router.use(authRequired);

router.get('/', async (req, res) => {
  const { subjectId, docType } = req.query;
  const filter = { published: true };
  if (subjectId) filter.subjectId = subjectId;
  if (docType) filter.docType = docType;

  const rows = await Document.find(filter).sort({ title: 1 }).lean();
  res.json({
    documents: rows.map((d) => ({
      id: d._id,
      title: d.title,
      subjectId: d.subjectId,
      docType: d.docType,
      isPremium: d.isPremium,
    })),
  });
});

router.get('/:docId/file', async (req, res) => {
  const doc = await Document.findOne({ _id: req.params.docId, published: true });
  if (!doc) return res.status(404).json({ error: 'Document not found' });
  if (!fs.existsSync(doc.filePath)) return res.status(404).json({ error: 'File missing on server' });
  res.sendFile(path.resolve(doc.filePath));
});

module.exports = router;
