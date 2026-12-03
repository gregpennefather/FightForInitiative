import 'package:fight_for_initiative/fighter/fighter.dart';
import 'package:fight_for_initiative/fighter/palettes.dart';
import 'package:flame/extensions.dart';
import 'package:flame_state_machine/flame_state_machine.dart';
import 'package:flutter/rendering.dart';

class IdleState<T extends Fighter> extends State<T> {
  late Paint bodyPaint;
  late Paint outlinePaint;

  IdleState(FighterPalette palette) {
    bodyPaint = palette.body.paint();
    outlinePaint = palette.bodyOutline.paint();
  }

  @override
  void onEnter(T owner, [State<T>? from]) {
    owner.outlinePaint = outlinePaint
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    owner.paint = bodyPaint;
  }

  @override
  void onUpdate(double dt, T owner) {
    // var positions = owner.world.orchestrator.fighterPositions().where(
    //   (p) => p != owner.position,
    // );

    // var dist = Vector2.zero() - owner.absoluteCenter;
    // owner.desiredPosition =
    //     owner.center.normalized() * 300 -
    //     owner.center; //dist.normalized() * -300;

    // // for (final other in positions) {
    // //   owner.desiredPosition += (other - owner.absoluteCenter).normalized() * -50;
    // // }
    // var slowRadius = owner.size.length * 2;

    // var desiredVelocity =
    //     (owner.desiredPosition - owner.absoluteCenter).normalized() *
    //     owner.maxVelocity;
    // if (desiredVelocity.length < slowRadius) {
    //   print("slowing ${desiredVelocity.length / slowRadius}");
    //   desiredVelocity *= (desiredVelocity.length / slowRadius);
    // }
    // var steering = desiredVelocity - owner.velocity;
    // steering = steering / owner.mass;
    // owner.velocity += owner.velocity + steering;
    // print(owner.velocity);

    // owner.velocity.clampLength(0, 100);

    super.onUpdate(dt, owner);
  }
}
