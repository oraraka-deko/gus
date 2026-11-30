import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/project_models.dart';
import '../models/widgets/widget_config.dart';
import '../models/widgets/widget_model.dart';
import 'editor_theme.dart';

part 'inspector_config_fields.dart';
part 'inspector_controls.dart';

class InspectorPanel extends StatelessWidget {
  const InspectorPanel({
    required this.screens,
    required this.screen,
    required this.selectedWidget,
    required this.onScreenChanged,
    required this.onUpdateWidget,
    required this.onPickImageFile,
    required this.onPasteImageSource,
    required this.onWidgetStatusChanged,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDuplicate,
    required this.onDelete,
    required this.onAction,
    super.key,
  });

  final List<ScreenModel> screens;
  final ScreenModel screen;
  final WidgetModel? selectedWidget;
  final ValueChanged<String> onScreenChanged;
  final void Function(WidgetModel widget, WidgetConfig config) onUpdateWidget;
  final Future<String?> Function() onPickImageFile;
  final Future<String?> Function() onPasteImageSource;
  final ValueChanged<WidgetModel> onWidgetStatusChanged;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final widget = selectedWidget;
    return Container(
      color: EditorColors.panel,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 17, 16, 18),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 53,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: EditorColors.panelRaised,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        key: const ValueKey('screen-selector'),
                        value: screen.id,
                        isExpanded: true,
                        dropdownColor: EditorColors.panelRaised,
                        items: screens
                            .map(
                              (item) => DropdownMenuItem(
                                value: item.id,
                                child: Text(item.name),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) onScreenChanged(value);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _IconAction(
                  icon: Icons.play_arrow,
                  onPressed: () => onAction('Run preview'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _IconAction(
                  icon: Icons.arrow_upward,
                  onPressed: widget?.isCouldMoveUp == true ? onMoveUp : null,
                ),
                _IconAction(
                  icon: Icons.arrow_downward,
                  onPressed: widget?.isCouldMoveDown == true
                      ? onMoveDown
                      : null,
                ),
                _IconAction(
                  icon: Icons.content_copy,
                  onPressed: widget == null ? null : onDuplicate,
                ),
                _IconAction(
                  icon: Icons.code,
                  onPressed: () => onAction('View source'),
                ),
                _IconAction(
                  icon: Icons.delete,
                  iconColor: const Color(0xFFE54B45),
                  onPressed: widget == null ? null : onDelete,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF55565A)),
          Expanded(
            child: widget == null
                ? const Center(
                    child: Text(
                      'Select a widget to edit its properties',
                      style: TextStyle(color: EditorColors.mutedText),
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _PanelTitle(
                        title: '${widget.name} (${widget.id.substring(0, 6)})',
                      ),
                      _TextOption(
                        key: ValueKey('name-${widget.id}'),
                        label: 'Widget Name',
                        value: widget.name,
                        onChanged: (value) =>
                            onWidgetStatusChanged(widget.copyWith(name: value)),
                        onSubmit: (value) => onWidgetStatusChanged(
                          widget.copyWith(name: value.trim()),
                        ),
                      ),
                      _ToggleOption(
                        label: 'Locked',
                        value: widget.isLocked,
                        onChanged: (value) => onWidgetStatusChanged(
                          widget.copyWith(isLocked: value),
                        ),
                      ),
                      _ToggleOption(
                        label: 'Visible',
                        value: widget.isVisible,
                        onChanged: (value) => onWidgetStatusChanged(
                          widget.copyWith(isVisible: value),
                        ),
                      ),
                      _PropertyHeader(title: 'Configuration'),
                      ..._configFields(widget),
                    ],
                  ),
          ),
        ],
      ),
    );
  }


}

