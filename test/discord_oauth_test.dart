// Accesso con Discord, parte nell'app: indirizzo verso Discord e controllo del
// ritorno (codice casuale "state" uguale a quello salvato, errori di Discord).
import 'dart:math';
import 'package:atlaslantern_flutter/features/auth/data/discord_oauth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('indirizzo verso Discord con permessi identify email e ritorno giusto', () {
    final uri = discordAuthorizeUri('abc');
    expect(uri.host, 'discord.com');
    expect(uri.queryParameters['client_id'], discordClientId);
    expect(uri.queryParameters['scope'], 'identify email');
    expect(uri.queryParameters['redirect_uri'], discordRedirectUri);
    expect(uri.queryParameters['state'], 'abc');
    // Il segreto non deve MAI comparire nell'app.
    expect(uri.toString().contains('secret'), isFalse);
  });

  test('codice casuale lungo 32 e diverso ogni volta', () {
    final a = newDiscordState(Random(1));
    final b = newDiscordState(Random(2));
    expect(a.length, 32);
    expect(a, isNot(b));
  });

  Uri back(String query) => Uri.parse('https://atlaslantern.web.app$discordRedirectPath?$query');

  test('ritorno valido: codice e modalità', () {
    final r = readDiscordCallback(back('code=C1&state=S1'), encodePending('S1', DiscordMode.link));
    expect(r.code, 'C1');
    expect(r.mode, DiscordMode.link);
    expect(r.error, isNull);
  });

  test('ritorno falso (state diverso o mancante) → rifiutato', () {
    expect(readDiscordCallback(back('code=C1&state=X'), encodePending('S1', DiscordMode.signin)).error,
        'discord/state-mismatch');
    expect(readDiscordCallback(back('code=C1&state=S1'), null).error, 'discord/state-mismatch');
  });

  test('annullato su Discord → errore dedicato; altra pagina → niente', () {
    expect(readDiscordCallback(back('error=access_denied'), null).error, 'discord/access_denied');
    final other = readDiscordCallback(Uri.parse('https://atlaslantern.web.app/home'), null);
    expect(other.code, isNull);
    expect(other.error, isNull);
  });
}
