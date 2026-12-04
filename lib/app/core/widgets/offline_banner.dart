import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Component "Banner Offline" (bonus Hive CE).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: t.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 22, color: t.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mode offline', style: text.labelMedium),
                Text('Resep tersimpan di HP', style: text.bodyMedium),
              ],
            ),
          ),
          Material(
            color: t.background,
            shape: const StadiumBorder(),
            child: InkWell(
              onTap: onReload,
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Text('Muat Ulang', style: text.labelMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
