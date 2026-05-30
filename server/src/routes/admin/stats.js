const express = require('express');
const { User, Document, Question, Exam, ExamAttempt } = require('../../models');
const { authRequired, adminRequired } = require('../../middleware/auth');

const router = express.Router();
router.use(authRequired, adminRequired);

router.get('/overview', async (_req, res) => {
  const [students, documents, questions, exams, submittedAttempts] = await Promise.all([
    User.countDocuments({ role: 'student' }),
    Document.countDocuments(),
    Question.countDocuments(),
    Exam.countDocuments(),
    ExamAttempt.countDocuments({ submittedAt: { $ne: null } }),
  ]);

  res.json({ students, documents, questions, exams, submittedAttempts });
});

router.get('/students', async (_req, res) => {
  const users = await User.find({ role: 'student' }).sort({ createdAt: -1 }).limit(200).lean();
  const rows = await Promise.all(
    users.map(async (u) => {
      const attempts = await ExamAttempt.countDocuments({
        userId: u._id,
        submittedAt: { $ne: null },
      });
      return {
        id: u._id,
        identifier: u.identifier,
        name: u.name,
        city: u.city,
        college_name: u.collegeName,
        batch: u.batch,
        created_at: u.createdAt,
        attempts,
      };
    })
  );
  res.json({ students: rows });
});

module.exports = router;
