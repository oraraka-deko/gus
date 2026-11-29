import 'package:material_ui/material_ui.dart';

import '../models/widgets/widget_config.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';

class WidgetPalette extends StatefulWidget {
  const WidgetPalette({
    required this.controller,
    required this.onAdd,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<WidgetKind> onAdd;

  @override
  State<WidgetPalette> createState() => _WidgetPaletteState();
}

class _WidgetPaletteState extends State<WidgetPalette> {
  String _search = '';
  final Set<String> _expanded = {'Base Widget', 'Page Widget', 'Layout Widget'};

  static const _groups = <String, List<(WidgetKind, IconData)>>{
    'Base Widget': [
      (WidgetKind.text, Icons.text_fields_rounded),
      (WidgetKind.editableText, Icons.text_format_rounded),
      (WidgetKind.textButton, Icons.smart_button_outlined),
      (WidgetKind.image, Icons.image_outlined),
      (WidgetKind.listView, Icons.list_alt_rounded),
      (WidgetKind.icon, Icons.star_outline_rounded),
    ],
    'Layout Widget': [
      (WidgetKind.column, Icons.view_week_rounded),
      (WidgetKind.row, Icons.view_column_rounded),
      (WidgetKind.listView, Icons.format_list_bulleted_rounded),
      (WidgetKind.sizedBox, Icons.crop_square_rounded),
      (WidgetKind.center, Icons.center_focus_strong_rounded),
      (WidgetKind.container, Icons.widgets_outlined),
      (WidgetKind.align, Icons.align_horizontal_center_rounded),
      (WidgetKind.gridViewCount, Icons.grid_view_rounded),
      (WidgetKind.spacer, Icons.space_bar_rounded),
      (WidgetKind.scrollView, Icons.swap_vert_rounded),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      color: EditorColors.panel,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: SizedBox(
              height: 50,
              child: TextField(
                controller: widget.controller,
                onChanged: (value) => setState(() => _search = value),
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search For Widget...',
                  hintStyle: const TextStyle(color: EditorColors.mutedText),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white,
                    size: 22,
                  ),
                  suffixIcon: _search.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            widget.controller.clear();
                            setState(() => _search = '');
                          },
                          icon: const Icon(Icons.close, size: 18),
                        ),
                  filled: true,
                  fillColor: EditorColors.background,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final entry in _groups.entries)
                  _WidgetGroup(
                    title: entry.key,
                    items: entry.value,
                    filter: _search,
                    expanded: _expanded.contains(entry.key),
                    onToggle: () => setState(() {
                      if (!_expanded.add(entry.key)) {
                        _expanded.remove(entry.key);
                      }
                    }),
                    onAdd: widget.onAdd,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetGroup extends StatelessWidget {
  const _WidgetGroup({
    required this.title,
    required this.items,
    required this.filter,
    required this.expanded,
    required this.onToggle,
    required this.onAdd,
  });

  final String title;
  final List<(WidgetKind, IconData)> items;
  final String filter;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<WidgetKind> onAdd;

  @override
  Widget build(BuildContext context) {
    final visible = items
        .where(
          (item) =>
              _label(item.$1).toLowerCase().contains(filter.toLowerCase()),
        )
        .toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Material(
          color: EditorColors.panelRaised,
          child: InkWell(
            onTap: onToggle,
            child: SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF8FB7FF),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_down
                          : Icons.chevron_right,
                      color: const Color(0xFF8FB7FF),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visible.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 106,
              ),
              itemBuilder: (context, index) {
                final (kind, icon) = visible[index];
                final label = _label(kind);
                return Draggable<EditorDragData>(
                  data: NewWidgetDragData(kind),
                  feedback: Material(
                    color: EditorColors.panelRaised,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(label),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.35,
                    child: _WidgetCard(
                      label: label,
                      icon: icon,
                      onTap: () => onAdd(kind),
                    ),
                  ),
                  child: _WidgetCard(
                    label: label,
                    icon: icon,
                    onTap: () => onAdd(kind),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  String _label(WidgetKind kind) => switch (kind) {
    WidgetKind.row => 'Row',
    WidgetKind.column => 'Column',
    WidgetKind.image => 'Image',
    WidgetKind.textButton => 'Text Button',
    WidgetKind.text => 'Text',
    WidgetKind.editableText => 'EditableText',
    WidgetKind.listView => 'ListView',
    WidgetKind.sizedBox => 'SizedBox',
    WidgetKind.center => 'Center',
    WidgetKind.container => 'Container',
    WidgetKind.align => 'Align',
    WidgetKind.icon => 'Icon',
    WidgetKind.gridViewCount => 'GridView.count',
    WidgetKind.spacer => 'Spacer',
    WidgetKind.scrollView => 'ScrollView',
  };
}

class _WidgetCard extends StatelessWidget {
  const _WidgetCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: EditorColors.panel,
    borderRadius: BorderRadius.circular(5),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: EditorColors.outline),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: const Color(0xFFE4E5E8)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  height: 1.1,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
