import 'package:material_ui/material_ui.dart';

/// Reusable pointer-hover wrapper backed by a [ValueNotifier<bool>] so widgets
class HoverBuilder extends StatefulWidget {
  const HoverBuilder({
    super.key,
    required this.builder,
    this.child,
    this.enabled = true,
    this.cursor = MouseCursor.defer,
  });

  final Widget Function(BuildContext context, bool hover, Widget? child)
  builder;
  final Widget? child;
  final bool enabled;
  final MouseCursor cursor;

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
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
