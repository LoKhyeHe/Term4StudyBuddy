import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class DigitalCompanion extends StatefulWidget {
  const DigitalCompanion({super.key});

  @override
  State<DigitalCompanion> createState() => _DigitalCompanionState();
}

class _DigitalCompanionState extends State<DigitalCompanion> {
  static const _avatarSize = 72.0;
  static const _walkSpeedPixelsPerSecond = 95.0;

  final Random _random = Random();
  final List<String> _bubbles = const [
    'You got this.',
    'Tiny break?',
    'One step at a time.',
    'Focus mode.',
    'Hydrate check.',
    'Nice progress.',
  ];

  Timer? _actionTimer;
  Timer? _walkTimer;
  Size _bounds = Size.zero;

  double _left = 20;
  double _top = 20;
  double _rotation = 0;
  double _scale = 1;
  Duration _moveDuration = const Duration(milliseconds: 2200);
  bool _isWalking = false;
  bool _leftFootForward = true;
  bool _facingRight = true;
  String _bubble = '';

  @override
  void initState() {
    super.initState();
    _scheduleNextAction();
  }

  @override
  void dispose() {
    _actionTimer?.cancel();
    _walkTimer?.cancel();
    super.dispose();
  }

  void _scheduleNextAction() {
    _actionTimer?.cancel();
    final delayMs = 1900 + _random.nextInt(2400);
    _actionTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      _doRandomAction();
      _scheduleNextAction();
    });
  }

  void _doRandomAction() {
    if (_bounds.width <= _avatarSize || _bounds.height <= _avatarSize) return;

    if (_isWalking && _random.nextBool()) {
      _showBubble();
      return;
    }

    final action = _random.nextInt(4);
    switch (action) {
      case 0:
        _moveToRandomSpot();
        break;
      case 1:
        _jump();
        break;
      case 2:
        _spin();
        break;
      default:
        _showBubble();
        break;
    }
  }

  void _moveToRandomSpot() {
    final maxLeft = max(0.0, _bounds.width - _avatarSize);
    final maxTop = max(0.0, _bounds.height - _avatarSize - 8);

    final nextLeft = _random.nextDouble() * maxLeft;
    final nextTop = _random.nextDouble() * maxTop;

    final distance = sqrt(pow(nextLeft - _left, 2) + pow(nextTop - _top, 2));
    final seconds = (distance / _walkSpeedPixelsPerSecond).clamp(1.8, 5.2);
    final moveDuration = Duration(milliseconds: (seconds * 1000).round());

    _startWalking(moveDuration);

    setState(() {
      _moveDuration = moveDuration;
      _facingRight = nextLeft >= _left;
      _left = nextLeft;
      _top = nextTop;
      _bubble = _random.nextBool()
          ? _bubbles[_random.nextInt(_bubbles.length)]
          : '';
    });
  }

  void _startWalking(Duration forDuration) {
    _walkTimer?.cancel();
    setState(() {
      _isWalking = true;
    });

    _walkTimer = Timer.periodic(const Duration(milliseconds: 170), (_) {
      if (!mounted) return;
      setState(() {
        _leftFootForward = !_leftFootForward;
      });
    });

    Future.delayed(forDuration + const Duration(milliseconds: 120), () {
      if (!mounted) return;
      _walkTimer?.cancel();
      setState(() {
        _isWalking = false;
        _leftFootForward = true;
      });
    });
  }

  void _jump() {
    setState(() {
      _scale = 1.12;
      _bubble = 'Boing!';
    });

    Future.delayed(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      setState(() {
        _scale = 1;
      });
    });
  }

  void _spin() {
    setState(() {
      _rotation += pi * 2;
      _bubble = 'Wheee!';
    });
  }

  void _showBubble() {
    setState(() {
      _bubble = _bubbles[_random.nextInt(_bubbles.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _bounds = Size(constraints.maxWidth, constraints.maxHeight);

        final maxLeft = max(0.0, _bounds.width - _avatarSize);
        final maxTop = max(0.0, _bounds.height - _avatarSize);
        final clampedLeft = _left.clamp(0.0, maxLeft).toDouble();
        final clampedTop = _top.clamp(0.0, maxTop).toDouble();

        if (clampedLeft != _left || clampedTop != _top) {
          _left = clampedLeft;
          _top = clampedTop;
        }

        return Stack(
          children: [
            AnimatedPositioned(
              duration: _moveDuration,
              curve: Curves.easeInOut,
              left: _left,
              top: _top,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: _bubble.isEmpty ? 0 : 1,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.bgDivider),
                      ),
                      child: Text(
                        _bubble,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  AnimatedScale(
                    duration: const Duration(milliseconds: 220),
                    scale: _scale,
                    child: AnimatedRotation(
                      duration: const Duration(milliseconds: 500),
                      turns: _rotation / (pi * 2),
                      child: _CompanionBody(
                        size: _avatarSize,
                        isWalking: _isWalking,
                        leftFootForward: _leftFootForward,
                        facingRight: _facingRight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CompanionBody extends StatelessWidget {
  final double size;
  final bool isWalking;
  final bool leftFootForward;
  final bool? facingRight;

  const _CompanionBody({
    required this.size,
    required this.isWalking,
    required this.leftFootForward,
    required this.facingRight,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accent;
    final facing = facingRight ?? true;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 2,
            child: Container(
              width: 34,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(facing ? 1 : -1, 1, 1),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 16,
                  child: Container(
                    width: 38,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.bgCard.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 24,
                  left: 8,
                  child: _Arm(
                    accent: accent,
                    offsetY: isWalking ? (leftFootForward ? -2 : 2) : 0,
                  ),
                ),
                Positioned(
                  top: 24,
                  right: 8,
                  child: _Arm(
                    accent: accent,
                    offsetY: isWalking ? (leftFootForward ? 2 : -2) : 0,
                  ),
                ),
                Positioned(
                  top: 4,
                  child: Container(
                    width: 30,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.75),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Eye(isBlinking: false),
                        const SizedBox(width: 5),
                        _Eye(isBlinking: false),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  child: Row(
                    children: [
                      _Leg(
                        accent: accent,
                        forward: isWalking && leftFootForward,
                      ),
                      const SizedBox(width: 8),
                      _Leg(
                        accent: accent,
                        forward: isWalking && !leftFootForward,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  final bool isBlinking;

  const _Eye({required this.isBlinking});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: isBlinking ? 1.5 : 5,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _Arm extends StatelessWidget {
  final Color accent;
  final double offsetY;

  const _Arm({required this.accent, required this.offsetY});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      transform: Matrix4.translationValues(0, offsetY, 0),
      width: 6,
      height: 16,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}

class _Leg extends StatelessWidget {
  final Color accent;
  final bool forward;

  const _Leg({required this.accent, required this.forward});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      transform: Matrix4.translationValues(
        forward ? 2 : -2,
        forward ? -1 : 1,
        0,
      ),
      width: 7,
      height: 14,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
