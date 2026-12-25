import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_w6_reading_log/config.dart';
import 'package:quiz_w6_reading_log/main.dart';
import 'package:quiz_w6_reading_log/validators.dart';

void main() {
  testWidgets('AppBar shows the student ID and empty state (P1)', (t) async {
    await t.pumpWidget(const ReadingLogApp());
    expect(find.textContaining(studentId), findsOneWidget);
    expect(find.text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'), findsOneWidget);
    expect(find.text('อ่านจบ 0/0 เล่ม'), findsOneWidget);
  });

  test('Validators enforce minTitle and maxPages boundaries (P2)', () {
    final tooShort = 'a' * (minTitle - 1);
    final exactWithSpaces = '  ${'a' * minTitle}  ';

    expect(validateTitle(null), isNotNull);
    expect(validateTitle('   '), isNotNull);
    expect(validateTitle(tooShort), isNotNull);
    expect(validateTitle('  $tooShort  '), isNotNull);
    expect(validateTitle(exactWithSpaces), isNull);

    expect(validatePages(null), isNotNull);
    expect(validatePages(''), isNotNull);
    expect(validatePages('abc'), isNotNull);
    expect(validatePages('12.5'), isNotNull);
    expect(validatePages('0'), isNotNull);
    expect(validatePages('${maxPages + 1}'), isNotNull);
    expect(validatePages('1'), isNull);
    expect(validatePages('$maxPages'), isNull);
  });

  testWidgets('Add, Back, Long title Row (no ListTile), and Detail done (P2-P6)', (t) async {
    await t.pumpWidget(const ReadingLogApp());

    // Open Add and press Back -> nothing added (P4)
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'), findsOneWidget);

    // Open Add and submit invalid values -> stays on Add with errors (P2)
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'a' * (minTitle - 1));
    await t.enterText(fields.at(1), '${maxPages + 1}');
    await t.tap(find.text('บันทึก'));
    await t.pumpAndSettle();
    expect(find.text('เพิ่มหนังสือ'), findsOneWidget);
    expect(find.textContaining('$minTitle'), findsWidgets);
    expect(find.textContaining('$maxPages'), findsWidgets);

    // Enter a valid long title (>= 60 chars) and valid pages -> saves to Home (P2, P3, P4)
    const longTitle =
        'การออกแบบและพัฒนาแอปพลิเคชันมือถือด้วย Flutter ฉบับสมบูรณ์สำหรับนักศึกษาปีสาม';
    expect(longTitle.length, greaterThanOrEqualTo(60));
    await t.enterText(fields.at(0), '  $longTitle  ');
    await t.enterText(fields.at(1), '$maxPages');
    await t.tap(find.text('บันทึก'));
    await t.pumpAndSettle();

    expect(find.byType(ListTile), findsNothing);
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(find.text('$maxPages'), findsOneWidget);
    expect(find.text(longTitle), findsOneWidget);
    expect(find.text('อ่านจบ 0/1 เล่ม'), findsOneWidget);

    // Tap row -> Detail -> press อ่านจบแล้ว -> strikethrough, icon changed, counter updated (P5)
    await t.tap(find.text(longTitle));
    await t.pumpAndSettle();
    expect(find.text('รายละเอียด'), findsOneWidget);
    await t.tap(find.text('อ่านจบแล้ว'));
    await t.pumpAndSettle();

    expect(find.text('อ่านจบ 1/1 เล่ม'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    final titleWidget = t.widget<Text>(find.text(longTitle));
    expect(titleWidget.style?.decoration, TextDecoration.lineThrough);
  });
}
