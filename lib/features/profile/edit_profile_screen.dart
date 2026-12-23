import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  bool _busy = false;
  bool _photoChanged = false;
  late String? _photo = context.read<AuthStore>().current?.photoUrl;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _recoverPhoto();
    }
  }

  Future<void> _recoverPhoto() async {
    try {
      final result = await _picker.retrieveLostData();
      if (!mounted || result.isEmpty) return;
      if (result.files?.isNotEmpty ?? false) {
        await _readPhoto(result.files!.first);
      } else if (result.exception != null) {
        snack(context, 'Could not restore the selected photo', error: true);
      }
    } catch (_) {
      // Picking remains available when Android has no recoverable selection.
    }
  }

  Future<void> _readPhoto(XFile file) async {
    if (await file.length() > 10 * 1024 * 1024) {
      throw ArgumentError('Choose an image smaller than 10 MB.');
    }
    final bytes = await file.readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final scale = math.min(
        1.0,
        384 / math.max(descriptor.width, descriptor.height),
      );
      final codec = await descriptor.instantiateCodec(
        targetWidth: math.max(1, (descriptor.width * scale).round()),
        targetHeight: math.max(1, (descriptor.height * scale).round()),
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final png = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (png == null || png.lengthInBytes > 512 * 1024) {
            throw ArgumentError('Please choose a smaller photo.');
          }
          if (mounted) {
            setState(() {
              _photo = Uri.dataFromBytes(
                png.buffer.asUint8List(),
                mimeType: 'image/png',
              ).toString();
              _photoChanged = true;
            });
          }
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  Future<void> _pickPhoto() async {
    setState(() => _busy = true);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 768,
        maxHeight: 768,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file != null && mounted) await _readPhoto(file);
    } catch (_) {
      if (mounted) {
        snack(
          context,
          'Could not open this photo. Choose a JPG, PNG or WebP image under 10 MB.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final auth = context.read<AuthStore>();
    try {
      if (_photoChanged) await auth.updateProfilePhoto(_photo);
      if (!mounted) return;
      auth.updateProfile(name: _name.text.trim(), phone: _phone.text.trim());
      Navigator.pop(context);
      snack(context, 'Profile updated');
    } catch (_) {
      if (mounted) {
        snack(
          context,
          'Could not save your profile. Please try again.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<AuthStore>().current!.name,
  );
  late final _phone = TextEditingController(
    text: context.read<AuthStore>().current!.phone,
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ResponsiveBody(
        maxWidth: 840,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Stack(
                  children: [
                    AvatarCircle(user.initials, size: 96, photoUrl: _photo),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: IconButton.filled(
                        tooltip: 'Change photo',
                        onPressed: _busy ? null : _pickPhoto,
                        icon: const Icon(Icons.add_a_photo_outlined, size: 19),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Wrap(
                  spacing: 12,
                  children: [
                    TextButton.icon(
                      onPressed: _busy ? null : _pickPhoto,
                      icon: const Icon(Icons.upload_rounded),
                      label: const Text('Upload photo'),
                    ),
                    if (_photo?.isNotEmpty ?? false)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _photo = '';
                                _photoChanged = true;
                              }),
                        child: const Text('Remove photo'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              AppTextField(
                controller: _name,
                label: 'Full name',
                icon: Icons.person_outline,
                validator: (v) =>
                    (v ?? '').trim().length < 2 ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                icon: Icons.mail_outline,
                initialValue: user.email,
                enabled: false,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'Phone',
                icon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                validator: (v) =>
                    RegExp(r'^[+\d][\d\s-]{7,}$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Enter a valid phone',
              ),
              const SizedBox(height: 26),
              PrimaryButton(
                'Save changes',
                loading: _busy,
                onPressed: _busy ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
