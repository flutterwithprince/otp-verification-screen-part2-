import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const QuantumAccessApp());

// ═══════════════════════════════════════════════════════════════════════
// APP ROOT
// ═══════════════════════════════════════════════════════════════════════

class QuantumAccessApp extends StatelessWidget {
  const QuantumAccessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quantum Access Protocol',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.secondary,
          selectionColor: AppColors.primary,
        ),
      ),
      home: const QuantumAccessScreen(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// THEME
// ═══════════════════════════════════════════════════════════════════════

class AppColors {
  static const Color background = Color(0xFF08090D);
  static const Color surface = Color(0xFF10131A);
  static const Color card = Color(0xFF151923);
  static const Color primary = Color(0xFF6E5BFF);
  static const Color secondary = Color(0xFF52E5FF);
  static const Color accent = Color(0xFFA855F7);
  static const Color text = Color(0xFFF8F9FA);
}

// ═══════════════════════════════════════════════════════════════════════
// AMBIENT BACKGROUND — depth layers, drifting particles, soft gradients
// ═══════════════════════════════════════════════════════════════════════

class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key});

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientParticle {
  Offset position;
  Offset velocity;
  double radius;
  double opacity;

  _AmbientParticle({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.opacity,
  });
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_AmbientParticle> _particles = [];
  final math.Random _rng = math.Random(11);
  Size _lastSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
    )..repeat();
  }

  void _ensureParticles(Size size) {
    if (_lastSize == size && _particles.isNotEmpty) return;
    _lastSize = size;
    _particles.clear();
    for (int i = 0; i < 42; i++) {
      _particles.add(
        _AmbientParticle(
          position: Offset(
            _rng.nextDouble() * size.width,
            _rng.nextDouble() * size.height,
          ),
          velocity: Offset(
            (_rng.nextDouble() - 0.5) * 14,
            (_rng.nextDouble() - 0.5) * 14,
          ),
          radius: _rng.nextDouble() * 1.6 + 0.4,
          opacity: _rng.nextDouble() * 0.35 + 0.05,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        _ensureParticles(size);
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              size: size,
              painter: _AmbientPainter(
                particles: _particles,
                t: _controller.value,
              ),
            );
          },
        );
      },
    );
  }
}

class _AmbientPainter extends CustomPainter {
  final List<_AmbientParticle> particles;
  final double t;

  _AmbientPainter({required this.particles, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.background);

    // Deep ambient gradient — layer 1 (slow drift)
    final blob1Center = Offset(
      size.width * (0.22 + 0.06 * math.sin(t * 2 * math.pi)),
      size.height * (0.18 + 0.05 * math.cos(t * 2 * math.pi)),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            RadialGradient(
              colors: [AppColors.primary.withOpacity(0.10), Colors.transparent],
            ).createShader(
              Rect.fromCircle(center: blob1Center, radius: size.width * 0.65),
            ),
    );

    // Deep ambient gradient — layer 2 (counter drift)
    final blob2Center = Offset(
      size.width * (0.82 - 0.07 * math.cos(t * 2 * math.pi)),
      size.height * (0.88 - 0.05 * math.sin(t * 2 * math.pi)),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                AppColors.secondary.withOpacity(0.07),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: blob2Center, radius: size.width * 0.75),
            ),
    );

    // Mid ambient gradient — layer 3 (accent wash)
    final blob3Center = Offset(
      size.width * (0.5 + 0.04 * math.sin(t * 2 * math.pi + 1.4)),
      size.height * (0.55 + 0.05 * math.cos(t * 2 * math.pi + 1.4)),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            RadialGradient(
              colors: [AppColors.accent.withOpacity(0.045), Colors.transparent],
            ).createShader(
              Rect.fromCircle(center: blob3Center, radius: size.width * 0.5),
            ),
    );

    // Drifting micro-particles
    for (final p in particles) {
      double dx = (p.position.dx + p.velocity.dx * t) % size.width;
      double dy = (p.position.dy + p.velocity.dy * t) % size.height;
      if (dx < 0) dx += size.width;
      if (dy < 0) dy += size.height;
      canvas.drawCircle(
        Offset(dx, dy),
        p.radius,
        Paint()..color = AppColors.text.withOpacity(p.opacity * 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════════════════
// OTP BOX — editable, animated border, glow, micro-interactions
// ═══════════════════════════════════════════════════════════════════════

enum _BoxVisualState { empty, focused, filled }

class OtpBox extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool locked;
  final bool autofocus;
  final bool enableAutofillHint;

  const OtpBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.locked,
    this.autofocus = false,
    this.enableAutofillHint = false,
  });

  @override
  State<OtpBox> createState() => OtpBoxState();
}

class OtpBoxState extends State<OtpBox> with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;
  bool _burst = false;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.12,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.12,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 65,
      ),
    ]).animate(_pulseController);

    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (widget.focusNode.hasFocus && widget.controller.text.isNotEmpty) {
      // Select existing digit so a new keystroke replaces it cleanly.
      widget.controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.controller.text.length,
      );
    }
    if (mounted) setState(() {});
  }

  /// Called by the parent whenever this box receives a new digit.
  /// Triggers the "expensive" entry animation: micro scale, pulse,
  /// light burst, and a premium haptic tick.
  void triggerEntry() {
    HapticFeedback.mediumImpact();
    setState(() => _burst = true);
    _pulseController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 480), () {
      if (mounted) setState(() => _burst = false);
    });
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.isNotEmpty;
    final isFocused = widget.focusNode.hasFocus;
    final state = hasText
        ? _BoxVisualState.filled
        : (isFocused ? _BoxVisualState.focused : _BoxVisualState.empty);

    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _pulseController]),
      builder: (context, _) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: SizedBox(
            width: 58,
            height: 70,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Animated border / glow / fill layer
                CustomPaint(
                  size: const Size(58, 70),
                  painter: _OtpBoxPainter(
                    state: state,
                    rotation: _rotationController.value,
                    glow: hasText
                        ? (0.65 + 0.35 * _pulseController.value)
                        : 0.0,
                  ),
                ),
                // Light burst on digit entry
                if (_burst)
                  IgnorePointer(
                    child: CustomPaint(
                      size: const Size(58, 70),
                      painter: _LightBurstPainter(
                        progress: _pulseController.value,
                      ),
                    ),
                  ),
                // The actual editable field
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: TextField(
                    obscureText: true,
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    enabled: !widget.locked,
                    autofocus: widget.autofocus,
                    autofillHints: widget.enableAutofillHint
                        ? const [AutofillHints.oneTimeCode]
                        : null,
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    showCursor: true,
                    cursorColor: AppColors.secondary,
                    cursorWidth: 1.6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: widget.onChanged,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Paints the box surface, border, and inner glow depending on its state.
class _OtpBoxPainter extends CustomPainter {
  final _BoxVisualState state;
  final double rotation;
  final double glow;

  _OtpBoxPainter({
    required this.state,
    required this.rotation,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(outerRect, const Radius.circular(18));

    // Outer ambient glow (focused / filled)
    if (state != _BoxVisualState.empty) {
      final glowColor = state == _BoxVisualState.focused
          ? AppColors.primary
          : AppColors.secondary;
      final glowStrength = state == _BoxVisualState.filled ? glow : 1.0;
      canvas.drawRRect(
        rrect.inflate(3),
        Paint()
          ..color = glowColor.withOpacity(0.20 * glowStrength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }

    // Base card surface
    canvas.drawRRect(rrect, Paint()..color = AppColors.card);

    // Inner energy glow when filled
    if (state == _BoxVisualState.filled) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  AppColors.primary.withOpacity(0.32 * glow),
                  AppColors.accent.withOpacity(0.0),
                ],
              ).createShader(
                Rect.fromCircle(
                  center: outerRect.center,
                  radius: size.longestSide * 0.85,
                ),
              ),
      );
    }

    // Border
    final innerRRect = RRect.fromRectAndRadius(
      outerRect.deflate(0.8),
      const Radius.circular(17.2),
    );

    final Paint borderPaint;
    switch (state) {
      case _BoxVisualState.focused:
        borderPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..shader = SweepGradient(
            transform: GradientRotation(rotation * 2 * math.pi),
            colors: const [
              AppColors.primary,
              AppColors.secondary,
              AppColors.accent,
              AppColors.primary,
            ],
            stops: const [0.0, 0.4, 0.75, 1.0],
          ).createShader(outerRect);
        break;
      case _BoxVisualState.filled:
        borderPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.secondary.withOpacity(0.55 + 0.45 * glow);
        break;
      case _BoxVisualState.empty:
        borderPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = AppColors.text.withOpacity(0.08);
        break;
    }

    canvas.drawRRect(innerRRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _OtpBoxPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.rotation != rotation ||
        oldDelegate.glow != glow;
  }
}

/// Light burst that radiates from the centre of a box the moment a digit
/// is entered — a brief flash with sparks, never a cheap bounce.
class _LightBurstPainter extends CustomPainter {
  final double progress; // 0..1

  _LightBurstPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final maxRadius = size.longestSide * 0.95;
    final fade = (1 - progress);

    canvas.drawCircle(
      center,
      maxRadius * progress,
      Paint()
        ..color = AppColors.secondary.withOpacity(fade * 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final sparkPaint = Paint()..color = AppColors.text.withOpacity(fade * 0.9);
    for (int i = 0; i < 6; i++) {
      final angle = (i / 6) * 2 * math.pi;
      final dist = maxRadius * progress * 0.85;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      canvas.drawCircle(pos, 1.4 * fade + 0.4, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LightBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ═══════════════════════════════════════════════════════════════════════
// MAIN SCREEN
// ═══════════════════════════════════════════════════════════════════════

class QuantumAccessScreen extends StatefulWidget {
  const QuantumAccessScreen({super.key});

  @override
  State<QuantumAccessScreen> createState() => _QuantumAccessScreenState();
}

class _QuantumAccessScreenState extends State<QuantumAccessScreen> {
  static const int _length = 6;

  final List<TextEditingController> _controllers = List.generate(
    _length,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _length,
    (_) => FocusNode(),
  );
  final List<GlobalKey<OtpBoxState>> _boxKeys = List.generate(
    _length,
    (_) => GlobalKey<OtpBoxState>(),
  );
  final List<GlobalKey> _boxWrapperKeys = List.generate(
    _length,
    (_) => GlobalKey(),
  );
  final GlobalKey _stackKey = GlobalKey();

  bool _locked = false;
  bool _boxesVisible = true;
  bool _showSync = false;
  List<Offset> _syncBoxCenters = [];

  Timer? _resendTimer;
  int _resendSeconds = 30;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendSeconds = 30;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  // ─── Input handling ────────────────────────────────────────────────

  void _handleChanged(int index, String value) {
    if (_locked) return;

    if (value.length > 1) {
      _distributePaste(value, originIndex: index);
      return;
    }

    if (value.isNotEmpty) {
      _boxKeys[index].currentState?.triggerEntry();
      if (index < _length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }

    setState(() {});
    _checkComplete();
  }

  void _distributePaste(String raw, {int originIndex = 0}) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    final chars = digits.split('');
    // A full 6-digit paste always fills from the very first box,
    // regardless of which field received the clipboard event.
    final fillStart = digits.length >= _length ? 0 : originIndex;

    for (int i = 0; i < _length; i++) {
      final charIndex = i - fillStart;
      if (charIndex >= 0 && charIndex < chars.length) {
        _controllers[i].text = chars[charIndex];
        _boxKeys[i].currentState?.triggerEntry();
      }
    }

    final lastFilledIndex = math.min(fillStart + chars.length, _length) - 1;
    if (lastFilledIndex >= 0 && lastFilledIndex < _length - 1) {
      _focusNodes[lastFilledIndex + 1].requestFocus();
    } else {
      _focusNodes[_length - 1].unfocus();
    }

    setState(() {});
    _checkComplete();
  }

  void _handleBackspace(int index) {
    if (_locked) return;
    if (_controllers[index].text.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
      setState(() {});
    }
  }

  void _checkComplete() {
    final complete = _controllers.every((c) => c.text.length == 1);
    if (complete && !_locked) {
      _startSyncSequence();
    }
  }

  // ─── Quantum Synchronization sequence ──────────────────────────────

  List<Offset> _measureBoxCenters() {
    final stackBox = _stackKey.currentContext!.findRenderObject() as RenderBox;
    return _boxWrapperKeys.map((key) {
      final box = key.currentContext!.findRenderObject() as RenderBox;
      final globalCenter = box.localToGlobal(box.size.center(Offset.zero));
      return stackBox.globalToLocal(globalCenter);
    }).toList();
  }

  void _startSyncSequence() {
    HapticFeedback.heavyImpact();
    final centers = _measureBoxCenters();
    setState(() {
      _locked = true;
      _syncBoxCenters = centers;
      _showSync = true;
    });
  }

  void _onDissolveBoxes() {
    if (mounted) setState(() => _boxesVisible = false);
  }

  // ─── Build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        key: _stackKey,
        children: [
          const Positioned.fill(child: AmbientBackground()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 72),
                  _buildEmblem(),
                  const SizedBox(height: 32),
                  _buildTitle(),
                  const SizedBox(height: 14),
                  _buildSubtitle(),
                  const SizedBox(height: 56),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                    opacity: _boxesVisible ? 1 : 0,
                    child: _buildOtpRow(),
                  ),
                  const SizedBox(height: 40),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 260),
                    opacity: _boxesVisible ? 1 : 0,
                    child: _buildResend(),
                  ),
                ],
              ),
            ),
          ),
          if (_showSync)
            Positioned.fill(
              child: _QuantumSyncOverlay(
                boxCenters: _syncBoxCenters,
                onDissolveBoxes: _onDissolveBoxes,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmblem() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.accent],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.background,
            border: Border.all(
              color: AppColors.secondary.withOpacity(0.8),
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        colors: [AppColors.text, AppColors.secondary],
      ).createShader(rect),
      child: const Text(
        'QUANTUM ACCESS PROTOCOL',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 3.2,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'Enter the 6-digit synchronization code\ntransmitted to your device',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.text.withOpacity(0.45),
        fontSize: 13.5,
        height: 1.5,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildOtpRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_length, (i) {
        return SizedBox(
          key: _boxWrapperKeys[i],
          width: 58,
          height: 70,
          child: Focus(
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace) {
                _handleBackspace(i);
              }
              return KeyEventResult.ignored;
            },
            child: OtpBox(
              key: _boxKeys[i],
              controller: _controllers[i],
              focusNode: _focusNodes[i],
              locked: _locked,
              autofocus: i == 0,
              enableAutofillHint: i == 0,
              onChanged: (value) => _handleChanged(i, value),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildResend() {
    final canResend = _resendSeconds == 0;
    return GestureDetector(
      onTap: canResend
          ? () {
              HapticFeedback.selectionClick();
              _startResendTimer();
            }
          : null,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'DIDN\'T RECEIVE A CODE?  ',
              style: TextStyle(
                color: AppColors.text.withOpacity(0.35),
                fontSize: 12,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: canResend
                  ? 'RESEND'
                  : 'RESEND IN 0:${_resendSeconds.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: canResend
                    ? AppColors.secondary
                    : AppColors.text.withOpacity(0.25),
                fontSize: 12,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// QUANTUM SYNCHRONIZATION OVERLAY
// ═══════════════════════════════════════════════════════════════════════

enum _SyncStep { beams, orbForm, charging, collapse, pause, shockwave, badge }

class _QuantumSyncOverlay extends StatefulWidget {
  final List<Offset> boxCenters;
  final VoidCallback onDissolveBoxes;

  const _QuantumSyncOverlay({
    required this.boxCenters,
    required this.onDissolveBoxes,
  });

  @override
  State<_QuantumSyncOverlay> createState() => _QuantumSyncOverlayState();
}

class _QuantumSyncOverlayState extends State<_QuantumSyncOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _beamController;
  late final AnimationController _orbFormController;
  late final AnimationController _reactorController;
  late final AnimationController _darkenController;
  late final AnimationController _collapseController;
  late final AnimationController _shockwaveController;
  late final AnimationController _badgeController;

  _SyncStep _step = _SyncStep.beams;

  @override
  void initState() {
    super.initState();

    _beamController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _orbFormController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _reactorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _darkenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _collapseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shockwaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    // Step 1 — energy beams travel from each box toward the centre.
    setState(() => _step = _SyncStep.beams);
    await _beamController.forward();

    // Step 2 — beams merge into a floating crystal orb, formed from particles.
    setState(() => _step = _SyncStep.orbForm);
    _darkenController.forward();
    HapticFeedback.lightImpact();
    await _orbFormController.forward();

    // Step 3 & 4 — screen darkens, orb becomes a miniature reactor/star.
    setState(() => _step = _SyncStep.charging);
    _reactorController.repeat();
    await Future.delayed(const Duration(milliseconds: 1500));
    _reactorController.stop();

    // Step 5a — the orb collapses inward.
    setState(() => _step = _SyncStep.collapse);
    HapticFeedback.lightImpact();
    await _collapseController.forward();

    // Step 5b — a moment of silence.
    setState(() => _step = _SyncStep.pause);
    await Future.delayed(const Duration(milliseconds: 200));

    // Step 5c — massive shockwave; OTP boxes dissolve into particles.
    setState(() => _step = _SyncStep.shockwave);
    HapticFeedback.heavyImpact();
    widget.onDissolveBoxes();
    await _shockwaveController.forward();

    // Step 6 — ACCESS GRANTED crystal badge reveal.
    setState(() => _step = _SyncStep.badge);
    HapticFeedback.mediumImpact();
    await _badgeController.forward();
  }

  @override
  void dispose() {
    _beamController.dispose();
    _orbFormController.dispose();
    _reactorController.dispose();
    _darkenController.dispose();
    _collapseController.dispose();
    _shockwaveController.dispose();
    _badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width / 2, size.height * 0.42);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _beamController,
        _orbFormController,
        _reactorController,
        _darkenController,
        _collapseController,
        _shockwaveController,
        _badgeController,
      ]),
      builder: (context, _) {
        return Stack(
          children: [
            // Step 3 — the screen darkens slightly.
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withOpacity(
                    _darkenController.value * 0.45,
                  ),
                ),
              ),
            ),

            // Beams / orb / reactor / collapse / shockwave / dissolve.
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SyncPainter(
                    step: _step,
                    center: center,
                    boxCenters: widget.boxCenters,
                    beamProgress: _beamController.value,
                    orbFormProgress: _orbFormController.value,
                    reactorTime: _reactorController.value,
                    collapseProgress: _collapseController.value,
                    shockwaveProgress: _shockwaveController.value,
                  ),
                ),
              ),
            ),

            // "SYNCHRONIZING IDENTITY" label
            Positioned(
              left: 0,
              right: 0,
              top: center.dy + 120,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 320),
                  opacity:
                      (_step == _SyncStep.charging ||
                          _step == _SyncStep.collapse)
                      ? 1
                      : 0,
                  child: Center(
                    child: ShaderMask(
                      shaderCallback: (rect) => LinearGradient(
                        colors: [
                          AppColors.text.withOpacity(0.85),
                          AppColors.secondary.withOpacity(0.85),
                        ],
                      ).createShader(rect),
                      child: const Text(
                        'SYNCHRONIZING IDENTITY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          letterSpacing: 5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Step 6 — the crystal "ACCESS GRANTED" badge.
            if (_step == _SyncStep.badge)
              Positioned.fill(
                child: _AccessGrantedBadge(
                  center: center,
                  progress: _badgeController.value,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The single CustomPainter that renders steps 1 through 5 of the
/// Quantum Synchronization sequence.
class _SyncPainter extends CustomPainter {
  final _SyncStep step;
  final Offset center;
  final List<Offset> boxCenters;
  final double beamProgress;
  final double orbFormProgress;
  final double reactorTime;
  final double collapseProgress;
  final double shockwaveProgress;

  static const double _orbBaseRadius = 56.0;

  _SyncPainter({
    required this.step,
    required this.center,
    required this.boxCenters,
    required this.beamProgress,
    required this.orbFormProgress,
    required this.reactorTime,
    required this.collapseProgress,
    required this.shockwaveProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (step) {
      case _SyncStep.beams:
        _paintBeams(canvas, beamProgress);
        break;

      case _SyncStep.orbForm:
        _paintBeams(canvas, (1 - orbFormProgress).clamp(0.0, 1.0));
        _paintConvergingParticles(canvas);
        final r =
            _orbBaseRadius *
            Curves.easeOutBack.transform(orbFormProgress).clamp(0.0, 1.4);
        _paintOrbCore(canvas, radius: r, glow: orbFormProgress.clamp(0.0, 1.0));
        break;

      case _SyncStep.charging:
        final pulse = _orbBaseRadius + 6 * math.sin(reactorTime * 2 * math.pi);
        _paintReactorLayers(canvas, fade: 1.0);
        _paintOrbitingParticles(canvas);
        _paintOrbCore(canvas, radius: pulse, glow: 1.0);
        break;

      case _SyncStep.collapse:
        final fade = (1 - collapseProgress).clamp(0.0, 1.0);
        final r =
            _orbBaseRadius * Curves.easeInCubic.transform(collapseProgress);
        _paintReactorLayers(canvas, fade: fade);
        _paintOrbitingParticles(canvas, fade: fade);
        _paintOrbCore(
          canvas,
          radius: (_orbBaseRadius - r).clamp(0.0, _orbBaseRadius),
          glow: fade,
        );
        break;

      case _SyncStep.pause:
        break;

      case _SyncStep.shockwave:
        _paintShockwave(canvas, size);
        _paintDissolveParticles(canvas);
        break;

      case _SyncStep.badge:
        break;
    }
  }

  // Step 1 — energy beams from each OTP box converging toward the centre.
  void _paintBeams(Canvas canvas, double progress) {
    if (progress <= 0) return;
    final eased = Curves.easeInOutCubic.transform(progress);

    for (final boxCenter in boxCenters) {
      final end = Offset.lerp(boxCenter, center, eased)!;

      canvas.drawLine(
        boxCenter,
        end,
        Paint()
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..color = AppColors.secondary.withOpacity(0.18 * progress)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      canvas.drawLine(
        boxCenter,
        end,
        Paint()
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.0),
              AppColors.secondary.withOpacity(0.95 * progress),
            ],
          ).createShader(Rect.fromPoints(boxCenter, end)),
      );

      // Leading spark at the tip of the beam.
      canvas.drawCircle(
        end,
        3.0 * progress,
        Paint()..color = AppColors.text.withOpacity(0.9 * progress),
      );
    }
  }

  // Step 2 — particles converging inward to seed the orb.
  void _paintConvergingParticles(Canvas canvas) {
    final rng = math.Random(42);
    final fade = (1 - orbFormProgress).clamp(0.0, 1.0);
    if (fade <= 0) return;
    final eased = Curves.easeIn.transform(orbFormProgress);

    for (int i = 0; i < 28; i++) {
      final angle = rng.nextDouble() * 2 * math.pi;
      final startRadius = 70 + rng.nextDouble() * 140;
      final start =
          center + Offset(math.cos(angle), math.sin(angle)) * startRadius;
      final pos = Offset.lerp(start, center, eased)!;
      canvas.drawCircle(
        pos,
        1.6,
        Paint()..color = AppColors.secondary.withOpacity(fade * 0.85),
      );
    }
  }

  // The luminous orb / miniature star at the centre of the sequence.
  void _paintOrbCore(
    Canvas canvas, {
    required double radius,
    required double glow,
  }) {
    if (radius <= 0 || glow <= 0) return;

    canvas.drawCircle(
      center,
      radius * 2.3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primary.withOpacity(0.45 * glow),
            AppColors.primary.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.3)),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withOpacity(0.95 * glow),
            AppColors.secondary.withOpacity(0.9 * glow),
            AppColors.primary.withOpacity(0.65 * glow),
            AppColors.accent.withOpacity(0.0),
          ],
          stops: const [0.0, 0.35, 0.7, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  // Step 4 — rotating energy layers around the reactor.
  void _paintReactorLayers(Canvas canvas, {required double fade}) {
    if (fade <= 0) return;

    final radii = [70.0, 86.0, 104.0];
    final speeds = [1.0, -0.65, 0.42];
    final colors = [AppColors.primary, AppColors.secondary, AppColors.accent];

    for (int i = 0; i < radii.length; i++) {
      final rect = Rect.fromCircle(
        center: center,
        radius: radii[i] * (1 + (1 - fade) * 0.3),
      );
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = colors[i].withOpacity(0.50 * fade);

      final startAngle = reactorTime * 2 * math.pi * speeds[i];
      canvas.drawArc(rect, startAngle, math.pi * 1.15, false, paint);
      canvas.drawArc(rect, startAngle + math.pi, math.pi * 0.55, false, paint);
    }
  }

  // Step 4 — magnetic particles orbiting and spiraling into the reactor.
  void _paintOrbitingParticles(Canvas canvas, {double fade = 1.0}) {
    if (fade <= 0) return;
    final rng = math.Random(7);

    for (int i = 0; i < 20; i++) {
      final phase = rng.nextDouble();
      final t = (reactorTime + phase) % 1.0;
      final radius = 132 * (1 - t) + 58 * t;
      final direction = i.isEven ? 1.0 : -1.0;
      final angle =
          phase * 2 * math.pi + reactorTime * 2 * math.pi * 1.5 * direction;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * radius;

      canvas.drawCircle(
        pos,
        1.3,
        Paint()..color = AppColors.text.withOpacity((1 - t) * 0.65 * fade),
      );
    }
  }

  // Step 5c — the massive shockwave ring expanding across the screen.
  void _paintShockwave(Canvas canvas, Size size) {
    final maxRadius = size.longestSide;
    final eased = Curves.easeOutCubic.transform(shockwaveProgress);
    final radius = maxRadius * eased;
    final fade = (1 - shockwaveProgress).clamp(0.0, 1.0);

    // Initial flash.
    if (shockwaveProgress < 0.22) {
      final flashOpacity = (1 - shockwaveProgress / 0.22) * 0.55;
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.white.withOpacity(flashOpacity),
      );
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = AppColors.secondary.withOpacity(fade * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    canvas.drawCircle(
      center,
      radius * 0.97,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.text.withOpacity(fade * 0.5),
    );
  }

  // Step 5c — OTP boxes dissolving into particles.
  void _paintDissolveParticles(Canvas canvas) {
    final rng = math.Random(99);
    final eased = Curves.easeOut.transform(shockwaveProgress);
    final fade = (1 - shockwaveProgress).clamp(0.0, 1.0);
    if (fade <= 0) return;

    for (final boxCenter in boxCenters) {
      for (int i = 0; i < 10; i++) {
        final angle = rng.nextDouble() * 2 * math.pi;
        final dist = eased * (30 + rng.nextDouble() * 90);
        final pos = boxCenter + Offset(math.cos(angle), math.sin(angle)) * dist;
        canvas.drawCircle(
          pos,
          1.4,
          Paint()..color = AppColors.primary.withOpacity(fade * 0.75),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SyncPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════════════════
// STEP 6 — ACCESS GRANTED CRYSTAL BADGE
// ═══════════════════════════════════════════════════════════════════════

class _AccessGrantedBadge extends StatelessWidget {
  final Offset center;
  final double progress;

  const _AccessGrantedBadge({required this.center, required this.progress});

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final scaleEase = Curves.easeOutBack.transform(clamped);
    final fade = Curves.easeOut.transform(clamped);

    return Positioned(
      left: 0,
      right: 0,
      top: center.dy - 100,
      child: Center(
        child: Opacity(
          opacity: fade,
          child: Transform.scale(
            scale: 0.7 + 0.3 * scaleEase,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: SizedBox(
                width: 260,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: const Size(160, 130),
                      painter: _CrystalBadgePainter(glow: fade),
                    ),
                    const SizedBox(height: 20),
                    ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [
                          AppColors.secondary,
                          AppColors.text,
                          AppColors.primary,
                        ],
                      ).createShader(rect),
                      child: const Text(
                        'ACCESS GRANTED',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'IDENTITY SYNCHRONIZED',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.text.withOpacity(0.45),
                        fontSize: 11,
                        letterSpacing: 3.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A faceted crystal badge with a luxury metallic glow — the "reveal"
/// that replaces a conventional checkmark icon.
class _CrystalBadgePainter extends CustomPainter {
  final double glow;

  _CrystalBadgePainter({required this.glow});

  @override
  void paint(Canvas canvas, Size size) {
    if (glow <= 0) return;
    final c = Offset(size.width / 2, size.height / 2);

    // Ambient halo.
    canvas.drawCircle(
      c,
      size.longestSide * 0.95,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                AppColors.secondary.withOpacity(0.35 * glow),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: c, radius: size.longestSide * 0.95),
            ),
    );

    // Hexagonal crystal silhouette.
    final w = size.width * 0.42;
    final h = size.height * 0.46;
    final points = <Offset>[
      c + Offset(0, -h),
      c + Offset(w, -h * 0.38),
      c + Offset(w, h * 0.38),
      c + Offset(0, h),
      c + Offset(-w, h * 0.38),
      c + Offset(-w, -h * 0.38),
    ];

    final path = Path()..addPolygon(points, true);

    canvas.drawPath(
      path,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.secondary.withOpacity(glow),
                AppColors.primary.withOpacity(glow),
                AppColors.accent.withOpacity(glow),
                Colors.white.withOpacity(0.92 * glow),
              ],
              stops: const [0.0, 0.4, 0.75, 1.0],
            ).createShader(
              Rect.fromCircle(center: c, radius: size.longestSide / 2),
            ),
    );

    // Inner facet lines for a cut-crystal look.
    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withOpacity(0.55 * glow);
    canvas.drawLine(points[0], c, facetPaint);
    canvas.drawLine(points[2], c, facetPaint);
    canvas.drawLine(points[4], c, facetPaint);
    canvas.drawLine(points[1], points[5], facetPaint);

    // Crisp outline.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withOpacity(0.75 * glow),
    );

    // Specular highlight.
    canvas.drawCircle(
      c + Offset(-w * 0.3, -h * 0.35),
      6 * glow,
      Paint()..color = Colors.white.withOpacity(0.7 * glow),
    );
  }

  @override
  bool shouldRepaint(covariant _CrystalBadgePainter oldDelegate) =>
      oldDelegate.glow != glow;
}
