import 'package:flutter/material.dart';


class AtlasLanternTheme {

  static ThemeData get light {

    return ThemeData(

      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blueGrey,
      ),

      scaffoldBackgroundColor:
          const Color(0xFFF8F7F4),

    );

  }

}