import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

// PERSONALIZE AQUI
const nomeDela = 'Larianna';
const seuNome = 'Igor';
const saudacao =
    'Olá Larianna, sou seu presente de Igor, especialmente para você!';
const recados = [
  'Pediram pra eu avisar: você é a pessoa favorita de alguém.',
  'Já bebeu água hoje? Eu me preocupo com você.',
  'Seu sorriso deixa meu pelo todo arrepiado.',
  'Se o dia foi difícil, fica um pouquinho aqui comigo.',
  '$seuNome tem muita sorte. Eu também!',
];

// Cada frase toca o áudio gravado (assets/audios/N.mp3)
const audios = {
  saudacao: 1,
  'Te amo muito, Tetê!': 2,
  'Tetê, você é o meu amor todinho.': 3,
  'Te amo daqui até a lua, Tetê, ida e volta.': 4,
  'O Igor te ama muito, Tetê. E eu também!': 5,
  'Pediram pra eu avisar: você é a pessoa favorita de alguém.': 6,
  'Já bebeu água hoje? Eu me preocupo com você.': 7,
  'Seu sorriso deixa meu pelo todo arrepiado.': 8,
  'Se o dia foi difícil, fica um pouquinho aqui comigo.': 9,
  'Igor tem muita sorte. Eu também!': 10,
  'Hmm, cafuné é tão bom!': 11,
  'Hihi! Na barriga faz cócegas!': 12,
  'Que carinho gostoso, Tetê.': 13,
  'Abraço bem apertado, Larianna!': 14,
  'Nhac! Obrigado, que delícia!': 15,
  'Smack! Um beijinho pra Tetê.': 16,
  'Dança comigo, Tetê!': 17,
  'Também tô com saudade. Manda um oi pro Igor!': 18,
  'Boa noite… sonha comigo. Zzz': 19,
};

void main() => runApp(const MaterialApp(
      title: 'Meu Ursinho',
      debugShowCheckedModeBanner: false,
      home: Casa(),
    ));

enum Humor { normal, feliz, comendo, dormindo, apaixonado, dancando }

class Casa extends StatefulWidget {
  const Casa({super.key});
  @override
  State<Casa> createState() => _CasaState();
}

class _CasaState extends State<Casa> with SingleTickerProviderStateMixin {
  late final AnimationController pulo = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500));
  Humor humor = Humor.normal;
  String fala = saudacao;
  final voz = AudioPlayer();
  bool piscando = false;
  int recado = 0;
  Timer? volta, piscar;

  @override
  void initState() {
    super.initState();
    tocar(saudacao);
    piscar = Timer.periodic(const Duration(seconds: 4), (_) async {
      setState(() => piscando = true);
      await Future.delayed(const Duration(milliseconds: 150));
      if (mounted) setState(() => piscando = false);
    });
  }

  Future<void> tocar(String texto) async {
    final n = audios[texto];
    if (n == null) return;
    await voz.stop();
    await voz.play(AssetSource('audios/$n.mp3'));
  }

  @override
  void dispose() {
    voz.dispose();
    volta?.cancel();
    piscar?.cancel();
    pulo.dispose();
    super.dispose();
  }

  void reagir(Humor h, String texto) {
    HapticFeedback.mediumImpact();
    volta?.cancel();
    setState(() {
      humor = h;
      fala = texto;
    });
    pulo.forward(from: 0);
    tocar(texto);
    if (h != Humor.dormindo) {
      volta = Timer(const Duration(seconds: 3),
          () => setState(() => humor = Humor.normal));
    }
  }

  int amor = 0;
  static const declaracoes = [
    'Te amo muito, Tetê!',
    'Tetê, você é o meu amor todinho.',
    'Te amo daqui até a lua, Tetê, ida e volta.',
    'O Igor te ama muito, Tetê. E eu também!',
  ];

  Widget botao(String emoji, String nome, VoidCallback acao) => FilledButton(
        onPressed: acao,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFFD9E0),
          foregroundColor: const Color(0xFF3B2F5C),
        ),
        child: Text('$emoji $nome'),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A3F75),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(fala,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 19, color: Color(0xFF3B2F5C))),
            ),
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: pulo,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, -30 * sin(pulo.value * pi)),
                    child: Transform.rotate(
                      angle: humor == Humor.dancando
                          ? 0.2 * sin(pulo.value * 4 * pi)
                          : 0,
                      child: child,
                    ),
                  ),
                  child: FittedBox(
                    child: GestureDetector(
                      onTapUp: (d) => d.localPosition.dy < 190
                          ? reagir(Humor.feliz, 'Hmm, cafuné é tão bom!')
                          : reagir(Humor.feliz, 'Hihi! Na barriga faz cócegas!'),
                      onLongPress: () => reagir(
                          Humor.apaixonado, 'Que carinho gostoso, Tetê.'),
                      child: CustomPaint(
                        size: const Size(300, 340),
                        painter: Urso(humor, piscando),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                botao('🤗', 'Abraço',
                    () => reagir(Humor.feliz, 'Abraço bem apertado, $nomeDela!')),
                botao('🍯', 'Dar mel',
                    () => reagir(Humor.comendo, 'Nhac! Obrigado, que delícia!')),
                botao('💌', 'Recadinho', () {
                  reagir(Humor.feliz, recados[recado]);
                  recado = (recado + 1) % recados.length;
                }),
                botao('❤️', 'Te amo', () {
                  reagir(Humor.apaixonado, declaracoes[amor]);
                  amor = (amor + 1) % declaracoes.length;
                }),
                botao('😘', 'Beijinho',
                    () => reagir(Humor.apaixonado, 'Smack! Um beijinho pra Tetê.')),
                botao('💃', 'Dançar',
                    () => reagir(Humor.dancando, 'Dança comigo, Tetê!')),
                botao('🥺', 'Saudade', () => reagir(Humor.apaixonado,
                    'Também tô com saudade. Manda um oi pro Igor!')),
                botao('🌙', 'Dormir',
                    () => reagir(Humor.dormindo, 'Boa noite… sonha comigo. Zzz')),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

class Urso extends CustomPainter {
  Urso(this.humor, this.piscando);
  final Humor humor;
  final bool piscando;

  @override
  void paint(Canvas c, Size s) {
    final pelo = Paint()..color = const Color(0xFFC98A52);
    final claro = Paint()..color = const Color(0xFFF4D3A8);
    final escuro = Paint()..color = const Color(0xFF3A241C);
    final rosa = Paint()..color = const Color(0x99FF7F96);
    final traco = Paint()
      ..color = escuro.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    void oval(double x, double y, double w, double h, Paint p) {
      final area = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      if (p != pelo && p != claro) {
        c.drawOval(area, p);
        return;
      }
      c.drawOval(
          area,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.3, -0.4),
              radius: 0.8,
              colors: [Color.lerp(p.color, Colors.white, 0.25)!, p.color,
                Color.lerp(p.color, Colors.black, 0.2)!],
            ).createShader(area));
      // fios de pelo na borda
      final fio = Paint()
        ..color = p.color
        ..strokeWidth = 1.5;
      for (var i = 0; i < 120; i++) {
        final a = i * 2 * pi / 120;
        final borda = Offset(x + cos(a) * w / 2, y + sin(a) * h / 2);
        c.drawLine(borda,
            borda + Offset(cos(a + 0.5), sin(a + 0.5)) * (3.0 + i % 3 * 2), fio);
      }
    }

    void bola(double x, double y, double r, Paint p) => oval(x, y, r * 2, r * 2, p);

    // corpo, patas e orelhas
    oval(150, 250, 170, 160, pelo);
    oval(150, 262, 105, 105, claro);
    for (final x in [85.0, 215.0]) {
      oval(x, 315, 75, 50, pelo);
      oval(x, 318, 40, 28, claro);
    }
    final abrindo = humor == Humor.feliz ? -30.0 : 0.0;
    oval(62, 230 + abrindo, 48, 90, pelo);
    oval(238, 230 + abrindo, 48, 90, pelo);
    for (final x in [75.0, 225.0]) {
      bola(x, 50, 34, pelo);
      bola(x, 50, 18, claro);
    }

    // cabeça
    bola(150, 118, 98, pelo);
    oval(150, 152, 90, 66, claro);
    oval(150, 137, 32, 22, escuro);
    oval(88, 145, 30, 18, rosa);
    oval(212, 145, 30, 18, rosa);

    // olhos
    for (final x in [112.0, 188.0]) {
      if (humor == Humor.dormindo || piscando) {
        c.drawLine(Offset(x - 12, 108), Offset(x + 12, 108), traco);
      } else if (humor == Humor.feliz) {
        c.drawArc(Rect.fromCircle(center: Offset(x, 112), radius: 12), pi, pi,
            false, traco);
      } else {
        // olhos grandes e brilhantes
        final branco = Paint()..color = Colors.white;
        oval(x, 108, 32, 36, escuro);
        bola(x + 6, 100, 6, branco);
        bola(x - 6, 117, 3, branco);
      }
    }

    bola(143, 132, 4, Paint()..color = Colors.white70);
    // lacinho
    final laco = Paint()..color = const Color(0xFFE8486B);
    for (final d in [-1.0, 1.0]) {
      c.drawPath(
          Path()
            ..moveTo(150, 212)
            ..lineTo(150 + 38 * d, 194)
            ..lineTo(150 + 38 * d, 230)
            ..close(),
          laco);
    }
    bola(150, 212, 10, laco);
    // corações
    if (humor == Humor.apaixonado) {
      for (final o in const [Offset(35, 90), Offset(265, 70), Offset(270, 160)]) {
        c.drawPath(
            Path()
              ..moveTo(o.dx, o.dy + 16)
              ..cubicTo(o.dx - 30, o.dy - 6, o.dx - 10, o.dy - 24, o.dx, o.dy - 8)
              ..cubicTo(o.dx + 10, o.dy - 24, o.dx + 30, o.dy - 6, o.dx, o.dy + 16),
            laco);
      }
    }

    // boca
    if (humor == Humor.comendo) {
      oval(150, 167, 26, 22, escuro);
    } else {
      c.drawArc(
          Rect.fromCircle(center: const Offset(150, 156), radius: 18),
          0.4, pi - 0.8, false, traco);
    }
  }

  @override
  bool shouldRepaint(Urso old) =>
      old.humor != humor || old.piscando != piscando;
}
