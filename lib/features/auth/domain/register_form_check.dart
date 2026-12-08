// Controllo del modulo di registrazione PRIMA di creare l'account (08/12/2026):
// ogni problema è legato al SUO campo (il messaggio compare sotto quel campo).
// - username: regole di UsernameRules (solo l'username, mai la password);
// - email e password: solo "vuoto"; la password accetta QUALUNQUE carattere
//   (simboli, spazi): le regole di lunghezza sono quelle di Firebase;
// - conferma: uguale alla password.
// Se cambia una regola: qui (e in UsernameRules per l'username).
import '../../profile/domain/username_rules.dart';

enum RegisterField { username, email, password, confirm }

/// Problema di un campo: vuoto, password diverse, oppure un errore dell'username.
sealed class RegisterProblem {
  const RegisterProblem();
}

class RegisterEmpty extends RegisterProblem {
  const RegisterEmpty();
}

class RegisterMismatch extends RegisterProblem {
  const RegisterMismatch();
}

class RegisterUsername extends RegisterProblem {
  const RegisterUsername(this.error);
  final UsernameError error;
}

/// Problemi per campo (vuota = tutto a posto).
Map<RegisterField, RegisterProblem> checkRegisterForm({
  required String username,
  required String email,
  required String password,
  required String confirm,
}) {
  final out = <RegisterField, RegisterProblem>{};
  if (username.trim().isEmpty) {
    out[RegisterField.username] = const RegisterEmpty();
  } else {
    final u = UsernameRules.check(username);
    if (u != null) out[RegisterField.username] = RegisterUsername(u);
  }
  if (email.trim().isEmpty) out[RegisterField.email] = const RegisterEmpty();
  if (password.isEmpty) out[RegisterField.password] = const RegisterEmpty();
  if (confirm.isEmpty) {
    out[RegisterField.confirm] = const RegisterEmpty();
  } else if (password.isNotEmpty && confirm != password) {
    out[RegisterField.confirm] = const RegisterMismatch();
  }
  return out;
}
