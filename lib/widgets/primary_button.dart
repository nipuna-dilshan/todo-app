import 'package:material_ui/material_ui.dart';
import 'package:task_app/theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          boxShadow: const [
            BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            elevation: 0,
            minimumSize: const Size.fromHeight(56),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.section,
              vertical: AppSpacing.large,
            ),
            shape: const StadiumBorder(
              side: BorderSide(color: AppColors.ink, width: 2),
            ),
            textStyle: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppColors.onPrimary),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.small),
                Icon(icon, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
