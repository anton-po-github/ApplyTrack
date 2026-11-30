import 'package:apply_track/core/motion/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// A proposal title that flies from the list card to the detail page.
/// The tag has one value per proposal id. When a page has no partner
/// (for example after a notification tap), the title just appears.
/// With reduced motion it is a plain [Text] and no [Hero].
class ProposalTitleHero extends StatelessWidget {
  const new({
    required this.proposalId,
    required this.title,
    required this.style,
    this.textKey,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String proposalId;
  final String title;
  final TextStyle style;

  /// Goes to the inner [Text], so tests can still find it.
  final Key? textKey;
  final int? maxLines;
  final TextOverflow? overflow;

  static String tagFor(String proposalId) => 'proposal-title-$proposalId';

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      key: textKey,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
    if (AppMotion.isReduced(context)) {
      return text;
    }
    // The Material gives the text a style in the overlay, so there is
    // no yellow underline during the flight.
    return Hero(
      tag: tagFor(proposalId),
      flightShuttleBuilder: _shuttle,
      child: Material(type: MaterialType.transparency, child: text),
    );
  }

  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final from = fromContext.findAncestorWidgetOfExactType<ProposalTitleHero>();
    final to = toContext.findAncestorWidgetOfExactType<ProposalTitleHero>();
    if (from == null || to == null) {
      return (toContext.widget as Hero).child;
    }
    return Material(
      type: MaterialType.transparency,
      child: DefaultTextStyleTransition(
        style: TextStyleTween(
          begin: from.style,
          end: to.style,
        ).animate(animation),
        child: Text(to.title, maxLines: to.maxLines, overflow: to.overflow),
      ),
    );
  }
}
