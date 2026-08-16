import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class CelebrationConfetti extends StatefulWidget {
  final Widget child;
  
  const CelebrationConfetti({
    super.key,
    required this.child,
  });

  @override
  State<CelebrationConfetti> createState() => CelebrationConfettiState();
}

class CelebrationConfettiState extends State<CelebrationConfetti> {
  late ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void play() {
    _controller.play();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _controller,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
            ],
            createParticlePath: drawStar,
          ),
        ),
      ],
    );
  }

  Path drawStar(Size size) {
    // Basic star shape for confetti
    double vw = size.width / 2;
    double vh = size.height / 2;
    Path path = Path();
    path.moveTo(vw, 0);
    path.lineTo(vw + vh * 0.22, vh * 0.3);
    path.lineTo(vw + vh * 0.95, vh * 0.35);
    path.lineTo(vw + vh * 0.38, vh * 0.7);
    path.lineTo(vw + vh * 0.6, vh * 1.5);
    path.lineTo(vw, vh * 1.1);
    path.lineTo(vw - vh * 0.6, vh * 1.5);
    path.lineTo(vw - vh * 0.38, vh * 0.7);
    path.lineTo(vw - vh * 0.95, vh * 0.35);
    path.lineTo(vw - vh * 0.22, vh * 0.3);
    path.close();
    return path;
  }
}
