const express = require('express');
const { parse } = require('csv-parse/sync');
const { Question, Subject } = require('../../models');
const { id, questionToClient } = require('../../utils/helpers');
const { authRequired, adminRequired } = require('../../middleware/auth');
const cache = require('../../utils/cache');

const invalidateQuestionCaches = () => cache.delPattern('admin:questions:*');

const router = express.Router();
router.use(authRequired, adminRequired);

router.post('/', async (req, res) => {
  const { subjectId, topic, language, prompt, options, correctOptionId, difficulty } = req.body;
  if (!prompt || !options?.length || !correctOptionId) {
    return res.status(400).json({ error: 'prompt, options[], correctOptionId required' });
  }
  const q = await Question.create({
    _id: id(),
    subjectId: subjectId || null,
    topic: topic || '',
    language: language || 'en',
    prompt,
    options,
    correctOptionId,
    difficulty: difficulty || 'medium',
  });
  await invalidateQuestionCaches();
  res.status(201).json({ question: questionToClient(q, false) });
});

router.post('/import', express.text({ type: ['text/csv', 'text/plain', 'application/json'], limit: '5mb' }), async (req, res) => {
  let csvText = req.body;
  if (typeof csvText === 'object' && csvText.csv) csvText = csvText.csv;
  if (!csvText || typeof csvText !== 'string') {
    return res.status(400).json({ error: 'Send CSV as body or { "csv": "..." }' });
  }

  const records = parse(csvText, {
    columns: true,
    skip_empty_lines: true,
    trim: true,
    relax_column_count: true,
  });

  const subjectCache = new Map();
  const getSubjectId = async (name) => {
    if (!name) return null;
    if (subjectCache.has(name)) return subjectCache.get(name);
    let row = await Subject.findOne({ name });
    if (!row) {
      const sid = id();
      row = await Subject.create({ _id: sid, name });
    }
    subjectCache.set(name, row._id);
    return row._id;
  };

  const created = [];
  const errors = [];

  for (let i = 0; i < records.length; i++) {
    const r = records[i];
    try {
      const prompt = r.prompt || r.question;
      if (!prompt) throw new Error('missing prompt');
      const options = [
        { id: 'a', text: r.optionA || r.optA || '' },
        { id: 'b', text: r.optionB || r.optB || '' },
        { id: 'c', text: r.optionC || r.optC || '' },
        { id: 'd', text: r.optionD || r.optD || '' },
      ].filter((o) => o.text);
      if (options.length < 2) throw new Error('need at least 2 options');

      let correct = (r.correct || r.correctOptionId || 'a').toLowerCase().trim();
      if (!['a', 'b', 'c', 'd'].includes(correct)) {
        const match = options.find((o) => o.text.toLowerCase() === correct);
        correct = match ? match.id : 'a';
      }

      const q = await Question.create({
        _id: id(),
        subjectId: await getSubjectId(r.subject),
        topic: r.topic || '',
        language: r.language || 'en',
        prompt,
        options,
        correctOptionId: correct,
        difficulty: r.difficulty || 'medium',
      });
      created.push(q._id);
    } catch (e) {
      errors.push({ row: i + 2, message: e.message });
    }
  }

  await invalidateQuestionCaches();
  res.status(201).json({ imported: created.length, errors });
});

router.get('/', async (req, res) => {
  const { subjectId, limit = '200', search } = req.query;
  const filter = {};
  if (subjectId) filter.subjectId = subjectId;
  if (search) filter.prompt = { $regex: search, $options: 'i' };

  // Cache key includes query params so filtered results are cached separately
  const cacheKey = `admin:questions:${subjectId || 'all'}:${limit}:${search || ''}`;
  const cached = await cache.get(cacheKey);
  if (cached) {
    res.setHeader('X-Cache', 'HIT');
    return res.json(cached);
  }

  const rows = await Question.find(filter).sort({ createdAt: -1 }).limit(Number(limit));
  const total = await Question.countDocuments(filter);
  const body = { questions: rows.map((q) => questionToClient(q, true)), total };
  await cache.set(cacheKey, body, cache.TTL.SHORT);
  res.setHeader('X-Cache', 'MISS');
  res.json(body);
});

// DELETE all questions (clear entire bank)
router.delete('/all', async (req, res) => {
  const result = await Question.deleteMany({});
  await invalidateQuestionCaches();
  res.json({ ok: true, deleted: result.deletedCount });
});

// DELETE broken questions (prompt < 15 chars or < 2 options with empty text)
router.delete('/broken', async (req, res) => {
  const all = await Question.find({});
  const toDelete = [];
  for (const q of all) {
    const isBroken =
      !q.prompt ||
      q.prompt.trim().length < 15 ||
      q.prompt.trim().split(/\s+/).length < 3 ||
      !q.options || q.options.length === 0 ||
      q.options.every((o) => !o.text || o.text.trim().length < 2);
    if (isBroken) toDelete.push(q._id);
  }
  if (toDelete.length) await Question.deleteMany({ _id: { $in: toDelete } });
  await invalidateQuestionCaches();
  res.json({ ok: true, deleted: toDelete.length });
});

router.delete('/:questionId', async (req, res) => {
  const r = await Question.findByIdAndDelete(req.params.questionId);
  if (!r) return res.status(404).json({ error: 'Not found' });
  await invalidateQuestionCaches();
  res.json({ ok: true });
});

module.exports = router;
