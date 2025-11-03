import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:forge2d_game/game.dart';

class Background extends SpriteComponent with HasGameReference<MyPhysicsGame> {
  Background({super.sprite})
      : super(anchor: Anchor.center, position: Vector2.zero());

  @override
  void onMount() {
    super.onMount();

    // Asegura que el tamaño del fondo coincida exactamente con la vista de la cámara.
    size = game.camera.visibleWorldRect.size.toVector2();
  }
}