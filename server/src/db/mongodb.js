const mongoose = require('mongoose');

const MONGODB_URI =
  process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/study_app';

async function connectMongo() {
  mongoose.set('strictQuery', true);
  await mongoose.connect(MONGODB_URI);
  console.log(`MongoDB connected: ${MONGODB_URI}`);
  return mongoose.connection;
}

module.exports = { connectMongo, mongoose };
