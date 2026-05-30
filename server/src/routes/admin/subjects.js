const express = require('express');
const { Subject } = require('../../models');
const { id } = require('../../utils/helpers');
const { authRequired, adminRequired } = require('../../middleware/auth');

const router = express.Router();
router.use(authRequired, adminRequired);

router.get('/', async (_req, res) => {
  const rows = await Subject.find().sort({ name: 1 }).lean();
  res.json({ subjects: rows.map((s) => ({ id: s._id, name: s.name })) });
});

router.post('/', async (req, res) => {
  const name = String(req.body.name || '').trim();
  if (!name) return res.status(400).json({ error: 'name required' });
  try {
    const subject = await Subject.create({ _id: id(), name });
    res.status(201).json({ subject: { id: subject._id, name: subject.name } });
  } catch (e) {
    if (e.code === 11000) return res.status(409).json({ error: 'Subject already exists' });
    throw e;
  }
});

module.exports = router;
