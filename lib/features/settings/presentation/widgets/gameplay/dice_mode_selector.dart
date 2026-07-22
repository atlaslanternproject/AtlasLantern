import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/dice/dice_provider.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/theme/atlas_colors.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../provider/settings_provider.dart';

class DiceModeSelector extends ConsumerStatefulWidget {
  const DiceModeSelector({
    super.key,
  });

  @override
  ConsumerState<DiceModeSelector> createState() =>
      _DiceModeSelectorState();
}

class _DiceModeSelectorState
    extends ConsumerState<DiceModeSelector> {

  DiceMode get selectedMode {
    return ref
        .watch(settingsControllerProvider)
        .diceMode;
  }

  int? lastRoll;


  void _performRoll() {

    if (selectedMode == DiceMode.automatic) {

      final result =
          ref
              .read(diceServiceProvider)
              .roll(
                DiceType.d20,
              );

      setState(() {
        lastRoll = result.total;
      });

    } else {

      _showManualInput();

    }
  }


  void _showManualInput() {

    final controller =
        TextEditingController();

    String? errorText;


    showDialog(
      context: context,
      builder: (context) {

        return StatefulBuilder(
          builder: (context, dialogSetState) {

            return AlertDialog(

              backgroundColor:
                  AtlasColors.card,

              title: const Text(
                'Inserisci tiro manuale',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),


              content: Column(

                mainAxisSize:
                    MainAxisSize.min,

                children: [

                  Container(

                    padding:
                        const EdgeInsets.all(16),

                    decoration:
                        BoxDecoration(

                      color:
                          AtlasColors.primary
                              .withValues(alpha: .12),

                      borderRadius:
                          BorderRadius.circular(
                            AtlasRadius.md,
                          ),

                      border:
                          Border.all(
                            color:
                                AtlasColors.primary,
                          ),
                    ),

                    child: const Text(

                      'Inserisci il risultato naturale del dado fisico.\n'
                      'AtlasLantern applicherà poi modificatori e bonus.',

                      style: TextStyle(
                        color:
                            Colors.white70,
                      ),
                    ),
                  ),


                  const SizedBox(
                    height: 16,
                  ),


                  TextField(

                    controller:
                        controller,

                    keyboardType:
                        TextInputType.number,

                    textAlign:
                        TextAlign.center,

                    style:
                        const TextStyle(
                      color:
                          Colors.white,
                      fontSize:
                          22,
                    ),


                    decoration:
                        InputDecoration(

                      hintText:
                          errorText ??
                          '1 - 20',

                      hintStyle:
                          TextStyle(

                        color:
                            errorText != null
                                ? Colors.redAccent
                                : Colors.white54,
                      ),


                      errorText:
                          errorText,
                    ),


                    onChanged: (_) {

                      if (errorText != null) {

                        dialogSetState(() {
                          errorText = null;
                        });

                      }

                    },
                  ),
                ],
              ),


              actions: [

                TextButton(

                  onPressed: () {

                    Navigator.pop(context);

                  },

                  child:
                      const Text(
                    'Annulla',
                  ),
                ),


                ElevatedButton(

                  onPressed: () {

                    final value =
                        int.tryParse(
                          controller.text,
                        );


                    if (value == null ||
                        value < 1 ||
                        value > 20) {

                      dialogSetState(() {

                        errorText =
                            'Valore fuori scala';

                      });

                      return;

                    }


                    setState(() {

                      lastRoll =
                          value;

                    });


                    Navigator.pop(context);

                  },


                  child:
                      const Text(
                    'Conferma',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }



  Widget _modeCard({

    required DiceMode mode,
    required String title,
    required String description,

  }) {


    final selected =
        selectedMode == mode;


    return InkWell(

      borderRadius:
          BorderRadius.circular(
            AtlasRadius.md,
          ),


      onTap: () async {

        await ref
            .read(
              settingsControllerProvider,
            )
            .setDiceMode(
              mode,
            );

      },


      child: Container(

        padding:
            const EdgeInsets.all(16),


        decoration:
            BoxDecoration(

          color:
              selected
                  ? AtlasColors.primary
                      .withValues(alpha: .25)

                  : AtlasColors.card,


          borderRadius:
              BorderRadius.circular(
                AtlasRadius.md,
              ),


          border:
              Border.all(

            color:
                selected
                    ? AtlasColors.primary
                    : AtlasColors.border,


            width:
                selected ? 2 : 1,

          ),
        ),


        child:
            Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,


          children: [

            Text(

              title,

              style:
                  const TextStyle(

                color:
                    Colors.white,

                fontWeight:
                    FontWeight.bold,

                fontSize:
                    18,

              ),
            ),


            const SizedBox(
              height: 8,
            ),


            Text(

              description,

              style:
                  const TextStyle(

                color:
                    Colors.white70,

              ),
            ),
          ],
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {


    return Container(

      padding:
          const EdgeInsets.all(16),


      decoration:
          BoxDecoration(

        color:
            AtlasColors.card,


        borderRadius:
            BorderRadius.circular(
              AtlasRadius.md,
            ),


        border:
            Border.all(
              color:
                  AtlasColors.border,
            ),
      ),


      child:
          Column(

        children: [

          _modeCard(

            mode:
                DiceMode.automatic,

            title:
                'Automatico',

            description:
                'AtlasLantern effettua il tiro del dado, mostra il risultato naturale e applica automaticamente modificatori e bonus.',

          ),


          const SizedBox(
            height: 12,
          ),


          _modeCard(

            mode:
                DiceMode.manual,

            title:
                'Manuale',

            description:
                'Inserisci il risultato naturale del dado reale. AtlasLantern calcolerà poi il risultato finale.',

          ),


          const SizedBox(
            height: 20,
          ),


          ElevatedButton.icon(

            icon:
                const Icon(
              Icons.casino,
            ),


            label:
                const Text(
              'Effettua un tiro',
            ),


            onPressed:
                _performRoll,

          ),



          if (lastRoll != null) ...[

            const SizedBox(
              height: 20,
            ),


            Container(

              width:
                  double.infinity,


              padding:
                  const EdgeInsets.all(20),


              decoration:
                  BoxDecoration(

                color:
                    AtlasColors.primary
                        .withValues(alpha: .20),


                borderRadius:
                    BorderRadius.circular(
                      AtlasRadius.md,
                    ),


                border:
                    Border.all(
                      color:
                          AtlasColors.primary,
                      width:
                          2,
                    ),
              ),


              child:
                  Column(

                children: [

                  const Text(

                    'Risultato naturale',

                    style:
                        TextStyle(

                      color:
                          Colors.white70,

                      fontSize:
                          16,

                    ),
                  ),


                  const SizedBox(
                    height: 8,
                  ),


                  Text(

                    '$lastRoll',

                    style:
                        const TextStyle(

                      color:
                          Colors.white,

                      fontSize:
                          42,

                      fontWeight:
                          FontWeight.bold,

                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}