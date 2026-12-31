// Misura quanto manca al limite di Firestore (1000 espressioni per richiesta) nei casi peggiori.
// Aggiunge alle regole un elenco di N numeri e cerca il più grande N che passa ancora = margine.
// Come si lancia: npm run misura (altre regole: variabile RULES con il percorso del file).
// Un margine sotto 20 è poco: prima di aggiungere campi, alleggerire le regole.
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc, updateDoc, serverTimestamp, setLogLevel } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

setLogLevel('silent');
const rules = readFileSync(process.env.RULES ?? fileURLToPath(new URL('../../firestore.rules', import.meta.url)), 'utf8');
const many = (n, k, v) => Object.fromEntries(Array.from({ length: n }, (_, i) => [k + i, v]));
const now = () => ({ updatedAt: serverTimestamp() });
const cls = (level) => ({ id: 'CLS012', level, subclass: 'SCL012', skills: ['A', 'B', 'C', 'D'], hp: Array(level).fill(5), choices: many(40, 'c', ['x']) });
const purse = (n) => ({ MON001: n, MON002: n, MON003: n, MON004: n, MON005: n });
const items = many(300, 'r', { ref: 'OBJ058', refVersion: 1, quantity: 20 });
const abilities = (n) => ({ AST001: n, AST002: 10, AST003: 10, AST004: 10, AST005: 10, AST006: 10 });
const texts = ['age', 'height', 'weight', 'eyes', 'skin', 'hair', 'appearance', 'personality', 'ideals', 'bonds', 'flaws', 'backstory', 'allies'];
const base = (classes = [cls(20)]) => ({ name: 'x'.repeat(40), size: 'gargantuan', abilities: abilities(30), abilityMethod: 'manual',
  species: { id: 'SPC009', option: 'abyssal', spellAbility: 'AST006', skill: 'ABL013' },
  background: { id: 'BCK001', increase: { AST004: 1, AST005: 1, AST006: 1 }, tool: 'TLS003' }, languages: Array(10).fill('LNG001'), classes,
  feats: Array(30).fill({ id: 'TLN001', source: 'other', level: 1 }), spells: { cantrips: Array(12).fill('C'), prepared: Array(40).fill('S'), book: Array(100).fill('S') },
  equipment: { class: 'c', background: 'b' }, overrides: Array(40).fill({ path: 'x', value: 1 }),
  story: { ...Object.fromEntries(texts.map((k) => [k, 'testo'])), alignment: 'NG' } });
const small = { name: 'a', size: 'tiny', abilities: abilities(10) };
const emptyPlay = { countCoinWeight: false, purse: {}, items: {} };
const state = { damage: 999, temp: 999, slots: many(10, 's', 4), hitDice: many(4, 'c', 5), uses: many(60, 'u', 3), inspiration: true,
  conditions: Array(20).fill('CND001'), exhaustion: 6, concentration: 'SPL0000001', deathOk: 3, deathFail: 3 };
const bag = { countCoinWeight: true, purse: purse(3), items };
const multi = [cls(5), cls(5), cls(5), cls(5)];
const spells4 = { ...base().spells, more: many(3, 'CLS00', {}), extra: Array(40).fill('S') };
const start = (b = small, schema = 2) => ({ schema, base: b, play: emptyPlay, createdAt: serverTimestamp(), ...now() });
const old1 = { name: 'a', size: 'tiny', strength: 10 };
const recent = !process.env.VECCHIE; // regole senza stato di gioco: solo i primi tre casi
const cases = {
  'creazione, tutto al massimo': [null, (r) => setDoc(r, { ...start(base()), play: bag })],
  'passaggio schema 1 -> 2, base e borsa': [start(old1, 1), (r) => updateDoc(r, { schema: 2, base: base(), play: bag, ...now() })],
  'modifica: tutta la base (1 classe) e la borsa': [start(), (r) => updateDoc(r, { base: base(), play: bag, ...now() })],
  ...(recent ? {
    'solo stato di gioco': [start(), (r) => updateDoc(r, { 'play.state': state, ...now() })],
    'stato e borsa': [start(), (r) => updateDoc(r, { play: { ...bag, state }, ...now() })],
    'salita di livello, 4 classi, e stato': [start(), (r) => updateDoc(r, { 'base.classes': multi, 'base.spells': spells4, 'base.feats': base().feats, 'base.abilities': abilities(20), 'play.state': state, ...now() })],
    'tutta la base con 4 classi, senza borsa': [start(), (r) => updateDoc(r, { base: { ...base(multi), spells: spells4 }, ...now() })],
    'MAI scritto dall\'app: base con 4 classi, borsa, stato, compagni': [start(), (r) => updateDoc(r, { base: { ...base(multi), spells: spells4 }, play: { ...bag, state, companions: many(10, 'c', {}) }, ...now() })],
  } : {}),
};
const padded = (n) => rules.replace('d.updatedAt == request.time', () => `d.updatedAt == request.time && [${Array(n).fill(0).join(',')}].size() >= 0`);
// Un progetto finto per ogni N: così le misure dei casi condividono le stesse regole.
const envs = new Map();
const envFor = (n) => envs.get(n) ?? envs.set(n, initializeTestEnvironment({ projectId: `demo-m${n}`, firestore: { host: '127.0.0.1', port: 8085, rules: padded(n) } })).get(n);
let id = Date.now(); // percorsi sempre nuovi: su uno già scritto la creazione sarebbe una modifica
async function passes(n, [before, write]) {
  const env = await envFor(n);
  const path = `players/u1/characters/m${id++}`;
  if (before) await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), path), before));
  try { await write(doc(env.authenticatedContext('u1').firestore(), path)); return true; } catch { return false; }
}
await Promise.all(Object.entries(cases).map(async ([name, c]) => {
  let lo = -1, hi = 1000;
  if (!(await passes(0, c))) { console.log(`NON PASSA  ${name}`); return; }
  lo = 0;
  while (hi - lo > 4) { const mid = 4 * Math.floor((lo + hi) / 8); if (mid <= lo) break; (await passes(mid, c)) ? (lo = mid) : (hi = mid); }
  console.log(`margine ${String(lo).padStart(4)}  ${name}`);
}));
await Promise.all([...envs.values()].map(async (e) => (await e).cleanup()));
process.exit(0);
