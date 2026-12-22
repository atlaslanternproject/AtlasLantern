// Prove delle decisioni di Discord e del controllo sviluppatore (npm test in functions/).
const test = require('node:test');
const assert = require('node:assert');
const { decideSignIn, decideLink, decideUnlink } = require('../src/discord_logic');
const { isOwner } = require('../src/dev_mode');

test('entrare: Discord già collegato → quel profilo', () => {
  assert.deepStrictEqual(decideSignIn({ linkedUid: 'u1', emailOwnerUid: 'u2' }), { action: 'signin', uid: 'u1' });
});

test('entrare: email già di un altro profilo → niente unione automatica', () => {
  assert.deepStrictEqual(decideSignIn({ linkedUid: null, emailOwnerUid: 'u2' }),
    { action: 'error', code: 'email-belongs-to-other' });
});

test('entrare: nessuno → nuovo profilo', () => {
  assert.deepStrictEqual(decideSignIn({ linkedUid: null, emailOwnerUid: null }), { action: 'create' });
});

test('collegare: già di un altro profilo → errore', () => {
  assert.strictEqual(decideLink({ callerUid: 'u1', linkedUid: 'u2' }).code, 'already-other-profile');
  assert.strictEqual(decideLink({ callerUid: 'u1', linkedUid: 'u1' }).action, 'none');
  assert.strictEqual(decideLink({ callerUid: 'u1', linkedUid: null }).action, 'link');
  assert.strictEqual(decideLink({ callerUid: null, linkedUid: null }).code, 'unauthenticated');
});

test('scollegare: mai l\'ultimo metodo', () => {
  assert.strictEqual(decideUnlink({ callerUid: 'u1', otherMethods: [] }).code, 'last-method');
  assert.strictEqual(decideUnlink({ callerUid: 'u1', otherMethods: ['password'] }).action, 'unlink');
});

test('modalità sviluppatore: solo il proprietario con email verificata', () => {
  assert.strictEqual(isOwner({ email: 'atlaslanternproject@gmail.com', email_verified: true }), true);
  assert.strictEqual(isOwner({ email: 'atlaslanternproject@gmail.com', email_verified: false }), false);
  assert.strictEqual(isOwner({ email: 'altro@gmail.com', email_verified: true }), false);
  assert.strictEqual(isOwner(undefined), false);
});
