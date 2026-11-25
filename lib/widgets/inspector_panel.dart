import 'package:material_ui/material_ui.dart';

import '../models/project_models.dart';
import '../models/widget_config.dart';
import '../models/widget_model.dart';
import 'editor_theme.dart';

class InspectorPanel extends StatelessWidget {
  const InspectorPanel({
    required this.screens,
    required this.screen,
    required this.selectedWidget,
    required this.onScreenChanged,
    required this.onUpdateWidget,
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

  List<Widget> _configFields(WidgetModel widget) {
    final config = widget.config;
    void update(WidgetConfig next) => onUpdateWidget(widget, next);
    switch (config) {
      case RowConfig():
        return [
          _EnumOption<String>(
            key: ValueKey('${widget.id}-main-axis'),
            label: 'Main Axis Alignment',
            value: config.mainAxisAlignment,
            values: const [
              'start',
              'end',
              'center',
              'spaceBetween',
              'spaceAround',
              'spaceEvenly',
            ],
            onChanged: (value) => update(
              RowConfig(
                mainAxisAlignment: value,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: config.mainAxisSize,
                padding: config.padding,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-cross-axis'),
            label: 'Cross Axis Alignment',
            value: config.crossAxisAlignment,
            values: const ['start', 'center', 'end', 'stretch'],
            onChanged: (value) => update(
              RowConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: value,
                mainAxisSize: config.mainAxisSize,
                padding: config.padding,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-main-size'),
            label: 'Main Axis Size',
            value: config.mainAxisSize,
            values: const ['min', 'max'],
            onChanged: (value) => update(
              RowConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: value,
                padding: config.padding,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-padding'),
            label: 'Padding',
            value: config.padding,
            max: 48,
            onChanged: (value) => update(
              RowConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: config.mainAxisSize,
                padding: value,
              ),
            ),
          ),
        ];
      case ColumnConfig():
        return [
          _EnumOption<String>(
            key: ValueKey('${widget.id}-main-axis'),
            label: 'Main Axis Alignment',
            value: config.mainAxisAlignment,
            values: const [
              'start',
              'end',
              'center',
              'spaceBetween',
              'spaceAround',
              'spaceEvenly',
            ],
            onChanged: (value) => update(
              ColumnConfig(
                mainAxisAlignment: value,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: config.mainAxisSize,
                padding: config.padding,
                spacing: config.spacing,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-cross-axis'),
            label: 'Cross Axis Alignment',
            value: config.crossAxisAlignment,
            values: const ['start', 'center', 'end', 'stretch'],
            onChanged: (value) => update(
              ColumnConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: value,
                mainAxisSize: config.mainAxisSize,
                padding: config.padding,
                spacing: config.spacing,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-main-size'),
            label: 'Main Axis Size',
            value: config.mainAxisSize,
            values: const ['min', 'max'],
            onChanged: (value) => update(
              ColumnConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: value,
                padding: config.padding,
                spacing: config.spacing,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-padding'),
            label: 'Padding',
            value: config.padding,
            max: 48,
            onChanged: (value) => update(
              ColumnConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: config.mainAxisSize,
                padding: value,
                spacing: config.spacing,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-spacing'),
            label: 'Child Spacing',
            value: config.spacing,
            max: 48,
            onChanged: (value) => update(
              ColumnConfig(
                mainAxisAlignment: config.mainAxisAlignment,
                crossAxisAlignment: config.crossAxisAlignment,
                mainAxisSize: config.mainAxisSize,
                padding: config.padding,
                spacing: value,
              ),
            ),
          ),
        ];
      case TextConfig():
        return [
          _TextOption(
            key: ValueKey('${widget.id}-text'),
            label: 'Text',
            value: config.data,
            onChanged: (value) => update(
              TextConfig(
                data: value,
                fontSize: config.fontSize,
                color: config.color,
                fontWeight: config.fontWeight,
                textAlign: config.textAlign,
              ),
            ),
            onSubmit: (value) => update(
              TextConfig(
                data: value,
                fontSize: config.fontSize,
                color: config.color,
                fontWeight: config.fontWeight,
                textAlign: config.textAlign,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-font-size'),
            label: 'Font Size',
            value: config.fontSize,
            max: 64,
            onChanged: (value) => update(
              TextConfig(
                data: config.data,
                fontSize: value,
                color: config.color,
                fontWeight: config.fontWeight,
                textAlign: config.textAlign,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-font-weight'),
            label: 'Font Weight',
            value: config.fontWeight,
            values: const ['normal', 'bold', 'w500', 'w600', 'w700'],
            onChanged: (value) => update(
              TextConfig(
                data: config.data,
                fontSize: config.fontSize,
                color: config.color,
                fontWeight: value,
                textAlign: config.textAlign,
              ),
            ),
          ),
        ];
      case TextButtonConfig():
        return [
          _TextOption(
            key: ValueKey('${widget.id}-button-label'),
            label: 'Button Label',
            value: config.label,
            onChanged: (value) => update(
              TextButtonConfig(
                label: value,
                onPressedCode: config.onPressedCode,
                navigationScreenId: config.navigationScreenId,
              ),
            ),
            onSubmit: (value) => update(
              TextButtonConfig(
                label: value,
                onPressedCode: config.onPressedCode,
                navigationScreenId: config.navigationScreenId,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-navigation-screen'),
            label: 'Navigate To',
            value: config.navigationScreenId ?? '',
            values: ['', for (final screen in screens) screen.id],
            display: (id) {
              if (id.isEmpty) return 'None';
              for (final screen in screens) {
                if (screen.id == id) return screen.name;
              }
              return 'Missing screen';
            },
            onChanged: (value) => update(
              TextButtonConfig(
                label: config.label,
                onPressedCode: config.onPressedCode,
                navigationScreenId: value.isEmpty ? null : value,
              ),
            ),
          ),
        ];
      case ImageConfig():
        return [
          _TextOption(
            key: ValueKey('${widget.id}-image-source'),
            label: 'Image Source',
            value: config.source,
            onChanged: (value) => update(
              ImageConfig(
                source: value,
                fit: config.fit,
                width: config.width,
                height: config.height,
              ),
            ),
            onSubmit: (value) => update(
              ImageConfig(
                source: value,
                fit: config.fit,
                width: config.width,
                height: config.height,
              ),
            ),
          ),
          _EnumOption<String>(
            key: ValueKey('${widget.id}-image-fit'),
            label: 'Image Fit',
            value: config.fit,
            values: const [
              'contain',
              'cover',
              'fill',
              'fitWidth',
              'fitHeight',
              'none',
              'scaleDown',
            ],
            onChanged: (value) => update(
              ImageConfig(
                source: config.source,
                fit: value,
                width: config.width,
                height: config.height,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-image-width'),
            label: 'Width',
            value: config.width,
            max: 300,
            onChanged: (value) => update(
              ImageConfig(
                source: config.source,
                fit: config.fit,
                width: value,
                height: config.height,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-image-height'),
            label: 'Height',
            value: config.height,
            max: 500,
            onChanged: (value) => update(
              ImageConfig(
                source: config.source,
                fit: config.fit,
                width: config.width,
                height: value,
              ),
            ),
          ),
        ];
      case EditableTextConfig():
        return [
          _TextOption(
            key: ValueKey('${widget.id}-hint'),
            label: 'Hint Text',
            value: config.hintText,
            onChanged: (value) => update(
              EditableTextConfig(
                hintText: value,
                initialText: config.initialText,
                maxLines: config.maxLines,
                obscureText: config.obscureText,
              ),
            ),
            onSubmit: (value) => update(
              EditableTextConfig(
                hintText: value,
                initialText: config.initialText,
                maxLines: config.maxLines,
                obscureText: config.obscureText,
              ),
            ),
          ),
          _TextOption(
            key: ValueKey('${widget.id}-initial'),
            label: 'Initial Text',
            value: config.initialText,
            onChanged: (value) => update(
              EditableTextConfig(
                hintText: config.hintText,
                initialText: value,
                maxLines: config.maxLines,
                obscureText: config.obscureText,
              ),
            ),
            onSubmit: (value) => update(
              EditableTextConfig(
                hintText: config.hintText,
                initialText: value,
                maxLines: config.maxLines,
                obscureText: config.obscureText,
              ),
            ),
          ),
          _ToggleOption(
            label: 'Obscure Text',
            value: config.obscureText,
            onChanged: (value) => update(
              EditableTextConfig(
                hintText: config.hintText,
                initialText: config.initialText,
                maxLines: config.maxLines,
                obscureText: value,
              ),
            ),
          ),
        ];
      case ListViewConfig():
        return [
          _EnumOption<String>(
            key: ValueKey('${widget.id}-scroll-direction'),
            label: 'Scroll Direction',
            value: config.scrollDirection,
            values: const ['vertical', 'horizontal'],
            onChanged: (value) => update(
              ListViewConfig(
                scrollDirection: value,
                reverse: config.reverse,
                padding: config.padding,
                shrinkWrap: config.shrinkWrap,
              ),
            ),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-list-padding'),
            label: 'Padding',
            value: config.padding,
            max: 48,
            onChanged: (value) => update(
              ListViewConfig(
                scrollDirection: config.scrollDirection,
                reverse: config.reverse,
                padding: value,
                shrinkWrap: config.shrinkWrap,
              ),
            ),
          ),
          _ToggleOption(
            label: 'Reverse',
            value: config.reverse,
            onChanged: (value) => update(
              ListViewConfig(
                scrollDirection: config.scrollDirection,
                reverse: value,
                padding: config.padding,
                shrinkWrap: config.shrinkWrap,
              ),
            ),
          ),
          _ToggleOption(
            label: 'Shrink Wrap',
            value: config.shrinkWrap,
            onChanged: (value) => update(
              ListViewConfig(
                scrollDirection: config.scrollDirection,
                reverse: config.reverse,
                padding: config.padding,
                shrinkWrap: value,
              ),
            ),
          ),
        ];
    }
    throw StateError('Unsupported widget configuration: ${config.kind.name}');
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Container(
    height: 58,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: EditorColors.background,
    child: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    ),
  );
}

class _PropertyHeader extends StatelessWidget {
  const _PropertyHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: EditorColors.panelRaised,
    child: Text(
      title,
      style: const TextStyle(color: Color(0xFF8FB7FF), fontSize: 15),
    ),
  );
}

class _TextOption extends StatefulWidget {
  const _TextOption({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onSubmit,
    super.key,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmit;

  @override
  State<_TextOption> createState() => _TextOptionState();
}

class _TextOptionState extends State<_TextOption> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _TextOption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(color: EditorColors.mutedText),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _controller,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmit,
          onEditingComplete: () => widget.onSubmit(_controller.text),
          decoration: const InputDecoration(
            isDense: true,
            filled: true,
            fillColor: EditorColors.background,
            border: OutlineInputBorder(),
          ),
        ),
      ],
    ),
  );
}

class _NumberOption extends StatelessWidget {
  const _NumberOption({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    super.key,
  });

  final String label;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: EditorColors.mutedText),
              ),
            ),
            Text(value.toStringAsFixed(0)),
          ],
        ),
        Slider(
          min: 0,
          max: max,
          divisions: max.round(),
          value: value.clamp(0, max),
          onChanged: onChanged,
        ),
      ],
    ),
  );
}

class _EnumOption<T> extends StatelessWidget {
  const _EnumOption({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
    this.display,
    super.key,
  });

  final String label;
  final T value;
  final List<T> values;
  final ValueChanged<T> onChanged;
  final String Function(T value)? display;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: EditorColors.mutedText)),
        const SizedBox(height: 6),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: EditorColors.background,
            border: Border.all(color: EditorColors.outline),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: EditorColors.panelRaised,
              items: values
                  .map(
                    (item) => DropdownMenuItem<T>(
                      value: item,
                      child: Text(
                        display?.call(item) ?? item.toString().split('.').last,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (item) {
                if (item != null) onChanged(item);
              },
            ),
          ),
        ),
      ],
    ),
  );
}

class _ToggleOption extends StatelessWidget {
  const _ToggleOption({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: EditorColors.panel,
    child: SwitchListTile(
      dense: true,
      title: Text(label, style: const TextStyle(color: EditorColors.mutedText)),
      value: value,
      onChanged: onChanged,
    ),
  );
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.onPressed,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    height: 53,
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: iconColor, size: 21),
      style: IconButton.styleFrom(
        backgroundColor: EditorColors.panelRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
    ),
  );
}
