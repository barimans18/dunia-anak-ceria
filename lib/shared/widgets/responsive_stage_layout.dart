import 'package:flutter/material.dart';
import 'focused_learning_bar.dart';

/// 3-state responsive learning stage layout (DESIGN.md / antislop-layoutmobile):
/// - Compact Phone (< 540dp): compact stacked Stage Card + 2-column grid
/// - Medium / Tablet Portrait (540-899dp): centered max-width Stage Card + 3-column grid
/// - Expanded / Tablet Landscape (>= 900dp): side-by-side 45:55 Stage + Grid
class ResponsiveStageLayout extends StatelessWidget {
  final Widget stageCard;
  final Widget gridView;
  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  const ResponsiveStageLayout({
    super.key,
    required this.stageCard,
    required this.gridView,
    required this.title,
    this.subtitle,
    required this.onBack,
  });

  static int gridColumnsForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 540) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isExpanded = width >= 900;
        final isMedium = width >= 540 && width < 900;
        final horizontalPad = isExpanded ? 24.0 : 16.0;

        return Column(
          children: [
            FocusedLearningBar(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
            ),
            Expanded(
              child: isExpanded
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 45,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  horizontalPad,
                                  4,
                                  10,
                                  16,
                                ),
                                child: SingleChildScrollView(
                                  child: stageCard,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 55,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  10,
                                  4,
                                  horizontalPad,
                                  16,
                                ),
                                child: gridView,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPad,
                          ),
                          child: isMedium
                              ? Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 560,
                                    ),
                                    child: stageCard,
                                  ),
                                )
                              : stageCard,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPad,
                            ),
                            child: gridView,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
