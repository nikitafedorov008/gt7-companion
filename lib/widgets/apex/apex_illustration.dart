// START_MODULE_CONTRACT
// PURPOSE: Explore alignment angles with animated vector diagrams and originals.
// SCOPE: Local educational controls, visibility/lifecycle and zoomable images.
// DEPENDS: M-MODEL-APEX
// LINKS: M-WIDGET-APEX, V-M-WIDGET-APEX
// END_MODULE_CONTRACT
// START_MODULE_MAP
// ApexIllustrationView - responsive diagram with local playback and source viewer.
// END_MODULE_MAP
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../models/apex/apex_illustration.dart';
import '../gt_loading_indicator.dart';
import '../../models/apex/catalog/figure_registry.dart';
import '../../models/apex/catalog/figure_study.dart';
import 'catalog/figure_painter.dart';
import 'catalog/figure_study_painter.dart';

typedef ApexIllustrationLabel = String Function(String russian, String english);

class ApexIllustrationView extends StatefulWidget {
  const ApexIllustrationView({
    super.key,
    required ApexIllustration this.diagram,
    required this.original,
    required this.label,
  }) : figure = null;

  const ApexIllustrationView.catalog({
    super.key,
    required ApexCatalogFigure this.figure,
    required this.original,
    required this.label,
  }) : diagram = null;

  final ApexIllustration? diagram;
  final ApexCatalogFigure? figure;
  final Uri original;
  final ApexIllustrationLabel label;

  @override
  State<ApexIllustrationView> createState() => _ApexIllustrationViewState();
}

class _ApexIllustrationViewState extends State<ApexIllustrationView>
    with
        SingleTickerProviderStateMixin,
        AutomaticKeepAliveClientMixin,
        WidgetsBindingObserver {
  late final AnimationController _animation;
  ScrollPosition? _position;
  bool _playing = true;
  bool _visible = false;
  bool _foreground = true;
  bool _showOriginal = true;
  bool _checkScheduled = false;
  bool _reduceMotion = false;
  bool _tickerEnabled = true;
  bool _routeVisible = true;

  @override
  bool get wantKeepAlive => true;

  String get _id => widget.diagram?.name ?? widget.figure!.imageId;
  double get _min => widget.diagram?.min ?? 0;
  double get _max => widget.diagram?.max ?? 1;
  double get _initial =>
      widget.diagram?.initial ?? (widget.figure?.study == null ? .2 : 0);

  String _valueLabel(double value) {
    if (widget.figure != null) return '${(value * 100).round()}%';
    return '${value > 0 ? '+' : ''}${value.toStringAsFixed(1)}°';
  }

  double get _angle => _min + _animation.value * (_max - _min);

  @override
  void initState() {
    super.initState();
    final study = widget.figure?.study;
    final motion = widget.figure?.motion;
    _showOriginal = study == null;
    _animation = AnimationController(
      vsync: this,
      duration: Duration(
        seconds: motion != null ? 7 : 5 * (study?.length ?? 1),
      ),
      value: (_initial - _min) / (_max - _min),
    );
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed ||
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.inactive);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (_position != position) {
      _position?.removeListener(_scheduleVisibility);
      _position = position;
      _position?.addListener(_scheduleVisibility);
    }
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _routeVisible = ModalRoute.of(context)?.isCurrent ?? true;
    _syncPlayback();
    _scheduleVisibility();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // An unfocused desktop window is inactive but still visible.
    _foreground =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _syncPlayback();
  }

  void _scheduleVisibility() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted) return;
      final box = context.findRenderObject();
      final viewport = context.findAncestorRenderObjectOfType<RenderViewport>();
      _visible = false;
      if (box is RenderBox && box.attached && box.hasSize) {
        if (viewport == null || _position == null) {
          _visible = true;
        } else {
          // Kept-alive sliver children have zero paint transforms. Layout
          // offsets correctly exclude them from animation while offscreen.
          final top = viewport.getOffsetToReveal(box, 0).offset;
          _visible =
              top + box.size.height > _position!.pixels &&
              top < _position!.pixels + _position!.viewportDimension;
        }
      }
      _syncPlayback();
    });
  }

  void _syncPlayback() {
    final active =
        _playing &&
        _visible &&
        _foreground &&
        !_reduceMotion &&
        _tickerEnabled &&
        _routeVisible &&
        (!_showOriginal || widget.figure?.study == null);
    if (active && !_animation.isAnimating) {
      _animation.repeat(
        reverse:
            widget.figure?.motion?.reversible ??
            (widget.figure?.study == null &&
                (widget.figure?.reversesPlayback ?? true)),
      );
    }
    if (!active && _animation.isAnimating) _animation.stop();
  }

  void _setAngle(double value) {
    setState(() {
      _playing = false;
    });
    _animation.stop();
    _animation.value = (value - _min) / (_max - _min);
  }

  void _toggleOriginal() {
    setState(() {
      _showOriginal = !_showOriginal;
    });
    _syncPlayback();
  }

  @override
  void dispose() {
    _position?.removeListener(_scheduleVisibility);
    WidgetsBinding.instance.removeObserver(this);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    _scheduleVisibility();
    final theme = Theme.of(context);
    final label = widget.label;
    final study = widget.figure?.study;
    final mechanism = widget.figure?.motion != null;
    final narrow = MediaQuery.sizeOf(context).width < 540;
    final frameRatio = narrow
        ? (widget.figure?.aspectRatioFor(widget.original) ?? 1.9).clamp(
            1.05,
            1.9,
          )
        : 1.9;
    final title = switch (widget.diagram) {
      null => label(widget.figure!.russianTitle, widget.figure!.englishTitle),
      ApexIllustration.toe => label('Схождение', 'Toe'),
      ApexIllustration.camber => label('Развал', 'Camber'),
      ApexIllustration.caster => label('Кастер', 'Caster'),
      ApexIllustration.steeringAxis => label(
        'Наклон оси поворота',
        'Steering-axis inclination',
      ),
    };
    final view = widget.figure != null
        ? label('Учебная схема', 'Educational diagram')
        : widget.diagram == ApexIllustration.toe
        ? label('Вид сверху · перед автомобиля ↑', 'Top view · front of car ↑')
        : widget.diagram == ApexIllustration.caster
        ? label('Вид сбоку · перед автомобиля ←', 'Side view · front of car ←')
        : label('Вид спереди', 'Front view');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: RepaintBoundary(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(thickness: 2),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            RepaintBoundary(
              child: AspectRatio(
                key: ValueKey('apex-frame-$_id'),
                aspectRatio: frameRatio,
                child: _showOriginal || (study != null && !mechanism)
                    ? ClipRect(
                        child: InteractiveViewer(
                          key: ValueKey(
                            _showOriginal
                                ? 'apex-original-frame-$_id'
                                : 'apex-study-frame-$_id',
                          ),
                          minScale: 1,
                          maxScale: 5,
                          child: Image.network(
                            widget.original.toString(),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            frameBuilder: (context, child, frame, synchronous) {
                              if (frame == null && !synchronous) {
                                return const Center(
                                  child: GtLoadingIndicator(),
                                );
                              }
                              final aspectRatio = switch (child) {
                                RawImage(image: final image?) =>
                                  image.width / image.height,
                                _ => widget.figure?.aspectRatioFor(
                                  widget.original,
                                ),
                              };
                              final image = Semantics(
                                image: true,
                                label: label(
                                  'Исходная иллюстрация',
                                  'Original illustration',
                                ),
                                child: child,
                              );
                              if (study != null && _showOriginal) return image;
                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  image,
                                  IgnorePointer(
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        key: ValueKey('apex-overlay-$_id'),
                                        painter: switch ((
                                          widget.diagram,
                                          study,
                                        )) {
                                          (final diagram?, _) =>
                                            _OriginalAngleOverlay(
                                              diagram: diagram,
                                              animation: _animation,
                                            ),
                                          (_, final steps?) => ApexStudyPainter(
                                            steps,
                                            _animation,
                                            aspectRatio!,
                                            const Color(0xFF91314D),
                                          ),
                                          _ => ApexCatalogPainter(
                                            figure: widget.figure!,
                                            animation: _animation,
                                            originalAspectRatio: aspectRatio,
                                          ),
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                            errorBuilder: (context, error, stack) => Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  label(
                                    'Иллюстрация недоступна. Попробуйте позже.',
                                    'Illustration unavailable. Try again later.',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : Semantics(
                        label: '$title. $view',
                        image: true,
                        child: InteractiveViewer(
                          key: ValueKey('apex-diagram-zoom-$_id'),
                          maxScale: 5,
                          child: CustomPaint(
                            key: ValueKey('apex-diagram-$_id'),
                            painter: widget.figure == null
                                ? _AlignmentPainter(
                                    diagram: widget.diagram!,
                                    animation: _animation,
                                    ink: theme.colorScheme.onSurface,
                                    accent: const Color(0xFF007C95),
                                    surface: theme.colorScheme.surfaceContainer,
                                  )
                                : ApexCatalogPainter(
                                    figure: widget.figure!,
                                    animation: _animation,
                                    label: label,
                                  ),
                          ),
                        ),
                      ),
              ),
            ),
            Text(
              _showOriginal
                  ? study != null
                        ? label(
                            'Оригинальная иллюстрация',
                            'Original illustration',
                          )
                        : label(
                            'Оригинал с анимированной разметкой',
                            'Original with animated guides',
                          )
                  : view,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (study != null && !_showOriginal && !mechanism)
              _studyControls(study, theme.textTheme),
            AnimatedBuilder(
              animation: _animation,
              builder: (context, _) => Column(
                children: [
                  Text(
                    _valueLabel(_angle),
                    key: ValueKey('apex-angle-$_id'),
                    style: theme.textTheme.titleMedium,
                  ),
                  Slider(
                    key: ValueKey('apex-angle-slider-$_id'),
                    label: _valueLabel(_angle),
                    semanticFormatterCallback: _valueLabel,
                    min: _min,
                    max: _max,
                    value: _angle.clamp(_min, _max),
                    onChanged: _setAngle,
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  key: ValueKey('apex-play-$_id'),
                  onPressed: _reduceMotion
                      ? null
                      : () {
                          setState(() {
                            _playing = !_playing;
                          });
                          _syncPlayback();
                        },
                  icon: Icon(
                    _playing && !_reduceMotion ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(
                    _playing && !_reduceMotion
                        ? label('Пауза', 'Pause')
                        : label('Воспроизвести', 'Play'),
                  ),
                ),
                TextButton.icon(
                  key: ValueKey('apex-reset-$_id'),
                  onPressed: () => _setAngle(0),
                  icon: const Icon(Icons.restart_alt),
                  label: Text(label('Сбросить', 'Reset')),
                ),
                TextButton.icon(
                  key: ValueKey('apex-original-$_id'),
                  onPressed: _toggleOriginal,
                  icon: Icon(
                    _showOriginal ? Icons.animation : Icons.image_outlined,
                  ),
                  label: Text(
                    _showOriginal
                        ? label('Интерактивная схема', 'Interactive diagram')
                        : study != null
                        ? label('Оригинал', 'Original')
                        : label('Оригинал с разметкой', 'Annotated original'),
                  ),
                ),
              ],
            ),
            if (study != null && !_showOriginal && mechanism)
              ...study.map(
                (step) => Text(
                  label(step.ru, step.en),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            if (study == null)
              Text(_description(), style: theme.textTheme.bodyMedium),
            if (narrow)
              Text(
                label(
                  'Разведите пальцы, чтобы увеличить рисунок.',
                  'Pinch out to enlarge the diagram.',
                ),
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 8),
            Text(
              label(
                widget.figure == null
                    ? 'Наклон направляющих увеличен ×3'
                    : 'Условное положение в демонстрации',
                widget.figure == null
                    ? 'Guide angles exaggerated ×3'
                    : 'Relative position in the demonstration',
              ),
              style: theme.textTheme.bodySmall,
            ),
            if (_reduceMotion)
              Text(
                label(
                  'Анимация отключена в настройках уменьшения движения. Используйте ползунок.',
                  'Animation disabled by reduced-motion settings. Use the slider.',
                ),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }

  Widget _studyControls(List<ApexStudyStep> steps, TextTheme textTheme) {
    final label = widget.label;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final (index, _) = ApexFigureStudy.sample(
          steps.length,
          _animation.value,
        );
        void select(int next) => _setAngle(next / steps.length);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  key: ValueKey('apex-study-previous-$_id'),
                  tooltip: label('Предыдущий этап', 'Previous step'),
                  onPressed: index > 0 ? () => select(index - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  label(
                    'Этап ${index + 1} из ${steps.length}',
                    'Step ${index + 1} of ${steps.length}',
                  ),
                  style: textTheme.titleSmall,
                ),
                IconButton(
                  key: ValueKey('apex-study-next-$_id'),
                  tooltip: label('Следующий этап', 'Next step'),
                  onPressed: index < steps.length - 1
                      ? () => select(index + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            IndexedStack(
              key: ValueKey('apex-study-caption-$_id'),
              index: index,
              children: [
                for (final step in steps)
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      label(step.ru, step.en),
                      style: textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _description() => switch (widget.diagram) {
    null => switch (widget.figure!.kind) {
      ApexFigureKind.force => widget.label(
        'Маркер показывает направление действия силы.',
        'The marker follows the direction of the applied force.',
      ),
      ApexFigureKind.lever => widget.label(
        'При одинаковой силе момент растёт вместе с плечом.',
        'For the same force, torque increases with the lever arm.',
      ),
      ApexFigureKind.spring => widget.label(
        'Ползунок показывает ход подвески. Пружина меняет длину вместе с ходом.',
        'The slider shows suspension travel. The spring changes length with travel.',
      ),
      ApexFigureKind.resonance => widget.label(
        'Размах колебаний больше, когда возбуждение близко к собственной частоте.',
        'Oscillation amplitude grows near the natural frequency.',
      ),
      ApexFigureKind.damping => widget.label(
        'Амортизатор сопротивляется движению и уменьшает колебания.',
        'The damper opposes motion and reduces oscillation.',
      ),
      ApexFigureKind.piston => widget.label(
        'Положение поршня меняется при повороте коленвала.',
        'The piston moves as the crankshaft turns.',
      ),
      ApexFigureKind.differential => widget.label(
        'В повороте внешнее колесо вращается быстрее внутреннего.',
        'The outside wheel turns faster than the inside wheel in a corner.',
      ),
      ApexFigureKind.limitedSlip => widget.label(
        'Блокировка уменьшает разницу скоростей колёс.',
        'Locking limits the difference in wheel speeds.',
      ),
      ApexFigureKind.gearbox => widget.label(
        'Маркер показывает последовательность передачи движения или энергии в этой системе.',
        'The marker follows the illustrated transmission of motion or energy.',
      ),
      ApexFigureKind.cam => widget.label(
        'Выступ кулачка перемещает толкатель при обороте вала.',
        'The cam lobe moves the follower as the shaft turns.',
      ),
      ApexFigureKind.camber => widget.label(
        'Дуга показывает наклон плоскости колеса относительно вертикали.',
        'The arc shows the tilt of the wheel plane from vertical.',
      ),
      ApexFigureKind.rotary => widget.label(
        'Вершины ротора движутся вдоль стенки камеры, пока его центр обходит ось вала.',
        'The rotor tips follow the chamber wall while its centre orbits the shaft axis.',
      ),
      ApexFigureKind.cycle => widget.label(
        'Ползунок выделяет последовательные стадии цикла.',
        'The slider highlights successive stages of the cycle.',
      ),
      ApexFigureKind.discBrake => widget.label(
        'Колодки прижимаются к двум сторонам тормозного диска.',
        'The pads clamp the two faces of the brake disc.',
      ),
      ApexFigureKind.drumBrake => widget.label(
        'Колодки расходятся и прижимаются к внутренней стенке барабана.',
        'The shoes move outward against the inside of the drum.',
      ),
      ApexFigureKind.antiRoll => widget.label(
        'При разном ходе колёс стабилизатор скручивается.',
        'Different wheel travel twists the anti-roll bar.',
      ),
      ApexFigureKind.solidAxle => widget.label(
        'Колёса связаны общей балкой: ход одного меняет наклон оси.',
        'Both wheels share a rigid beam: wheel travel changes the axle angle.',
      ),
      ApexFigureKind.independentAxle => widget.label(
        'Колёса могут перемещаться относительно кузова независимо друг от друга.',
        'The wheels can move independently relative to the body.',
      ),
      ApexFigureKind.tire => widget.label(
        'Рисунок иллюстрирует изменение формы шины под нагрузкой.',
        'The diagram illustrates how the tyre deforms under load.',
      ),
      ApexFigureKind.downforce => widget.label(
        'Длина каждой стрелки показывает относительную прижимную силу на её оси.',
        'Arrow length illustrates the relative downforce on each axle.',
      ),
      ApexFigureKind.temperature => widget.label(
        'Низкая цветовая температура даёт тёплый оттенок, высокая — холодный.',
        'Lower color temperature shifts toward warm tones and higher toward cool tones.',
      ),
      ApexFigureKind.flow => widget.label(
        'Маркер показывает направление потока в условном представлении.',
        'The marker follows the illustrated flow direction.',
      ),
      ApexFigureKind.trajectory => widget.label(
        'Маркер показывает движение вдоль изображённой траектории.',
        'The marker moves along the illustrated trajectory.',
      ),
      ApexFigureKind.graph => widget.label(
        'Маркер показывает последовательность или направление на схеме. Проценты обозначают только положение ползунка.',
        'The marker shows sequence or direction. Percentages describe the slider position.',
      ),
      ApexFigureKind.focus => widget.label(
        'Маркер перемещается между ближней и дальней зонами фокуса.',
        'The marker moves between near and far focal planes.',
      ),
    },
    ApexIllustration.toe => widget.label(
      'Суммарный угол между колёсами делится поровну. При плюсе передние кромки ближе друг к другу, при минусе — дальше.',
      'Total toe is split equally between the wheels. The front edges are closer with positive toe and farther apart with negative toe.',
    ),
    ApexIllustration.camber => widget.label(
      'Угол каждого колеса измеряется от вертикали. При минусе верх колёс наклонён к центру, при плюсе — наружу.',
      'Camber is measured from vertical for each wheel. Wheel tops lean inward with negative camber and outward with positive camber.',
    ),
    ApexIllustration.caster => widget.label(
      'Плюс: верх оси поворота наклонён назад по ходу автомобиля. Колесо остаётся на месте.',
      'Positive: the top of the steering axis leans rearward. The wheel stays in place.',
    ),
    ApexIllustration.steeringAxis => widget.label(
      'Плюс: верх оси поворота наклонён к центру автомобиля. Само колесо остаётся вертикальным.',
      'Positive: the top of the steering axis leans toward the vehicle centre. The wheel remains upright.',
    ),
  };
}

/// Draws a separate guide layer in the source image's pixel coordinates.
class _OriginalAngleOverlay extends CustomPainter {
  _OriginalAngleOverlay({required this.diagram, required this.animation})
    : super(repaint: animation);

  final ApexIllustration diagram;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    const source = Size(1920, 1080);
    final fitted = applyBoxFit(BoxFit.contain, source, size).destination;
    final destination = Alignment.center.inscribe(fitted, Offset.zero & size);
    final degrees = diagram.min + animation.value * (diagram.max - diagram.min);
    final left = diagram.leftRotation(degrees);
    final right = diagram.rightRotation(degrees);

    canvas.save();
    canvas.clipRect(destination);
    canvas.translate(destination.left, destination.top);
    canvas.scale(destination.width / source.width);
    switch (diagram) {
      case ApexIllustration.toe:
        _guide(canvas, const Offset(537, 600), left, 475, 265);
        _guide(canvas, const Offset(1374, 600), right, 475, 265);
      case ApexIllustration.camber:
        _guide(canvas, const Offset(1018, 974), right, 730, 0);
      case ApexIllustration.caster:
        _guide(canvas, const Offset(940, 680), left, 555, 290);
      case ApexIllustration.steeringAxis:
        _guide(canvas, const Offset(970, 1000), right, 870, 0);
    }
    canvas.restore();
  }

  void _guide(
    Canvas canvas,
    Offset pivot,
    double angle,
    double reach,
    double below,
  ) {
    const color = Color(0xFF91314D);
    const neutral = Color(0xFF4C6574);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final direction = Offset(math.sin(angle), -math.cos(angle));
    final start = pivot - direction * below;
    final end = pivot + direction * reach;
    final arc = Rect.fromCircle(center: pivot, radius: reach * .88);

    // A pale outline keeps the annotation legible over tread and printed lines.
    for (final halo in [true, false]) {
      paint
        ..color = halo ? const Color(0xEDFFFFFF) : neutral
        ..strokeWidth = halo ? 15 : 7;
      for (double y = pivot.dy - reach; y < pivot.dy + below; y += 30) {
        canvas.drawLine(
          Offset(pivot.dx, y),
          Offset(pivot.dx, math.min(y + 18, pivot.dy + below)),
          paint,
        );
      }
      if (angle.abs() > .001) {
        paint
          ..color = halo ? const Color(0xEDFFFFFF) : color
          ..strokeWidth = halo ? 17 : 9;
        canvas.drawLine(start, end, paint);
        canvas.drawArc(arc, -math.pi / 2, angle, false, paint);
      }
    }
    canvas.drawCircle(pivot, 12, Paint()..color = const Color(0xEDFFFFFF));
    canvas.drawCircle(pivot, 7, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _OriginalAngleOverlay oldDelegate) =>
      diagram != oldDelegate.diagram || animation != oldDelegate.animation;
}

class _AlignmentPainter extends CustomPainter {
  _AlignmentPainter({
    required this.diagram,
    required this.animation,
    required this.ink,
    required this.accent,
    required this.surface,
  }) : super(repaint: animation);
  final ApexIllustration diagram;
  final Animation<double> animation;
  final Color ink, accent, surface;
  double get angle =>
      diagram.min + animation.value * (diagram.max - diagram.min);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 640, size.height / 336);
    final outline = _stroke(ink.withValues(alpha: .52), 2);
    final detail = _stroke(ink.withValues(alpha: .35), 1.5);
    final body = Paint()..color = surface;
    final axis = _stroke(accent, 2.6);
    switch (diagram) {
      case ApexIllustration.toe:
        _drawToe(canvas, outline, detail, body, axis);
      case ApexIllustration.camber:
        _drawCamber(canvas, outline, detail, body, axis);
      case ApexIllustration.caster:
      case ApexIllustration.steeringAxis:
        _drawSteering(canvas, outline, detail, body, axis);
    }
    canvas.restore();
  }

  void _drawToe(
    Canvas canvas,
    Paint outline,
    Paint detail,
    Paint body,
    Paint axis,
  ) {
    final shell = Path()
      ..moveTo(225, 285)
      ..lineTo(218, 113)
      ..quadraticBezierTo(218, 55, 265, 43)
      ..quadraticBezierTo(320, 31, 375, 43)
      ..quadraticBezierTo(422, 55, 422, 113)
      ..lineTo(415, 285)
      ..close();
    canvas.drawPath(shell, body);
    canvas.drawPath(shell, outline);
    final cabin = Path()
      ..moveTo(264, 226)
      ..lineTo(249, 129)
      ..quadraticBezierTo(320, 105, 391, 129)
      ..lineTo(376, 226)
      ..quadraticBezierTo(320, 243, 264, 226)
      ..close();
    canvas.drawPath(cabin, detail);
    final glass = Paint()..color = accent.withValues(alpha: .20);
    final windscreen = Path()
      ..moveTo(254, 130)
      ..quadraticBezierTo(320, 114, 386, 130)
      ..lineTo(372, 160)
      ..quadraticBezierTo(320, 151, 268, 160)
      ..close();
    final rearGlass = Path()
      ..moveTo(271, 194)
      ..quadraticBezierTo(320, 202, 369, 194)
      ..lineTo(381, 226)
      ..quadraticBezierTo(320, 244, 259, 226)
      ..close();
    for (final window in [windscreen, rearGlass]) {
      canvas.drawPath(window, glass);
      canvas.drawPath(window, detail);
    }
    canvas.drawLine(const Offset(250, 96), const Offset(390, 96), detail);
    canvas.drawLine(const Offset(244, 266), const Offset(396, 266), detail);
    for (final x in [241.0, 399.0]) {
      canvas.drawLine(Offset(x, 109), Offset(x, 247), detail);
      canvas.drawLine(Offset(x - 7, 253), Offset(x + 7, 253), outline);
    }
    for (final x in [245.0, 395.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 74), width: 16, height: 25),
        outline,
      );
    }
    _dash(canvas, const Offset(320, 48), const Offset(320, 287), detail);
    _arrow(canvas, const Offset(320, 51), const Offset(320, 17), outline);
    const left = Offset(207, 155);
    const right = Offset(433, 155);
    final turn = diagram.leftRotation(angle);
    _drawTreadAt(canvas, left, turn, const Rect.fromLTWH(-21, -56, 42, 112));
    _drawTreadAt(canvas, right, -turn, const Rect.fromLTWH(-21, -56, 42, 112));
    _angleGuide(canvas, left, turn, 83, 69, outline, axis);
    _angleGuide(canvas, right, -turn, 83, 69, outline, axis);
    // Measure between matching points on the two tyre centre lines.
    final dimension = _stroke(const Color(0xFF96500D), 2);
    for (final end in [-1.0, 1.0]) {
      final start = left + _up(turn, 59 * end);
      final finish = right + _up(-turn, 59 * end);
      canvas.drawLine(start, finish, dimension);
      _arrowhead(canvas, finish, start, dimension, 7);
      _arrowhead(canvas, start, finish, dimension, 7);
    }
  }

  void _drawCamber(
    Canvas canvas,
    Paint outline,
    Paint detail,
    Paint body,
    Paint axis,
  ) {
    final crossmember = Path()
      ..moveTo(237, 150)
      ..lineTo(273, 130)
      ..lineTo(367, 130)
      ..lineTo(403, 150)
      ..lineTo(387, 177)
      ..lineTo(253, 177)
      ..close();
    canvas.drawPath(crossmember, body);
    canvas.drawPath(crossmember, outline);
    final bonnet = Path()
      ..moveTo(223, 164)
      ..quadraticBezierTo(244, 134, 268, 120)
      ..quadraticBezierTo(320, 102, 372, 120)
      ..quadraticBezierTo(399, 134, 417, 164)
      ..lineTo(413, 202)
      ..lineTo(227, 202)
      ..close();
    canvas.drawPath(bonnet, body);
    canvas.drawPath(bonnet, outline);
    final windscreen = Path()
      ..moveTo(261, 141)
      ..lineTo(276, 124)
      ..quadraticBezierTo(320, 111, 364, 124)
      ..lineTo(379, 141)
      ..close();
    canvas.drawPath(windscreen, Paint()..color = accent.withValues(alpha: .20));
    canvas.drawPath(windscreen, detail);
    for (final x in [250.0, 390.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 172), width: 34, height: 11),
          const Radius.circular(4),
        ),
        detail,
      );
    }
    canvas.drawLine(const Offset(284, 182), const Offset(356, 182), outline);
    canvas.drawLine(const Offset(240, 241), const Offset(400, 241), outline);
    for (final x in [203.0, 437.0]) {
      final inward = x < 320 ? 1 : -1;
      final mount = Offset(x + 62 * inward, 160);
      final rotation = diagram.leftRotation(angle) * inward;
      const tyre = Rect.fromLTWH(-24, -63, 48, 126);
      // The support point of the rotated rounded rectangle stays on the road.
      const cornerRadius = 9.0;
      final halfHeight =
          (tyre.width / 2 - cornerRadius) * math.sin(rotation).abs() +
          (tyre.height / 2 - cornerRadius) * math.cos(rotation) +
          cornerRadius;
      final hub = Offset(x, 288 - halfHeight);
      canvas.drawLine(mount, hub, _stroke(ink.withValues(alpha: .52), 8));
      canvas.drawCircle(mount, 7, body);
      canvas.drawCircle(mount, 7, detail);
      _drawTreadAt(canvas, hub, rotation, tyre);
      _angleGuide(
        canvas,
        hub,
        rotation,
        119,
        97,
        outline,
        axis,
        lower: halfHeight / math.cos(rotation),
      );
    }
    canvas.drawLine(const Offset(125, 288), const Offset(515, 288), outline);
  }

  void _drawSteering(
    Canvas canvas,
    Paint outline,
    Paint detail,
    Paint body,
    Paint axis,
  ) {
    final caster = diagram == ApexIllustration.caster;
    final pivot = Offset(caster ? 320 : 351, 210);
    final turn = caster
        ? diagram.leftRotation(angle)
        : diagram.rightRotation(angle);
    canvas.drawLine(const Offset(152, 293), const Offset(488, 293), outline);
    if (caster) {
      canvas.drawCircle(pivot, 83, Paint()..color = ink.withValues(alpha: .78));
      canvas.drawCircle(pivot, 72, body);
      canvas.drawCircle(pivot, 65, detail);
      canvas.drawCircle(pivot, 55, outline);
      for (var i = 0; i < 6; i++) {
        final direction = _up(i * math.pi / 3, 1);
        canvas.drawLine(
          pivot + direction * 20,
          pivot + direction * 51,
          _stroke(ink.withValues(alpha: .42), 9),
        );
        canvas.drawCircle(
          pivot + direction * 12,
          2.8,
          Paint()..color = ink.withValues(alpha: .72),
        );
      }
      canvas.drawCircle(pivot, 19, outline);
      _arrow(canvas, const Offset(217, 92), const Offset(160, 92), outline);
    } else {
      _drawTreadAt(canvas, pivot, 0, const Rect.fromLTWH(-35, -42, 70, 125));
      canvas.drawLine(
        const Offset(231, 248),
        pivot + const Offset(-26, 25),
        outline,
      );
    }
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(turn);
    final piston = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -117, 22, 121),
      const Radius.circular(5),
    );
    canvas.drawRRect(piston, body);
    canvas.drawRRect(piston, outline);
    canvas.drawLine(
      const Offset(0, -151),
      const Offset(0, -92),
      _stroke(ink.withValues(alpha: .54), 7),
    );
    for (final y in [-145.0, -78.0]) {
      final perch = RRect.fromRectAndRadius(
        Rect.fromLTWH(-26, y, 52, 7),
        const Radius.circular(3),
      );
      canvas.drawRRect(perch, body);
      canvas.drawRRect(perch, outline);
    }
    final coil = Path()..moveTo(-20, -137);
    for (var i = 0; i < 4; i++) {
      final y = -137.0 + i * 14;
      coil.cubicTo(-20, y - 3, 24, y - 2, 24, y + 4);
      coil.cubicTo(24, y + 9, -20, y + 7, -20, y + 14);
    }
    canvas.drawPath(coil, _stroke(ink.withValues(alpha: .73), 3.5));
    canvas.restore();
    _angleGuide(
      canvas,
      pivot,
      turn,
      181,
      161,
      outline,
      axis,
      lower: 83 / math.cos(turn),
    );
  }

  void _drawTreadAt(Canvas canvas, Offset pivot, double rotation, Rect rect) {
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(rotation);
    final tyre = RRect.fromRectAndRadius(rect, const Radius.circular(9));
    canvas.drawRRect(tyre, Paint()..color = ink.withValues(alpha: .76));
    canvas.save();
    canvas.clipRRect(tyre);
    final grooves = _stroke(const Color(0xFFCAD5D9), 1.7);
    final shoulder = rect.width * .19;
    for (final x in [-shoulder, shoulder]) {
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), grooves);
    }
    for (double y = rect.top + 8; y < rect.bottom; y += 11) {
      canvas.drawLine(
        Offset(rect.left + 3, y),
        Offset(-shoulder, y + 4),
        grooves,
      );
      canvas.drawLine(
        Offset(rect.right - 3, y),
        Offset(shoulder, y + 4),
        grooves,
      );
      final chevron = Path()
        ..moveTo(-shoulder, y - 1)
        ..lineTo(0, y + 3)
        ..lineTo(shoulder, y - 1);
      canvas.drawPath(chevron, grooves);
    }
    canvas.restore();
    canvas.drawRRect(tyre, _stroke(ink.withValues(alpha: .8), 2));
    canvas.restore();
  }

  void _angleGuide(
    Canvas canvas,
    Offset pivot,
    double turn,
    double reach,
    double radius,
    Paint guide,
    Paint axis, {
    double lower = 0,
  }) {
    _dash(canvas, pivot + Offset(0, lower), pivot - Offset(0, reach), guide);
    if (turn.abs() > .001) {
      canvas.drawLine(pivot - _up(turn, lower), pivot + _up(turn, reach), axis);
      final arc = _stroke(accent, 4);
      canvas.drawArc(
        Rect.fromCircle(center: pivot, radius: radius),
        -math.pi / 2,
        turn,
        false,
        arc,
      );
      canvas.drawCircle(
        pivot + _up(turn, radius),
        2.8,
        Paint()..color = accent,
      );
    }
    canvas.drawCircle(pivot, 3.2, Paint()..color = accent);
  }

  Offset _up(double radians, double length) =>
      Offset(math.sin(radians) * length, -math.cos(radians) * length);

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _dash(Canvas canvas, Offset start, Offset end, Paint paint) {
    final delta = end - start;
    final length = delta.distance;
    final direction = delta / length;
    for (double offset = 0; offset < length; offset += 12) {
      canvas.drawLine(
        start + direction * offset,
        start + direction * math.min(offset + 7, length),
        paint,
      );
    }
  }

  void _arrow(Canvas canvas, Offset start, Offset end, Paint paint) {
    canvas.drawLine(start, end, paint);
    _arrowhead(canvas, start, end, paint, 12);
  }

  void _arrowhead(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
    double length,
  ) {
    final unit = (end - start) / (end - start).distance;
    final normal = Offset(-unit.dy, unit.dx);
    canvas.drawLine(end, end - unit * length + normal * (length * .58), paint);
    canvas.drawLine(end, end - unit * length - normal * (length * .58), paint);
  }

  @override
  bool shouldRepaint(covariant _AlignmentPainter old) =>
      diagram != old.diagram ||
      animation != old.animation ||
      ink != old.ink ||
      accent != old.accent ||
      surface != old.surface;
}
