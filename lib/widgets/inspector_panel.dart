import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/project_models.dart';
import '../models/widgets/widget_config.dart';
import '../models/widgets/widget_model.dart';
import 'editor_theme.dart';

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
        final centerSlice = config.centerSlice.length == 4
            ? List<double>.of(config.centerSlice)
            : <double>[
                config.width / 3,
                config.height / 3,
                config.width * 2 / 3,
                config.height * 2 / 3,
              ];
        void updateCenterSlice(int index, double value) {
          final values = config.centerSlice.length == 4
              ? List<double>.of(config.centerSlice)
              : List<double>.of(centerSlice);
          values[index] = value;
          update(config.copyWith(centerSlice: values));
        }
        return [
          _ImageSourceOption(
            key: ValueKey('${widget.id}-image-source'),
            value: config.source,
            onChanged: (value) => update(config.copyWith(source: value)),
            onPickFile: onPickImageFile,
            onPaste: onPasteImageSource,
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
            onChanged: (value) => update(config.copyWith(fit: value)),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-image-width'),
            label: 'Width',
            value: config.width,
            max: 300,
            onChanged: (value) => update(config.copyWith(width: value)),
          ),
          _NumberOption(
            key: ValueKey('${widget.id}-image-height'),
            label: 'Height',
            value: config.height,
            max: 500,
            onChanged: (value) => update(config.copyWith(height: value)),
          ),
          ExpansionTile(
            key: ValueKey('${widget.id}-image-advanced'),
            title: const Text('Advanced image options'),
            children: [
              _NumberOption(
                key: ValueKey('${widget.id}-image-scale'),
                label: 'Scale',
                value: config.scale,
                min: 0.1,
                max: 5,
                divisions: 49,
                onChanged: (value) => update(config.copyWith(scale: value)),
              ),
              _TextOption(
                key: ValueKey('${widget.id}-image-semantic-label'),
                label: 'Semantic Label',
                value: config.semanticLabel,
                onChanged: (value) =>
                    update(config.copyWith(semanticLabel: value)),
                onSubmit: (value) =>
                    update(config.copyWith(semanticLabel: value)),
              ),
              _ToggleOption(
                label: 'Exclude From Semantics',
                value: config.excludeFromSemantics,
                onChanged: (value) =>
                    update(config.copyWith(excludeFromSemantics: value)),
              ),
              _TextOption(
                key: ValueKey('${widget.id}-image-color'),
                label: 'Color Tint (ARGB hex)',
                value: config.color,
                onChanged: (value) => update(config.copyWith(color: value)),
                onSubmit: (value) => update(config.copyWith(color: value)),
              ),
              _NumberOption(
                key: ValueKey('${widget.id}-image-opacity'),
                label: 'Opacity',
                value: config.opacity,
                max: 1,
                divisions: 100,
                onChanged: (value) => update(config.copyWith(opacity: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-blend-mode'),
                label: 'Color Blend Mode',
                value: config.colorBlendMode,
                values: ['', ...BlendMode.values.map((mode) => mode.name)],
                display: (value) => value.isEmpty ? 'None' : value,
                onChanged: (value) =>
                    update(config.copyWith(colorBlendMode: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-alignment'),
                label: 'Alignment',
                value: config.alignment,
                values: const [
                  'topLeft',
                  'topCenter',
                  'topRight',
                  'centerLeft',
                  'center',
                  'centerRight',
                  'bottomLeft',
                  'bottomCenter',
                  'bottomRight',
                  'topStart',
                  'topEnd',
                  'centerStart',
                  'centerEnd',
                  'bottomStart',
                  'bottomEnd',
                ],
                onChanged: (value) => update(config.copyWith(alignment: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-repeat'),
                label: 'Repeat',
                value: config.repeat,
                values: const ['noRepeat', 'repeat', 'repeatX', 'repeatY'],
                onChanged: (value) => update(config.copyWith(repeat: value)),
              ),
              _ToggleOption(
                label: 'Match Text Direction',
                value: config.matchTextDirection,
                onChanged: (value) =>
                    update(config.copyWith(matchTextDirection: value)),
              ),
              _ToggleOption(
                label: 'Gapless Playback',
                value: config.gaplessPlayback,
                onChanged: (value) =>
                    update(config.copyWith(gaplessPlayback: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-filter-quality'),
                label: 'Filter Quality',
                value: config.filterQuality,
                values: const ['none', 'low', 'medium', 'high'],
                onChanged: (value) =>
                    update(config.copyWith(filterQuality: value)),
              ),
              _ToggleOption(
                label: 'Anti-alias',
                value: config.isAntiAlias,
                onChanged: (value) =>
                    update(config.copyWith(isAntiAlias: value)),
              ),
              _HeadersOption(
                key: ValueKey('${widget.id}-image-headers'),
                value: config.headers,
                onChanged: (value) => update(config.copyWith(headers: value)),
              ),
              _NumberOption(
                key: ValueKey('${widget.id}-image-cache-width'),
                label: 'Cache Width (0 = automatic)',
                value: config.cacheWidth.toDouble(),
                max: 4096,
                onChanged: (value) =>
                    update(config.copyWith(cacheWidth: value.round())),
              ),
              _NumberOption(
                key: ValueKey('${widget.id}-image-cache-height'),
                label: 'Cache Height (0 = automatic)',
                value: config.cacheHeight.toDouble(),
                max: 4096,
                onChanged: (value) =>
                    update(config.copyWith(cacheHeight: value.round())),
              ),
              _ToggleOption(
                label: 'Use Logical Cache Size',
                value: config.useLogicalCacheSize,
                onChanged: (value) =>
                    update(config.copyWith(useLogicalCacheSize: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-web-strategy'),
                label: 'Web HTML Element Strategy',
                value: config.webHtmlElementStrategy,
                values: const ['never', 'fallback', 'prefer'],
                onChanged: (value) =>
                    update(config.copyWith(webHtmlElementStrategy: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-frame-builder'),
                label: 'Frame Builder',
                value: config.frameBuilder,
                values: const ['none', 'fadeIn'],
                onChanged: (value) =>
                    update(config.copyWith(frameBuilder: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-loading-builder'),
                label: 'Loading Builder',
                value: config.loadingBuilder,
                values: const ['none', 'progress'],
                onChanged: (value) =>
                    update(config.copyWith(loadingBuilder: value)),
              ),
              _EnumOption<String>(
                key: ValueKey('${widget.id}-image-error-builder'),
                label: 'Error Builder',
                value: config.errorBuilder,
                values: const ['placeholder', 'icon', 'none'],
                onChanged: (value) =>
                    update(config.copyWith(errorBuilder: value)),
              ),
              _ToggleOption(
                label: 'Use Center Slice',
                value: config.centerSlice.length == 4,
                onChanged: (value) => update(
                  config.copyWith(centerSlice: value ? centerSlice : const []),
                ),
              ),
              if (config.centerSlice.length == 4) ...[
                for (var index = 0; index < 4; index++)
                  _NumberOption(
                    key: ValueKey('${widget.id}-image-center-slice-$index'),
                    label: [
                      'Center Slice Left',
                      'Center Slice Top',
                      'Center Slice Right',
                      'Center Slice Bottom',
                    ][index],
                    value: config.centerSlice[index],
                    max: 500,
                    onChanged: (value) => updateCenterSlice(index, value),
                  ),
              ],
            ],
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

class _ImageSourceOption extends StatefulWidget {
  const _ImageSourceOption({
    required this.value,
    required this.onChanged,
    required this.onPickFile,
    required this.onPaste,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final Future<String?> Function() onPickFile;
  final Future<String?> Function() onPaste;

  @override
  State<_ImageSourceOption> createState() => _ImageSourceOptionState();
}

class _ImageSourceOptionState extends State<_ImageSourceOption> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _sourceLabel(widget.value));
  }

  @override
  void didUpdateWidget(covariant _ImageSourceOption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = _sourceLabel(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _insertSource(Future<String?> Function() getSource) async {
    final source = await getSource();
    if (source == null) return;
    _controller.text = _sourceLabel(source);
    widget.onChanged(source);
  }

  String _sourceLabel(String source) {
    if (!source.startsWith('data:image/')) return source;
    final mimeType = source.substring('data:'.length).split(';').first;
    final encodedLength = source.length - (source.indexOf(',') + 1);
    final sizeInKb = (encodedLength * 0.75 / 1024).round();
    return 'Embedded image ($mimeType, $sizeInKb KB)';
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 12, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Image Source',
          style: TextStyle(color: EditorColors.mutedText),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onChanged: widget.onChanged,
                onSubmitted: widget.onChanged,
                decoration: const InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: EditorColors.background,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Choose image file',
              visualDensity: VisualDensity.compact,
              onPressed: () => _insertSource(widget.onPickFile),
              icon: const Icon(Icons.folder_open_outlined, size: 19),
            ),
            IconButton(
              tooltip: 'Paste image, file, or source path',
              visualDensity: VisualDensity.compact,
              onPressed: () => _insertSource(widget.onPaste),
              icon: const Icon(Icons.content_paste, size: 19),
            ),
          ],
        ),
      ],
    ),
  );
}

class _HeadersOption extends StatefulWidget {
  const _HeadersOption({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<String, String> value;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  State<_HeadersOption> createState() => _HeadersOptionState();
}

class _HeadersOptionState extends State<_HeadersOption> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: jsonEncode(widget.value));
  }

  @override
  void didUpdateWidget(covariant _HeadersOption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = jsonEncode(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveHeaders() {
    try {
      final decoded = jsonDecode(_controller.text);
      if (decoded is! Map) {
        throw const FormatException('Headers must be a JSON object');
      }
      final headers = <String, String>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String || entry.value is! String) {
          throw const FormatException('Header names and values must be text');
        }
        headers[entry.key as String] = entry.value as String;
      }
      widget.onChanged(headers);
      setState(() => _errorText = null);
    } on FormatException {
      setState(() => _errorText = 'Enter a JSON object with text values');
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HTTP Headers (JSON)',
          style: TextStyle(color: EditorColors.mutedText),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _controller,
          minLines: 2,
          maxLines: 4,
          onChanged: (_) {
            if (_errorText != null) setState(() => _errorText = null);
          },
          onSubmitted: (_) => _saveHeaders(),
          onEditingComplete: _saveHeaders,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: EditorColors.background,
            border: const OutlineInputBorder(),
            errorText: _errorText,
          ),
        ),
      ],
    ),
  );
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
    this.min = 0,
    this.divisions,
    super.key,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int? divisions;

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
          min: min,
          max: max,
          divisions: divisions ?? (max - min).round(),
          value: value.clamp(min, max),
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
