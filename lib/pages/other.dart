import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pgp_self_service/controllers/counterController.dart';


class OtherScreen extends StatelessWidget {
  OtherScreen({super.key});

  final CounterController _counterController = Get.find();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Screen was clicked ${_counterController.counter.value}"),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: (){
            Get.back();

          }, child: const Text("Open other Screen"))

        ],
      )
    );
  }
}
