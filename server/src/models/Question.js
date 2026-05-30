const mongoose = require('mongoose');

const optionSchema = new mongoose.Schema(
  {
    id: { type: String, required: true },
    text: { type: String, required: true },
  },
  { _id: false }
);

const questionSchema = new mongoose.Schema(
  {
    _id: { type: String, required: true },
    subjectId: { type: String, default: null, index: true },
    topic: { type: String, default: '' },
    language: { type: String, default: 'en' },
    prompt: { type: String, required: true },
    options: { type: [optionSchema], required: true },
    correctOptionId: { type: String, required: true },
    difficulty: { type: String, default: 'medium' },
    subject: { type: String, default: '' },
    source: { type: String, default: '' },
  },
  { timestamps: true, versionKey: false }
);

module.exports = mongoose.model('Question', questionSchema);
