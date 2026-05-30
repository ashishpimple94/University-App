const mongoose = require('mongoose');

const examSchema = new mongoose.Schema(
  {
    _id: { type: String, required: true },
    title: { type: String, required: true },
    subjectId: { type: String, default: null, index: true },
    description: { type: String, default: '' },
    questionCount: { type: Number, required: true },
    durationSeconds: { type: Number, required: true },
    shuffleQuestions: { type: Boolean, default: true },
    published: { type: Boolean, default: false, index: true },
    questionIds: { type: [String], default: [] },
  },
  { timestamps: true, versionKey: false }
);

module.exports = mongoose.model('Exam', examSchema);
