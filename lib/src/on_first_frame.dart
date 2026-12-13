import 'package:flutter/widgets.dart';

/// Runs [action] once, after the first frame, so a golden can show a sheet, dialog or snack bar opened the real way.
///
/// ```dart
/// OnFirstFrame(
///   action: (context) => showModalBottomSheet<void>(context: context, builder: (_) => const MySheet()),
///   child: const SizedBox.expand(),
/// )
/// ```
final class OnFirstFrame extends StatefulWidget {
  /// Runs [action] after the first frame that draws [child].
  const OnFirstFrame({required this.action, required this.child, super.key});

  /// What to do once the first frame is drawn, with a context below the host app.
  final void Function(BuildContext context) action;

  /// The widget drawn underneath.
  final Widget child;

  @override
  State<OnFirstFrame> createState() => _OnFirstFrameState();
}

final class _OnFirstFrameState extends State<OnFirstFrame> {
  @override
  void initState() {
    super.initState();
    // Nothing rebuilds between this frame and its post-frame callbacks, so the state is still mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.action(context));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
