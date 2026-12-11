import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'components/ball_component.dart';
import 'components/brick_component.dart';
import 'components/paddle_component.dart';
import 'components/floating_text.dart';
import 'components/particle_system.dart';
import 'levels/level_data.dart';
import '../models/level_model.dart';
import '../core/storage_manager.dart';
import '../core/audio_manager.dart';

class BrickBreakerGame extends FlameGame with PanDetector {
  int levelNumber;
  late LevelModel levelModel;
  final List<BallComponent> balls = [];
  final List<BrickComponent> bricks = [];
  late PaddleComponent paddle;

  Vector2 aimVector = Vector2(0, -1);
  bool isAiming = false;
  bool isTurnActive = false;
  int score = 0;
  int ballCount = 1; // Single ball mode
  int ballsToSpawn = 0;
  double spawnTimer = 0;
  Vector2? launchPosition;
  double animOffset = 0;

  Function(int score, bool victory)? onGameEnded;

  BrickBreakerGame({required this.levelNumber});

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final levels = LevelData.generate100Levels();
    levelModel = levels.firstWhere(
      (l) => l.levelNumber == levelNumber,
      orElse: () => levels.first,
    );

    double paddleWidth = 100;
    launchPosition = Vector2(size.x / 2, size.y - 65);
    paddle = PaddleComponent(
      position: Vector2(size.x / 2 - paddleWidth / 2, size.y - 65),
      size: Vector2(paddleWidth, 18),
    );
    add(paddle);

    spawnBricks();
  }

  void spawnBricks() {
    double marginX = 20;
    double startY = 85;
    double brickWidth = (size.x - (marginX * 2) - (6 * 6)) / 7;
    double brickHeight = 28;

    for (var bc in levelModel.bricks) {
      double x = marginX + bc.col * (brickWidth + 6);
      double y = startY + bc.row * (brickHeight + 6);

      final brick = BrickComponent(
        position: Vector2(x, y),
        size: Vector2(brickWidth, brickHeight),
        health: bc.health,
        type: bc.type,
        gridRow: bc.row,
        gridCol: bc.col,
      );
      bricks.add(brick);
      add(brick);
    }
  }

  @override
  void onPanStart(DragStartInfo info) {
    final touchPos = info.eventPosition.global;
    if (!isTurnActive) {
      isAiming = true;
      _handleTouchAimAndMove(touchPos, Vector2.zero());
    }
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    final touchPos = info.eventPosition.global;
    final delta = info.delta.global;

    if (!isTurnActive) {
      isAiming = true;
      _handleTouchAimAndMove(touchPos, delta);
    } else {
      paddle.position.x += delta.x;
      paddle.position.x = paddle.position.x.clamp(0, size.x - paddle.size.x);
    }
  }

  void _handleTouchAimAndMove(Vector2 touchPos, Vector2 delta) {
    if (touchPos.y >= paddle.position.y - 40) {
      paddle.position.x += delta.x;
      paddle.position.x = paddle.position.x.clamp(0, size.x - paddle.size.x);
    }

    launchPosition = Vector2(paddle.position.x + paddle.size.x / 2, paddle.position.y - 12);

    Vector2 diff = touchPos - launchPosition!;
    if (diff.y < 0) {
      Vector2 newAim = diff.normalized();
      newAim.y = newAim.y.clamp(-0.98, -0.15);
      aimVector = newAim.normalized();
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    if (isAiming && !isTurnActive) {
      isAiming = false;
      shootBalls();
    }
  }

  void shootBalls() {
    isTurnActive = true;
    ballsToSpawn = ballCount;
    spawnTimer = 0;
    AudioManager.playLaunch();
  }

  void _spawnSingleBall() {
    launchPosition = Vector2(paddle.position.x + paddle.size.x / 2, paddle.position.y - 12);
    final ball = BallComponent(
      position: launchPosition!.clone(),
      velocity: aimVector * 580,
    );
    balls.add(ball);
    add(ball);
    ball.launch(aimVector);
  }

  @override
  void render(Canvas canvas) {
    // Mission Grid Background
    final bgPaint = Paint()..color = const Color(0xFF050814);
    canvas.drawRect(size.toRect(), bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B).withOpacity(0.4)
      ..strokeWidth = 1;

    for (double x = 0; x < size.x; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), gridPaint);
    }
    for (double y = 0; y < size.y; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), gridPaint);
    }

    // Bottom Danger Laser Line
    final dangerPaint = Paint()
      ..color = const Color(0xFFFF0055)
      ..strokeWidth = 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(Offset(0, size.y - 110), Offset(size.x, size.y - 110), dangerPaint);

    super.render(canvas);

    // Wall-Reflecting Trajectory Ray
    if (isAiming && !isTurnActive) {
      final paint = Paint()
        ..color = const Color(0xFF00F0FF)
        ..style = PaintingStyle.fill;

      Vector2 startOrigin = Vector2(paddle.position.x + paddle.size.x / 2, paddle.position.y - 8);
      Vector2 rayDir = aimVector.normalized();
      double stepDist = 18;

      Vector2 current = startOrigin + (rayDir * (animOffset % stepDist));
      Vector2 step = rayDir * stepDist;

      for (int i = 0; i < 28; i++) {
        current += step;

        // Bounce off Left Wall
        if (current.x <= 12) {
          current.x = 12;
          rayDir.x = rayDir.x.abs();
          step = rayDir * stepDist;
        }
        // Bounce off Right Wall
        else if (current.x >= size.x - 12) {
          current.x = size.x - 12;
          rayDir.x = -rayDir.x.abs();
          step = rayDir * stepDist;
        }

        if (current.y <= 60) break;

        bool hitBrick = false;
        for (var brick in bricks) {
          if (brick.toRect().contains(Offset(current.x, current.y))) {
            hitBrick = true;
            break;
          }
        }

        canvas.drawCircle(Offset(current.x, current.y), 3.5, paint);

        if (hitBrick) break;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    animOffset += dt * 40;

    if (isTurnActive && ballsToSpawn > 0) {
      spawnTimer += dt;
      if (spawnTimer >= 0.1) {
        spawnTimer = 0;
        _spawnSingleBall();
        ballsToSpawn--;
      }
    }

    if (!isTurnActive) return;

    int subSteps = 4;
    double subDt = dt / subSteps;

    for (int step = 0; step < subSteps; step++) {
      for (var ball in List.from(balls)) {
        if (!ball.isMoving) continue;

        // Anti-Stuck Velocity Guard
        if (ball.velocity.y.abs() < 60) {
          ball.velocity.y = ball.velocity.y < 0 ? -120 : 120;
        }

        ball.position += ball.velocity * subDt;

        // Wall Bounces
        if (ball.position.x - ball.radius < 0) {
          ball.position.x = ball.radius;
          ball.velocity.x = ball.velocity.x.abs();
        } else if (ball.position.x + ball.radius > size.x) {
          ball.position.x = size.x - ball.radius;
          ball.velocity.x = -ball.velocity.x.abs();
        }

        if (ball.position.y - ball.radius < 60) {
          ball.position.y = 60 + ball.radius;
          ball.velocity.y = ball.velocity.y.abs();
        }

        // Bottom Out Check
        if (ball.position.y > size.y) {
          onBallLost(ball);
          continue;
        }

        // Paddle Collision Check
        Rect ballRect = ball.toRect();
        Rect paddleRect = paddle.toRect();

        if (ball.velocity.y > 0 && ballRect.overlaps(paddleRect)) {
          AudioManager.playHit();
          double paddleCenter = paddle.position.x + paddle.size.x / 2;
          double hitPoint = (ball.position.x - paddleCenter) / (paddle.size.x / 2);
          hitPoint = hitPoint.clamp(-0.85, 0.85);

          double speed = ball.velocity.length;
          ball.velocity = Vector2(hitPoint * 0.8, -1.0).normalized() * speed;
          ball.position.y = paddle.position.y - ball.radius - 1;
        }

        // Brick Collisions Check
        for (var brick in List.from(bricks)) {
          Rect brRect = brick.toRect();
          if (ball.toRect().overlaps(brRect)) {
            brick.hit(1);
            score += 10;
            AudioManager.playHit();

            Rect overlap = ball.toRect().intersect(brRect);
            if (overlap.width < overlap.height) {
              if (ball.position.x < brick.position.x + brick.size.x / 2) {
                ball.position.x = brick.position.x - ball.radius - 1;
                ball.velocity.x = -ball.velocity.x.abs();
              } else {
                ball.position.x = brick.position.x + brick.size.x + ball.radius + 1;
                ball.velocity.x = ball.velocity.x.abs();
              }
            } else {
              if (ball.position.y < brick.position.y + brick.size.y / 2) {
                ball.position.y = brick.position.y - ball.radius - 1;
                ball.velocity.y = -ball.velocity.y.abs();
              } else {
                ball.position.y = brick.position.y + brick.size.y + ball.radius + 1;
                ball.velocity.y = ball.velocity.y.abs();
              }
            }
            break;
          }
        }
      }
    }
  }

  void destroyBrick(BrickComponent brick) {
    bricks.remove(brick);
    brick.removeFromParent();
    AudioManager.playDestroy();

    BrickParticle.spawnBurst(this, brick.position + brick.size / 2, brick.color);

    add(FloatingText(
      text: '+50',
      position: brick.position.clone(),
      color: const Color(0xFFFFE600),
    ));

    if (bricks.isEmpty) {
      endGame(true);
    }
  }

  void onBallLost(BallComponent ball) {
    balls.remove(ball);
    ball.removeFromParent();

    if (balls.isEmpty && ballsToSpawn == 0 && isTurnActive) {
      isTurnActive = false;
      advanceTurn();
    }
  }

  void advanceTurn() {
    for (var brick in bricks) {
      brick.position.y += 34;
      if (brick.position.y >= size.y - 120) {
        endGame(false);
        return;
      }
    }
  }

  void endGame(bool victory) {
    isTurnActive = false;
    StorageManager.setHighScore(score);
    if (victory) {
      AudioManager.playVictory();
      int unlocked = StorageManager.getUnlockedLevel();
      if (levelNumber >= unlocked) {
        StorageManager.setUnlockedLevel(levelNumber + 1);
      }
    } else {
      AudioManager.playGameOver();
    }
    if (onGameEnded != null) {
      onGameEnded!(score, victory);
    }
  }
}
