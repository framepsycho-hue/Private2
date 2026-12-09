import 'package:flutter/material.dart';

const accLabel = {'correct': '정확', 'distorted': '왜곡', 'absent': '없음'};
const plLabel = {'proper': '적절', 'poor': '부적절'};

String fmt(num n) {
  final v = (n * 10).round() / 10;
  return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

/// Taylor 방식 환산표: 정확+적절 2, 정확+부적절 1, 왜곡+적절 1, 왜곡+부적절 0.5, 없음 0
double unitScore(String acc, String? pl) {
  if (acc == 'absent') return 0;
  switch ('$acc,$pl') {
    case 'correct,proper':
      return 2;
    case 'correct,poor':
      return 1;
    case 'distorted,proper':
      return 1;
    case 'distorted,poor':
      return 0.5;
  }
  return 0;
}

class UnitInfo {
  const UnitInfo(this.name, this.rubric, this.color);
  final String name;
  final String rubric;
  final Color color;
}

// 번호 순서(1~18)와 색은 채점용 번호/색상 도형 기준
const units = <UnitInfo>[
  UnitInfo('왼쪽 바깥 십자', '직사각형 바깥 왼쪽 위의 십자와, 직사각형 왼쪽 변으로 이어지는 짧은 수평 연결선', Color(0xFFE3B01E)),
  UnitInfo('큰 직사각형', '네 변이 닫힌 큰 직사각형. 가로가 세로보다 긺', Color(0xFF17877A)),
  UnitInfo('대각선 십자', '직사각형의 네 모서리를 잇는 두 대각선(X)', Color(0xFF3B5BA5)),
  UnitInfo('수평 중앙선', '직사각형을 좌우로 가로지르는 수평 중앙선', Color(0xFFBFC3EE)),
  UnitInfo('수직 중앙선', '직사각형을 상하로 가로지르는 수직 중앙선', Color(0xFFFFB3C7)),
  UnitInfo('왼쪽 작은 직사각형', '직사각형 안 왼쪽의 작은 직사각형과 그 안의 X(대각선 2개)', Color(0xFFE21F1F)),
  UnitInfo('6번 위 짧은 선분', '6번 직사각형 바로 위의 짧은 수평 선분', Color(0xFF808080)),
  UnitInfo('평행선 4개', '직사각형 안 왼쪽 위의 평행한 수평선 4개. 개수가 정확해야 함', Color(0xFFE21F1F)),
  UnitInfo('위쪽 삼각형', '직사각형 위쪽 오른쪽 모서리 위의 삼각형(수직선 + 빗변)', Color(0xFFE3B01E)),
  UnitInfo('작은 수직선', '직사각형 안 오른쪽 위 영역의 짧은 수직선', Color(0xFFE21F1F)),
  UnitInfo('원과 점 3개', '오른쪽 위 영역의 원과 그 안의 점 3개. 점 개수가 정확해야 함', Color(0xFFE21F1F)),
  UnitInfo('평행선 5개', '오른쪽 아래 영역에서 대각선과 교차하는 평행선 5개. 개수가 정확해야 함', Color(0xFFE21F1F)),
  UnitInfo('오른쪽 삼각형 두 변', '직사각형 오른쪽에 붙은 삼각형의 위·아래 두 변이 꼭짓점에서 만남', Color(0xFF9B59B6)),
  UnitInfo('마름모', '삼각형 꼭짓점에 붙은 마름모', Color(0xFFE3B01E)),
  UnitInfo('삼각형 안 수직선', '오른쪽 삼각형 안의 수직선. 직사각형 오른쪽 변과 평행', Color(0xFF1A1A1A)),
  UnitInfo('삼각형 안 수평선', '오른쪽 삼각형 안의 수평선. 수평 중앙선의 연장', Color(0xFFB5D61A)),
  UnitInfo('아래 십자', '직사각형 아래로 내려오는 수직선, 오른쪽으로 이어지는 수평선, 끝의 작은 십자', Color(0xFF8B1A24)),
  UnitInfo('왼쪽 아래 사각형', '직사각형 왼쪽 아래에 붙은 사각형과 그 안의 대각선', Color(0xFFE3B01E)),
];

/// 표준 도형을 그리고, 선택한 단위만 진하게 표시한다 (좌표계 890x690)
class FigurePainter extends CustomPainter {
  FigurePainter(this.selected);
  final int selected; // 1~18

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 890 < size.height / 690 ? size.width / 890 : size.height / 690;
    canvas.save();
    canvas.scale(s);
    canvas.translate(-20, 0);
    for (var n = 1; n <= 18; n++) {
      if (n != selected) _unit(canvas, n);
    }
    _unit(canvas, selected); // 선택한 단위를 맨 위에
    canvas.restore();
  }

  void _unit(Canvas c, int n) {
    final op = n == selected ? 1.0 : 0.18;
    Paint pt(Color col) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = col.withOpacity(op);
    final p = pt(units[n - 1].color);
    void l(double a, double b, double x, double y) => c.drawLine(Offset(a, b), Offset(x, y), p);

    switch (n) {
      case 1:
        l(68, 35, 68, 355);
        l(35, 73, 97, 73);
        l(68, 195, 108, 195);
        break;
      case 2:
        c.drawRect(Rect.fromLTWH(110, 150, 550, 375), p);
        break;
      case 3:
        l(110, 150, 660, 525);
        l(660, 150, 110, 525);
        break;
      case 4:
        l(114, 342, 656, 342);
        break;
      case 5:
        l(383, 153, 383, 524);
        break;
      case 6:
        c.drawRect(Rect.fromLTWH(117, 245, 130, 186), p);
        l(117, 245, 247, 431);
        l(247, 245, 117, 431);
        break;
      case 7:
        l(115, 235, 228, 235);
        break;
      case 8:
        l(166, 188, 380, 188);
        l(224, 228, 380, 228);
        l(281, 267, 380, 267);
        l(341, 308, 380, 308);
        break;
      case 9:
        c.drawPath(Path()..moveTo(382, 150)..lineTo(382, 12)..lineTo(660, 150), p);
        break;
      case 10:
        l(457, 155, 457, 285);
        break;
      case 11:
        {
          c.drawCircle(const Offset(575, 287), 52, p);
          final f = Paint()..color = p.color;
          for (final o in const [Offset(553, 273), Offset(598, 273), Offset(576, 299)]) {
            c.drawCircle(o, 6, f);
          }
          break;
        }
      case 12:
        l(430, 414, 474, 364);
        l(468, 440, 512, 390);
        l(503, 467, 548, 410);
        l(537, 490, 580, 434);
        l(572, 512, 616, 458);
        break;
      case 13:
        c.drawLine(const Offset(660, 150), const Offset(858, 342), pt(const Color(0xFF9B59B6)));
        c.drawLine(const Offset(660, 525), const Offset(858, 342), pt(const Color(0xFFF2BE1A)));
        break;
      case 14:
        c.drawPath(Path()..moveTo(850, 378)..lineTo(893, 418)..lineTo(866, 475)..lineTo(825, 418)..close(), p);
        break;
      case 15:
        l(725, 215, 725, 460);
        break;
      case 16:
        l(660, 342, 858, 342);
        break;
      case 17:
        l(383, 525, 383, 603);
        l(250, 603, 590, 603);
        l(556, 575, 556, 640);
        break;
      case 18:
        c.drawPath(Path()..moveTo(250, 530)..lineTo(250, 678)..lineTo(110, 678)..lineTo(110, 530), p);
        l(110, 530, 250, 672);
        break;
    }
  }

  @override
  bool shouldRepaint(FigurePainter old) => old.selected != selected;
}
