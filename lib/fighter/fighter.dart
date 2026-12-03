import 'dart:ui';
import 'package:fight_for_initiative/fighter/dead.state.dart';
import 'package:fight_for_initiative/fighter/idle.state.dart';
import 'package:fight_for_initiative/game.dart';
import 'package:flame/components.dart';
import 'package:flame_state_machine/flame_state_machine.dart';
import 'package:flutter/material.dart' hide State;

class Fighter extends CircleComponent
    with HasStates<Fighter>, HasWorldReference<FFIWorld>, HasGameReference {
  @override
  late final StateMachine<Fighter> stateMachine;
  late Paint outlinePaint;
  bool isAlive = true;

  Vector2 desiredPosition = Vector2.zero();
  Vector2 desiredOffset = Vector2.zero();
  Vector2 steering = Vector2.zero();

  Vector2 velocity = Vector2.zero();
  late final double maxVelocity = 200;
  late final double mass = 10;

  Vector2 get localCenter => size / 2;
  Vector2 get globalCenter => position + localCenter;

  Fighter(
    Vector2 position,
    double radius,
    State<Fighter> idleState,
    State<Fighter> deadState,
    ComponentKey? key,
  ) : super(
        radius: radius,
        position: position,
        anchor: Anchor.center,
        paint: Paint(),
        priority: 5,
        key: key,
      ) {
    stateMachine = StateMachine<Fighter>(owner: this, initialState: idleState);
    stateMachine.register(
      to: (deadState),
      guard: (fighter) => !fighter.isAlive,
      priority: 100,
    );
  }

  registerStates(IdleState idle, DeadState dead) {}

  @override
  void update(double dt) {
    var positions = world.orchestrator.getFighterPositions();

    // var a = position;
    // var b = Vector2(100,100);
    // var d = (b - a) * 1.1;
    // var desiredPosition = a + d;


    // final direction = desiredPosition.normalized();
    // final offset = direction * 300 - position;
    // final distance = offset.length;
    var t = positions.where((element) => element.$1 == key).first;
    desiredOffset = t.$2 - position;
    var desiredVelocity = desiredOffset.normalized() * maxVelocity;
    var distance = desiredVelocity.length;
    if (distance < size.x * 2) {
      desiredVelocity = desiredVelocity * (distance / (size.x*2));
    }
    steering = desiredVelocity - velocity;

    velocity = (velocity + steering);
    velocity.clampLength(0, 100);

    position += velocity * dt;

    super.update(dt);
  }

  @override
  Future<void> render(Canvas canvas) async {
    super.render(canvas);
    canvas.drawCircle(Offset(radius, radius), radius, outlinePaint);
    var pa = positionOfAnchor(Anchor.center);
    canvas.drawCircle(
      localCenter.toOffset(),
      2,
      Paint()..color = Colors.yellow,
    );

    // var p0 = -transform.offset;
    // var p1 = -absoluteCenter + p0;
    // canvas.drawLine(Offset(p0.x, p0.y), Offset(desiredPosition.x, desiredPosition.y), Paint()..color=Colors.redAccent);
    // canvas.drawLine(
    //   Offset(p1.x, p1.y),
    //   p0.toOffset(),
    //   Paint()..color = Colors.green,
    // );
    // canvas.drawLine((desiredOffset - transform.offset).toOffset(), -transform.offset.toOffset(), Paint()..color = Colors.blue,);
    // canvas.drawLine((steering - transform.offset).toOffset(), -transform.offset.toOffset(), Paint()..color = Colors.green,);
    // canvas.drawCircle(
    //   (desiredOffset - transform.offset).toOffset(),
    //   5,
    //   Paint()..color = Colors.orange,
    // );
  }

  void killed() async {
    isAlive = false;
  }
}
