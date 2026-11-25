import 'package:material_ui/material_ui.dart';

import 'editor_theme.dart';

class EditorTopBar extends StatelessWidget {
  const EditorTopBar({
    required this.compact,
    required this.onNew,
    required this.onProjects,
    required this.onSave,
    required this.onExport,
    required this.onPreview,
    required this.previewMode,
    super.key,
  });

  final bool compact;
  final VoidCallback onNew;
  final VoidCallback onProjects;
  final VoidCallback onSave;
  final VoidCallback onExport;
  final VoidCallback onPreview;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: EditorColors.background,
        border: Border(bottom: BorderSide(color: Color(0xFF353638))),
      ),
      child: Row(
        children: [
          const _Brand(),
          const Spacer(),
          _ToolbarButton(icon: Icons.add, onPressed: onNew),
          if (!compact) ...[
            const SizedBox(width: 14),
            _ToolbarButton(
              icon: Icons.rate_review_outlined,
              onPressed: () => _showMessage(context, 'Feedback'),
            ),
            const SizedBox(width: 14),
            _ToolbarButton(icon: Icons.download_rounded, onPressed: onExport),
            const SizedBox(width: 16),
            _HeaderAction(
              icon: Icons.description_rounded,
              label: 'My Projects',
              onPressed: onProjects,
            ),
            const SizedBox(width: 16),
          ],
          _HeaderAction(
            icon: Icons.save_rounded,
            label: compact ? null : 'Save',
            onPressed: onSave,
          ),
          if (!compact) ...[
            const SizedBox(width: 16),
            _ToolbarButton(
              icon: previewMode ? Icons.visibility_off : Icons.visibility,
              onPressed: onPreview,
            ),
            const SizedBox(width: 16),
            Container(
              width: 58,
              height: 32,
              decoration: BoxDecoration(
                color: EditorColors.accent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.dark_mode, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFF45464A),
              child: Icon(Icons.person, color: Colors.white70, size: 22),
            ),
          ],
        ],
      ),
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 34,
          height: 42,
          child: CustomPaint(painter: _BrandMarkPainter()),
        ),
        const SizedBox(width: 14),
        const Text(
          'v 0.9.0',
          style: TextStyle(
            color: EditorColors.mutedText,
            fontSize: 16,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = EditorColors.accent;
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.45)
      ..lineTo(size.width * 0.12, size.height)
      ..lineTo(size.width * 0.12, size.height * 0.62)
      ..close();
    canvas.drawPath(path, paint);
    final cut = Path()
      ..moveTo(size.width, size.height * 0.12)
      ..lineTo(size.width * 0.47, size.height * 0.56)
      ..lineTo(size.width * 0.47, size.height * 0.26)
      ..close();
    canvas.drawPath(cut, Paint()..color = const Color(0xFF7890FF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 38,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: EditorColors.panelRaised,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
        icon: Icon(icon, size: 22),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String? label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: EditorColors.accent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: label == null ? 13 : 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
        icon: Icon(icon, size: 21),
        label: label == null
            ? const SizedBox.shrink()
            : Text(label!, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
