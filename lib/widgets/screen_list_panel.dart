import 'package:material_ui/material_ui.dart';

import '../models/project_models.dart';
import 'editor_theme.dart';

class ScreenListPanel extends StatefulWidget {
  const ScreenListPanel({
    required this.screens,
    required this.selectedScreenId,
    required this.onSelect,
    required this.onCreate,
    required this.onRename,
    required this.onDuplicate,
    required this.onDelete,
    required this.onPreviewAll,
    super.key,
  });

  final List<ScreenModel> screens;
  final String selectedScreenId;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreate;
  final ValueChanged<String> onRename;
  final ValueChanged<String> onDuplicate;
  final ValueChanged<String> onDelete;
  final VoidCallback onPreviewAll;

  @override
  State<ScreenListPanel> createState() => _ScreenListPanelState();
}

class _ScreenListPanelState extends State<ScreenListPanel> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final screens = widget.screens
        .where(
          (screen) => screen.name.toLowerCase().contains(_search.toLowerCase()),
        )
        .toList();
    return Container(
      color: EditorColors.panel,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              onChanged: (value) => setState(() => _search = value),
              decoration: InputDecoration(
                hintText: 'Search For Screen',
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: EditorColors.panelRaised,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: widget.onCreate,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.centerLeft,
                    ),
                    icon: const Icon(Icons.add, color: Colors.white, size: 23),
                    label: const Text(
                      'New Screen',
                      maxLines: 1,
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: widget.onPreviewAll,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: const Text(
                        'Preview All',
                        maxLines: 1,
                        style: TextStyle(color: EditorColors.accent),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF55565A)),
          Expanded(
            child: ListView.builder(
              itemCount: screens.length,
              itemBuilder: (context, index) {
                final screen = screens[index];
                final selected = screen.id == widget.selectedScreenId;
                return Material(
                  color: selected
                      ? EditorColors.panelRaised
                      : Colors.transparent,
                  child: InkWell(
                    onTap: () => widget.onSelect(screen.id),
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20, right: 12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 9,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                screen.name,
                                style: TextStyle(
                                  color: selected
                                      ? const Color(0xFF8FB7FF)
                                      : EditorColors.mutedText,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            if (selected) ...[
                              IconButton(
                                tooltip: 'Rename screen',
                                onPressed: () => widget.onRename(screen.id),
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Duplicate screen',
                                onPressed: () => widget.onDuplicate(screen.id),
                                icon: const Icon(
                                  Icons.content_copy,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete screen',
                                onPressed: widget.screens.length <= 1
                                    ? null
                                    : () => widget.onDelete(screen.id),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Color(0xFFE54B45),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
