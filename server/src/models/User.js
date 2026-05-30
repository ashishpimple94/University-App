const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
  {
    _id: { type: String, required: true },
    identifier: { type: String, required: true, unique: true, index: true },
    passwordHash: { type: String, default: null },
    role: { type: String, enum: ['student', 'admin'], default: 'student' },
    name: { type: String, default: '' },
    city: { type: String, default: '' },
    collegeName: { type: String, default: '' },
    batch: { type: String, default: '' },
  },
  { timestamps: true, versionKey: false }
);

module.exports = mongoose.model('User', userSchema);
