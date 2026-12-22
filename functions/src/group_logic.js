// Decisioni della lista del gruppo, senza Firebase (provate da test/group_logic.test.js).
// Richieste ammesse: { action: 'list' } | { action: 'add', username } | { action: 'remove', uid }.
// L'username segue le stesse regole dell'app (3-20 caratteri, lettere, numeri, _).

function decideGroupAction(data) {
  const action = data && data.action;
  if (action === 'list') return { type: 'list' };
  if (action === 'add') {
    const u = typeof data.username === 'string' ? data.username.trim().replace(/^@/, '') : '';
    if (!/^[A-Za-z0-9_]{3,20}$/.test(u)) return { error: 'bad-username' };
    return { type: 'add', usernameLower: u.toLowerCase() };
  }
  if (action === 'remove') {
    if (typeof data.uid !== 'string' || !/^[A-Za-z0-9]{10,128}$/.test(data.uid)) return { error: 'bad-uid' };
    return { type: 'remove', uid: data.uid };
  }
  return { error: 'bad-action' };
}

module.exports = { decideGroupAction };
