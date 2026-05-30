const express = require('express');
const { Exam, Question, ExamAttempt } = require('../../models');
const { id, examToClient, questionToClient } = require('../../utils/helpers');
const { authRequired } = require('../../middleware/auth');
const cache = require('../../utils/cache');

const KEYS = {
  studentExams: 'student:exams',
  examDetail: (examId) => `exam:${examId}:detail`,
  examQuestions: (examId) => `exam:${examId}:questions`,
};

const router = express.Router();
router.use(authRequired);

router.get('/', async (_req, res) => {
  const cached = await cache.get(KEYS.studentExams);
  if (cached) {
    res.setHeader('X-Cache', 'HIT');
    return res.json(cached);
  }
  const rows = await Exam.find({ published: true }).sort({ createdAt: -1 });
  const body = { exams: rows.map((e) => examToClient(e, true)) };
  await cache.set(KEYS.studentExams, body, cache.TTL.MEDIUM);
  res.setHeader('X-Cache', 'MISS');
  res.json(body);
});

router.get('/:examId', async (req, res) => {
  const exam = await Exam.findOne({ _id: req.params.examId, published: true });
  if (!exam) return res.status(404).json({ error: 'Exam not found' });
  res.json({ exam: examToClient(exam, true) });
});

router.post('/:examId/start', async (req, res) => {
  const exam = await Exam.findOne({ _id: req.params.examId, published: true });
  if (!exam) return res.status(404).json({ error: 'Exam not found' });

  const now = new Date();
  const active = await ExamAttempt.findOne({
    examId: exam._id,
    userId: req.user.sub,
    submittedAt: null,
    endsAt: { $gt: now },
  });

  if (active) {
    return res.json({
      attempt: formatAttempt(active, exam),
      resumed: true,
    });
  }

  const attemptId = id();
  const startedAt = new Date();
  const endsAt = new Date(startedAt.getTime() + exam.durationSeconds * 1000);

  const attempt = await ExamAttempt.create({
    _id: attemptId,
    examId: exam._id,
    userId: req.user.sub,
    startedAt,
    endsAt,
    total: exam.questionCount,
    answers: new Map(),
  });

  res.status(201).json({
    attempt: formatAttempt(attempt, exam),
    resumed: false,
  });
});

router.get('/:examId/questions', async (req, res) => {
  const { examId } = req.params;
  const cacheKey = KEYS.examQuestions(examId);

  const cached = await cache.get(cacheKey);
  if (cached) {
    res.setHeader('X-Cache', 'HIT');
    return res.json(cached);
  }

  const exam = await Exam.findOne({ _id: examId, published: true });
  if (!exam) return res.status(404).json({ error: 'Exam not found' });

  const qrows = await Question.find({ _id: { $in: exam.questionIds } });
  const order = new Map(exam.questionIds.map((qid, i) => [qid, i]));
  qrows.sort((a, b) => (order.get(a._id) ?? 0) - (order.get(b._id) ?? 0));

  const body = {
    examId: exam._id,
    title: exam.title,
    durationSeconds: exam.durationSeconds,
    questions: qrows.map((q) => questionToClient(q, true)),
  };
  await cache.set(cacheKey, body, cache.TTL.LONG);
  res.setHeader('X-Cache', 'MISS');
  res.json(body);
});

router.post('/attempts/:attemptId/submit', async (req, res) => {
  const attempt = await ExamAttempt.findById(req.params.attemptId);
  if (!attempt) return res.status(404).json({ error: 'Attempt not found' });
  if (attempt.userId !== req.user.sub) return res.status(403).json({ error: 'Not your attempt' });
  if (attempt.submittedAt) return res.status(400).json({ error: 'Already submitted' });

  const answers = req.body.answers || {};
  const exam = await Exam.findById(attempt.examId);
  const qrows = await Question.find({ _id: { $in: exam.questionIds } });

  let score = 0;
  for (const q of qrows) {
    if (answers[q._id] === q.correctOptionId) score++;
  }

  const now = new Date();
  const timedOut = now > attempt.endsAt;

  attempt.submittedAt = now;
  attempt.score = score;
  attempt.answers = new Map(Object.entries(answers));
  await attempt.save();

  res.json({
    attemptId: attempt._id,
    score,
    total: attempt.total,
    accuracyPercent: attempt.total ? Math.round((score / attempt.total) * 100) : 0,
    timedOut,
    submittedAt: now.toISOString(),
  });
});

router.get('/:examId/quiz', async (req, res) => {
  const { examId } = req.params;
  const cacheKey = `exam:${examId}:quiz`;

  const cached = await cache.get(cacheKey);
  if (cached) {
    res.setHeader('X-Cache', 'HIT');
    return res.json(cached);
  }

  const exam = await Exam.findOne({ _id: examId, published: true });
  if (!exam) return res.status(404).json({ error: 'Exam not found' });

  const qrows = await Question.find({ _id: { $in: exam.questionIds } });
  const order = new Map(exam.questionIds.map((qid, i) => [qid, i]));
  qrows.sort((a, b) => (order.get(a._id) ?? 0) - (order.get(b._id) ?? 0));

  const body = {
    id: exam._id,
    title: exam.title,
    durationSeconds: exam.durationSeconds,
    questions: qrows.map((q) => {
      const c = questionToClient(q, true);
      return {
        id: c.id,
        prompt: c.prompt,
        options: c.options,
        correctOptionId: q.correctOptionId,
      };
    }),
  };
  await cache.set(cacheKey, body, cache.TTL.LONG);
  res.setHeader('X-Cache', 'MISS');
  res.json(body);
});

function formatAttempt(attempt, exam) {
  const endsAt = new Date(attempt.endsAt);
  const remainingMs = Math.max(0, endsAt.getTime() - Date.now());
  return {
    id: attempt._id,
    examId: attempt.examId,
    examTitle: exam.title,
    startedAt: attempt.startedAt.toISOString(),
    endsAt: attempt.endsAt.toISOString(),
    remainingSeconds: Math.ceil(remainingMs / 1000),
    durationSeconds: exam.durationSeconds,
    total: attempt.total,
    submitted: !!attempt.submittedAt,
    score: attempt.score,
  };
}

module.exports = router;
