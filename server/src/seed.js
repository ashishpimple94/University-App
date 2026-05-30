require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const { connectMongo } = require('./db/mongodb');
const { User, Subject, Question, Exam } = require('./models');
const { id } = require('./utils/helpers');

async function seed() {
  await connectMongo();

  let physics = await Subject.findOne({ name: 'Physics' });
  if (!physics) physics = await Subject.create({ _id: id(), name: 'Physics' });

  let gk = await Subject.findOne({ name: 'General Knowledge' });
  if (!gk) gk = await Subject.create({ _id: id(), name: 'General Knowledge' });

  const count = await Question.countDocuments();
  if (count === 0) {
    const questions = [
      {
        subjectId: gk._id,
        topic: 'India',
        prompt: 'What is the capital of India?',
        options: [
          { id: 'a', text: 'Mumbai' },
          { id: 'b', text: 'New Delhi' },
          { id: 'c', text: 'Kolkata' },
          { id: 'd', text: 'Chennai' },
        ],
        correctOptionId: 'b',
      },
      {
        subjectId: gk._id,
        topic: 'Science',
        prompt: 'Which planet is known as the Red Planet?',
        options: [
          { id: 'a', text: 'Venus' },
          { id: 'b', text: 'Mars' },
          { id: 'c', text: 'Jupiter' },
          { id: 'd', text: 'Saturn' },
        ],
        correctOptionId: 'b',
      },
      {
        subjectId: physics._id,
        topic: 'Units',
        prompt: 'SI unit of force is?',
        options: [
          { id: 'a', text: 'Joule' },
          { id: 'b', text: 'Newton' },
          { id: 'c', text: 'Watt' },
          { id: 'd', text: 'Pascal' },
        ],
        correctOptionId: 'b',
      },
      {
        subjectId: gk._id,
        topic: 'Math',
        prompt: 'What is 15 × 4?',
        options: [
          { id: 'a', text: '45' },
          { id: 'b', text: '60' },
          { id: 'c', text: '54' },
          { id: 'd', text: '40' },
        ],
        correctOptionId: 'b',
      },
      {
        subjectId: gk._id,
        topic: 'Biology',
        prompt: 'Which gas do plants absorb from the atmosphere?',
        options: [
          { id: 'a', text: 'Oxygen' },
          { id: 'b', text: 'Nitrogen' },
          { id: 'c', text: 'Carbon dioxide' },
          { id: 'd', text: 'Hydrogen' },
        ],
        correctOptionId: 'c',
      },
    ];

    for (const q of questions) {
      await Question.create({ _id: id(), ...q });
    }
  }

  const qids = (await Question.find().limit(5).select('_id')).map((q) => q._id);
  const examId = 'exam-demo-english';
  const existingExam = await Exam.findById(examId);
  if (!existingExam && qids.length >= 3) {
    await Exam.create({
      _id: examId,
      title: 'English Practice (Timed)',
      subjectId: gk._id,
      description: 'Demo exam from seed — 5 min timer',
      questionCount: qids.length,
      durationSeconds: 300,
      shuffleQuestions: true,
      published: true,
      questionIds: qids,
    });
  }

  const adminEmail = process.env.ADMIN_EMAIL || 'admin@study.app';
  const adminPass = process.env.ADMIN_PASSWORD || 'admin123';
  const admin = await User.findOne({ identifier: adminEmail, role: 'admin' });
  if (!admin) {
    await User.create({
      _id: id(),
      identifier: adminEmail,
      passwordHash: bcrypt.hashSync(adminPass, 10),
      role: 'admin',
      name: 'Admin',
    });
  }

  console.log('Seed complete (MongoDB).');
  console.log(`  Admin login: ${adminEmail} / ${adminPass}`);
  console.log(`  Demo exam id: exam-demo-english (300s timer, published)`);
  await mongoose.connection.close();
}

seed().catch((e) => {
  console.error(e);
  process.exit(1);
});
