const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { User } = require('../models');
const { id } = require('../utils/helpers');
const { authRequired } = require('../middleware/auth');

const router = express.Router();

router.post('/student/login', async (req, res) => {
  const identifier = String(req.body.identifier || '').trim();
  if (!identifier) return res.status(400).json({ error: 'identifier required' });

  let user = await User.findOne({ identifier });
  if (!user) {
    user = await User.create({
      _id: id(),
      identifier,
      role: 'student',
    });
  }

  const token = jwt.sign(
    { sub: user._id, role: user.role, identifier: user.identifier },
    process.env.JWT_SECRET || 'dev-secret',
    { expiresIn: '30d' }
  );

  res.json({ token, user: userPayload(user) });
});

router.post('/admin/login', async (req, res) => {
  const email = String(req.body.email || '').trim();
  const password = String(req.body.password || '');
  const adminEmail = process.env.ADMIN_EMAIL || 'admin@study.app';
  const adminPass = process.env.ADMIN_PASSWORD || 'admin123';

  let user = await User.findOne({ identifier: email, role: 'admin' });

  if (!user && email === adminEmail && password === adminPass) {
    user = await User.create({
      _id: id(),
      identifier: email,
      passwordHash: bcrypt.hashSync(adminPass, 10),
      role: 'admin',
      name: 'Admin',
    });
  } else if (user?.passwordHash && !bcrypt.compareSync(password, user.passwordHash)) {
    return res.status(401).json({ error: 'Invalid admin credentials' });
  } else if (!user && (email !== adminEmail || password !== adminPass)) {
    return res.status(401).json({ error: 'Invalid admin credentials' });
  } else if (!user) {
    user = await User.create({
      _id: id(),
      identifier: email,
      passwordHash: bcrypt.hashSync(password, 10),
      role: 'admin',
      name: 'Admin',
    });
  }

  const token = jwt.sign(
    { sub: user._id, role: 'admin', identifier: user.identifier },
    process.env.JWT_SECRET || 'dev-secret',
    { expiresIn: '7d' }
  );

  res.json({ token, user: userPayload(user) });
});

router.get('/me', authRequired, async (req, res) => {
  const user = await User.findById(req.user.sub);
  if (!user) return res.status(404).json({ error: 'User not found' });
  res.json({ user: userPayload(user) });
});

router.patch('/me/profile', authRequired, async (req, res) => {
  const { name, city, collegeName, batch } = req.body;
  const user = await User.findByIdAndUpdate(
    req.user.sub,
    {
      name: name ?? '',
      city: city ?? '',
      collegeName: collegeName ?? '',
      batch: batch ?? '',
    },
    { new: true }
  );
  res.json({ user: userPayload(user) });
});

function userPayload(user) {
  return {
    id: user._id,
    identifier: user.identifier,
    role: user.role,
    name: user.name,
    city: user.city,
    collegeName: user.collegeName,
    batch: user.batch,
    isProfileComplete:
      !!user.name?.trim() &&
      !!user.city?.trim() &&
      !!user.collegeName?.trim() &&
      !!user.batch?.trim(),
  };
}

module.exports = router;
