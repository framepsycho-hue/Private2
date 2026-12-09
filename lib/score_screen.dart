import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'units.dart';

class ScoreScreen extends StatefulWidget {
  const ScoreScreen({super.key, this.photo});
  final Uint8List? photo; // 없으면 사진 없이 채점
  @override
  State<ScoreScreen> createState() => _ScoreScreenState();
}

class _ScoreScreenState extends State<ScoreScreen> {
  final acc = List<String?>.filled(18, null);
  final pl = List<String?>.filled(18, null);
  int cur = 0;

  bool done(int i) => acc[i] == 'absent' || (acc[i] != null && pl[i] != null);
  double score(int i) => done(i) ? unitScore(acc[i]!, pl[i]) : 0;
  double get total => List.generate(18, score).fold(0.0, (s, e) => s + e);
  int get doneCount => List.generate(18, done).where((e) => e).length;

  void _setAcc(Set<String> s) => setState(() {
        acc[cur] = s.isEmpty ? null : s.first;
        if (acc[cur] == null || acc[cur] == 'absent') pl[cur] = null;
      });

  void _setPl(Set<String> s) => setState(() => pl[cur] = s.isEmpty ? null : s.first);

  Future<void> _copy() async {
    final b = StringBuffer('ROCF 채점 결과 (검사자 수기 채점)\n총점: ${fmt(total)} / 36 (채점 완료 $doneCount/18)\n');
    for (var i = 0; i < 18; i++) {
      final result = done(i)
          ? '${accLabel[acc[i]]}${pl[i] == null ? '' : ' / ${plLabel[pl[i]]}'} → ${fmt(score(i))}점'
          : '미채점';
      b.writeln('${i + 1}. ${units[i].name}: $result');
    }
    await Clipboard.setData(ClipboardData(text: b.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('결과를 복사했습니다')));
    }
  }

  void _openPhoto() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(title: const Text('그림 사진 (두 손가락으로 확대)')),
            body: Center(child: InteractiveViewer(maxScale: 8, child: Image.memory(widget.photo!))),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final u = units[cur];
    final a = acc[cur];

    return Scaffold(
      appBar: AppBar(
        title: const Text('수기 채점'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: fmt(total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                TextSpan(text: ' / 36', style: TextStyle(color: cs.onSurfaceVariant)),
              ])),
            ),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        LinearProgressIndicator(value: doneCount / 18),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            doneCount == 18 ? '18개 단위를 모두 채점했습니다.' : '채점한 단위 $doneCount / 18 (미채점 단위는 0점으로 계산됩니다)',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (widget.photo != null) ...[
            Expanded(
              child: Column(children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _openPhoto,
                    child: AspectRatio(
                      aspectRatio: 890 / 690,
                      child: Container(color: Colors.black12, child: Image.memory(widget.photo!, fit: BoxFit.contain)),
                    ),
                  ),
                ),
                Text('피검자 그림 (탭하면 확대)', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
              ]),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: AspectRatio(
                  aspectRatio: 890 / 690,
                  child: Container(
                    color: Colors.white,
                    child: SizedBox.expand(child: CustomPaint(painter: FigurePainter(cur + 1))),
                  ),
                ),
              ),
              Text('표준 도형 (선택 단위 강조)', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        _chips(cs),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(color: u.color, shape: BoxShape.circle, border: Border.all(color: Colors.black38, width: 0.5)),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text('${cur + 1}. ${u.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 6),
              Text(u.rubric, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              const SizedBox(height: 12),
              Text('정확도', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  emptySelectionAllowed: true,
                  segments: const [
                    ButtonSegment(value: 'correct', label: Text('정확')),
                    ButtonSegment(value: 'distorted', label: Text('왜곡')),
                    ButtonSegment(value: 'absent', label: Text('없음')),
                  ],
                  selected: a == null ? <String>{} : {a},
                  onSelectionChanged: _setAcc,
                ),
              ),
              if (a != null && a != 'absent') ...[
                const SizedBox(height: 12),
                Text('위치', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    emptySelectionAllowed: true,
                    segments: const [
                      ButtonSegment(value: 'proper', label: Text('적절')),
                      ButtonSegment(value: 'poor', label: Text('부적절')),
                    ],
                    selected: pl[cur] == null ? <String>{} : {pl[cur]!},
                    onSelectionChanged: _setPl,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(children: [
                Text('단위 점수 ', style: TextStyle(color: cs.onSurfaceVariant)),
                if (done(cur)) ...[
                  Text(fmt(score(cur)), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  Text(' / 2', style: TextStyle(color: cs.onSurfaceVariant)),
                ] else
                  Text(a == null ? '정확도를 선택하세요' : '위치를 선택하세요', style: TextStyle(color: cs.onSurfaceVariant)),
              ]),
              const SizedBox(height: 8),
              Text(
                '정확+적절 2점 · 정확+부적절 1점 · 왜곡+적절 1점 · 왜곡+부적절 0.5점 · 없음 0점',
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 80),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => setState(() => cur = (cur + 17) % 18), child: const Text('이전'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: () => setState(() => cur = (cur + 1) % 18), child: const Text('다음'))),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: FilledButton(onPressed: _copy, child: const Text('결과 복사'))),
          ]),
        ),
      ),
    );
  }

  Widget _chips(ColorScheme cs) => GridView.count(
        crossAxisCount: 6,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1.15,
        children: [
          for (var i = 0; i < 18; i++)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => cur = i),
              child: Container(
                decoration: BoxDecoration(
                  // 완료: 연한 초록 / 정확도만 선택: 노랑 / 미채점: 기본
                  color: done(i)
                      ? cs.primaryContainer
                      : (acc[i] != null ? const Color(0xFFFFF3CD) : cs.surface),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: i == cur ? cs.primary : cs.outlineVariant, width: i == cur ? 2 : 0.5),
                ),
                child: Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 12, height: 12,
                      decoration: BoxDecoration(color: units[i].color, shape: BoxShape.circle, border: Border.all(color: Colors.black38, width: 0.5)),
                    ),
                    const SizedBox(width: 4),
                    Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface)),
                  ]),
                ),
              ),
            ),
        ],
      );
}
