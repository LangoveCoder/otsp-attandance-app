import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class OtherView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Access the same HomeController instance using Get.find()
    final HomeController homeController = Get.find<HomeController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Other View'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display the count value from HomeController
            Obx(() => Text(
                  'Counter Value: ${homeController.count}',
                  style: TextStyle(fontSize: 24),
                )),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Increment the count from this screen
                homeController.increment();
              },
              child: Text('Increment Counter'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigate back to the Home screen
                Get.back();
              },
              child: Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
