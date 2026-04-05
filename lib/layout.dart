import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pgp_self_service/helpers/responsiveness.dart';
import 'package:pgp_self_service/widgets/large_screen.dart';
import 'package:pgp_self_service/widgets/small_screen.dart';
import 'package:pgp_self_service/widgets/medium_screen.dart';

class SiteLayout extends StatelessWidget {
  const SiteLayout({required Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text('Självbetjäning'), // Provide a Text widget for the title
      ),
      body: ResponsiveWidget(
        key: UniqueKey(),
        largeScreen: const LargeScreen(),
        smallScreen: const SmallScreen(),
        mediumScreen: const MediumScreen(),
      ),
    );
  }
}
