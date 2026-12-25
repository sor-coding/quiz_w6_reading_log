# Quiz Q1 + Q2 · ส่วนปฏิบัติ · คำตอบ

ชื่อ-สกุล: แวอีซอมุดดีน แวนาแว
รหัสนักศึกษา: 67133538
ค่าของฉัน (จาก lib/config.dart): minTitle = 5 · maxPages = 600

ทุกข้อต้องอ้างโค้ดของตัวเองเป็น `ไฟล์:บรรทัด` และใช้ภาพจากแอปของตัวเอง
คำตอบที่ไม่ตรงกับโค้ดที่ส่ง ข้อนั้นได้ 0

## A1 · validation (Q1)
- วางโค้ด validateTitle ของฉัน (`lib/validators.dart:4-13`):
  ```dart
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
  ```
- input ที่ถูกปฏิเสธ (ยาว minTitle − 1 = 4 ตัวอักษร หลัง trim) คือ `"Dart"` ข้อความ error ที่ขึ้น: `ชื่อหนังสือต้องยาวอย่างน้อย 5 ตัวอักษร` → `screenshots/s2_error.png`
- input ที่ผ่านพอดีขอบ (ยาว minTitle = 5 ตัวอักษร มีช่องว่างหน้า/หลัง) คือ `"  Dart5  "`
- ทำไมช่องว่างหน้า/หลังไม่ทำให้ผลผิด: เพราะใน `lib/validators.dart:5` มีการเรียก `.trim()` เพื่อตัดช่องว่างด้านหน้าและด้านหลังออกก่อนเก็บในตัวแปร `cleaned` แล้วจึงนำ `cleaned` มาตรวจ `isEmpty` (`lib/validators.dart:6`) และความยาว `cleaned.length < minTitle` (`lib/validators.dart:9`) ทำให้ช่องว่างส่วนเกินไม่ถูกนับรวมเป็นความยาวของชื่อหนังสือ (และตอนสร้าง `Book` ใน `lib/screens/add_screen.dart:29` ก็เรียก `.trim()` ด้วย)

## A2 · setState (Q1)
- บรรทัดที่เรียก setState หลังกด "อ่านจบแล้ว": `lib/screens/home_screen.dart:40-42` (`setState(() { book.finished = true; });`)
- ลองลบ setState ออกเฉพาะบรรทัดนั้น (เปลี่ยน `book.finished = true;` ตรง ๆ) แล้วรันใหม่ เห็นอะไรบนจอ และทำไม:
  - เมื่อกดปุ่ม "อ่านจบแล้ว" แล้วกลับมาหน้า Home หน้าจอ **ไม่เปลี่ยนแปลง** — ชื่อหนังสือยังไม่มีเส้นขีดฆ่า ไอคอนสถานะยังเป็นรูปหนังสือ (`Icons.menu_book`) และตัวนับด้านบนยังแสดงจำนวนเดิม (เช่น `อ่านจบ 0/1 เล่ม` ไม่เปลี่ยนเป็น `1/1`)
  - ที่เป็นแบบนี้เพราะถึงแม้ค่า `book.finished` ในหน่วยความจำจะถูกเปลี่ยนเป็น `true` แล้ว แต่เราไม่ได้เรียก `setState()` ทำให้ Flutter ไม่รู้ว่า State ของ `_HomeScreenState` เปลี่ยน จึงไม่สั่งรัน `build()` ใหม่เพื่อวาดหน้าจออัปเดตตามข้อมูลล่าสุด
- (ใส่ `setState` กลับคืนที่ `lib/screens/home_screen.dart:40-42` แล้วก่อนส่ง)

## A3 · รับผลลัพธ์จาก Add (Q2)
- วางโค้ดใน Home ที่รอผลจาก AddScreen (`lib/screens/home_screen.dart:20-31`):
  ```dart
  Future<void> _openAddScreen() async {
    final addedBook = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted) return;
    if (addedBook != null) {
      setState(() {
        _books.add(addedBook);
      });
    }
  }
  ```
- ในแอปของฉัน ถ้ากด Back ที่หน้าเพิ่มหนังสือ ค่าที่ได้คืออะไร และบรรทัดไหนจัดการ:
  - เมื่อกด Back ที่ `AddScreen` ตัว `Navigator.push<Book>(...)` จะคืนค่าเป็น `null`
  - จัดการที่ `lib/screens/home_screen.dart:26` (`if (addedBook != null)`) ทำให้ไม่เข้าบล็อก `setState` และไม่เพิ่มรายการใด ๆ ลงใน `_books`
- ทำไมต้องตรวจ mounted หลัง await:
  - เพราะระหว่างที่รอผู้ใช้ใช้งานหน้า `AddScreen` (ช่วง `await`) ตัว Widget ของ `HomeScreen` อาจถูกถอดออกจาก Widget tree ไปแล้ว (unmounted) การตรวจ `if (!mounted) return;` ที่ `lib/screens/home_screen.dart:25` ช่วยป้องกันการเรียก `setState()` หรือใช้ `context` บน State ที่ถูกทำลายไปแล้ว ซึ่งจะทำให้เกิด runtime error

## A4 · ข้อมูลระหว่างหน้า (Q2)
- Home ส่งอะไรให้ DetailScreen และส่งทางไหน:
  - ส่งอ็อบเจกต์ `Book` ของแถวที่ผู้ใช้แตะ (`book`) ผ่าน constructor parameter `book` ของ `DetailScreen` ที่ `lib/screens/home_screen.dart:36` (`MaterialPageRoute(builder: (_) => DetailScreen(book: book))`) และรับไว้ที่ `lib/screens/detail_screen.dart:6` (`const DetailScreen({super.key, required this.book});`)
- DetailScreen ส่งอะไรกลับ:
  - เมื่อกดปุ่ม "อ่านจบแล้ว" จะส่งค่า `true` (ชนิด `bool`) กลับไปให้ `HomeScreen` ผ่าน `Navigator.pop(context, true)` ที่ `lib/screens/detail_screen.dart:37` (หากกด Back จะส่งกลับเป็น `null`)
- list ของหนังสืออยู่ที่ไหน ทำไมไม่เก็บใน AddScreen:
  - เก็บไว้ที่ `_HomeScreenState` ในตัวแปร `final List<Book> _books = [];` ที่ `lib/screens/home_screen.dart:16` เพียงที่เดียว (Single source of truth)
  - ไม่เก็บใน `AddScreen` เพราะ `AddScreen` เป็นหน้าชั่วคราวที่ถูกสร้างขึ้นเมื่อกด `+` และถูกทำลาย (pop) ทันทีที่บันทึกหรือกด Back หากเก็บ list ไว้ใน `AddScreen` ข้อมูลจะหายเมื่อปิดหน้า และ `HomeScreen` ซึ่งเป็นหน้าหลักที่ต้องแสดงรายการและอัปเดตตัวนับจะไม่สามารถจัดการสถานะรวมของหนังสือทั้งหมดได้โดยตรง
- controller ถูก dispose ที่ไหน:
  - ที่ `lib/screens/add_screen.dart:19-23` ภายในเมธอด `dispose()` ของ `_AddScreenState` โดยเรียก `_titleController.dispose();` (บรรทัด 20) และ `_pagesController.dispose();` (บรรทัด 21) ก่อน `super.dispose();` (บรรทัด 22)

## การใช้ AI และแหล่งข้อมูล (ต้องกรอก ไม่หักคะแนนที่ใช้)
- ใช้อะไร (เช่น docs.flutter.dev, โค้ด Lab L4, ChatGPT, Copilot) และใช้ทำส่วนไหน:
  - ใช้ AI (Antigravity / Gemini) ช่วยวางโครงสร้างโค้ดใน `lib/validators.dart`, `lib/screens/home_screen.dart`, `lib/screens/add_screen.dart`, `lib/screens/detail_screen.dart`, เขียน unit/widget test เพื่อตรวจเงื่อนไข P1–P6 และช่วยเรียบเรียงคำตอบใน `ANSWERS.md`
  - อ้างอิง Flutter documentation สำหรับการใช้งาน `Form`, `TextFormField`, `Navigator.push`/`pop` และ `flutter_test`
- ตรวจหรือแก้อะไรเองหลังได้คำตอบ:
  - ตรวจสอบรหัสนักศึกษา `67133538` ใน `lib/config.dart` และตรวจค่า `minTitle = 5`, `maxPages = 600`
  - ทดลองลบ `setState` ออกชั่วคราวแล้วรันทดสอบจริงเพื่อยืนยันผลตามข้อ A2 แล้วใส่กลับคืน
  - ตรวจสอบเลขบรรทัดทุกจุดที่อ้างอิงใน `ANSWERS.md` ให้ตรงกับโค้ดจริงใน `lib/` ตรวจคำที่ต้องสะกดตรงตามโจทย์ และตรวจสอบภาพหน้าจอทั้ง 4 รูป (`s1_empty.png`–`s4_done.png`)
