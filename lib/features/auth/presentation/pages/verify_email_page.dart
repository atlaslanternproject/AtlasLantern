import 'package:flutter/material.dart';

import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const AtlasHero(),

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1E26),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.mark_email_read_outlined,
                          color: Colors.amber,
                          size: 72,
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          "Verifica il tuo indirizzo email",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          "Abbiamo inviato una email di verifica al tuo indirizzo.\n\nAprila e conferma il tuo account prima di entrare nella Taverna.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 32),

                        AtlasPrimaryButton(
                          text: "Ho verificato",
                          onPressed: () {},
                        ),

                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            "Reinvia email",
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}