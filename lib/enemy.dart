import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart' hide Particle;
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
 
import 'game.dart';
import 'body_component_with_user_data.dart';

const enemySize = 5.0;

enum EnemyColor {
  pink(color: 'pink', boss: false),
  blue(color: 'blue', boss: false),
  green(color: 'green', boss: false),
  yellow(color: 'yellow', boss: false),
  pinkBoss(color: 'pink', boss: true),
  blueBoss(color: 'blue', boss: true),
  greenBoss(color: 'green', boss: true),
  yellowBoss(color: 'yellow', boss: true);

  final bool boss;
  final String color;

  const EnemyColor({required this.color, required this.boss});

  static EnemyColor get randomColor =>
      EnemyColor.values[Random().nextInt(EnemyColor.values.length)];

  String get fileName =>
      'alien${color.capitalize}_${boss ? 'suit' : 'square'}.png';
}

class Enemy extends BodyComponentWithUserData<MyPhysicsGame> with ContactCallbacks {
  final EnemyColor _enemyColor;

  Enemy(Vector2 position, Sprite sprite, this._enemyColor) // Este es el constructor correcto
      : super(
          renderBody: false,
          bodyDef: BodyDef()
            ..position = position
            ..type = BodyType.dynamic,
          fixtureDefs: [
            FixtureDef(
              PolygonShape()..setAsBoxXY(enemySize / 2, enemySize / 2),
              friction: 0.3,
            ),
          ],
          children: [
            SpriteComponent(
              anchor: Anchor.center,
              sprite: sprite,
              size: Vector2.all(enemySize),
            ),
          ],
        );

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    var impactVelocity =
        (contact.bodyA.linearVelocity - contact.bodyB.linearVelocity).length;
    if (impactVelocity > 35) {
      game.increaseScore(100); // Aumenta la puntuación en 100
      _createExplosion();
      removeFromParent();
    }
  }

  void _createExplosion() {
    final particle = ParticleSystemComponent(
      particle: TranslatedParticle(
        offset: position,
        child: Particle.generate(
          count: 15,
          lifespan: 0.5,
          generator: (i) => AcceleratedParticle(
            speed: Vector2(
                  Random().nextDouble() * 200 - 100,
                  Random().nextDouble() * -200,
                ) *
                0.5,
            child: CircleParticle(
              radius: 1.5,
              paint: Paint()..color = _getColorFromEnum(),
            ),
          ),
        ),
      ),
    );
    game.world.add(particle);
  }

  Color _getColorFromEnum() {
    switch (_enemyColor) {
      case EnemyColor.pink:
      case EnemyColor.pinkBoss:
        return Colors.pink.shade200;
      case EnemyColor.blue:
      case EnemyColor.blueBoss:
        return Colors.blue.shade200;
      case EnemyColor.green:
      case EnemyColor.greenBoss:
        return Colors.green.shade200;
      case EnemyColor.yellow:
      case EnemyColor.yellowBoss:
        return Colors.yellow.shade200;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Usar game.size y el zoom para obtener los límites del mundo de forma segura
    final worldWidth = game.size.x / game.camera.viewfinder.zoom;
    final worldLeft = -worldWidth / 2;
    final worldRight = worldWidth / 2;
    if (position.x > worldRight + 10 || position.x < worldLeft - 10) {
      removeFromParent();
    }
  }
}

extension on String {
  String get capitalize =>
      characters.first.toUpperCase() + characters.skip(1).toLowerCase().join();
}