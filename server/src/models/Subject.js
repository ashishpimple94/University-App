const mongoose = require('mongoose');

const subjectSchema = new mongoose.Schema(
  {
    _id: { type: String, required: true },
    name: { type: String, required: true, unique: true },
  },
  { timestamps: true, versionKey: false }
);

module.exports = mongoose.model('Subject', subjectSchema);
