part of 'inspector_panel.dart';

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
