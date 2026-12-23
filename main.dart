import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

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
const declaracoes = [
  'Te amo muito, Tetê!',
  'Tetê, você é o meu amor todinho.',
  'Te amo daqui até a lua, Tetê, ida e volta.',
  'O Igor te ama muito, Tetê. E eu também!',
];
const presentes = [
  'Tcharam! Um vale-abraço de urso, válido pra sempre!',
  'Um vale-cafuné sem data de validade, só pra Tetê.',
  'Um vale-sorvete! É só avisar o Igor.',
  'Um vale-filme debaixo do cobertor. Eu levo a pipoca!',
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
      'Hmm? Acordei! Bom te ver, Tetê!': 20,
  'Cadê a Tetê? Não tô vendo ninguém...': 21,
  'Achei! Te vi, Tetê!': 22,
  'Wheee! Olha eu rodando!': 23,
  'Fecha os olhos e faz um pedido, Tetê. Eu já fiz o meu: ficar com você.': 24,
  'Pega os corações, Tetê! Você tem 15 segundos!': 25,
  'Tcharam! Um vale-abraço de urso, válido pra sempre!': 26,
  'Um vale-cafuné sem data de validade, só pra Tetê.': 27,
  'Um vale-sorvete! É só avisar o Igor.': 28,
  'Um vale-filme debaixo do cobertor. Eu levo a pipoca!': 29,
};

void main() => runApp(const MaterialApp(
      title: 'Ursinho da Larianna',
      debugShowCheckedModeBanner: false,
      home: Casa(),
    ));

enum Humor { normal, feliz, comendo, dormindo, apaixonado, dancando, cocegas, escondido }

class P {
  P(this.c, this.x, this.y, this.vx, this.vy, this.vida,
      {this.g = -30, this.size = 28, this.jogo = false});
  String c;
  double x, y, vx, vy, vida, g, size;
  bool jogo;
  double idade = 0;
}

class Casa extends StatefulWidget {
  const Casa({super.key});
  @override
  State<Casa> createState() => _CasaState();
}

class _CasaState extends State<Casa> with SingleTickerProviderStateMixin {
  late final Ticker ticker;
  final voz = AudioPlayer();
  final rnd = Random();
  final ps = <P>[];
  Duration ultimo = Duration.zero;
  Size area = Size.zero;
  Humor humor = Humor.normal;
  String fala = saudacao;
  double t = 0, piscar = 0, proxPiscada = 3, acao = 0, giro = 0;
  Offset olhar = Offset.zero, alvoOlhar = Offset.zero;
  bool jogando = false;
  double tempoJogo = 0, proxCoracao = 0;
  int pontos = 0, recado = 0, amor = 0;

  @override
  void initState() {
    super.initState();
    tocar(saudacao);
    ticker = createTicker(tick)..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    voz.dispose();
    super.dispose();
  }

  Rect get urso {
    final livre = area.height - 135 - 190;
    final w = max(120.0, min(min(area.width * 0.8, livre * 300 / 340), 340.0));
    final h = w * 340 / 300;
    return Rect.fromLTWH((area.width - w) / 2, 135 + (livre - h) / 2, w, h);
  }

  Future<void> tocar(String texto, {String? audio}) async {
    final n = audios[audio ?? texto];
    await voz.stop();
    if (n != null) await voz.play(AssetSource('audios/$n.mp3'));
  }

  void jorrar(String ch, int n,
      {Offset? de, double g = -30, double vel = 130, double vida = 2.2, double size = 26}) {
    final o = de ?? urso.center.translate(0, -urso.height * 0.2);
    for (var i = 0; i < n; i++) {
      final a = rnd.nextDouble() * 2 * pi;
      final v = vel * (0.35 + rnd.nextDouble() * 0.65);
      ps.add(P(ch, o.dx, o.dy, cos(a) * v, sin(a) * v - 50, vida,
          g: g, size: size + rnd.nextInt(12)));
    }
  }

  void reagir(Humor h, String texto, {double dur = 3, String? audio}) {
    HapticFeedback.mediumImpact();
    setState(() {
      humor = h;
      fala = texto;
      acao = dur;
    });
    tocar(texto, audio: audio);
    if (h == Humor.apaixonado) jorrar('❤️', 16);
    if (h == Humor.feliz) jorrar('✨', 8, vida: 1.5);
    if (h == Humor.comendo) jorrar('🍯', 4, vel: 70);
    if (h == Humor.dancando) jorrar('🎵', 6);
  }

  void tick(Duration d) {
    final dt = min((d - ultimo).inMicroseconds / 1e6, 0.05);
    ultimo = d;
    t += dt;
    proxPiscada -= dt;
    if (proxPiscada <= 0) {
      piscar = 0.16;
      proxPiscada = 2.5 + rnd.nextDouble() * 3;
    }
    if (piscar > 0) piscar -= dt;
    olhar = Offset.lerp(olhar, alvoOlhar, min(1.0, dt * 8))!;
    alvoOlhar = Offset.lerp(alvoOlhar, Offset.zero, min(1.0, dt * 0.6))!;
    if (giro > 0) giro = max(0.0, giro - dt * 7);
    if (area != Size.zero) {
      if (humor == Humor.dormindo && rnd.nextDouble() < dt * 0.9) {
        ps.add(P('Z', urso.center.dx + urso.width * 0.28, urso.top + urso.height * 0.25,
            14, -38, 2.6, g: 0, size: 20 + rnd.nextInt(14).toDouble()));
      }
      if (humor == Humor.dancando && rnd.nextDouble() < dt * 3.5) {
        ps.add(P(rnd.nextBool() ? '♪' : '♫', urso.center.dx + (rnd.nextDouble() - 0.5) * urso.width,
            urso.top + urso.height * 0.2, (rnd.nextDouble() - 0.5) * 40, -60, 2, g: 0, size: 30));
      }
      if (jogando) {
        tempoJogo -= dt;
        proxCoracao -= dt;
        if (proxCoracao <= 0) {
          proxCoracao = 0.55;
          ps.add(P('❤️', 30 + rnd.nextDouble() * (area.width - 60), -20, 0,
              130 + rnd.nextDouble() * 90, 99, g: 0, size: 46, jogo: true));
        }
        if (tempoJogo <= 0) {
          jogando = false;
          ps.removeWhere((p) => p.jogo);
          reagir(Humor.apaixonado, 'Você pegou $pontos corações! Te amo muito, Tetê!',
              audio: 'Te amo muito, Tetê!');
        }
      }
      for (final p in ps) {
        p.idade += dt;
        p.vy += p.g * dt;
        p.x += p.vx * dt;
        p.y += p.vy * dt;
      }
      ps.removeWhere((p) => p.idade > p.vida || p.y > area.height + 60);
    }
    if (acao > 0) {
      acao -= dt;
      if (acao <= 0) {
        if (humor == Humor.escondido) {
          reagir(Humor.feliz, 'Achei! Te vi, Tetê!', dur: 2.5);
        } else {
          humor = Humor.normal;
        }
      }
    }
    setState(() {});
  }

  Offset olharPara(Offset p) => Offset(
      ((p.dx - urso.center.dx) / (urso.width / 2)).clamp(-1.0, 1.0).toDouble(),
      ((p.dy - urso.center.dy) / (urso.height / 2)).clamp(-1.0, 1.0).toDouble());

  void toque(Offset p) {
    if (jogando) {
      final i = ps.indexWhere((q) => q.jogo && (Offset(q.x, q.y) - p).distance < 42);
      if (i >= 0) {
        HapticFeedback.lightImpact();
        jorrar('✨', 5, de: Offset(ps[i].x, ps[i].y), vel: 90, vida: 0.8, size: 20);
        ps.removeAt(i);
        pontos++;
        return;
      }
    }
    if (!urso.contains(p)) return;
    alvoOlhar = olharPara(p);
    if (humor == Humor.dormindo) {
      reagir(Humor.feliz, 'Hmm? Acordei! Bom te ver, Tetê!');
      return;
    }
    final y = (p.dy - urso.top) / urso.height;
    if (y < 0.56) {
      reagir(Humor.feliz, 'Hmm, cafuné é tão bom!', dur: 2.5);
    } else {
      reagir(Humor.cocegas, 'Hihi! Na barriga faz cócegas!', dur: 1.8);
    }
  }

  void carinho(Offset p, bool inicio) {
    if (jogando || !urso.contains(p)) return;
    alvoOlhar = olharPara(p);
    if (inicio && humor != Humor.dormindo) {
      reagir(Humor.feliz, 'Que carinho gostoso, Tetê.', dur: 2);
    } else if (rnd.nextDouble() < 0.2) {
      jorrar('❤️', 1, de: p, vel: 40, size: 22);
    }
  }

  void presente() {
    reagir(Humor.feliz, presentes[rnd.nextInt(presentes.length)], dur: 4);
    for (final e in ['🎉', '🎊', '✨', '⭐']) {
      jorrar(e, 10, g: 280, vel: 260, vida: 3);
    }
  }

  void desejo() {
    reagir(Humor.apaixonado,
        'Fecha os olhos e faz um pedido, Tetê. Eu já fiz o meu: ficar com você.',
        dur: 5);
    ps.add(P('🌠', -20, 60, 420, 140, 2.2, g: 0, size: 44));
  }

  void jogo() {
    setState(() {
      jogando = true;
      tempoJogo = 15;
      pontos = 0;
      proxCoracao = 0;
      humor = Humor.feliz;
      acao = 15;
      fala = 'Pega os corações, Tetê! Você tem 15 segundos!';
    });
    tocar(fala);
  }

  Widget b(String e, String n, VoidCallback f) => FilledButton(
        onPressed: f,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFFD9E0),
          foregroundColor: const Color(0xFF3B2F5C),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        child: Text('$e $n'),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF241C4A),
      body: SafeArea(
        child: LayoutBuilder(builder: (ctx, bc) {
          area = bc.biggest;
          final ur = urso;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => toque(d.localPosition),
            onPanStart: (d) => carinho(d.localPosition, true),
            onPanUpdate: (d) => carinho(d.localPosition, false),
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: Cenario(t, ur.bottom))),
              Positioned.fromRect(
                  rect: ur,
                  child: CustomPaint(painter: Urso(humor, t, piscar, olhar, giro))),
              Positioned.fill(
                  child: IgnorePointer(child: CustomPaint(painter: Particulas(ps)))),
              Positioned(
                left: 16,
                right: 16,
                top: 12,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    key: ValueKey(fala),
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                    ),
                    child: Text(fala,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18, height: 1.25, color: Color(0xFF3B2F5C))),
                  ),
                ),
              ),
              if (jogando)
                Positioned(
                  right: 18,
                  top: 112,
                  child: Text('⏱ ${tempoJogo.ceil()}s   ❤️ $pontos',
                      style: const TextStyle(
                          fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    b('🤗', 'Abraço', () => reagir(Humor.feliz, 'Abraço bem apertado, $nomeDela!')),
                    b('🍯', 'Dar mel', () => reagir(Humor.comendo, 'Nhac! Obrigado, que delícia!')),
                    b('💌', 'Recadinho', () {
                      reagir(Humor.feliz, recados[recado]);
                      recado = (recado + 1) % recados.length;
                    }),
                    b('❤️', 'Te amo', () {
                      reagir(Humor.apaixonado, declaracoes[amor]);
                      amor = (amor + 1) % declaracoes.length;
                    }),
                    b('😘', 'Beijinho', () => reagir(Humor.apaixonado, 'Smack! Um beijinho pra Tetê.')),
                    b('💃', 'Dançar', () => reagir(Humor.dancando, 'Dança comigo, Tetê!', dur: 6)),
                    b('🥺', 'Saudade',
                        () => reagir(Humor.apaixonado, 'Também tô com saudade. Manda um oi pro Igor!')),
                    b('🎁', 'Presente', presente),
                    b('🙈', 'Esconde',
                        () => reagir(Humor.escondido, 'Cadê a Tetê? Não tô vendo ninguém...', dur: 2.6)),
                    b('🌀', 'Girar', () {
                      reagir(Humor.feliz, 'Wheee! Olha eu rodando!', dur: 2);
                      giro = 2 * pi;
                    }),
                    b('⭐', 'Desejo', desejo),
                    b('🎮', 'Jogo', jogo),
                    b('🌙', 'Dormir',
                        () => reagir(Humor.dormindo, 'Boa noite… sonha comigo. Zzz', dur: 1e9)),
                  ],
                ),
              ),
            ]),
          );
        }),
      ),
    );
  }
}

class Cenario extends CustomPainter {
  Cenario(this.t, this.chaoY);
  final double t, chaoY;
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF241C4A), Color(0xFF5B3F8C), Color(0xFFD9708F)],
          ).createShader(r));
    final rd = Random(5);
    for (var i = 0; i < 45; i++) {
      final x = rd.nextDouble() * s.width, y = rd.nextDouble() * s.height * 0.6;
      final a = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 2 + i));
      c.drawCircle(Offset(x, y), 0.8 + rd.nextDouble() * 1.6,
          Paint()..color = Colors.white.withOpacity(a));
    }
    c.drawOval(Rect.fromLTWH(-s.width * 0.3, chaoY - 34, s.width * 1.6, 420),
        Paint()..color = const Color(0xFF3A2A66));
    c.drawOval(Rect.fromLTWH(-s.width * 0.3, chaoY - 34, s.width * 1.6, 420),
        Paint()
          ..color = const Color(0x33FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(Cenario o) => true;
}

class Particulas extends CustomPainter {
  Particulas(this.ps);
  final List<P> ps;
  @override
  void paint(Canvas c, Size s) {
    for (final p in ps) {
      final a = 1 - p.idade / p.vida;
      final op = p.jogo ? 1.0 : min(1.0, max(0.0, a) * 3);
      final tp = TextPainter(
        text: TextSpan(
            text: p.c,
            style: TextStyle(fontSize: p.size, color: Colors.white.withOpacity(op))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, Offset(p.x - tp.width / 2, p.y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(Particulas o) => true;
}

class Urso extends CustomPainter {
  Urso(this.h, this.t, this.piscar, this.olhar, this.giro);
  final Humor h;
  final double t, piscar, giro;
  final Offset olhar;

  static const pelo = Color(0xFFC98A52);
  static const claro = Color(0xFFF4D3A8);
  static const escuro = Color(0xFF3A241C);

  Paint grad(Rect r, Color cor) => Paint()
    ..shader = RadialGradient(
      center: const Alignment(-0.35, -0.45),
      radius: 0.95,
      colors: [Color.lerp(cor, Colors.white, 0.28)!, cor, Color.lerp(cor, Colors.black, 0.32)!],
      stops: const [0, 0.6, 1],
    ).createShader(r);

  void bola(Canvas c, double x, double y, double w, double hh, Color cor,
      {int fios = 0, int seed = 1}) {
    final r = Rect.fromCenter(center: Offset(x, y), width: w, height: hh);
    c.drawOval(r, grad(r, cor));
    if (fios > 0) {
      final rd = Random(seed);
      final p = Paint()
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < fios; i++) {
        final a = rd.nextDouble() * 2 * pi;
        final k = 0.55 + rd.nextDouble() * 0.45;
        final b = Offset(x + cos(a) * w / 2 * k, y + sin(a) * hh / 2 * k);
        final d = Offset(cos(a + 0.4), sin(a + 0.4)) * (3 + rd.nextDouble() * 5);
        p.color = Color.lerp(cor, rd.nextBool() ? Colors.black : Colors.white,
                0.14 + rd.nextDouble() * 0.12)!
            .withOpacity(0.55);
        c.drawLine(b, b + d, p);
      }
    }
  }

  Path coracao(Offset o, double r) => Path()
    ..moveTo(o.dx, o.dy + r)
    ..cubicTo(o.dx - r * 1.9, o.dy - r * 0.2, o.dx - r * 0.8, o.dy - r * 1.6, o.dx, o.dy - r * 0.5)
    ..cubicTo(o.dx + r * 0.8, o.dy - r * 1.6, o.dx + r * 1.9, o.dy - r * 0.2, o.dx, o.dy + r);

  void braco(Canvas c, double lado, double ang) {
    c.save();
    c.translate(150 + lado * 80, 212);
    c.rotate(-lado * ang);
    bola(c, 0, 36, 46, 92, pelo, fios: 40, seed: 20 + lado.toInt());
    bola(c, 0, 72, 26, 20, claro);
    c.restore();
  }

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 300);
    final branco = Paint()..color = Colors.white;
    final tr = Paint()
      ..color = escuro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    // sombra no chão
    c.drawOval(Rect.fromCenter(center: const Offset(150, 336), width: 200, height: 22),
        Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    // movimento do corpo todo
    c.save();
    c.translate(150, 335);
    var pulo = 0.0;
    if (h == Humor.dancando) {
      c.rotate(0.14 * sin(t * 9));
      pulo = -8 * sin(t * 9).abs();
    }
    if (h == Humor.cocegas) c.rotate(0.05 * sin(t * 45));
    if (h == Humor.feliz || h == Humor.apaixonado) pulo = -4 * sin(t * 6).abs();
    c.translate(0, pulo);
    c.scale(cos(giro), 1 + 0.018 * sin(t * 2.2));
    c.translate(-150, -335);

    // corpo, barriga e pés
    bola(c, 150, 252, 176, 170, pelo, fios: 90, seed: 2);
    bola(c, 150, 266, 108, 112, claro, fios: 60, seed: 3);
    for (final x in [88.0, 212.0]) {
      bola(c, x, 318, 76, 52, pelo, fios: 30, seed: 4 + x.toInt());
      bola(c, x, 322, 42, 30, claro);
    }

    // braços
    var angE = 0.16 + 0.03 * sin(t * 1.6), angD = angE;
    if (h == Humor.feliz || h == Humor.apaixonado) angE = angD = 2.35 + 0.18 * sin(t * 9);
    if (h == Humor.dancando) {
      angE = 2.2 + 0.4 * sin(t * 9);
      angD = 2.2 + 0.4 * sin(t * 9 + pi);
    }
    if (h == Humor.cocegas) angE = angD = 0.9 + 0.3 * sin(t * 30);
    if (h == Humor.comendo) angE = angD = 1.3;
    if (h != Humor.escondido) {
      braco(c, -1, angE);
      braco(c, 1, angD);
    }

    // cabeça (acompanha o dedo)
    c.save();
    c.translate(150, 200);
    c.rotate(olhar.dx * 0.06);
    c.translate(-150 + olhar.dx * 3, -200 + olhar.dy * 2);

    final bal = 0.07 * sin(t * 1.7) + ((h == Humor.feliz || h == Humor.apaixonado) ? 0.1 * sin(t * 12) : 0);
    for (final lado in [-1.0, 1.0]) {
      c.save();
      c.translate(150 + lado * 75, 70);
      c.rotate(lado * bal);
      bola(c, 0, -18, 68, 68, pelo, fios: 30, seed: 40 + lado.toInt());
      bola(c, 0, -16, 38, 38, claro);
      c.restore();
    }
    bola(c, 150, 118, 196, 190, pelo, fios: 150, seed: 7);
    bola(c, 150, 154, 96, 70, claro, fios: 50, seed: 8);
    for (final x in [86.0, 214.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, 146), width: 36, height: 22),
          Paint()
            ..color = const Color(0xFFFF7F96).withOpacity(0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    }

    // olhos
    final fechado = h == Humor.dormindo || piscar > 0;
    final alegre = h == Humor.feliz || h == Humor.cocegas || h == Humor.dancando;
    for (final ex in [112.0, 188.0]) {
      final ox = olhar.dx * 4, oy = olhar.dy * 3;
      final sobrancelha = Paint()
        ..color = const Color(0xFF8A5530)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final alto = (h == Humor.apaixonado || h == Humor.escondido) ? 6.0 : 0.0;
      c.drawLine(Offset(ex - 14, 86 - alto), Offset(ex + 14, 84 - alto), sobrancelha);
      if (h == Humor.escondido) continue;
      if (fechado) {
        c.drawArc(Rect.fromCircle(center: Offset(ex, 104), radius: 12), 0.3, pi - 0.6, false, tr..strokeWidth = 5);
      } else if (alegre) {
        c.drawArc(Rect.fromCircle(center: Offset(ex, 114), radius: 12), pi, pi, false, tr..strokeWidth = 5);
      } else if (h == Humor.apaixonado) {
        c.drawPath(coracao(Offset(ex, 108), 13), Paint()..color = const Color(0xFFE8486B));
        c.drawCircle(Offset(ex - 5, 102), 3, branco);
      } else {
        final r = Rect.fromCenter(center: Offset(ex, 108), width: 34, height: 38);
        c.drawOval(
            r,
            Paint()
              ..shader = const RadialGradient(
                colors: [Color(0xFF7A4A2A), Color(0xFF2A1812), Color(0xFF120A07)],
                stops: [0, 0.55, 1],
              ).createShader(r));
        c.drawCircle(Offset(ex + ox * 0.6, 110 + oy * 0.6), 8.5, Paint()..color = Colors.black);
        c.drawCircle(Offset(ex + 7 + ox * 0.3, 99 + oy * 0.3), 6.5, branco);
        c.drawCircle(Offset(ex - 6 + ox * 0.3, 118 + oy * 0.3), 3, Paint()..color = Colors.white70);
      }
    }
    tr.strokeWidth = 3.6;

    // nariz e boca
    bola(c, 150, 136, 34, 24, escuro);
    c.drawOval(Rect.fromCenter(center: const Offset(143, 131), width: 12, height: 6),
        Paint()..color = Colors.white.withOpacity(0.55));
    c.drawLine(const Offset(150, 148), const Offset(150, 157), tr);
    final aberta = alegre || h == Humor.apaixonado;
    if (h == Humor.comendo) {
      final o = 6 + 7 * sin(t * 13).abs();
      c.drawOval(Rect.fromCenter(center: const Offset(150, 166), width: 22, height: o + 6),
          Paint()..color = const Color(0xFF4A1B1E));
    } else if (aberta) {
      final boca = Path()
        ..moveTo(131, 157)
        ..quadraticBezierTo(150, 190, 169, 157)
        ..quadraticBezierTo(150, 163, 131, 157);
      c.drawPath(boca, Paint()..color = const Color(0xFF4A1B1E));
      c.drawOval(Rect.fromCenter(center: const Offset(150, 171), width: 17, height: 9),
          Paint()..color = const Color(0xFFE8708A));
    } else {
      c.drawArc(Rect.fromCircle(center: const Offset(141, 155), radius: 10), 0.3, 2.5, false, tr);
      c.drawArc(Rect.fromCircle(center: const Offset(159, 155), radius: 10), 0.35, 2.5, false, tr);
    }
    c.restore();

    // lacinho
    final laco = Paint()..color = const Color(0xFFE8486B);
    for (final d in [-1.0, 1.0]) {
      c.drawPath(
          Path()
            ..moveTo(150, 214)
            ..lineTo(150 + 38 * d, 196)
            ..lineTo(150 + 38 * d, 232)
            ..close(),
          laco);
    }
    c.drawCircle(const Offset(150, 214), 10, laco);
    c.drawCircle(const Offset(146, 210), 3, Paint()..color = Colors.white.withOpacity(0.5));

    // mãos no rosto (esconde-esconde)
    if (h == Humor.escondido) {
      final bracoP = Paint()
        ..color = pelo
        ..strokeWidth = 38
        ..strokeCap = StrokeCap.round;
      c.drawLine(const Offset(72, 218), const Offset(114, 112), bracoP);
      c.drawLine(const Offset(228, 218), const Offset(186, 112), bracoP);
      for (final x in [114.0, 186.0]) {
        bola(c, x, 110, 62, 58, pelo, fios: 20, seed: x.toInt());
        bola(c, x, 122, 30, 20, claro);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Urso o) => true;
}
