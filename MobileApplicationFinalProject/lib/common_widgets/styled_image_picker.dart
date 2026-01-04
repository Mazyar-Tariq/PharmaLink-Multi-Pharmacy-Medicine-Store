// Styled Image Picker with Preview and Validation
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class StyledImagePicker extends StatelessWidget {
  final String? imagePath;
  final List<String>? imagePaths;
  final bool multiple;
  final String label;
  final String? errorText;
  final Function(String) onImageSelected;
  final Function(List<String>)? onMultipleImagesSelected;
  final VoidCallback? onRemove;
  final bool isRequired;

  const StyledImagePicker({
    super.key,
    this.imagePath,
    this.imagePaths,
    this.multiple = false,
    required this.label,
    this.errorText,
    required this.onImageSelected,
    this.onMultipleImagesSelected,
    this.onRemove,
    this.isRequired = false,
  });

  bool get _hasImage => imagePath != null || (imagePaths?.isNotEmpty ?? false);
  bool get _hasError => errorText != null && errorText!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _hasError ? Colors.red.shade700 : Colors.grey.shade800,
                ),
              ),
              if (isRequired)
                Text(
                  ' *',
                  style: TextStyle(
                    color: Colors.red.shade500,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const Spacer(),
              if (_hasImage)
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 14, color: Colors.green.shade600),
                    const SizedBox(width: 4),
                    Text(
                      multiple
                          ? '${imagePaths?.length ?? 0} selected'
                          : 'Selected',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        // Image picker container
        InkWell(
          onTap: () => _pickImage(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 140),
            decoration: BoxDecoration(
              color: _hasError
                  ? Colors.red.shade50
                  : _hasImage
                      ? Colors.green.shade50
                      : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _hasError
                    ? Colors.red.shade300
                    : _hasImage
                        ? Colors.green.shade300
                        : Colors.grey.shade300,
                width: _hasImage || _hasError ? 2 : 1.5,
              ),
            ),
            child: _hasImage
                ? _buildImagePreview(context)
                : _buildUploadPlaceholder(),
          ),
        ),

        // Error text
        if (_hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 14, color: Colors.red.shade600),
                const SizedBox(width: 6),
                Text(
                  errorText!,
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildUploadPlaceholder() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _hasError ? Colors.red.shade100 : Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_upload_outlined,
              size: 36,
              color: _hasError ? Colors.red.shade400 : Colors.blue.shade400,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tap to upload ${multiple ? 'images' : 'image'}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _hasError ? Colors.red.shade700 : Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'PNG, JPG up to 5MB',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(BuildContext context) {
    if (multiple && imagePaths != null && imagePaths!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: imagePaths!.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(imagePaths![index]),
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ActionChip(
                  icon: Icons.add_photo_alternate,
                  label: 'Change',
                  onTap: () => _pickImage(context),
                ),
                if (onRemove != null) ...[
                  const SizedBox(width: 12),
                  _ActionChip(
                    icon: Icons.delete_outline,
                    label: 'Remove All',
                    isDestructive: true,
                    onTap: onRemove!,
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    if (imagePath != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath!),
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 100,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, size: 40),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ActionChip(
                  icon: Icons.refresh,
                  label: 'Change',
                  onTap: () => _pickImage(context),
                ),
                if (onRemove != null) ...[
                  const SizedBox(width: 12),
                  _ActionChip(
                    icon: Icons.delete_outline,
                    label: 'Remove',
                    isDestructive: true,
                    onTap: onRemove!,
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();

    try {
      if (multiple) {
        final images = await picker.pickMultiImage(imageQuality: 80);
        if (images.isNotEmpty) {
          onMultipleImagesSelected?.call(images.map((e) => e.path).toList());
        }
      } else {
        final image = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
        if (image != null) {
          onImageSelected(image.path);
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    }
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red.shade600 : Colors.blue.shade600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

