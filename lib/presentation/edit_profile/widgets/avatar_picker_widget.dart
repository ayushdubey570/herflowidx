import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AvatarPickerWidget extends StatefulWidget {
  final String? avatarPath;
  final Function(String?) onImageSelected;

  const AvatarPickerWidget({
    Key? key,
    this.avatarPath,
    required this.onImageSelected,
  }) : super(key: key);

  @override
  State<AvatarPickerWidget> createState() => _AvatarPickerWidgetState();
}

class _AvatarPickerWidgetState extends State<AvatarPickerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _pulseController.forward().then((_) {
          _pulseController.reset();
        });
        _showImagePickerDialog();
      },
      child: Stack(
        children: [
          // Avatar Container
          Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.secondary,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: widget.avatarPath != null
                ? ClipOval(
                    child: _buildAvatarImage(),
                  )
                : Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 15.w,
                  ),
          ).animate(controller: _pulseController).scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.1, 1.1),
                duration: 300.ms,
              ),

          // Edit Button
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 9.w,
              height: 9.w,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.tertiary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 4.w,
              ),
            )
                .animate()
                .scale(delay: 600.ms, duration: 400.ms)
                .fadeIn(delay: 600.ms, duration: 400.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage() {
    if (widget.avatarPath == null) {
      return const SizedBox();
    }

    // Check if it's a network image or local file
    if (widget.avatarPath!.startsWith('http')) {
      return CustomImageWidget(
        imageUrl: widget.avatarPath!,
        width: 30.w,
        height: 30.w,
        fit: BoxFit.cover,
      );
    } else {
      // Local file
      if (kIsWeb) {
        // For web, we'd need to handle this differently
        return CustomImageWidget(
          imageUrl: widget.avatarPath!,
          width: 30.w,
          height: 30.w,
          fit: BoxFit.cover,
        );
      } else {
        return Image.file(
          File(widget.avatarPath!),
          width: 30.w,
          height: 30.w,
          fit: BoxFit.cover,
        );
      }
    }
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.only(bottom: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Text(
              'Profile Photo',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 3.h),

            // Options
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOptionButton(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                _buildOptionButton(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                if (widget.avatarPath != null)
                  _buildOptionButton(
                    icon: Icons.delete,
                    label: 'Remove',
                    onTap: _removeAvatar,
                    color: AppTheme.lightTheme.colorScheme.error,
                  ),
              ],
            ),

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final buttonColor = color ?? AppTheme.lightTheme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              color: buttonColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: buttonColor,
              size: 7.w,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: buttonColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);

    try {
      // Request permissions
      bool hasPermission = true;
      if (source == ImageSource.camera) {
        if (!kIsWeb) {
          final status = await Permission.camera.request();
          hasPermission = status.isGranted;
        }
      } else {
        if (!kIsWeb) {
          final status = await Permission.photos.request();
          hasPermission = status.isGranted;
        }
      }

      if (!hasPermission) {
        _showPermissionDialog(source);
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        widget.onImageSelected(image.path);

        // Show success feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 2.w),
                const Text('Profile photo updated!'),
              ],
            ),
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _showErrorDialog('Failed to select image. Please try again.');
    }
  }

  void _removeAvatar() {
    Navigator.pop(context);
    widget.onImageSelected(null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile photo removed'),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showPermissionDialog(ImageSource source) {
    final sourceName =
        source == ImageSource.camera ? 'camera' : 'photo library';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text(
          'Please allow access to your $sourceName to select a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}