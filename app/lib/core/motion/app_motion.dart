import 'package:material_ui/material_ui.dart';

/// One place for animation lengths, so every animation follows the
/// "reduce motion" setting of the phone or the browser.
abstract final class AppMotion {
  /// The normal length of a short animation.
  static const Duration standard = Duration(milliseconds: 200);

  /// True when the user asked for no animations (Android "Remove
  /// animations", or "prefers-reduced-motion" on the web).
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration] normally, and [Duration.zero] when motion is reduced.
  static Duration of(BuildContext context, {Duration duration = standard}) {
    return isReduced(context) ? Duration.zero : duration;
  }
}
