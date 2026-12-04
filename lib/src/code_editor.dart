import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class CodeEditor extends StatefulWidget {
  const CodeEditor({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final bool readOnly;

  @override
  State<CodeEditor> createState() => _CodeEditorState();
}

class _CodeEditorState extends State<CodeEditor> {
  static const _style = TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    height: 1.55,
    color: Color(0xFFE9F1ED),
  );

  final _fieldKey = GlobalKey();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    return ColoredBox(
      color: const Color(0xFF18211D),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.controller,
        child: TextField(
          key: _fieldKey,
          controller: widget.controller,
          scrollController: _scrollController,
          onChanged: widget.onChanged,
          readOnly: widget.readOnly,
          expands: true,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          style: _style,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(color: Color(0xFF819087)),
            contentPadding: const EdgeInsets.fromLTRB(12, 18, 18, 18),
          ),
        ),
        builder: (context, value, field) {
          final lineStarts = [
            0,
            for (final match in '\n'.allMatches(value.text)) match.end,
          ];
          final digits = lineStarts.length.toString().padLeft(2).length;
          final gutterWidth = 16 + digits * textScaler.scale(_style.fontSize!);
          return Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsets.only(left: gutterWidth),
                child: field,
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: gutterWidth,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _LineNumbers(
                      fieldKey: _fieldKey,
                      scrollController: _scrollController,
                      lineStarts: lineStarts,
                      style: _style.copyWith(color: const Color(0xFF819087)),
                      textScaler: textScaler,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LineNumbers extends CustomPainter {
  _LineNumbers({
    required this.fieldKey,
    required ScrollController scrollController,
    required this.lineStarts,
    required this.style,
    required this.textScaler,
  }) : super(repaint: scrollController);

  final GlobalKey fieldKey;
  final List<int> lineStarts;
  final TextStyle style;
  final TextScaler textScaler;

  RenderEditable? _findEditable(RenderObject root) {
    if (root is RenderEditable) return root;
    RenderEditable? editable;
    root.visitChildren((child) => editable ??= _findEditable(child));
    return editable;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF141C18),
    );
    canvas.drawLine(
      Offset(size.width - 0.5, 0),
      Offset(size.width - 0.5, size.height),
      Paint()..color = const Color(0xFF303B34),
    );

    final field = fieldKey.currentContext?.findRenderObject();
    if (field == null) return;
    final editable = _findEditable(field);
    if (editable == null || !editable.hasSize) return;

    // Use the field's own layout so wrapped rows and scrolling stay aligned.
    final top = editable.localToGlobal(Offset.zero, ancestor: field).dy;
    final bottom = top + editable.size.height;
    final firstOffset = editable
        .getPositionForPoint(editable.localToGlobal(Offset.zero))
        .offset;
    final nextLine = lineStarts.indexWhere((offset) => offset > firstOffset);
    final firstLine = nextLine == -1 ? lineStarts.length - 1 : nextLine - 1;
    final label = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    );

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, top, size.width, bottom));
    for (var index = firstLine; index < lineStarts.length; index++) {
      final caret = editable.getLocalRectForCaret(
        TextPosition(offset: lineStarts[index]),
      );
      final y = top + caret.center.dy;
      if (y - editable.preferredLineHeight / 2 >= bottom) break;
      label
        ..text = TextSpan(text: '${index + 1}', style: style)
        ..layout();
      label.paint(
        canvas,
        Offset(size.width - label.width - 8, y - label.height / 2),
      );
    }
    canvas.restore();
    label.dispose();
  }

  @override
  bool shouldRepaint(_LineNumbers oldDelegate) => true;
}
