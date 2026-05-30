const mongoose = require('mongoose');

const examAttemptSchema = new mongoose.Schema(
  {
    _id: { type: String, required: true },
    examId: { type: String, required: true, index: true },
    userId: { type: String, required: true, index: true },
    startedAt: { type: Date, required: true },
    endsAt: { type: Date, required: true },
    submittedAt: { type: Date, default: null },
    score: { type: Number, default: null },
    total: { type: Number, required: true },
    answers: { type: Map, of: String, default: {} },
  },
  { versionKey: false }
);

module.exports = mongoose.model('ExamAttempt', examAttemptSchema);
