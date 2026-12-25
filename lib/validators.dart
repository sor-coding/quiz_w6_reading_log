import 'config.dart';

/// Validates the book title: required and at least [minTitle] chars after trim.
String? validateTitle(String? value) {
  final cleaned = (value ?? '').trim();
  if (cleaned.isEmpty) {
    return 'กรุณากรอกชื่อหนังสือ';
  }
  if (cleaned.length < minTitle) {
    return 'ชื่อหนังสือต้องยาวอย่างน้อย $minTitle ตัวอักษร';
  }
  return null;
}

/// Validates page count: whole number between 1 and [maxPages].
String? validatePages(String? value) {
  final cleaned = (value ?? '').trim();
  if (cleaned.isEmpty) {
    return 'กรุณากรอกจำนวนหน้า';
  }
  final parsed = int.tryParse(cleaned);
  if (parsed == null) {
    return 'กรุณากรอกจำนวนหน้าเป็นจำนวนเต็ม';
  }
  if (parsed < 1 || parsed > maxPages) {
    return 'จำนวนหน้าต้องอยู่ระหว่าง 1–$maxPages หน้า';
  }
  return null;
}

String limitsText() => 'ชื่อ ≥ $minTitle ตัวอักษร · 1–$maxPages หน้า';
