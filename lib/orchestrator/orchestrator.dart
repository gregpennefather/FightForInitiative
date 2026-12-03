import 'dart:async';
import 'dart:ffi';
import 'dart:math';
import 'dart:ui';

import 'package:fight_for_initiative/field/spawn_point.dart';
import 'package:fight_for_initiative/fighter/archer/archer.dart';
import 'package:fight_for_initiative/fighter/fighter.dart';
import 'package:fight_for_initiative/fighter/mage/mage.dart';
import 'package:fight_for_initiative/fighter/warrior/warrior.dart';
import 'package:fight_for_initiative/game.dart';
import 'package:fight_for_initiative/orchestrator/fighter_type.dart';
import 'package:fight_for_initiative/orchestrator/orchestrator_countdown.dart';
import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:flutter/material.dart';

class Orchestrator extends Component with HasWorldReference<FFIWorld> {
  final double _radius = 30.0;
  late List<ComponentKey?> fighterKeys;
  late OrchestratorCountdown countdownComponent;

  bool fightStarted = false;

  Orchestrator() : super(key: ComponentKey.named("Orchestrator")) {
    fighterKeys = List<ComponentKey?>.filled(3, null);
  }

  int get fighterCount => fighterKeys.where((e) => e != null).length;

  int get unassignedFighters => fighterKeys.length - fighterCount;

  late List<Vector2> fighterPositions;

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();
    countdownComponent = OrchestratorCountdown(Vector2.zero(), 5);
    add(countdownComponent);
  }

  @override
  void update(double dt) {
    super.update(dt);
    var readyToFight =
        !fightStarted && fighterCount > 1 && world.field.spawnPointCount == 0;
    if (!countdownComponent.running && readyToFight) {
      countdownComponent.start();
    } else if (countdownComponent.running && !readyToFight) {
      countdownComponent.stop();
    }

    fighterPositions = getFighterPositions().map((e) => e.$2).toList();
  }


  @override
  void render(Canvas canvas) {
    super.render(canvas);
    fighterPositions.forEach((p) => canvas.drawCircle(p.toOffset(), 5.0, Paint()..color=Colors.purple));
    canvas.drawCircle(Offset.zero, 5,  Paint()..color=Colors.purple);
  }

  List<(ComponentKey, Vector2)> getFighterPositions() {
    var fighterPositions = fighterKeys
        .where((k) => k != null)
        .map((k) => (k,world.game.findByKey<Fighter>(k!)))
        .map((p) => (p.$1!, p.$2!.position as Vector2))
        .toList();
    fighterPositions.insertAll(
      fighterPositions.length,
      world.children.query<SpawnPoint>().map((sp) => (sp.key!, sp.position)),
    );
    return getSpacedPositions(fighterPositions);
  }

  void timerComplete() {
    print("timer complete");
    fightStarted = true;
  }

  void trySpawn(Vector2 position) {
    if (fighterKeys.any((cKey) => cKey == null)) {
      spawnFighter(position);
    } else {
      print("Cannot spawn more fighters");
    }
  }

  Future<void> spawnFighter(Vector2 position) async {
    world.add(randomFighter(position));
  }

  Fighter randomFighter(Vector2 position) {
    var keys = fighterKeys.indexed.where((e) => e.$2 == null).toList();
    var rnd = Random();
    FighterType selectedKey =
        FighterType.values[keys[keys.length > 1
                ? rnd.nextIntBetween(0, keys.length - 1)
                : 0]
            .$1];

    var newComponent = switch (selectedKey) {
      FighterType.archer => ArcherFighter(position, _radius),
      FighterType.mage => MageFighter(position, _radius),
      FighterType.warrior => WarriorFighter(position, _radius),
    };

    fighterKeys[selectedKey.index] = newComponent.key;
    return newComponent;
  }

  List<(ComponentKey,Vector2)> getSpacedPositions(List<(ComponentKey,Vector2)> fighters) {
    List<(ComponentKey, Vector2)> output = List.from(fighters);
    for (var i = 0; i < fighters.length; i++) {
      var self = fighters[i].$2;
      var a = self;
      for(var j = 0; j < fighters.length; j++) {
        if (i == j) continue;
        var b = fighters[j].$2;
        var d = (b - a).inverted();
        self = self + d;
      }
      output[i] = (output[i].$1, getIdlePoint(self, 300));
    }

    return output;
  }

  Vector2 getIdlePoint(Vector2 current, double idleDistance) {
    return current.normalized() * idleDistance;
  }
}
