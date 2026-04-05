import 'package:flutter/material.dart';
import 'package:pgp_self_service/controllers/counterController.dart';
import 'package:get/get.dart';
import 'package:pgp_self_service/pages/other.dart';


class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final CounterController counterController = Get.put(CounterController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(()=>Column(
        mainAxisAlignment: MainAxisAlignment.center,

      )),
          floatingActionButton: FloatingActionButton(onPressed: (){counterController.increment();}
    ,child: const Icon(Icons.add),
    ),
    );
  }
}
