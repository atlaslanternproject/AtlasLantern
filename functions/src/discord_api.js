// Chiamate a Discord (solo da qui, sul server): codice → token → utente.
// Il Client Secret arriva da Secret Manager (DISCORD_CLIENT_SECRET): MAI nel codice,
// nel repository o nei log. Nei log si scrive solo lo stato HTTP, mai token o email.
// Client ID e indirizzo di ritorno NON sono segreti.
const DISCORD_CLIENT_ID = '1578088963900448988';
const DISCORD_REDIRECT_URI = 'https://atlaslantern.web.app/auth/discord/callback';
const API = 'https://discord.com/api/v10';

/** Scambia il codice di Discord con un token (una sola chiamata per accesso). */
async function exchangeCode(code, clientSecret) {
  const res = await fetch(`${API}/oauth2/token`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      client_id: DISCORD_CLIENT_ID,
      client_secret: clientSecret,
      grant_type: 'authorization_code',
      code,
      redirect_uri: DISCORD_REDIRECT_URI,
    }),
  });
  if (!res.ok) throw new Error(`discord-token-${res.status}`);
  const body = await res.json();
  return body.access_token;
}

/** Utente Discord: id, email e se l'email è verificata (permessi identify + email). */
async function fetchDiscordUser(accessToken) {
  const res = await fetch(`${API}/users/@me`, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (!res.ok) throw new Error(`discord-user-${res.status}`);
  const u = await res.json();
  return { id: String(u.id), email: u.email || null, verified: u.verified === true };
}

module.exports = { exchangeCode, fetchDiscordUser, DISCORD_CLIENT_ID, DISCORD_REDIRECT_URI };
