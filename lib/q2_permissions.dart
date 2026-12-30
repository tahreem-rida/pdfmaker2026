import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  final ImagePicker picker = ImagePicker();

  final FlutterLocalNotificationsPlugin notifications =
  FlutterLocalNotificationsPlugin();

  String message = 'Choose an option to test permissions.';
  String location = '';
  XFile? selectedImage;

  @override
  void initState() {
    super.initState();
    initializeNotifications();
  }

  Future<void> initializeNotifications() async {
    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(settings);
  }

  Future<void> showNotification() async {
    final permission = await Permission.notification.request();

    if (!permission.isGranted) {
      setState(() {
        message = permission.isPermanentlyDenied
            ? 'Notification permission permanently denied. Enable it in Settings.'
            : 'Notification permission denied.';
      });

      if (permission.isPermanentlyDenied) {
        await openAppSettings();
      }
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'task_channel',
      'Task Notifications',
      channelDescription: 'Notifications when tasks are completed',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await notifications.show(
      0,
      'Task Completed',
      'Your task has been completed successfully!',
      details,
    );

    setState(() {
      message = 'Completion notification sent!';
    });
  }

  Future<void> openCamera() async {
    final permission = await Permission.camera.request();

    if (permission.isPermanentlyDenied) {
      setState(() {
        message = 'Camera permission permanently denied. Enable it in Settings.';
      });
      await openAppSettings();
      return;
    }

    if (!permission.isGranted) {
      setState(() {
        message = 'Camera permission denied.';
      });
      return;
    }

    try {
      final image = await picker.pickImage(
        source: ImageSource.camera,
      );

      if (image != null) {
        setState(() {
          selectedImage = image;
          message = 'Camera image selected successfully!';
        });
        await showNotification();
      } else {
        setState(() {
          message = 'Camera operation cancelled.';
        });
      }
    } catch (e) {
      setState(() {
        message = 'Camera error: $e';
      });
    }
  }

  Future<void> openGallery() async {
    final permission = await Permission.photos.request();

    if (permission.isPermanentlyDenied) {
      setState(() {
        message = 'Gallery permission permanently denied. Enable it in Settings.';
      });
      await openAppSettings();
      return;
    }

    if (!permission.isGranted && !permission.isLimited) {
      setState(() {
        message = 'Gallery permission denied.';
      });
      return;
    }

    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        setState(() {
          selectedImage = image;
          message = 'Gallery image selected successfully!';
        });
        await showNotification();
      } else {
        setState(() {
          message = 'Gallery selection cancelled.';
        });
      }
    } catch (e) {
      setState(() {
        message = 'Gallery error: $e';
      });
    }
  }

  Future<void> getLocation() async {
    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        message = 'Location permission permanently denied. Enable it in Settings.';
      });
      await openAppSettings();
      return;
    }

    if (permission == LocationPermission.denied) {
      setState(() {
        message = 'Location permission denied.';
      });
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition();

      setState(() {
        location =
        'Latitude: ${position.latitude}\nLongitude: ${position.longitude}';
        message = 'Location retrieved successfully!';
      });

      await showNotification();
    } catch (e) {
      setState(() {
        message = 'Location error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permissions & Notifications'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test Permissions',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: openCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Open Camera'),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: openGallery,
              icon: const Icon(Icons.photo),
              label: const Text('Open Gallery'),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: getLocation,
              icon: const Icon(Icons.location_on),
              label: const Text('Get Location'),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: showNotification,
              icon: const Icon(Icons.notifications),
              label: const Text('Test Notification'),
            ),

            const Divider(height: 35),

            const Text(
              'Result',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Text(message),
              ),
            ),

            if (selectedImage != null) ...[
              const SizedBox(height: 15),
              Image.file(
                File(selectedImage!.path),
                height: 180,
              ),
            ],

            if (location.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text(location),
            ],
          ],
        ),
      ),
    );
  }
}
