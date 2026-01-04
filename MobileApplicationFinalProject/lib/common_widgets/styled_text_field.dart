// Styled Text Field with Real-time Validation Feedback
import 'package:flutter/material.dart';

class StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;
  final bool enabled;

  const StyledTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.isRequired = false,
    this.enabled = true,
  });

  @override
  State<StyledTextField> createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<StyledTextField> {
  bool _hasError = false;
  bool _isValid = false;
  bool _isFocused = false;
  String? _errorText;

  void _validateField(String? value) {
    if (widget.validator != null) {
      final error = widget.validator!(value);
      setState(() {
        _hasError = error != null;
        _isValid = error == null && (value?.isNotEmpty ?? false);
        _errorText = error;
      });
    } else if (widget.isRequired) {
      setState(() {
        _hasError = value?.isEmpty ?? true;
        _isValid = value?.isNotEmpty ?? false;
      });
    }
  }

  Color get _borderColor {
    if (_hasError) return Colors.red.shade400;
    if (_isValid) return Colors.green.shade400;
    if (_isFocused) return Theme.of(context).primaryColor;
    return Colors.grey.shade300;
  }

  Color get _fillColor {
    if (!widget.enabled) return Colors.grey.shade200;
    if (_hasError) return Colors.red.shade50;
    if (_isValid) return Colors.green.shade50;
    return Colors.grey.shade50;
  }

  Color get _iconColor {
    if (_hasError) return Colors.red.shade600;
    if (_isValid) return Colors.green.shade600;
    return Colors.grey.shade600;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label with required indicator
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _hasError ? Colors.red.shade700 : Colors.grey.shade800,
                ),
              ),
              if (widget.isRequired)
                Text(
                  ' *',
                  style: TextStyle(
                    color: Colors.red.shade500,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              const Spacer(),
              // Validation status indicator
              if (_isValid)
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 14, color: Colors.green.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Valid',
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

        // Text Field
        Focus(
          onFocusChange: (hasFocus) {
            setState(() => _isFocused = hasFocus);
            if (!hasFocus) {
              _validateField(widget.controller.text);
            }
          },
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            maxLines: widget.maxLines,
            enabled: widget.enabled,
            onChanged: (value) {
              _validateField(value);
              widget.onChanged?.call(value);
            },
            validator: (value) {
              final error = widget.validator?.call(value);
              setState(() {
                _hasError = error != null;
                _isValid = error == null && (value?.isNotEmpty ?? false);
                _errorText = error;
              });
              return null; // We handle error display ourselves
            },
            style: TextStyle(
              fontSize: 16,
              color: widget.enabled ? Colors.grey.shade900 : Colors.grey.shade600,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              helperText: widget.helperText,
              helperMaxLines: 2,
              prefixIcon: widget.prefixIcon != null
                  ? Icon(widget.prefixIcon, color: _iconColor)
                  : null,
              suffixIcon: _buildSuffixIcon(),
              filled: true,
              fillColor: _fillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _borderColor, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _borderColor, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _borderColor, width: 2),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
            ),
          ),
        ),

        // Error message
        if (_hasError && _errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 14, color: Colors.red.shade600),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _errorText!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.suffixIcon != null) return widget.suffixIcon;

    if (_isValid && widget.controller.text.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Icon(Icons.check_circle, color: Colors.green.shade600, size: 22),
      );
    } else if (_hasError) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Icon(Icons.error, color: Colors.red.shade600, size: 22),
      );
    }
    return null;
  }
}

