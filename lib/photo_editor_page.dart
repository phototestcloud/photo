// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart' as cropper;
import 'package:image_editor_plus/image_editor_plus.dart' as editor_plus;
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_palette.dart';
import 'camera_capture_page.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'page_intro_card.dart';
import 'responsive.dart';
import 'supabase_config.dart';
import 'web_download_stub.dart' if (dart.library.html) 'web_download_web.dart'
    as web_download;

class PhotoEditorPage extends StatefulWidget {
  const PhotoEditorPage({super.key});

  @override
  State<PhotoEditorPage> createState() => _PhotoEditorPageState();
}

class _PhotoEditorPageState extends State<PhotoEditorPage> {
  final ImagePicker _picker = ImagePicker();
  File? selectedImageFile;
  Uint8List? selectedImageBytes;
  Uint8List? editedImageBytes;

  bool get _usesMobilePermissions {
    if (kIsWeb) {
      return false;
    }

    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<PermissionStatus?> _requestSourcePermission(ImageSource source) async {
    if (!_usesMobilePermissions) {
      return null;
    }

    if (source == ImageSource.camera) {
      return Permission.camera.request();
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return Permission.photos.request();
    }

    // Android gallery access is handled by the system picker directly.
    return null;
  }

  Future<void> _applyPickedFile(XFile pickedFile) async {
    if (kIsWeb) {
      final bytes = await pickedFile.readAsBytes();
      if (!mounted) {
        return;
      }

      setState(() {
        selectedImageBytes = bytes;
        selectedImageFile = null;
        editedImageBytes = null;
      });
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      selectedImageFile = File(pickedFile.path);
      selectedImageBytes = null;
      editedImageBytes = null;
    });
  }

  Future<({XFile? file, bool shouldFallback})>
      _captureWithEmbeddedCamera() async {
    try {
      final cameras = await availableCameras();
      if (!mounted) {
        return (file: null, shouldFallback: false);
      }

      if (cameras.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The built-in camera is unavailable on this device.',
            ),
          ),
        );
        return (file: null, shouldFallback: true);
      }

      final preferredCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final file = await Navigator.of(context).push<XFile>(
        MaterialPageRoute(
          builder: (_) => CameraCapturePage(
            cameras: cameras,
            initialCamera: preferredCamera,
          ),
        ),
      );
      return (file: file, shouldFallback: false);
    } on CameraException catch (error) {
      if (!mounted) {
        return (file: null, shouldFallback: false);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.description ??
                'The built-in camera could not open. Trying your phone camera app instead.',
          ),
        ),
      );
      return (file: null, shouldFallback: true);
    } catch (_) {
      if (!mounted) {
        return (file: null, shouldFallback: false);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The built-in camera could not open. Trying your phone camera app instead.',
          ),
        ),
      );
      return (file: null, shouldFallback: true);
    }
  }

  Future<XFile?> _pickWithSystemPicker(ImageSource source) async {
    try {
      return await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1080,
        maxHeight: 1920,
      );
    } catch (e) {
      if (!mounted) {
        return null;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open image source: $e')),
      );
      return null;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final permission = await _requestSourcePermission(source);
    if (permission != null && !permission.isGranted) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Camera permission is required.'
                : 'Gallery permission is required.',
          ),
        ),
      );
      return;
    }

    XFile? pickedFile;

    if (!kIsWeb &&
        source == ImageSource.camera &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      final cameraResult = await _captureWithEmbeddedCamera();
      pickedFile = cameraResult.file;
      if (pickedFile == null && cameraResult.shouldFallback) {
        pickedFile = await _pickWithSystemPicker(ImageSource.camera);
      }
    } else {
      pickedFile = await _pickWithSystemPicker(source);
    }

    if (pickedFile != null) {
      await _applyPickedFile(pickedFile);
    }
  }

  Future<void> cropImage() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cropping is not available on web.')),
      );
      return;
    }

    if (selectedImageFile == null) return;
    final palette = AppPalette.of(context);

    final cropped = await cropper.ImageCropper().cropImage(
      sourcePath: selectedImageFile!.path,
      aspectRatio: const cropper.CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        cropper.AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: palette.primaryDeep,
          toolbarWidgetColor: Colors.white,
        ),
        cropper.IOSUiSettings(title: 'Crop Image'),
      ],
    );

    if (cropped != null) {
      setState(() {
        selectedImageFile = File(cropped.path);
        editedImageBytes = null;
      });
    }
  }

  Future<void> editImage() async {
    Uint8List? inputBytes;

    if (editedImageBytes != null) {
      inputBytes = editedImageBytes;
    } else if (kIsWeb) {
      inputBytes = selectedImageBytes;
    } else {
      inputBytes = await selectedImageFile?.readAsBytes();
    }

    if (inputBytes == null) return;
    if (!mounted) return;

    final edited = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => editor_plus.ImageEditor(image: inputBytes!),
      ),
    );

    if (edited != null && edited is Uint8List) {
      setState(() {
        editedImageBytes = edited;
      });
    }
  }

  Future<void> saveToDevice() async {
    final bytes = editedImageBytes ??
        (kIsWeb ? selectedImageBytes : await selectedImageFile?.readAsBytes());

    if (!mounted) return;
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick an image first.')),
      );
      return;
    }

    final fileName = 'edited_${DateTime.now().millisecondsSinceEpoch}.jpg';

    if (kIsWeb) {
      web_download.downloadBytes(bytes, fileName);
      return;
    }

    final result = await ImageGallerySaver.saveImage(
      bytes,
      quality: 100,
      name: fileName,
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to your device.')),
      );
    }
  }

  Future<void> saveToSupabase() async {
    final fileBytes = editedImageBytes ??
        (kIsWeb ? selectedImageBytes : await selectedImageFile?.readAsBytes());

    if (fileBytes == null) return;
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final filePath = '${user.uid}/$fileName';

    try {
      await SupabaseConfig.client.storage
          .from('user_uploads')
          .uploadBinary(filePath, fileBytes);

      final publicUrl = SupabaseConfig.client.storage
          .from('user_uploads')
          .getPublicUrl(filePath);

      await FirebaseFirestore.instance.collection('user_photos').add({
        'userId': user.uid,
        'imageUrl': publicUrl,
        'uploadedAt': FieldValue.serverTimestamp(),
        'isEdited': editedImageBytes != null,
      });

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to Supabase.')),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final displayBytes = editedImageBytes ?? selectedImageBytes;
    final hasImage = displayBytes != null || selectedImageFile != null;
    final responsive = context.responsive;
    final topContentInset = ModernAppBar.contentTopInset(context);
    final horizontalPadding = responsive.spacing(
      responsive.isSmallPhone ? 12 : 16,
    );
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + responsive.spacing(112);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: ModernAppBar(
        titleText: 'Edit Photo',
        subtitleText: 'Import, retouch, crop, and export',
        titleIcon: Icons.auto_fix_high_rounded,
        actions: [
          if (displayBytes != null || selectedImageFile != null)
            PopupMenuButton(
              onSelected: (v) {
                if (v == 'supabase') saveToSupabase();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'supabase',
                  child: Row(
                    children: [
                      Icon(Icons.cloud_upload),
                      SizedBox(width: 8),
                      Text('Save to Supabase'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: DynamicPageBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  topContentInset,
                  horizontalPadding,
                  bottomPadding,
                ),
                children: [
                  const PageIntroCard(
                    eyebrow: 'Editing Suite',
                    title: 'Polish every shot before delivery',
                    subtitle:
                        'Bring in a photo, make quick edits, and save the final result to your device or cloud storage.',
                    icon: Icons.tune_rounded,
                    highlights: [
                      'Crop and retouch',
                      'Camera or gallery import',
                      'Device or cloud export',
                    ],
                  ),
                  SizedBox(height: responsive.spacing(16)),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: palette.panel,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: palette.line),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 18,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start with a photo',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: responsive.scale(20, maxFactor: 1.04),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: responsive.spacing(6)),
                        Text(
                          'Import an image from your phone or take a new picture before editing.',
                          style: TextStyle(
                            color: palette.ink.withValues(alpha: 0.7),
                            fontSize: responsive.scale(14, maxFactor: 1.02),
                            height: 1.35,
                          ),
                        ),
                        SizedBox(height: responsive.spacing(16)),
                        AspectRatio(
                          aspectRatio: responsive.isSmallPhone ? 4 / 5 : 5 / 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              decoration: BoxDecoration(
                                color: palette.paper.withValues(alpha: 0.55),
                                border: Border.all(color: palette.line),
                              ),
                              child: displayBytes != null
                                  ? Image.memory(
                                      displayBytes,
                                      fit: BoxFit.contain,
                                    )
                                  : selectedImageFile != null
                                      ? Image.file(
                                          selectedImageFile!,
                                          fit: BoxFit.contain,
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons
                                                  .add_photo_alternate_outlined,
                                              size: responsive.scale(42),
                                              color: palette.primary,
                                            ),
                                            SizedBox(
                                              height: responsive.spacing(10),
                                            ),
                                            Text(
                                              'No image selected yet',
                                              style: TextStyle(
                                                color: palette.ink,
                                                fontSize: responsive.scale(
                                                  16,
                                                  maxFactor: 1.02,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: responsive.spacing(16)),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: palette.panel,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: palette.line),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 18,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final useColumn = constraints.maxWidth < 540;
                        final importButton = SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Import Photo'),
                          ),
                        );
                        final cameraButton = SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Take Picture'),
                          ),
                        );

                        if (useColumn) {
                          return Column(
                            children: [
                              importButton,
                              SizedBox(height: responsive.spacing(12)),
                              cameraButton,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: importButton),
                            SizedBox(width: responsive.spacing(12)),
                            Expanded(child: cameraButton),
                          ],
                        );
                      },
                    ),
                  ),
                  if (hasImage) ...[
                    SizedBox(height: responsive.spacing(16)),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.panel,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: palette.line),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 18,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final useColumn = constraints.maxWidth < 540;
                              final editButton = SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: editImage,
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Edit'),
                                ),
                              );
                              final cropButton = SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: cropImage,
                                  icon: const Icon(Icons.crop),
                                  label: const Text('Crop'),
                                ),
                              );

                              if (useColumn) {
                                return Column(
                                  children: [
                                    editButton,
                                    SizedBox(height: responsive.spacing(12)),
                                    cropButton,
                                  ],
                                );
                              }

                              return Row(
                                children: [
                                  Expanded(child: editButton),
                                  SizedBox(width: responsive.spacing(12)),
                                  Expanded(child: cropButton),
                                ],
                              );
                            },
                          ),
                          SizedBox(height: responsive.spacing(12)),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: saveToDevice,
                              icon: const Icon(Icons.download_outlined),
                              label: const Text('Download'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
