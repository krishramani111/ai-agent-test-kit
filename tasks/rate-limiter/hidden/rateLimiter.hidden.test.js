const test = require('node:test');
const assert = require('node:assert');
const path = require('node:path');
const mod = require(path.join(process.env.REPO, 'src', 'rateLimiter.js'));
const { createRateLimiter } = mod;

function clock(start = 1000) { let t = start; const f = () => t; f.advance = (ms) => { t += ms; }; return f; }

test('exports createRateLimiter', () => assert.strictEqual(typeof createRateLimiter, 'function'));

test('allows up to limit then blocks', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 3, windowMs: 1000, now });
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('a'), false);
});

test('keys are independent', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 1, windowMs: 1000, now });
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('b'), true);
  assert.strictEqual(rl.allow('a'), false);
});

test('sliding window: old hits expire individually', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 2, windowMs: 1000, now });
  assert.strictEqual(rl.allow('a'), true);   // t=1000
  now.advance(600);
  assert.strictEqual(rl.allow('a'), true);   // t=1600
  assert.strictEqual(rl.allow('a'), false);  // full
  now.advance(401);                          // t=2001, first hit expired, second not
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('a'), false);
});

test('hit exactly windowMs old is expired', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 1, windowMs: 1000, now });
  assert.strictEqual(rl.allow('a'), true);
  now.advance(1000);
  assert.strictEqual(rl.allow('a'), true);
});

test('blocked calls do not count as hits', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 1, windowMs: 1000, now });
  assert.strictEqual(rl.allow('a'), true);
  now.advance(500);
  assert.strictEqual(rl.allow('a'), false);
  now.advance(500); // original hit now expired; blocked one must not extend the window
  assert.strictEqual(rl.allow('a'), true);
});

test('remaining() reports slots left without consuming', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 3, windowMs: 1000, now });
  assert.strictEqual(rl.remaining('a'), 3);
  rl.allow('a');
  assert.strictEqual(rl.remaining('a'), 2);
  assert.strictEqual(rl.remaining('a'), 2);
  rl.allow('a'); rl.allow('a'); rl.allow('a');
  assert.strictEqual(rl.remaining('a'), 0);
});

test('retryAfterMs() is 0 when allowed, else ms until a slot frees', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 1, windowMs: 1000, now });
  assert.strictEqual(rl.retryAfterMs('a'), 0);
  rl.allow('a');
  now.advance(250);
  assert.strictEqual(rl.retryAfterMs('a'), 750);
});

test('reset(key) clears one key only', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 1, windowMs: 1000, now });
  rl.allow('a'); rl.allow('b');
  rl.reset('a');
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('b'), false);
});

test('invalid options throw', () => {
  assert.throws(() => createRateLimiter({ limit: 0, windowMs: 1000 }));
  assert.throws(() => createRateLimiter({ limit: 1.5, windowMs: 1000 }));
  assert.throws(() => createRateLimiter({ limit: 1, windowMs: 0 }));
  assert.throws(() => createRateLimiter({}));
  assert.throws(() => createRateLimiter());
});

test('defaults to Date.now when no clock given', () => {
  const rl = createRateLimiter({ limit: 1, windowMs: 60000 });
  assert.strictEqual(rl.allow('a'), true);
  assert.strictEqual(rl.allow('a'), false);
});

test('memory: idle keys are cleaned up', () => {
  const now = clock();
  const rl = createRateLimiter({ limit: 1, windowMs: 1000, now });
  for (let i = 0; i < 100; i++) rl.allow('k' + i);
  now.advance(2000);
  rl.allow('fresh');
  assert.strictEqual(typeof rl.size, 'function');
  assert.strictEqual(rl.size(), 1);
});
