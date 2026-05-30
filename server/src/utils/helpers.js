const { v4: uuid } = require('uuid');

function id() {
  return uuid();
}

function questionToClient(q, hideCorrect = true) {
  const options = q.options || [];
  return {
    id: q._id,
    subjectId: q.subjectId,
    subject: q.subject || '',
    topic: q.topic,
    language: q.language,
    prompt: q.prompt,
    difficulty: q.difficulty,
    source: q.source || '',
    options: options.map((o) => ({ id: o.id, text: o.text })),
    correctOptionId: q.correctOptionId,
    ...(hideCorrect ? {} : { correctOptionId: q.correctOptionId }),
  };
}

function examToClient(exam, includeTimer = true) {
  return {
    id: exam._id,
    title: exam.title,
    subjectId: exam.subjectId,
    description: exam.description,
    questionCount: exam.questionCount,
    ...(includeTimer ? { durationSeconds: exam.durationSeconds } : {}),
    shuffleQuestions: !!exam.shuffleQuestions,
    published: !!exam.published,
    createdAt: exam.createdAt,
  };
}

module.exports = { id, questionToClient, examToClient };
