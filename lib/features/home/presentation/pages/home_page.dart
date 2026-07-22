import 'package:flutter/material.dart';
import '../../../../core/widgets/navigation/atlas_bottom_bar.dart';
import '../../../settings/presentation/pages/settings_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  final pages = const [
    Center(child: Text('HOME')),
    Center(child: Text('PERSONAGGI')),
    Center(child: Text('CAMPAGNE')),
    Center(child: Text('COMPENDIO')),
    SettingsPage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: AtlasBottomBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}