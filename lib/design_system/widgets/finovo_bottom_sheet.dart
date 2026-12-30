import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'finovo_button.dart';

/// Expandable Finovo modal bottom sheet.
///
/// - Opens at half screen ([initialSize], default `0.58`).
/// - Sliding up over either the header or content expands smoothly to full screen (`1.0`),
///   flattening top corners and keeping the title + close (`×`) button pinned cleanly below
///   the status bar.
/// - Sliding down snaps back to half screen, and pulling further down dismisses the sheet.
class FinovoBottomSheet extends StatefulWidget {
  const FinovoBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.initialSize = 0.58,
    this.scrollController,
    this.draggableController,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final double initialSize;
  final ScrollController? scrollController;
  final DraggableScrollableController? draggableController;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required WidgetBuilder builder,
    double initialSize = 0.58,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _ExpandableSheetHost(
        title: title,
        initialSize: initialSize,
        builder: builder,
      ),
    );
  }

  @override
  State<FinovoBottomSheet> createState() => _FinovoBottomSheetState();
}

class _FinovoBottomSheetState extends State<FinovoBottomSheet> {
  double _extent = 0.58;

  @override
  void initState() {
    super.initState();
    _extent = widget.initialSize;
    widget.draggableController?.addListener(_onExtentChanged);
  }

  @override
  void didUpdateWidget(covariant FinovoBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draggableController != widget.draggableController) {
      oldWidget.draggableController?.removeListener(_onExtentChanged);
      widget.draggableController?.addListener(_onExtentChanged);
    }
  }

  @override
  void dispose() {
    widget.draggableController?.removeListener(_onExtentChanged);
    super.dispose();
  }

  void _onExtentChanged() {
    final controller = widget.draggableController;
    if (controller == null || !controller.isAttached) return;
    if ((controller.size - _extent).abs() > 0.004) {
      setState(() => _extent = controller.size);
    }
  }

  void _handleHeaderDragUpdate(DragUpdateDetails details) {
    final controller = widget.draggableController;
    if (controller == null || !controller.isAttached) return;
    final screenHeight = MediaQuery.sizeOf(context).height;
    if (screenHeight <= 0) return;

    final next = (controller.size - (details.delta.dy / screenHeight)).clamp(
      0.0,
      1.0,
    );
    controller.jumpTo(next);
  }

  void _handleHeaderDragEnd(DragEndDetails details) {
    final controller = widget.draggableController;
    if (controller == null || !controller.isAttached) return;
    final velocity = details.primaryVelocity ?? 0;
    final current = controller.size;
    final half = widget.initialSize;

    // Fast flick up -> full screen.
    if (velocity < -320) {
      controller.animateTo(
        1.0,
        duration: FinovoDurations.normal,
        curve: FinovoDurations.standard,
      );
      return;
    }

    // Fast flick down -> half screen if above half, else dismiss.
    if (velocity > 320) {
      if (current > half + 0.08) {
        controller.animateTo(
          half,
          duration: FinovoDurations.normal,
          curve: FinovoDurations.standard,
        );
      } else {
        Navigator.of(context).maybePop();
      }
      return;
    }

    // Settle to nearest snap point.
    if (current < half * 0.65) {
      Navigator.of(context).maybePop();
    } else if (current >= (half + 1.0) / 2) {
      controller.animateTo(
        1.0,
        duration: FinovoDurations.normal,
        curve: FinovoDurations.standard,
      );
    } else {
      controller.animateTo(
        half,
        duration: FinovoDurations.normal,
        curve: FinovoDurations.standard,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    // Smoothly transition from rounded sheet corners at half screen to flat
    // full-screen edges + status-bar safe padding when dragged past 0.85.
    final fullProgress = ((_extent - 0.82) / 0.18).clamp(0.0, 1.0);
    final cornerRadius = FinovoRadii.sheet * (1.0 - fullProgress);
    final extraTopPadding = topInset * fullProgress;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(cornerRadius)),
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: FinovoSizes.maxContentWidth,
          ),
          child: Column(
            children: [
              // Pinned draggable header (drag handle + title + close X button)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: widget.draggableController != null
                    ? _handleHeaderDragUpdate
                    : null,
                onVerticalDragEnd: widget.draggableController != null
                    ? _handleHeaderDragEnd
                    : null,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    FinovoSpacing.md,
                    FinovoSpacing.xs + extraTopPadding,
                    FinovoSpacing.md,
                    FinovoSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedOpacity(
                        duration: FinovoDurations.fast,
                        opacity: 1.0 - (fullProgress * 0.45),
                        child: Center(
                          child: Container(
                            width: FinovoSizes.dragHandleWidth,
                            height: FinovoSizes.dragHandleHeight,
                            margin: const EdgeInsets.symmetric(
                              vertical: FinovoSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.border,
                              borderRadius: FinovoRadii.pillAll,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: FinovoSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.title,
                              style: FinovoTypography.heading3.copyWith(
                                color: colors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          FinovoIconButton(
                            icon: Icons.close_rounded,
                            tooltip: 'Close',
                            onPressed:
                                widget.onClose ??
                                () => Navigator.of(context).maybePop(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: widget.scrollController,
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    FinovoSpacing.md,
                    FinovoSpacing.xxs,
                    FinovoSpacing.md,
                    FinovoSpacing.lg + bottomInset,
                  ),
                  child: SafeArea(top: false, child: widget.child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpandableSheetHost extends StatefulWidget {
  const _ExpandableSheetHost({
    required this.title,
    required this.initialSize,
    required this.builder,
  });

  final String title;
  final double initialSize;
  final WidgetBuilder builder;

  @override
  State<_ExpandableSheetHost> createState() => _ExpandableSheetHostState();
}

class _ExpandableSheetHostState extends State<_ExpandableSheetHost> {
  final DraggableScrollableController _draggableController =
      DraggableScrollableController();

  @override
  void dispose() {
    _draggableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final half = widget.initialSize.clamp(0.35, 0.85);
    return DraggableScrollableSheet(
      controller: _draggableController,
      initialChildSize: half,
      minChildSize: 0.25,
      maxChildSize: 1.0,
      expand: false,
      snap: true,
      snapSizes: [half, 1.0],
      builder: (context, scrollController) {
        return FinovoBottomSheet(
          title: widget.title,
          initialSize: half,
          scrollController: scrollController,
          draggableController: _draggableController,
          onClose: () => Navigator.of(context).pop(),
          child: widget.builder(context),
        );
      },
    );
  }
}
