/**
 * Redis cache utility
 *
 * Design goals:
 *  - Graceful fallback: if Redis is down, every call is a no-op and the
 *    route still works normally (MongoDB takes over).
 *  - Simple API: get / set / del / delPattern
 *  - JSON-aware: automatically stringifies/parses values.
 *
 * Key namespaces used in this app:
 *   student:exams                → published exam list (TTL 60 s)
 *   admin:exams                  → all exams for admin panel (TTL 30 s)
 *   admin:questions:<page>:<q>   → paginated question bank (TTL 30 s)
 *   exam:<id>                    → single exam detail (TTL 120 s)
 */

const Redis = require('ioredis');

const REDIS_URL = process.env.REDIS_URL || 'redis://127.0.0.1:6379';

// Default TTLs (seconds)
const TTL = {
  SHORT:  30,   // admin lists — invalidated on writes anyway
  MEDIUM: 60,   // student exam list
  LONG:   120,  // individual exam detail
};

let client = null;
let connected = false;

function getClient() {
  if (client) return client;

  client = new Redis(REDIS_URL, {
    lazyConnect: true,
    enableOfflineQueue: false,  // don't queue commands while disconnected
    maxRetriesPerRequest: 0,    // fail fast so routes don't hang
    retryStrategy: (times) => {
      // Reconnect with back-off: 1s, 2s, 4s … max 30s
      if (times > 10) return null; // stop retrying after 10 attempts
      return Math.min(1000 * 2 ** times, 30_000);
    },
  });

  client.on('connect', () => {
    connected = true;
    console.log('[cache] Redis connected');
  });

  client.on('error', (err) => {
    if (connected) console.warn('[cache] Redis error:', err.message);
    connected = false;
  });

  client.on('close', () => {
    connected = false;
  });

  // Attempt to connect (non-blocking — routes don't wait for this)
  client.connect().catch(() => {});

  return client;
}

/**
 * Get a cached value. Returns null on miss or Redis error.
 * @param {string} key
 * @returns {Promise<any|null>}
 */
async function get(key) {
  try {
    const raw = await getClient().get(key);
    if (raw === null) return null;
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

/**
 * Set a value in the cache.
 * @param {string} key
 * @param {any}    value  — will be JSON-stringified
 * @param {number} [ttl=TTL.MEDIUM]  — seconds
 */
async function set(key, value, ttl = TTL.MEDIUM) {
  try {
    await getClient().set(key, JSON.stringify(value), 'EX', ttl);
  } catch {
    // silently swallow — cache write failure is not fatal
  }
}

/**
 * Delete one or more specific keys.
 * @param {...string} keys
 */
async function del(...keys) {
  if (!keys.length) return;
  try {
    await getClient().del(...keys);
  } catch {
    // silently swallow
  }
}

/**
 * Delete all keys matching a glob pattern (e.g. "admin:questions:*").
 * Uses SCAN to avoid blocking the server.
 * @param {string} pattern
 */
async function delPattern(pattern) {
  try {
    const c = getClient();
    let cursor = '0';
    do {
      const [nextCursor, keys] = await c.scan(cursor, 'MATCH', pattern, 'COUNT', 100);
      cursor = nextCursor;
      if (keys.length) await c.del(...keys);
    } while (cursor !== '0');
  } catch {
    // silently swallow
  }
}

/**
 * Simple middleware factory: caches the full JSON response for a GET route.
 *
 * Usage:
 *   router.get('/exams', cache.middleware('student:exams', 60), handler)
 *
 * @param {string} key
 * @param {number} [ttl]
 */
function middleware(key, ttl = TTL.MEDIUM) {
  return async (req, res, next) => {
    const cached = await get(key);
    if (cached !== null) {
      res.setHeader('X-Cache', 'HIT');
      return res.json(cached);
    }

    // Patch res.json to intercept and cache the response
    const originalJson = res.json.bind(res);
    res.json = (body) => {
      res.setHeader('X-Cache', 'MISS');
      set(key, body, ttl).catch(() => {});  // async, don't await
      return originalJson(body);
    };

    next();
  };
}

module.exports = { get, set, del, delPattern, middleware, TTL };
