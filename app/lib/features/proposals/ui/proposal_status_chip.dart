import 'package:apply_track/core/motion/app_motion.dart';
import 'package:apply_track/features/proposals/domain/proposal_status.dart';
import 'package:material_ui/material_ui.dart';

/// The coloured status label. Used by the list card and the detail screen.
/// The colours fade when the status changes (not with reduced motion).
class ProposalStatusChip extends StatelessWidget {
  const new({required this.status, super.key});

  final ProposalStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color foreground) = switch (status) {
      ProposalStatus.won => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      ProposalStatus.lost => (scheme.errorContainer, scheme.onErrorContainer),
      ProposalStatus.draft => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      _ => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    };
    return AnimatedContainer(
      duration: AppMotion.of(context),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: AnimatedDefaultTextStyle(
        duration: AppMotion.of(context),
        curve: Curves.easeInOut,
        style: Theme.of(context).textTheme.labelMedium!
            .copyWith(color: foreground),
        child: Text(status.label),
      ),
    );
  }
}
