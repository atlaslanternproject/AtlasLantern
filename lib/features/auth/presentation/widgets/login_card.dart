import 'package:flutter/material.dart';

import '../../../../core/widgets/buttons/atlas_discord_button.dart';
import '../../../../core/widgets/buttons/atlas_google_button.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/common/atlas_divider.dart';
import '../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';

class LoginCard extends StatelessWidget {
  const LoginCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AtlasCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Bentornato',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 24),

          const AtlasTextField(
            hintText: 'Email o Username',
            prefixIcon: Icons.person_outline,
          ),

          const SizedBox(height: 16),

          const AtlasPasswordField(),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text(
                'Password dimenticata?',
              ),
            ),
          ),

          const SizedBox(height: 12),

          AtlasPrimaryButton(
            text: 'Accedi',
            onPressed: () {},
          ),

          const SizedBox(height: 20),

          const AtlasDivider(),

          const SizedBox(height: 20),

          AtlasGoogleButton(
            onPressed: () {},
          ),

          const SizedBox(height: 12),

const Text(
  "VERSIONE NUOVA",
  style: TextStyle(
    color: Colors.yellow,
    fontSize: 30,
  ),
),

          AtlasDiscordButton(
            onPressed: () {},
          ),

          const SizedBox(height: 20),

          TextButton(
            onPressed: () {},
            child: const Text(
              'Non hai un account? Registrati',
            ),
          ),
        ],
      ),
    );
  }
}