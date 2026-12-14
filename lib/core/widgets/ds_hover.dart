import 'package:material_ui/material_ui.dart';

/// Reusable pointer-hover wrapper backed by a [ValueNotifier<bool>] so widgets
/// can animate hover states without calling `setState`.
class DsHoverBuilder extends StatefulWidget {
  const DsHoverBuilder({
    super.key,
    required this.builder,
    this.child,
    this.enabled = true,
    this.cursor = MouseCursor.defer,
  });

  final Widget Function(BuildContext context, bool hover, Widget? child) builder;
  final Widget? child;
  final bool enabled;
  final MouseCursor cursor;

  @override
  State<DsHoverBuilder> createState() => _DsHoverBuilderState();
}

class _DsHoverBuilderState extends State<DsHoverBuilder> {
  final ValueNotifier<bool> _hover = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.builder(context, false, widget.child);
    }
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) => _hover.value = true,
      onExit: (_) => _hover.value = false,
      child: ValueListenableBuilder<bool>(
        valueListenable: _hover,
        builder: widget.builder,
        child: widget.child,
      ),
    );
  }
}
