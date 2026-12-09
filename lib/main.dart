import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'score_screen.dart';

void main() => runApp(const RocfApp());

class RocfApp extends StatelessWidget {
  const RocfApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ROCF 수기 채점',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F6E56))),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F6E56), brightness: Brightness.dark),
        ),
        home: HomeScreen(),
      );
}

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final picker = ImagePicker();

  /// src가 null이면 사진 없이 채점 화면으로 이동
  Future<void> _go(BuildContext context, ImageSource? src) async {
    Uint8List? bytes;
    if (src != null) {
      final f = await picker.pickImage(source: src, maxWidth: 2000, maxHeight: 2000, imageQuality: 85);
      if (f == null) return;
      bytes = await f.readAsBytes();
    }
    if (!context.mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => ScoreScreen(photo: bytes)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('ROCF 수기 채점')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(
          'Rey 복합도형검사 Taylor 방식 18개 단위를 검사자가 직접 채점하고, 점수 합산은 앱이 해 줍니다.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: FilledButton.icon(onPressed: () => _go(context, ImageSource.camera), icon: const Icon(Icons.photo_camera), label: const Text('촬영'))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton.tonalIcon(onPressed: () => _go(context, ImageSource.gallery), icon: const Icon(Icons.photo_library), label: const Text('사진 선택'))),
        ]),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => _go(context, null), child: const Text('사진 없이 채점'))),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '이 앱은 인터넷 권한이 없고 사진과 점수를 저장하거나 전송하지 않습니다. '
              '앱을 닫으면 입력한 내용이 사라지니, 채점 후 "결과 복사"로 메모장 등에 옮겨 두세요.',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ),
        ),
      ]),
    );
  }
}
