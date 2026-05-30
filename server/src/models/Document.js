const mongoose = require('mongoose');

const documentSchema = new mongoose.Schema(
  {
    _id: { type: String, required: true },
    title: { type: String, required: true },
    subjectId: { type: String, default: null, index: true },
    docType: { type: String, default: 'notes' },
    fileName: { type: String, required: true },
    filePath: { type: String, required: true },
    isPremium: { type: Boolean, default: false },
    published: { type: Boolean, default: false, index: true },
  },
  { timestamps: true, versionKey: false }
);

module.exports = mongoose.model('Document', documentSchema);
