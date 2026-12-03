import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'services/processing_workmanager_dispatcher.dart';

const _skipIntroForIntegrationTests = bool.fromEnvironment(
  'CUTAWAN_DISABLE_INTRO',
);

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isAndroid) {
    await Workmanager().initialize(cutawanWorkmanagerDispatcher);
  }

  // Emulator parity tests exercise rendering, not the branded video intro.
  // Starting directly avoids holding Flutter's first frame while the
  // emulator initializes an unrelated video-player texture.
  if (_skipIntroForIntegrationTests) {
    runApp(const CutawanApp());
    return;
  }

  // Keep Android's plain launch background visible until the first video
  // frame is ready. This prevents a still logo or placeholder screen.
  binding.deferFirstFrame();

  VideoPlayerController? introController;
  try {
    final controller = VideoPlayerController.asset(
      'assets/cutawan_intro.mp4',
    );
    introController = controller;
    await controller.initialize().timeout(const Duration(seconds: 20));
    await controller.setLooping(false);
    await controller.setVolume(0);
  } catch (_) {
    try {
      await introController?.dispose().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Continue to the dashboard if the intro asset cannot be prepared.
    }
    introController = null;
  }

  runApp(
    CutawanApp(
      showIntro: introController != null,
      introController: introController,
    ),
  );
  binding.allowFirstFrame();
}
