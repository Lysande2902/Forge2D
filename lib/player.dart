import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'game.dart';
// Necesario para la extensión String.capitalize
import 'body_component_with_user_data.dart';

const playerSize = 5.0;

enum PlayerColor {
  pink,
  blue,
  green,
  yellow;

  static PlayerColor get randomColor =>
      PlayerColor.values[Random().nextInt(PlayerColor.values.length)];

  String get fileName =>
      'alien${toString().split('.').last.capitalize}_round.png';
}

class Player extends BodyComponentWithUserData<MyPhysicsGame>
    with DragCallbacks, TapCallbacks {
  Player(this.color, Vector2 position, Sprite sprite)
      : _sprite = sprite,
      super(
        renderBody: false,
        bodyDef: BodyDef()
          ..position = position
          ..type = BodyType.static
          ..angularDamping = 0.1
          ..linearDamping = 0.1,
        fixtureDefs: [
          FixtureDef(CircleShape()..radius = playerSize / 2)
            ..restitution = 0.4
            ..density = 0.75
            ..friction = 0.5,
        ],
      );

  final Sprite _sprite;
  final PlayerColor color;

  bool _hasBeenLaunched = false;
  bool _abilityUsed = false;

  @override
  Future<void> onLoad() {
    addAll([
      CustomPainterComponent(
        painter: _DragPainter(this),
        anchor: Anchor.center,
        size: Vector2(playerSize, playerSize),
        position: Vector2(0, 0),
      ),
      SpriteComponent(
        anchor: Anchor.center,
        sprite: _sprite,
        size: Vector2(playerSize, playerSize),
        position: Vector2(0, 0),
      ),
    ]);
    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!body.isAwake) {
      removeFromParent();
    }

    // Calcular los límites del mundo dinámicamente
    final worldWidth = game.size.x / game.camera.viewfinder.zoom;
    final worldLeft = -worldWidth / 2;
    final worldRight = worldWidth / 2;

    if (position.x > worldRight + 10 ||
        position.x < worldLeft - 10) {
      removeFromParent();
    }
  }

  Vector2 _dragStart = Vector2.zero();
  Vector2 _dragDelta = Vector2.zero();
  Vector2 get dragDelta => _dragDelta;

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (body.bodyType == BodyType.static) {
      _dragStart = event.localPosition;
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (body.bodyType == BodyType.static) {
      _dragDelta = event.localEndPosition - _dragStart;
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (body.bodyType == BodyType.static) {
      _hasBeenLaunched = true;
      children
          .whereType<CustomPainterComponent>()
          .firstOrNull
          ?.removeFromParent();
      body.setType(BodyType.dynamic);
      body.applyLinearImpulse(_dragDelta * -50);
      add(RemoveEffect(delay: 5.0));
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    if (_hasBeenLaunched && !_abilityUsed) {
      _useAbility();
    }
  }

  void _useAbility() {
    _abilityUsed = true;

    switch (color) {
      case PlayerColor.blue:
        // Habilidad: Dividirse en 3
        final originalVelocity = body.linearVelocity.clone();
        for (var i = -1; i < 2; i++) {
          game.world.add(
            Player(
              PlayerColor.blue,
              body.position.clone(),
              game.aliens.getSprite(PlayerColor.blue.fileName),
            )
              ..body.setType(BodyType.dynamic)
              ..body.linearVelocity = originalVelocity
              ..body.applyLinearImpulse(Vector2(i * 2000, -2000.0))
              ..add(RemoveEffect(delay: 3.0)),
          );
        }
        removeFromParent();
        break;
      case PlayerColor.yellow:
        // Habilidad: Impulso de velocidad
        body.applyLinearImpulse(body.linearVelocity.normalized() * 5000);
        break;
      case PlayerColor.green:
        // Habilidad: Aumentar masa
        for (final fixture in body.fixtures) {
          fixture.density = fixture.density * 8;
        }
        body.resetMassData();
        break;
      case PlayerColor.pink:
        // Sin habilidad especial
        break;
    }
  }
}

extension on String {
  String get capitalize =>
      characters.first.toUpperCase() + characters.skip(1).toLowerCase().join();
}

class _DragPainter extends CustomPainter {
  _DragPainter(this.player);

  final Player player;

  @override
  void paint(Canvas canvas, Size size) {
    if (player.dragDelta != Vector2.zero()) {
      var center = size.center(Offset.zero);
      canvas.drawLine(
        center,
        center + (player.dragDelta * -1).toOffset(),
        Paint()
          ..color = Colors.orange.withAlpha(180)
          ..strokeWidth = 0.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}