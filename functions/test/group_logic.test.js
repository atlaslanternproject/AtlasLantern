// Prove delle decisioni della lista del gruppo (npm test in functions/).
const test = require('node:test');
const assert = require('node:assert');
const { decideGroupAction } = require('../src/group_logic');

test('elenco', () => {
  assert.deepStrictEqual(decideGroupAction({ action: 'list' }), { type: 'list' });
});

test('aggiunta per username: maiuscole e @ iniziale accettati', () => {
  assert.deepStrictEqual(decideGroupAction({ action: 'add', username: ' @Mario_99 ' }),
    { type: 'add', usernameLower: 'mario_99' });
});

test('username non valido rifiutato', () => {
  assert.deepStrictEqual(decideGroupAction({ action: 'add', username: 'a' }), { error: 'bad-username' });
  assert.deepStrictEqual(decideGroupAction({ action: 'add', username: 'nome con spazi' }), { error: 'bad-username' });
  assert.deepStrictEqual(decideGroupAction({ action: 'add' }), { error: 'bad-username' });
});

test('rimozione per uid', () => {
  assert.deepStrictEqual(decideGroupAction({ action: 'remove', uid: 'abcDEF1234567890' }),
    { type: 'remove', uid: 'abcDEF1234567890' });
  assert.deepStrictEqual(decideGroupAction({ action: 'remove', uid: '../x' }), { error: 'bad-uid' });
});

test('azione sconosciuta o assente', () => {
  assert.deepStrictEqual(decideGroupAction({ action: 'drop' }), { error: 'bad-action' });
  assert.deepStrictEqual(decideGroupAction(null), { error: 'bad-action' });
});
