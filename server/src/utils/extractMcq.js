/**
 * Robust PDF → MCQ Extractor  (v2 — fragmented-line aware)
 *
 * Handles:
 *   - Digital PDFs (well-formatted text)
 *   - Scanned PDFs where EACH WORD is on its own line
 *   - Dirty OCR artifacts: *o(c)  "'(d)  B8:  etc.
 *   - Text-form answers: "Answer: Prime Minister"  (matched back to option text)
 *   - Letter-form answers: "Answer: (b)" / "Ans: B"
 */

// ── Constants ────────────────────────────────────────────────────────────────
const MIN_PROMPT_LEN  = 15;   // chars — skip tiny fragments
const MAX_PROMPT_LEN  = 600;  // chars — skip absurdly long noise
const MIN_OPTION_LEN  = 1;    // chars — minimum option text length

// ── Public API ───────────────────────────────────────────────────────────────
/**
 * @param {string} rawText  Raw text from pdf-parse
 * @returns {{ prompt, options, correctOptionId, format }[]}
 */
function extractMcq(rawText) {
  const normalized = normalizePdfText(rawText);
  const blocks     = segmentIntoBlocks(normalized);
  const questions  = [];
  const seen       = new Set();

  for (const block of blocks) {
    const q = parseBlock(block);
    if (!q) continue;
    const key = q.prompt.toLowerCase().slice(0, 80);
    if (seen.has(key)) continue;
    seen.add(key);
    questions.push(q);
  }

  return questions;
}

// ── Phase 1: Normalize ───────────────────────────────────────────────────────
/**
 * Joins word-per-line PDFs back into logical lines.
 * After joining, each element represents a "semantic unit":
 *   - A question line:   "1. The Governor of a State is …"
 *   - An option line:    "(a) Prime Minister"
 *   - An answer line:    "Answer: Prime Minister"
 *   - Garbage (skipped)
 */
function normalizePdfText(raw) {
  // Step 1: split & basic clean
  const rawLines = raw
    .replace(/\r\n/g, '\n')
    .replace(/\r/g, '\n')
    .split('\n')
    .map(l => cleanOcrArtifacts(l.trim()))
    .filter(l => l.length > 0 && !/^['""\-–—|=*\.]+$/.test(l)); // remove pure-symbol lines

  // Step 1b: expand inline-merged option lines before tagging
  // e.g. "(b) Vice President *o(c) Chief Minister" → two separate lines
  const expandedLines = [];
  for (const l of rawLines) {
    // Only try to split if the line contains an embedded secondary option marker
    // (i.e., not just starting with an option)
    const hasEmbedded = /[^\(][*"'`.,;:|!@#$%^& ]+\(?\s*[a-dA-D]\s*[.):]/g.test(l);
    if (hasEmbedded) {
      const parts = splitInlineOptions(l);
      expandedLines.push(...parts);
    } else {
      expandedLines.push(l);
    }
  }

  // Step 2: tag each raw line with its structural role
  // Returns array of { role: 'question'|'option'|'answer'|'noise', content }
  const tagged = expandedLines.map(l => ({
    role:    detectRole(l),
    content: l,
  }));

  // Step 3: join non-structural lines into the preceding structural line
  // This fixes word-per-line PDFs
  const joined = [];
  let buffer = '';
  let bufRole = 'noise';

  for (const { role, content } of tagged) {
    if (role !== 'noise') {
      // Flush previous buffer
      if (buffer) joined.push({ role: bufRole, content: buffer.trim() });
      buffer  = content;
      bufRole = role;
    } else {
      // Continuation of previous line
      if (bufRole === 'noise') {
        // still haven't started anything — skip or accumulate
        buffer = buffer ? buffer + ' ' + content : content;
      } else {
        buffer += ' ' + content;
      }
    }
  }
  if (buffer) joined.push({ role: bufRole, content: buffer.trim() });

  return joined;
}

/**
 * Detect the structural role of a line.
 * Order matters — check most specific first.
 */
function detectRole(line) {
  // Answer line: "Answer:", "Ans:", "Correct:", "Key:"
  if (/^(?:answer|ans(?:wer)?|correct(?:\s+answer)?|key)\s*[:\-]/i.test(line)) return 'answer';

  // Option line: "(a)", "a)", "A.", "A -"
  // NOTE: option text may be on the NEXT line, so we allow the letter alone
  if (/^\(?\s*[a-dA-D]\s*[.):\-]/.test(line)) return 'option';

  // Question line: "1." "2)" "Q1." "Q.2" "(1)"
  if (/^(?:\(?\s*Q\.?\s*)?\d{1,3}\s*[.)]\s*\S/.test(line)) return 'question';

  return 'noise';
}

// ── Phase 2: Segment into question blocks ────────────────────────────────────
/**
 * Groups the tagged joined lines into question blocks:
 * { questionLine, optionLines[], answerLine? }
 */
function segmentIntoBlocks(taggedLines) {
  const blocks = [];
  let current  = null;

  for (const { role, content } of taggedLines) {
    if (role === 'question') {
      if (current) blocks.push(current);
      current = { questionLine: content, optionLines: [], answerLine: null };
    } else if (role === 'option' && current) {
      current.optionLines.push(content);
    } else if (role === 'answer' && current) {
      current.answerLine = content;
    }
    // noise after a question gets absorbed in joining step above
  }
  if (current) blocks.push(current);

  return blocks;
}

// ── Phase 3: Parse each block into a Question ────────────────────────────────
function parseBlock({ questionLine, optionLines, answerLine }) {
  // Extract prompt text (strip leading number)
  const qm = questionLine.match(/^(?:\(?\s*Q\.?\s*)?\d{1,3}\s*[.)]\s*(.+)/i);
  if (!qm) return null;
  const prompt = cleanText(qm[1]);
  if (!isValidPrompt(prompt)) return null;

  // Parse options
  const options = [];
  for (const ol of optionLines) {
    const om = ol.match(/^\(?\s*([a-dA-D])\s*[.):\-]\s*(.+)/);
    if (!om) continue;
    const optId  = om[1].toLowerCase();
    const optTxt = cleanText(om[2]);
    if (optTxt.length >= MIN_OPTION_LEN) {
      options.push({ id: optId, text: optTxt });
    }
  }

  // Ensure options are sorted a→d before resolving answer
  options.sort((a, b) => a.id.localeCompare(b.id));

  // Parse correct answer
  let correctOptionId = null;
  if (answerLine) {
    correctOptionId = resolveAnswer(answerLine, options);
  }

  // Validate — skip if options have duplicate ids (merged questions artifact)
  const optIds = options.map(o => o.id);
  const uniqueOptIds = new Set(optIds);
  // Deduplicate: keep first occurrence of each option id
  const deduped = [];
  const seen = new Set();
  for (const o of options) {
    if (!seen.has(o.id)) { seen.add(o.id); deduped.push(o); }
  }

  if (deduped.length >= 2) {
    // FORMAT A: Standard MCQ with 2+ unique options
    const correctInDeduped = correctOptionId && deduped.find(o => o.id === correctOptionId)
      ? correctOptionId
      : deduped[0].id;
    return {
      prompt,
      options: deduped,
      correctOptionId: correctInDeduped,
      format: 'mcq',
    };
  }

  // FORMAT B: Q&A — no options found, use answer text as single option
  if (answerLine) {
    const ansText = extractAnswerText(answerLine);
    if (ansText && ansText.length >= 2) {
      return {
        prompt,
        options: [{ id: 'a', text: ansText }],
        correctOptionId: 'a',
        format: 'qa',
      };
    }
  }

  return null; // not enough info
}

// ── Answer resolution ────────────────────────────────────────────────────────
/**
 * Resolve "Answer: Prime Minister" → 'a' (by matching option text)
 * Resolve "Answer: (b)" / "Ans: B" → 'b'
 */
function resolveAnswer(answerLine, options) {
  // Strip label prefix: "Answer:", "Ans:", etc.
  const body = answerLine
    .replace(/^(?:answer|ans(?:wer)?|correct(?:\s+answer)?|key)\s*[:\-]\s*/i, '')
    .trim();

  if (!body) return null;

  // Letter answer: "(b)" / "b" / "B" / "(2)" / "2"
  const letterMatch = body.match(/^\(?([a-dA-D1-4])\)?\s*\.?\s*$/);
  if (letterMatch) {
    const raw = letterMatch[1].toLowerCase();
    const mapped = { '1': 'a', '2': 'b', '3': 'c', '4': 'd' };
    return mapped[raw] ?? raw;
  }

  // Option starts with letter: "b) Prime Minister" or "b. Prime Minister"
  const optLetterMatch = body.match(/^([a-dA-D])\s*[.)]\s*/);
  if (optLetterMatch) {
    return optLetterMatch[1].toLowerCase();
  }

  // Text answer: match against option texts (fuzzy)
  const bodyLower = body.toLowerCase();
  let best = null;
  let bestScore = 0;
  for (const opt of options) {
    const score = overlapScore(bodyLower, opt.text.toLowerCase());
    if (score > bestScore) {
      bestScore = score;
      best = opt.id;
    }
  }
  // Only accept if overlap is decent (>= 40% of answer body)
  if (best && bestScore >= 0.4) return best;

  // Fallback: first option
  return options[0]?.id ?? null;
}

/**
 * Simple word-overlap score between two strings (0.0 – 1.0)
 */
function overlapScore(a, b) {
  const wa = new Set(a.split(/\W+/).filter(w => w.length > 2));
  const wb = new Set(b.split(/\W+/).filter(w => w.length > 2));
  if (wa.size === 0) return 0;
  let common = 0;
  for (const w of wa) if (wb.has(w)) common++;
  return common / wa.size;
}

function extractAnswerText(answerLine) {
  return answerLine
    .replace(/^(?:answer|ans(?:wer)?|correct(?:\s+answer)?|key)\s*[:\-]\s*/i, '')
    .trim();
}

// ── Helpers ──────────────────────────────────────────────────────────────────
/**
 * Fix common OCR artifacts before any parsing:
 *   *o(c) → (c)
 *   "'(d) → (d)
 *   .(c)  → (c)
 *   B8:   → 8.  (question number corruption)
 *   r8    → 18 (digit corruption)
 */
function cleanOcrArtifacts(line) {
  return line
    // Remove leading noise chars before option letters: *o(c) "'(d) .(c)
    .replace(/^[\s*"'`.,;:|!@#$%^&]+(?=\(?[a-dA-D]\s*[.):])/g, '')
    // Fix corrupted question numbers at start: "B8." → "8." "B8:" → "8."
    .replace(/^[A-Z](\d{1,3})[.):]/g, (_, n) => `${n}.`)
    // Fix "r" prepended to numbers: "r8" → "18", "r6" → "16"
    .replace(/\br(\d{1,2})\b/g, (_, n) => `1${n}`)
    // Normalize option separators
    .replace(/^\(?\s*([a-dA-D])\s*[.):\-]\s*/g, (_, c) => `(${c.toLowerCase()}) `)
    // Collapse multiple spaces
    .replace(/\s{2,}/g, ' ')
    .trim();
}

/**
 * Split a single "option" line that actually contains multiple options inline.
 * e.g. "(b) Vice President *o(c) Chief Minister" → ["(b) Vice President", "(c) Chief Minister"]
 */
function splitInlineOptions(line) {
  // Look for embedded option markers (possibly with OCR noise before them)
  // Pattern: any of: "(a)" "(b)" "(c)" "(d)" optionally preceded by noise chars
  const splitPattern = /(?:^|[\s*"'`.,;:|!@#$%^&]*)(?=\(?\s*[a-dA-D]\s*[.):])/g;
  const parts = line.split(splitPattern).map(p => p.trim()).filter(Boolean);
  if (parts.length <= 1) return [line];
  return parts.map(p => cleanOcrArtifacts(p));
}

function cleanText(text) {
  return text
    .replace(/\s{2,}/g, ' ')
    .replace(/[""]/g, '"')
    .replace(/['']/g, "'")
    .replace(/[\u00a0\u200b]/g, ' ')
    // Remove trailing OCR artifacts: single chars, punctuation noise
    .replace(/\s+[IlrntI|\-–—=,:;.'"]+\s*$/, '')
    .replace(/\s+[A-Z]\s*$/, '')   // trailing single uppercase (OCR artifact)
    .trim();
}

function isValidPrompt(text) {
  if (!text || text.length < MIN_PROMPT_LEN || text.length > MAX_PROMPT_LEN) return false;
  const words = text.split(/\s+/).filter(w => w.length > 1);
  if (words.length < 3) return false;
  // reject if it's purely numbers/symbols
  if (/^[\d\s\W]+$/.test(text)) return false;
  return true;
}

module.exports = { extractMcq };
