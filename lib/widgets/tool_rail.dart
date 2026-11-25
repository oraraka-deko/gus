import 'package:material_ui/material_ui.dart';

import 'editor_theme.dart';

enum EditorView { screens, widgets, tree }

class ToolRail extends StatelessWidget {
  const ToolRail({
    required this.selectedView,
    required this.onSelected,
    super.key,
  });

  final EditorView selectedView;
  final ValueChanged<EditorView> onSelected;

  static const _entries = [
    (EditorView.screens, Icons.file_download_outlined, 'Screens'),
    (EditorView.widgets, Icons.grid_view_rounded, 'Widgets'),
    (EditorView.tree, Icons.tune_rounded, 'Widget tree'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      decoration: const BoxDecoration(
        color: EditorColors.background,
        border: Border(right: BorderSide(color: Color(0xFF353638))),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          for (final (view, icon, label) in _entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Tooltip(
                message: label,
                child: InkWell(
                  onTap: () => onSelected(view),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: selectedView == view
                          ? EditorColors.accent
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      icon,
                      size: 23,
                      color: selectedView == view
                          ? Colors.white
                          : const Color(0xFFB8B9BE),
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IconButton(
              tooltip: 'Collapse sidebar',
              onPressed: () {},
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: EditorColors.accent,
                shape: const CircleBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
