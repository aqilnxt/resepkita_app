import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Component "Input": label di atas kolom, ikon di kiri, pesan error di bawah.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.hint,
    this.validator,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.autofocus = false,
    this.maxLines = 1,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final String? hint;
  final String? Function(String?)? validator;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final int maxLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          // Error baru tampil setelah tombol submit ditekan; setelah itu kolom yang error
          // divalidasi ulang secara realtime sehingga pesannya hilang begitu isinya benar.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onFieldSubmitted: onSubmitted,
          autofillHints: autofillHints,
          autofocus: autofocus,
          maxLines: maxLines,
          maxLength: maxLength,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null ? null : Icon(icon, size: 22),
            suffixIcon: suffix,
            counterStyle: TextStyle(color: t.textMuted, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
