import 'package:flutter/material.dart';
import 'package:pgp_self_service/controllers/counterController.dart';
import 'package:get/get.dart';
import 'package:pgp_self_service/pages/other.dart';

class LargeScreen extends StatelessWidget {
  const LargeScreen({super.key});

  //final CounterController counterController = Get.put(CounterController());

  @override
  Widget build(BuildContext context) {
    return Container(
      // Add your widgets here
      child: Center(
        child: Text('Your Body Content Here'),
      ),
    );
  }
}
