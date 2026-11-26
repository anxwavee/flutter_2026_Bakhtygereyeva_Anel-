import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final _picker = ImagePicker();
  bool _busy = false;

  Future<void> _choosePhoto() => _pickAndSave(ImageSource.gallery);

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted ||
          PermissionStatus.limited ||
          PermissionStatus.provisional:
        await _pickAndSave(ImageSource.camera);
      case PermissionStatus.denied:
        _snack(
          'The camera is needed to take a photo. '
          'You can still choose one from the gallery.',
        );
      case PermissionStatus.permanentlyDenied:
        await _showOpenSettingsDialog();
      case PermissionStatus.restricted:
        _snack(
          'The camera is blocked on this device (e.g. parental controls).',
        );
    }
  }

  Future<void> _pickAndSave(ImageSource source) async {
    final settings = context.read<SettingsModel>();
    setState(() => _busy = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      final file = await _copyToDocuments(picked);
      await FileImage(file).evict();
      if (!mounted) return;
      await settings.setAvatarPath(file.path);
    } on PlatformException catch (e) {
      if (mounted) _snack('Could not get the photo (${e.code}).');
    } on FileSystemException {
      if (mounted) _snack('Could not save the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<File> _copyToDocuments(XFile picked) async {
    final dir = await getApplicationDocumentsDirectory();
    return File(picked.path).copy('${dir.path}/avatar.jpg');
  }

  Future<void> _showOpenSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.no_photography_outlined),
        title: const Text('Camera access is off'),
        content: const Text(
          'You chose "Don\'t allow", so the system will not ask again. '
          'To take a profile photo, open App settings → Permissions → Allow. '
          'You can still pick a photo from the gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open != true) return;
    final opened = await openAppSettings();
    if (!opened && mounted) _snack('Could not open Settings.');
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final email = context.watch<AuthModel>().email;
    final path = settings.avatarPath;
    final initial = (email == null || email.isEmpty)
        ? '?'
        : email.characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 64,
              foregroundImage: path == null ? null : FileImage(File(path)),
              child: Text(
                initial,
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
          ),
          if (email != null) ...[
            const SizedBox(height: 12),
            Center(child: Text(email)),
          ],
          const SizedBox(height: 24),
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _choosePhoto,
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _takePhoto,
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take photo'),
          ),
          if (path != null)
            TextButton(
              onPressed: _busy ? null : () => settings.setAvatarPath(null),
              child: const Text('Remove photo'),
            ),
        ],
      ),
    );
  }
}
