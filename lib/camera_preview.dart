// camera_preview.dart
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'display_pictures_screen.dart';
import 'shared_preferences_helper.dart';

class TakePictureScreenDiary extends StatefulWidget {
  const TakePictureScreenDiary({Key? key}) : super(key: key);

  @override
  State<TakePictureScreenDiary> createState() => _TakePictureScreenDiaryState();
}

class _TakePictureScreenDiaryState extends State<TakePictureScreenDiary> {
  late List<CameraDescription> cameras;
  CameraController? controller; // camera controller
  XFile? takenImage; // captured image file

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // Load available cameras
  Future<void> _initializeCamera() async {
    cameras = await availableCameras(); // loads phone cameras

    controller = CameraController(
      cameras.first, // use back camera
      ResolutionPreset.medium, // reduce lag
      enableAudio: false,
    );

    await controller!.initialize();

    if (!mounted) return;

    setState(() {});
  }

  // TAKE PICTURE FUNCTION
  Future<void> _takePicture() async {
    if (!controller!.value.isInitialized) {
      return;
    }

    takenImage = await controller!.takePicture();

    // Save image path to SharedPreferences (lab structure)
    Map<String, dynamic> paths = await SharedPreferencesHelper.getDictionary(
      'myAppImagePaths',
    );

    paths["myAppImage_${paths.length}"] = takenImage!.path;

    await SharedPreferencesHelper.saveDictionary('myAppImagePaths', paths);

    if (!mounted) return;

    // Navigate to display screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DisplayPictureScreen(imagePath: takenImage!.path),
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose(); // release camera
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return Scaffold(
        appBar: AppBar(title: Text("Live Camera Preview")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Live Camera Preview"),
        backgroundColor: Colors.green,
      ),
      body: CameraPreview(controller!),
      floatingActionButton: FloatingActionButton(
        onPressed: _takePicture,
        child: Icon(Icons.camera),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
