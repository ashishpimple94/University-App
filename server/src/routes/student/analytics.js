const express = require('express');
const { ExamAttempt, Exam } = require('../../models');
const { authRequired } = require('../../middleware/auth');

const router = express.Router();
router.use(authRequired);

router.get('/summary', async (req, res) => {
  const attempts = await ExamAttempt.find({
    userId: req.user.sub,
    submittedAt: { $ne: null },
  })
    .sort({ submittedAt: -1 })
    .limit(50)
    .lean();

  const examIds = [...new Set(attempts.map((a) => a.examId))];
  const exams = await Exam.find({ _id: { $in: examIds } }).lean();
  const titleById = Object.fromEntries(exams.map((e) => [e._id, e.title]));

  let correct = 0;
  let total = 0;
  for (const a of attempts) {
    correct += a.score || 0;
    total += a.total || 0;
  }

  res.json({
    attemptCount: attempts.length,
    totalMarks: correct,
    accuracyPercent: total ? Math.round((correct / total) * 100) : 0,
    attempts: attempts.map((a) => ({
      id: a._id,
      examId: a.examId,
      examTitle: titleById[a.examId] || a.examId,
      score: a.score,
      total: a.total,
      submittedAt: a.submittedAt,
      timedOut: a.submittedAt && a.endsAt && new Date(a.submittedAt) > new Date(a.endsAt),
    })),
  });
});

module.exports = router;
