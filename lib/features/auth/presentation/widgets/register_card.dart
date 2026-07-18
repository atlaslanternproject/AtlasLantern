import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/buttons/atlas_discord_button.dart';
import '../../../../core/widgets/buttons/atlas_google_button.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/common/atlas_divider.dart';
import '../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';

class RegisterCard extends StatelessWidget {
  const RegisterCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AtlasCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Crea il tuo account",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 24),

          const AtlasTextField(
            hintText: "Username",
            prefixIcon: Icons.person_outline,
          ),

          const SizedBox(height: 16),

          const AtlasTextField(
            hintText: "Email",
            prefixIcon: Icons.email_outlined,
          ),

          const SizedBox(height: 16),

          const AtlasPasswordField(
            hintText: "Password",
          ),

          const SizedBox(height: 16),

          const AtlasPasswordField(
            hintText: "Conferma password",
          ),

          const SizedBox(height: 20),

          AtlasPrimaryButton(
            text: "Registrati",
            onPressed: () {},
          ),

          const SizedBox(height: 20),

          const AtlasDivider(),

          const SizedBox(height: 20),

          AtlasGoogleButton(
            onPressed: () {},
          ),

          const SizedBox(height: 12),

          AtlasDiscordButton(
            onPressed: () {},
          ),

          const SizedBox(height: 16),

          TextButton(
            onPressed: () {
              context.go('/');
            },
            child: const Text(
              "Hai già un account? Accedi",
            ),
          ),
        ],
      ),
    );
  }
}