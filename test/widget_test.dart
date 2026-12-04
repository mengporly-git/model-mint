import 'package:dart_model_convert/main.dart';
import 'package:dart_model_convert/src/code_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('line numbers follow wrapping, scrolling, and edits', (
    tester,
  ) async {
    final controller = TextEditingController(
      text:
          'first\n${List.filled(12, 'word').join(' ')}\n\n'
          '${List.filled(25, 'more').join('\n')}',
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 250,
            height: 340,
            child: CodeEditor(controller: controller, hintText: 'JSON'),
          ),
        ),
      ),
    );

    final gutter = find.descendant(
      of: find.byType(CodeEditor),
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter != null,
      ),
    );
    List<double> labelPositions() {
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(gutter)
          .painter!
          .paint(canvas, tester.getSize(gutter));
      return [
        for (final call in canvas.invocations)
          if (call.invocation.memberName == #drawParagraph)
            (call.invocation.positionalArguments[1] as Offset).dy,
      ];
    }

    final initial = labelPositions();
    expect(initial.length, greaterThanOrEqualTo(4));
    final lineHeight = initial[1] - initial[0];
    expect(initial[2] - initial[1], greaterThan(2 * lineHeight));
    expect(initial[3] - initial[2], closeTo(lineHeight, 1));

    final scroll = tester
        .widget<TextField>(find.byType(TextField))
        .scrollController!;
    expect(scroll.position.maxScrollExtent, greaterThan(10));
    scroll.jumpTo(10);
    await tester.pump();
    expect(labelPositions().first, closeTo(initial.first - 10, 1));

    controller.clear();
    await tester.pump();
    expect(labelPositions(), hasLength(1));
  });

  testWidgets('loads the converter and generates the example', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ModelMintApp());
    await tester.pump();

    expect(find.text('ModelMint'), findsOneWidget);
    expect(find.text('JSON input'), findsOneWidget);
    expect(find.text('Generated models'), findsOneWidget);
    expect(find.text('1 classes'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Root class'), findsNothing);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );

    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields, hasLength(3));
    expect(fields.last.controller!.text, contains('class Response'));
    expect(fields.last.controller!.text, contains('final String greeting;'));
    expect(fields.last.controller!.text, isNot(contains('int _int(')));
    final nameField = find.byWidget(fields.first);
    for (final field in [fields[1], fields.last]) {
      final span = field.controller!.buildTextSpan(
        context: tester.element(find.byWidget(field)),
        style: field.style,
        withComposing: false,
      );
      expect(span.toPlainText(), field.controller!.text);
      final colors = <Color>{};
      span.visitChildren((child) {
        if (child is TextSpan && child.style?.color != null) {
          colors.add(child.style!.color!);
        }
        return true;
      });
      expect(colors.length, greaterThan(2));
    }
    final jsonField = find.byWidget(fields[1]);
    expect(
      tester.getTopLeft(nameField).dy,
      lessThan(tester.getTopLeft(jsonField).dy),
    );
    expect(tester.getSize(nameField).width, greaterThan(148));
  });
}
