import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    if (!mounted) return;

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/avatar.jpg';
    await File(picked.path).copy(path);
    await FileImage(File(path)).evict();
    if (!mounted) return;

    await context.read<SettingsModel>().setAvatarPath(path);
    setState(() {});
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        _showMessage('We need the camera to take your profile photo');
      case PermissionStatus.permanentlyDenied:
        await _showSettingsDialog();
      case PermissionStatus.restricted:
      case PermissionStatus.provisional:
        _showMessage('The camera is not allowed on this device');
    }
  }

  Future<void> _showSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera is turned off'),
        content: const Text(
          'You said No to the camera. To take a profile photo, '
          'allow the camera in the app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) {
      await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    final email = context.watch<AuthModel>().email ?? '?';

    Widget avatar;
    if (path != null && File(path).existsSync()) {
      avatar = CircleAvatar(radius: 60, backgroundImage: FileImage(File(path)));
    } else {
      avatar = CircleAvatar(
        radius: 60,
        child: Text(
          email.substring(0, 1).toUpperCase(),
          style: const TextStyle(fontSize: 40),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: avatar),
          const SizedBox(height: 16),
          Center(child: Text(email)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.photo),
            label: const Text('Choose photo'),
            onPressed: () => _pick(ImageSource.gallery),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take photo'),
            onPressed: _takePhoto,
          ),
        ],
      ),
    );
  }
}
