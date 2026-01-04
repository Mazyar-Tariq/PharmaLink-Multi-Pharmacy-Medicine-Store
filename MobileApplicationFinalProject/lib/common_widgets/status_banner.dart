// Status Banner Widget for Error/Success/Warning/Info Messages
import 'package:flutter/material.dart';

enum BannerType { error, success, warning, info }

class StatusBanner extends StatelessWidget {
  final String message;
  final BannerType type;
  final VoidCallback? onDismiss;
  final String? title;

  const StatusBanner({
    super.key,
    required this.message,
    this.type = BannerType.error,
    this.onDismiss,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: config.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: config.borderColor.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: config.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(config.icon, color: config.iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? config.defaultTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: config.textColor,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    color: config.textColor.withOpacity(0.85),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (onDismiss != null)
            GestureDetector(
              onTap: onDismiss,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(Icons.close, color: config.iconColor, size: 18),
              ),
            ),
        ],
      ),
    );
  }

  _BannerConfig _getConfig() {
    switch (type) {
      case BannerType.success:
        return _BannerConfig(
          backgroundColor: Colors.green.shade50,
          borderColor: Colors.green.shade200,
          iconBackground: Colors.green.shade100,
          iconColor: Colors.green.shade700,
          textColor: Colors.green.shade800,
          icon: Icons.check_circle_outline,
          defaultTitle: 'Success',
        );
      case BannerType.warning:
        return _BannerConfig(
          backgroundColor: Colors.orange.shade50,
          borderColor: Colors.orange.shade200,
          iconBackground: Colors.orange.shade100,
          iconColor: Colors.orange.shade700,
          textColor: Colors.orange.shade800,
          icon: Icons.warning_amber_outlined,
          defaultTitle: 'Warning',
        );
      case BannerType.info:
        return _BannerConfig(
          backgroundColor: Colors.blue.shade50,
          borderColor: Colors.blue.shade200,
          iconBackground: Colors.blue.shade100,
          iconColor: Colors.blue.shade700,
          textColor: Colors.blue.shade800,
          icon: Icons.info_outline,
          defaultTitle: 'Info',
        );
      case BannerType.error:
        return _BannerConfig(
          backgroundColor: Colors.red.shade50,
          borderColor: Colors.red.shade200,
          iconBackground: Colors.red.shade100,
          iconColor: Colors.red.shade700,
          textColor: Colors.red.shade800,
          icon: Icons.error_outline,
          defaultTitle: 'Error',
        );
    }
  }
}

class _BannerConfig {
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackground;
  final Color iconColor;
  final Color textColor;
  final IconData icon;
  final String defaultTitle;

  _BannerConfig({
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackground,
    required this.iconColor,
    required this.textColor,
    required this.icon,
    required this.defaultTitle,
  });
}

