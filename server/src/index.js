require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const { connectMongo } = require('./db/mongodb');

const authRoutes = require('./routes/auth');
const adminSubjects = require('./routes/admin/subjects');
const adminDocuments = require('./routes/admin/documents');
const adminQuestions = require('./routes/admin/questions');
const adminExams = require('./routes/admin/exams');
const adminStats = require('./routes/admin/stats');
const studentDocuments = require('./routes/student/documents');
const studentExams = require('./routes/student/exams');
const studentAnalytics = require('./routes/student/analytics');

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors({
  origin: (origin, callback) => {
    // Allow all localhost origins (any port) + no-origin requests (curl, mobile)
    if (!origin || /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
}));
app.use(express.json({ limit: '2mb' }));

app.get('/health', (_req, res) => {
  const mongoState = mongoose.connection.readyState;
  const mongoOk = mongoState === 1;
  res.json({
    ok: mongoOk,
    service: 'study-app-api',
    mongodb: mongoOk ? 'connected' : 'disconnected',
    db: process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/study_app',
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/admin/subjects', adminSubjects);
app.use('/api/admin/documents', adminDocuments);
app.use('/api/admin/questions', adminQuestions);
app.use('/api/admin/exams', adminExams);
app.use('/api/admin/stats', adminStats);
app.use('/api/student/documents', studentDocuments);
app.use('/api/student/exams', studentExams);
app.use('/api/student/analytics', studentAnalytics);

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(err.status || 500).json({ error: err.message || 'Server error' });
});

async function main() {
  await connectMongo();
  app.listen(PORT, () => {
    console.log(`Study API running on http://localhost:${PORT}`);
    console.log(`  Health:  GET  /health`);
    console.log(`  Admin:   POST /api/auth/admin/login`);
    console.log(`  Student: POST /api/auth/student/login`);
  });
}

main().catch((err) => {
  console.error('Failed to start server:', err.message);
  console.error('Make sure MongoDB is running on localhost: mongod');
  process.exit(1);
});
