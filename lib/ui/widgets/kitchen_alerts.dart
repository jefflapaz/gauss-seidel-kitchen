/// Kitchen Alerts: Error and non-blocking warning banners.
library;

import 'package:material_ui/material_ui.dart';

import '../theme/kitchen_theme.dart';

enum KitchenAlertSeverity { error, warning, info }

class KitchenAlertBanner extends StatelessWidget {
  final KitchenAlertSeverity severity;
  final String title;
  final String message;

  const KitchenAlertBanner({
    super.key,
    required this.severity,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final Color accent;
    final IconData icon;

    switch (severity) {
      case KitchenAlertSeverity.error:
        bg = KitchenColors.chiliSoft;
        border = KitchenColors.chiliRed.withValues(alpha: 0.4);
        accent = KitchenColors.chiliRed;
        icon = Icons.local_fire_department_rounded;
      case KitchenAlertSeverity.warning:
        bg = KitchenColors.honeySoft;
        border = KitchenColors.honeyMustard.withValues(alpha: 0.55);
        accent = const Color(0xFFB5781A);
        icon = Icons.warning_amber_rounded;
      case KitchenAlertSeverity.info:
        bg = KitchenColors.sageSoft;
        border = KitchenColors.sageGreen.withValues(alpha: 0.4);
        accent = KitchenColors.sageGreen;
        icon = Icons.check_circle_outline_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.3),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: KitchenTheme.labelStyle(
                    size: 14,
                    weight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: KitchenTheme.labelStyle(
                    size: 13.5,
                    weight: FontWeight.w500,
                    color: KitchenColors.espresso,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
