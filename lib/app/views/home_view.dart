import 'dart:async';
import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart'; 
import 'dart:typed_data'; 
import 'dart:ui' as ui;
import 'package:gallery_saver/gallery_saver.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<XFile> _images = []; // To store images
  TextEditingController _controller = TextEditingController(); // Controller for input field
  String? customNumber;

  // Function to capture an image
  Future<void> captureImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _images.add(image); // Add the captured image to the list
      });

      // If two images are captured, combine them
      if (_images.length == 2) {
        await stackImages(_images[0], _images[1]);
      }
    } else {
      Get.snackbar('Error', 'No image captured');
    }
  }

  // Function to stack images side-by-side using dart:ui
  Future<void> stackImages(XFile image1, XFile image2) async {
    try {
      if (customNumber == null || customNumber!.isEmpty) {
        Get.snackbar('Error', 'Please enter a number');
        return;
      }

      // Load the images as files
      File file1 = File(image1.path);
      File file2 = File(image2.path);

      // Decode the images into ui.Image
      ui.Image img1 = await _loadImage(file1);
      ui.Image img2 = await _loadImage(file2);

      // Resize the images (350px width, 500px height for each)
      img1 = await _resizeImage(img1, 350, 500);
      img2 = await _resizeImage(img2, 350, 500);

      // Create a new image to combine both images (700px width, 500px height)
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromPoints(Offset(0, 0), Offset(700, 500)));

      // Draw both images side-by-side
      canvas.drawImage(img1, Offset(0, 0), Paint());
      canvas.drawImage(img2, Offset(350, 0), Paint());

      // End recording and convert to image
      final picture = recorder.endRecording();
      final imgByteData = await picture.toImage(700, 500);
      final byteData = await imgByteData.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      // Get the directory for storing the image locally
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/${customNumber!}.png'; // Use custom number only

      // Save the composite image
      final compositeFile = File(filePath)..writeAsBytesSync(bytes);

      // Save the image to the gallery
      await GallerySaver.saveImage(filePath);

      // Update the state to reflect the saved image and refresh the UI
      setState(() {
        _images.clear(); // Clear the images list after processing
        _controller.clear(); // Clear the TextField
        customNumber = null; // Clear the custom number
      });

      Get.snackbar('Success', 'Images stacked and saved to gallery at $filePath');
      print('Composite image saved at: $filePath');
    } catch (e) {
      Get.snackbar('Error', 'Failed to process images: $e');
      print('Error: $e');
    }
  }

  // Function to load an image from a file
  Future<ui.Image> _loadImage(File file) async {
    final bytes = await file.readAsBytes();
    final completer = Completer<ui.Image>(); 
    ui.decodeImageFromList(Uint8List.fromList(bytes), (result) {
      return completer.complete(result);
    });
    return completer.future;
  }

  // Function to resize the image
  Future<ui.Image> _resizeImage(ui.Image image, int width, int height) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromPoints(Offset(0, 0), Offset(width.toDouble(), height.toDouble())));
    final paint = Paint();
    canvas.drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), paint);
    final picture = recorder.endRecording();
    final imgByteData = await picture.toImage(width, height);
    return imgByteData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home View'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TextField to enter custom number
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Enter roll number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number, // Allow only numbers
                onChanged: (value) {
                  setState(() {
                    customNumber = value; // Update the custom number
                  });
                },
              ),
            ),
            ElevatedButton.icon(
              onPressed: captureImage,
              icon: const Icon(Icons.camera_alt), // Camera icon
              label: const Text('Capture Image'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
            if (_images.length == 2)
              Text(
                'Two images captured!',
                style: TextStyle(fontSize: 20, color: Colors.green),
              ),
          ],
        ),
      ),
    );
  }
}
