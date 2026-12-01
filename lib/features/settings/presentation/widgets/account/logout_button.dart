import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
class LogoutButton extends StatelessWidget {
  const LogoutButton({
    super.key,
  });
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    context.go('/');
  }
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.atlas.dialogSurface,
              borderRadius: BorderRadius.circular(
                AtlasRadius.lg,
              ),
              border: Border.all(
                color: context.atlas.primary.withValues(
                  alpha: 0.25,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: context.atlas.shadow.withValues(
                    alpha: 0.45,
                  ),
                  blurRadius: 25,
                  offset: const Offset(0,12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.atlas.error.withValues(
                      alpha: 0.15,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.logout,
                    size: 36,
                    color: context.atlas.error,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Uscire da AtlasLantern?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.atlas.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'La sessione verrà chiusa su questo dispositivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.atlas.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: context.atlas.textFaint,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Resta',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.atlas.errorStrong,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _logout(context);
                        },
                        child: Text(
                          'Esci',
                          style: TextStyle(
                            // Testo sopra un pulsante colorato: sempre chiaro.
                            color: context.atlas.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.logout,
        color: context.atlas.error,
      ),
      title: Text(
        'Logout',
        style: TextStyle(
          color: context.atlas.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () {
        _showLogoutDialog(context);
      },
    );
  }
}