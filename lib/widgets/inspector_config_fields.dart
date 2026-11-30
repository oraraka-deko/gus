part of 'inspector_panel.dart';

extension _InspectorConfigurationFields on InspectorPanel {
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
          onChanged: (value) =>
              update(config.copyWith(mainAxisAlignment: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-cross-axis'),
          label: 'Cross Axis Alignment',
          value: config.crossAxisAlignment,
          values: const ['start', 'center', 'end', 'stretch', 'baseline'],
          onChanged: (value) =>
              update(config.copyWith(crossAxisAlignment: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-main-size'),
          label: 'Main Axis Size',
          value: config.mainAxisSize,
          values: const ['min', 'max'],
          onChanged: (value) => update(config.copyWith(mainAxisSize: value)),
        ),
        _NumberOption(
          key: ValueKey('${widget.id}-spacing'),
          label: 'Child Spacing',
          value: config.spacing,
          max: 150,
          onChanged: (value) => update(config.copyWith(spacing: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-text-direction'),
          label: 'Text Direction',
          value: config.textDirection,
          values: const ['ltr', 'rtl'],
          onChanged: (value) =>
              update(config.copyWith(textDirection: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-vertical-direction'),
          label: 'Vertical Direction',
          value: config.verticalDirection,
          values: const ['down', 'up'],
          onChanged: (value) =>
              update(config.copyWith(verticalDirection: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-text-baseline'),
          label: 'Text Baseline',
          value: config.textBaseline,
          values: const ['alphabetic', 'ideographic'],
          onChanged: (value) =>
              update(config.copyWith(textBaseline: value)),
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
              spacing: config.spacing,
            ),
          ),
        ),
      
             _NumberOption(
          key: ValueKey('${widget.id}-spacing'),
          label: 'Child Spacing',
          value: config.spacing,
          max: 150,
          onChanged: (value) => update(config.copyWith(spacing: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-text-direction'),
          label: 'Text Direction',
          value: config.textDirection,
          values: const ['ltr', 'rtl'],
          onChanged: (value) =>
              update(config.copyWith(textDirection: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-vertical-direction'),
          label: 'Vertical Direction',
          value: config.verticalDirection,
          values: const ['down', 'up'],
          onChanged: (value) =>
              update(config.copyWith(verticalDirection: value)),
        ),
        _EnumOption<String>(
          key: ValueKey('${widget.id}-text-baseline'),
          label: 'Text Baseline',
          value: config.textBaseline,
          values: const ['alphabetic', 'ideographic'],
          onChanged: (value) =>
              update(config.copyWith(textBaseline: value)),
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
