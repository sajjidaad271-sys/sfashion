import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';
import 'gold_threads.dart';
import 'home_controls.dart';
import 'home_models.dart';
import 'home_motion.dart';
import 'script_text.dart';

/// Campaign carousel: slow zoom, parallax, handwritten titles and dots that
/// fill until the next slide.
class HeroSection extends StatefulWidget {
  const HeroSection({super.key, required this.slides, required this.onSlide});

  final List<HomeSlide> slides;
  final ValueChanged<HomeSlide> onSlide;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  final PageController _pages = PageController();
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6500),
  )..addStatusListener(_onClock);
  late final AnimationController _writing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);

  HomeMotion? _motion;
  int _index = 0;
  bool _still = false;
  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    _motion?.ready.removeListener(_begin);
    _motion = HomeMotion.of(context)..ready.addListener(_begin);
    _begin();
  }

  void _begin() {
    if (_begun || !(_motion?.ready.value ?? false)) return;
    _begun = true;
    _play();
  }

  void _play() {
    if (_still) {
      _writing.value = 1;
      return;
    }
    _writing.forward(from: 0);
    if (widget.slides.length > 1) _clock.forward(from: 0);
  }

  void _onClock(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_pages.hasClients) return;
    _pages.animateToPage(
      (_index + 1) % widget.slides.length,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  void _onPage(int index) {
    setState(() => _index = index);
    _play();
  }

  @override
  void dispose() {
    _motion?.ready.removeListener(_begin);
    _pages.dispose();
    _clock.dispose();
    _writing.dispose();
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);

    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => SizedBox(
        height: s(164),
        child: MouseRegion(
          onHover: (PointerHoverEvent event) {
            final Size? size = context.size;
            if (size == null || size.isEmpty) return;
            _pointer.value = Offset(
              event.localPosition.dx / size.width * 2 - 1,
              event.localPosition.dy / size.height * 2 - 1,
            );
          },
          onExit: (_) => _pointer.value = Offset.zero,
          child: Listener(
            // Holding the finger on the picture pauses it.
            onPointerDown: (_) => _clock.stop(),
            onPointerUp: (_) => _resume(),
            onPointerCancel: (_) => _resume(),
            child: StitchedCard(
              progress: reveal,
              radius: s(20),
              shadow: true,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  DragWithMouse(
                    child: PageView.builder(
                      controller: _pages,
                      onPageChanged: _onPage,
                      itemCount: widget.slides.length,
                      itemBuilder: (BuildContext context, int index) =>
                          _Slide(
                        slide: widget.slides[index],
                        index: index,
                        pages: _pages,
                        clock: _clock,
                        writing: _writing,
                        current: index == _index,
                        pointer: _pointer,
                        onTap: () => widget.onSlide(widget.slides[index]),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: s(7),
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          for (int i = 0; i < widget.slides.length; i++)
                            _Dot(active: i == _index, clock: _clock),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _resume() {
    if (!mounted || _still || !_begun || widget.slides.length < 2) return;
    if (!_clock.isAnimating) _clock.forward();
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.slide,
    required this.index,
    required this.pages,
    required this.clock,
    required this.writing,
    required this.current,
    required this.pointer,
    required this.onTap,
  });

  final HomeSlide slide;
  final int index;
  final PageController pages;
  final Animation<double> clock;
  final Animation<double> writing;
  final bool current;
  final ValueNotifier<Offset> pointer;
  final VoidCallback onTap;

  Animation<double> _step(double from, double to) => current
      ? writing.drive(
          CurveTween(curve: Interval(from, to, curve: Curves.easeInOutSine)),
        )
      : const AlwaysStoppedAnimation<double>(0);

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final Widget photo = Image(
      image: slide.image,
      fit: BoxFit.cover,
      alignment: slide.fullWidth ? Alignment.centerLeft : Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[Color(0xFFF1D9C6), Color(0xFFFBEADD)],
            ),
          ),
        ),
        ClipRect(
          child: AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[pages, clock, pointer]),
            child: slide.fullWidth
                ? photo
                : FractionallySizedBox(
                    widthFactor: .62,
                    alignment: Alignment.centerLeft,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (Rect bounds) => const LinearGradient(
                        colors: <Color>[Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                        stops: <double>[.62, 1],
                      ).createShader(bounds),
                      child: photo,
                    ),
                  ),
            builder: (BuildContext context, Widget? child) {
              final double page = pages.hasClients &&
                      pages.position.haveDimensions
                  ? pages.page ?? 0
                  : 0;
              final double shift = (page - index).clamp(-1, 1).toDouble();
              return FractionalTranslation(
                translation: Offset(
                  shift * .22 - pointer.value.dx * .008,
                  -pointer.value.dy * .012,
                ),
                child: Transform.scale(
                  scale: 1.03 + (current ? .05 * clock.value : 0),
                  child: child,
                ),
              );
            },
          ),
        ),
        Align(
          alignment: const Alignment(.71, -.1),
          child: SizedBox(
            width: s(150),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ScriptReveal(
                    text: slide.title,
                    size: s(34),
                    progress: _step(0, .45),
                  ),
                  Transform.translate(
                    offset: Offset(0, -s(9)),
                    child: ScriptReveal(
                      text: slide.accent,
                      size: s(29),
                      progress: _step(.3, .8),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, -s(9)),
                    child: FadeTransition(
                      opacity: _step(.55, .9),
                      child: Text(
                        slide.body,
                        textAlign: TextAlign.center,
                        style: LuxeText.body(s(11.5)),
                      ),
                    ),
                  ),
                  FadeTransition(
                    opacity: _step(.65, 1),
                    child: GoldButton(
                      label: slide.button,
                      semanticLabel: slide.button,
                      height: s(31),
                      onTap: onTap,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.clock});

  final bool active;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: active ? 26 : 6,
        height: 6,
        alignment: Alignment.centerLeft,
        clipBehavior: Clip.antiAlias,
        decoration: const ShapeDecoration(
          color: Color(0xCCFFF8EC),
          shape: StadiumBorder(side: BorderSide(color: LuxeColors.gold)),
        ),
        child: active
            ? AnimatedBuilder(
                animation: clock,
                builder: (BuildContext context, Widget? child) =>
                    FractionallySizedBox(
                  widthFactor: clock.value.clamp(.12, 1).toDouble(),
                  heightFactor: 1,
                  child: child,
                ),
                child: const ColoredBox(color: LuxeColors.buttonMid),
              )
            : null,
      );
}

/// Silk ribbon with the words of the season running across the page.
class RibbonMarquee extends StatefulWidget {
  const RibbonMarquee({super.key, required this.words});

  final List<String> words;

  @override
  State<RibbonMarquee> createState() => _RibbonMarqueeState();
}

class _RibbonMarqueeState extends State<RibbonMarquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.stop();
    } else if (!_run.isAnimating) {
      _run.repeat();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Transform.rotate(
          angle: -.018,
          child: SizedBox(
            width: double.infinity,
            height: s(30),
            child: CustomPaint(
              painter: _RibbonPainter(_run, widget.words, s(17)),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter(this.run, this.words, this.fontSize) : super(repaint: run);

  final Animation<double> run;
  final List<String> words;
  final double fontSize;

  late final TextPainter _text = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      style: homeScript(fontSize, color: LuxeColors.goldLight),
      children: <InlineSpan>[
        for (final String word in words) ...<InlineSpan>[
          TextSpan(text: word),
          TextSpan(
            text: '    ✦    ',
            style: TextStyle(
              fontFamily: LuxeText.family,
              fontSize: fontSize * .55,
              color: LuxeColors.goldBright,
            ),
          ),
        ],
      ],
    ),
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    // A little wider than the page, because the ribbon is tilted.
    final Rect band = Rect.fromLTRB(-20, 0, size.width + 20, size.height);
    canvas.drawRect(
      band.shift(const Offset(0, 4)),
      Paint()..color = const Color(0x2E6B330F),
    );
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF5A2A0C),
            Color(0xFF8A4A20),
            Color(0xFF6B330F),
            Color(0xFF4F230A),
          ],
          stops: <double>[0, .3, .65, 1],
        ).createShader(band),
    );
    final Paint seam = Paint()
      ..color = const Color(0xB3E4AB64)
      ..strokeWidth = .7;
    canvas
      ..drawLine(Offset(band.left, 3), Offset(band.right, 3), seam)
      ..drawLine(
        Offset(band.left, size.height - 3),
        Offset(band.right, size.height - 3),
        seam,
      );

    if (_text.width <= 0) return;
    canvas
      ..save()
      ..clipRect(band);
    final double y = (size.height - _text.height) / 2;
    for (double x = -20 - run.value * _text.width;
        x < band.right;
        x += _text.width) {
      _text.paint(canvas, Offset(x, y));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.run != run || old.words != words || old.fontSize != fontSize;
}
