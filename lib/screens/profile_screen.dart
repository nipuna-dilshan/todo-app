import 'package:material_ui/material_ui.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/notification_bell_icon.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authService,
    required this.totalTaskCount,
    required this.activeTaskCount,
    required this.completedTaskCount,
    required this.onSignOut,
    required this.isSigningOut,
  });

  final AuthService authService;
  final int totalTaskCount;
  final int activeTaskCount;
  final int completedTaskCount;
  final VoidCallback onSignOut;
  final bool isSigningOut;

  @override
  Widget build(BuildContext context) {
    final name = authService.displayName;
    final displayName = name == null || name.trim().isEmpty
        ? 'My Profile'
        : name;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.section,
            AppSpacing.pageMargin,
            AppSpacing.section,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Profile Screen',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  const NotificationBellIcon(),
                ],
              ),
              const SizedBox(height: AppSpacing.extraSmall),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  key: const ValueKey('profile-accent-underline'),
                  width: 48,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    border: Border.all(color: AppColors.ink, width: 2),
                    borderRadius: BorderRadius.circular(AppRadii.small),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              _ProfileIdentityCard(
                displayName: displayName,
                email: authService.email,
                totalTaskCount: totalTaskCount,
                activeTaskCount: activeTaskCount,
                completedTaskCount: completedTaskCount,
              ),
              const SizedBox(height: AppSpacing.large),
              _TaskCountCard(
                key: const ValueKey('profile-total-count'),
                label: 'Total Tasks',
                count: totalTaskCount,
                color: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                icon: Icons.auto_awesome,
              ),
              const SizedBox(height: AppSpacing.medium),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _TaskCountCard(
                        key: const ValueKey('profile-active-count'),
                        label: 'Active Tasks',
                        count: activeTaskCount,
                        color: AppColors.secondarySoft,
                        foregroundColor: AppColors.ink,
                        icon: Icons.bolt,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.medium),
                    Expanded(
                      child: _TaskCountCard(
                        key: const ValueKey('profile-completed-count'),
                        label: 'Completed Tasks',
                        count: completedTaskCount,
                        color: AppColors.tertiarySoft,
                        foregroundColor: AppColors.ink,
                        icon: Icons.local_fire_department,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.section),
              _SignOutButton(isSigningOut: isSigningOut, onPressed: onSignOut),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileIdentityCard extends StatelessWidget {
  const _ProfileIdentityCard({
    required this.displayName,
    required this.email,
    required this.totalTaskCount,
    required this.activeTaskCount,
    required this.completedTaskCount,
  });

  final String displayName;
  final String? email;
  final int totalTaskCount;
  final int activeTaskCount;
  final int completedTaskCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      key: const ValueKey('profile-identity-card'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.ink, width: 2),
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: const [
          BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 96,
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        border: Border(
                          bottom: BorderSide(color: AppColors.ink, width: 2),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.large,
                    top: 12,
                    child: Opacity(
                      opacity: 0.3,
                      child: SizedBox(
                        width: 40,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List<Widget>.generate(
                            6,
                            (_) => const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.onPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox(width: 8, height: 8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -24,
                    top: -24,
                    child: _DecorationCircle(
                      color: AppColors.secondary,
                      size: 96,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -40,
                    child: Center(
                      child: _DecorationCircle(
                        color: AppColors.tertiary,
                        size: 96,
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 112,
                    top: 16,
                    child: Icon(
                      Icons.star,
                      color: AppColors.onPrimary,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.large,
              0,
              AppSpacing.large,
              AppSpacing.large,
            ),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const SizedBox(width: double.infinity, height: 52),
                    Positioned(
                      top: -62,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          key: const ValueKey('profile-avatar-frame'),
                          width: 98,
                          height: 98,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.fromBorderSide(
                              BorderSide(color: AppColors.ink, width: 2),
                            ),
                          ),
                          child: CircleAvatar(
                            backgroundColor: AppColors.primarySoft,
                            radius: 44,
                            child: Text(
                              'N',
                              key: const ValueKey('profile-avatar-initial'),
                              style: theme.textTheme.displayMedium?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineLarge,
                ),
                if (email != null) ...[
                  const SizedBox(height: AppSpacing.extraSmall),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.extraSmall,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      border: Border.all(color: AppColors.ink),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      email!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.large),
                Row(
                  children: [
                    Expanded(
                      child: _MiniCountChip(
                        label: 'Total',
                        count: totalTaskCount,
                        color: AppColors.primarySoft,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: _MiniCountChip(
                        label: 'Active',
                        count: activeTaskCount,
                        color: AppColors.secondarySoft,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: _MiniCountChip(
                        label: 'Done',
                        count: completedTaskCount,
                        color: AppColors.tertiarySoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCountChip extends StatelessWidget {
  const _MiniCountChip({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.extraSmall,
        vertical: AppSpacing.small,
      ),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.ink, width: 2),
        borderRadius: BorderRadius.circular(AppRadii.large),
        boxShadow: const [
          BoxShadow(color: AppColors.ink, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Text('$count', style: theme.textTheme.titleMedium),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _TaskCountCard extends StatelessWidget {
  const _TaskCountCard({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    required this.foregroundColor,
    required this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final Color foregroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.ink, width: 2),
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: const [
          BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Icon(icon, color: AppColors.ink, size: 20),
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              color: foregroundColor,
            ),
          ),
          const SizedBox(height: AppSpacing.extraSmall),
          Text(
            '$count',
            style: theme.textTheme.displayMedium?.copyWith(
              color: foregroundColor,
              fontSize: 32,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorationCircle extends StatelessWidget {
  const _DecorationCircle({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.isSigningOut, required this.onPressed});

  final bool isSigningOut;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        side: const BorderSide(color: AppColors.ink, width: 2),
      ),
      child: InkWell(
        onTap: isSigningOut ? null : onPressed,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          key: const ValueKey('profile-logout-button'),
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.section,
            vertical: AppSpacing.medium,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.all(Radius.circular(AppRadii.pill)),
            boxShadow: [BoxShadow(color: AppColors.ink, offset: Offset(0, 3))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSigningOut)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.danger,
                  ),
                )
              else
                const Icon(Icons.logout, color: AppColors.danger, size: 20),
              const SizedBox(width: AppSpacing.small),
              Text(
                isSigningOut ? 'Logging out...' : 'Log out',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppColors.danger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
