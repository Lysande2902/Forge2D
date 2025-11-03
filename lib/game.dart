import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_kenney_xml/flame_kenney_xml.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'background.dart';
import 'brick.dart';
import 'enemy.dart';
import 'player.dart';
import 'ground.dart'; // Ruta corregida y groundSize importado

class MyPhysicsGame extends Forge2DGame with TapCallbacks {
  MyPhysicsGame()
      : super(
          gravity: Vector2(0, 10),
          camera: CameraComponent.withFixedResolution(
            width: 800,
            height: 600,
          ),
        );

  late final XmlSpriteSheet aliens;
  late final XmlSpriteSheet elements;
  late final XmlSpriteSheet tiles;

  // Variables para la puntuación y el temporizador
  int score = 0;
  double _elapsedTime = 0.0;
  late final TextComponent _scoreText;
  late final TextComponent _timerText;

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();

    FlameAudio.bgm.play('audio_game.mp3');

    final backgroundImage = await images.load('colored_grass.png');
    final spriteSheets = await Future.wait([
      XmlSpriteSheet.load(
        imagePath: 'spritesheet_aliens.png',
        xmlPath: 'spritesheet_aliens.xml',
      ),
      XmlSpriteSheet.load(
        imagePath: 'spritesheet_elements.png',
        xmlPath: 'spritesheet_elements.xml',
      ),
      XmlSpriteSheet.load(
        imagePath: 'spritesheet_tiles.png',
        xmlPath: 'spritesheet_tiles.xml',
      ),
    ]);

    aliens = spriteSheets[0]; // Ahora la asignación es válida
    elements = spriteSheets[1]; // Ahora la asignación es válida
    tiles = spriteSheets[2]; // Ahora la asignación es válida

    await world.add(Background(sprite: Sprite(backgroundImage)));
    await addGround();
    await addBoundaries();
    unawaited(addBricks().then((_) => addEnemies()));
    await addPlayer();

    // Inicializar los componentes de texto para el HUD
    _scoreText = TextComponent(
      text: 'Score: 0',
      position: Vector2(10, 10),
      anchor: Anchor.topLeft,
      textRenderer: TextPaint(
        style: const TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
    _timerText = TextComponent(
      text: 'Time: 0.0',
      position: Vector2(camera.viewport.size.x - 10, 10),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: const TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );

    // Añadir los textos a la cámara para que se queden fijos en la pantalla
    camera.viewport.addAll([_scoreText, _timerText]);
  }

  Future<void> addGround() async {
    // Usamos game.size y el zoom para calcular los límites del mundo visible
    final worldWidth = size.x / camera.viewfinder.zoom;
    final worldHeight = size.y / camera.viewfinder.zoom;
    final groundSprite = tiles.getSprite('grass.png');

    // Calcular la posición Y para el suelo, usando el borde inferior del mundo visible
    final groundY = (worldHeight / 2) - (groundSize / 2);

    final groundPieces = <Ground>[];
    // Iterar desde el borde izquierdo hasta el borde derecho del mundo visible
    // Hacemos el suelo 3 veces más ancho para que los objetos no se caigan por los lados.
    for (var x = -worldWidth * 1.5; x < worldWidth * 1.5; x += groundSize) {
      groundPieces.add(Ground(Vector2(x, groundY), groundSprite));
    }
    await world.addAll(groundPieces);
  }

  Future<void> addBoundaries() async {
    final worldWidth = size.x / camera.viewfinder.zoom;
    final worldHeight = size.y / camera.viewfinder.zoom;

    // Usamos el rectángulo visible de la cámara para definir los límites exactos.
    final visibleRect = camera.visibleWorldRect;
    final leftWall = visibleRect.left;
    final rightWall = visibleRect.right;
    final topWall = visibleRect.top;
    final bottomWall = visibleRect.bottom;

    // Creamos una cadena de puntos para los muros en forma de "U": Izquierda -> Abajo -> Derecha
    final screenBounds = [
      Vector2(leftWall, topWall), // Empezamos desde arriba a la izquierda
      Vector2(leftWall, bottomWall),
      Vector2(rightWall, bottomWall),
      Vector2(rightWall, topWall), // Terminamos arriba a la derecha
    ];

    await world.add(BodyComponent(
      bodyDef: BodyDef(),
      fixtureDefs: [
        FixtureDef(ChainShape()..createChain(screenBounds)),
      ],
    ));
  }

  final _random = Random();

  Future<void> addBricks() async {
    final worldHeight = size.y / camera.viewfinder.zoom;

    for (var i = 0; i < 5; i++) {
      final type = BrickType.randomType;
      final size = BrickSize.randomSize;
      await world.add(
        Brick(
          type: type,
          size: size,
          damage: BrickDamage.none,
          position: Vector2(
            _random.nextDouble() * 5 - 2.5,
            -worldHeight / 2 - (_random.nextDouble() * 5),
          ),
          sprites: brickFileNames(
            type,
            size,
          ).map((key, filename) => MapEntry(key, elements.getSprite(filename))),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  Future<void> addPlayer() async {
    final worldWidth = size.x / camera.viewfinder.zoom;
    final worldLeft = -worldWidth / 2;
    final color = PlayerColor.randomColor;
    await world.add(
      Player(
        color,
        Vector2(worldLeft * 2 / 3, 0), // Posicionar al jugador en el lado izquierdo
        aliens.getSprite(color.fileName),
      ),
    );
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    if (enemiesFullyAdded && world.children.whereType<Enemy>().isEmpty) {
      restart();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Actualizar temporizador
    _elapsedTime += dt;
    _timerText.text = 'Time: ${_elapsedTime.toStringAsFixed(1)}';


    // Si no hay un jugador en el mundo y todavía hay enemigos, añadir uno nuevo
    if (isMounted &&
        world.children.whereType<Player>().isEmpty &&
        world.children.whereType<Enemy>().isNotEmpty) {
      addPlayer();
    }

    if (isMounted &&
        enemiesFullyAdded &&
        world.children.whereType<Enemy>().isEmpty &&
        world.children.whereType<TextComponent>().isEmpty) {
      _handleWin();
      world.addAll(
        [
          (position: Vector2(0.5, 0.5), color: Colors.white),
          (position: Vector2.zero(), color: Colors.orangeAccent),
        ].map(
          (e) => TextComponent(
            text: 'You win!',
            anchor: Anchor.center,
            position: e.position,
            textRenderer: TextPaint(
              style: TextStyle(color: e.color, fontSize: 16),
            ),
          ),
        ),
      );
    }
  }

  Future<void> _handleWin() async {
    // 1. Obtener el usuario actual
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return; // No hacer nada si no hay usuario logueado

    try {
      // 2. Obtener el perfil actual del jugador
      final currentProfile = await Supabase.instance.client
          .from('profiles')
          .select('games_played, games_won, highest_score, best_time')
          .eq('id', user.id)
          .single();

      // 3. Calcular las nuevas estadísticas
      final newGamesPlayed = (currentProfile['games_played'] as int) + 1;
      final newGamesWon = (currentProfile['games_won'] as int) + 1;

      final currentHighest = currentProfile['highest_score'] as int;
      final newHighestScore = max(currentHighest, score);

      final currentBestTime = currentProfile['best_time'] as double?;
      double newBestTime = currentBestTime ?? _elapsedTime;
      if (currentBestTime != null && _elapsedTime < currentBestTime) {
        newBestTime = _elapsedTime;
      }

      // 4. Actualizar el perfil en la base de datos
      await Supabase.instance.client.from('profiles').update({
        'games_played': newGamesPlayed,
        'games_won': newGamesWon,
        'highest_score': newHighestScore,
        'best_time': newBestTime,
      }).eq('id', user.id);
    } catch (e) {
      // Opcional: Manejar errores, por ejemplo, si no se puede conectar a la DB.
      debugPrint("Error updating score: $e");
    }
  }

  void increaseScore(int points) {
    score += points;
    _scoreText.text = 'Score: $score';
  }

  var enemiesFullyAdded = false;

  void restart() {
    // Crea una lista de todos los componentes a eliminar para evitar errores de modificación concurrente.
    final componentsToRemove = world.children.where((c) => c is! Background).toList();
    
    // Elimina todos los componentes excepto el fondo.
    for (final component in componentsToRemove) {
      component.removeFromParent();
    }

    // Restablece el estado del juego y vuelve a construir el mundo.
    enemiesFullyAdded = false;
    score = 0;
    _elapsedTime = 0.0;
    _scoreText.text = 'Score: 0';
    addGround();
    addBoundaries();
    unawaited(addBricks().then((_) => addEnemies()));
    addPlayer();
  }

  Future<void> addEnemies() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    final worldRight = (size.x / camera.viewfinder.zoom) / 2;
    for (var i = 0; i < 3; i++) {
      final color = EnemyColor.randomColor;
      await world.add(
        Enemy(
          Vector2(worldRight / 3 + (_random.nextDouble() * 7 - 3.5), 0),
          aliens.getSprite(color.fileName),
          color,
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    enemiesFullyAdded = true;
  }
}