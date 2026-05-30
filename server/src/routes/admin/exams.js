const express = require('express');
const { Exam, Question } = require('../../models');
const { id, examToClient, questionToClient } = require('../../utils/helpers');
const { authRequired, adminRequired } = require('../../middleware/auth');
const cache = require('../../utils/cache');

// Keys to invalidate whenever exam data changes
const EXAM_CACHE_KEYS = ['admin:exams', 'student:exams'];
const invalidateExamCaches = (...extraKeys) =>
  cache.del(...EXAM_CACHE_KEYS, ...extraKeys);

const router = express.Router();
router.use(authRequired, adminRequired);

router.post('/', async (req, res) => {
  const {
    title,
    subjectId,
    description = '',
    questionCount,
    durationSeconds,
    shuffleQuestions = true,
    publish = false,
    questionIds,
  } = req.body;

  if (!title || !questionCount || !durationSeconds) {
    return res.status(400).json({
      error: 'title, questionCount, durationSeconds required',
    });
  }

  const count = Number(questionCount);
  const duration = Number(durationSeconds);
  if (count < 1 || duration < 60) {
    return res.status(400).json({ error: 'questionCount >= 1, durationSeconds >= 60' });
  }

  let picked = [];
  let usedFilter = 'subject';
  if (Array.isArray(questionIds) && questionIds.length) {
    picked = questionIds.slice(0, count);
  } else {
    // Try with subjectId filter first, then fall back to ALL questions
    let pool = [];
    if (subjectId) {
      pool = await Question.find({ subjectId }).select('_id').lean();
    }
    if (!pool.length || pool.length < count) {
      // Fall back to entire bank
      pool = await Question.find({}).select('_id').lean();
      usedFilter = 'all';
    }
    if (pool.length < count) {
      return res.status(400).json({
        error: `Not enough questions in bank (have ${pool.length}, need ${count}). Add more via Questions page.`,
      });
    }
    const ids = pool.map((p) => p._id);
    if (shuffleQuestions) shuffle(ids);
    picked = ids.slice(0, count);
  }

  const examId = id();
  const exam = await Exam.create({
    _id: examId,
    title,
    subjectId: subjectId || null,
    description,
    questionCount: picked.length,
    durationSeconds: duration,
    shuffleQuestions: !!shuffleQuestions,
    published: !!publish,
    questionIds: picked,
  });

  await invalidateExamCaches();
  res.status(201).json({ exam: examToClient(exam) });
});

router.get('/', async (_req, res) => {
  const cached = await cache.get('admin:exams');
  if (cached) {
    res.setHeader('X-Cache', 'HIT');
    return res.json(cached);
  }
  const rows = await Exam.find().sort({ createdAt: -1 });
  const body = { exams: rows.map((e) => examToClient(e)) };
  await cache.set('admin:exams', body, cache.TTL.SHORT);
  res.setHeader('X-Cache', 'MISS');
  res.json(body);
});

router.get('/:examId', async (req, res) => {
  const exam = await Exam.findById(req.params.examId);
  if (!exam) return res.status(404).json({ error: 'Exam not found' });

  const qrows = await Question.find({ _id: { $in: exam.questionIds } });
  const order = new Map(exam.questionIds.map((qid, i) => [qid, i]));
  qrows.sort((a, b) => (order.get(a._id) ?? 0) - (order.get(b._id) ?? 0));

  res.json({
    exam: examToClient(exam),
    questions: qrows.map((q) => questionToClient(q, false)),
  });
});

router.patch('/:examId/publish', async (req, res) => {
  const published = req.body.published !== false;
  const exam = await Exam.findByIdAndUpdate(req.params.examId, { published }, { new: true });
  if (!exam) return res.status(404).json({ error: 'Exam not found' });
  await invalidateExamCaches(
    `exam:${req.params.examId}:detail`,
    `exam:${req.params.examId}:questions`,
    `exam:${req.params.examId}:quiz`
  );
  res.json({ ok: true, published: exam.published });
});

router.delete('/:examId', async (req, res) => {
  const r = await Exam.findByIdAndDelete(req.params.examId);
  if (!r) return res.status(404).json({ error: 'Exam not found' });
  await invalidateExamCaches(
    `exam:${req.params.examId}:detail`,
    `exam:${req.params.examId}:questions`,
    `exam:${req.params.examId}:quiz`
  );
  res.json({ ok: true });
});

function shuffle(arr) {
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
}

module.exports = router;
