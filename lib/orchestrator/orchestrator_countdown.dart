import 'dart:async';
import 'dart:ui';

import 'package:fight_for_initiative/orchestrator/orchestrator.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

class OrchestratorCountdown extends PositionComponent
    with ParentIsA<Orchestrator> {
  Timer? _timer;

  double timerDuration;
  Timer get timer => _timer ??= Timer(
    timerDuration,
    autoStart: false,
    repeat: false,
    onTick: timerComplete,
  );

  final fightEffect = SequenceEffect([
    ScaleEffect.by(
      Vector2.all(1.5),
      EffectController(
        duration: .5,
        curve: Curves.decelerate,
        reverseDuration: 0.5,
        reverseCurve: Curves.decelerate,
      ),
    ),
    RemoveEffect(delay: 0.1),
  ]);

  TextComponent? _textComponent;

  TextComponent get textComponent => _textComponent ??= _getTextComponent();

  OrchestratorCountdown(Vector2 position, this.timerDuration)
    : super(position: position);

  bool get running => timer.isRunning();

  start() {
    timer.reset();
    timer.start();
  }

  stop() {
    timer.stop();
    timer.reset();
  }

  @override
  FutureOr<void> onLoad() {
    add(textComponent);
    return super.onLoad();
  }

  @override
  void update(double dt) {
    timer.update(dt);
    if (timer.isRunning() && timer.limit - timer.current < 5) {
      print((timer.limit - timer.current).ceil().toStringAsFixed(0));
      textComponent.text = (timer.limit - timer.current).ceil().toStringAsFixed(
        0,
      );
    } else if (!timer.finished && textComponent.text.isNotEmpty) {
      textComponent.text = "";
    }
  }

  timerComplete() {
    textComponent.text = "FIGHT!";
    add(fightEffect);
    parent.timerComplete();
  }

  TextComponent _getTextComponent() {
    final renderer = TextPaint(
      style: TextStyle(fontSize: 128.0, color: Colors.white),
    );

    final textComponent = TextComponent(
      text: "",
      textRenderer: renderer,
      anchor: Anchor.center,
    );
    return textComponent;
  }
}
