import 'package:flutter/material.dart';
import 'dart:async';
import '../models/song.dart';
import '../data/favorite_songs.dart';

import 'package:palette_generator/palette_generator.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late List<Song> songs;
  late int currentIndex;
  late Song song;

  bool isPlaying = false;
  bool isFavorite = false;
  bool isInitialized = false;

  int currentSeconds = 0;
  int totalSeconds = 0;

  Timer? timer;

  Color dominantColor = Colors.black;

  // 🔧 parse "3:20" → seconds
  int parseDuration(String duration) {
    try {
      final parts = duration.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    } catch (e) {
      return 0;
    }
  }

  // 🔧 format seconds → mm:ss
  String formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  // 🎨 lấy màu từ ảnh (có chống crash)
  Future<void> updateBackgroundColor(String imageUrl) async {
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        NetworkImage(imageUrl),
      );

      if (!mounted) return;

      setState(() {
        dominantColor = palette.dominantColor?.color ?? Colors.black;
      });
    } catch (e) {
      // ❌ lỗi mạng → fallback
      if (!mounted) return;

      setState(() {
        dominantColor = Colors.black;
      });
    }
  }

  // ⏱ fake player
  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;

      if (currentSeconds < totalSeconds) {
        setState(() {
          currentSeconds++;
        });
      } else {
        t.cancel();
        setState(() {
          isPlaying = false;
        });
      }
    });
  }

  void loadSong() {
    timer?.cancel();

    song = songs[currentIndex];
    totalSeconds = parseDuration(song.duration);
    currentSeconds = 0;

    isFavorite = FavoriteSongs.favorites.any((s) => s.id == song.id);

    updateBackgroundColor(song.imageUrl);

    if (isPlaying) {
      startTimer();
    }
  }

  void nextSong() {
    setState(() {
      currentIndex = (currentIndex + 1) % songs.length;
      loadSong();
    });
  }

  void prevSong() {
    setState(() {
      currentIndex = (currentIndex - 1 + songs.length) % songs.length;
      loadSong();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ chỉ init 1 lần
    if (!isInitialized) {
      final args = ModalRoute.of(context)!.settings.arguments as Map;

      songs = args['songs'];
      currentIndex = args['index'];

      loadSong();
      isInitialized = true;
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [dominantColor, Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🔙 + ❤️
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          isFavorite = !isFavorite;

                          if (isFavorite) {
                            FavoriteSongs.favorites.add(song);
                          } else {
                            FavoriteSongs.favorites.removeWhere(
                              (s) => s.id == song.id,
                            );
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🎨 IMAGE
              Hero(
                tag: song.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    song.imageUrl,
                    width: 260,
                    height: 260,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        width: 260,
                        height: 260,
                        color: Colors.grey[800],
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 260,
                      height: 260,
                      color: Colors.grey[800],
                      child: const Icon(
                        Icons.music_note,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 🎵 TEXT
              Text(
                song.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                song.artist,
                style: TextStyle(color: Colors.grey[300], fontSize: 16),
              ),

              const SizedBox(height: 40),

              // ⏱ SLIDER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Slider(
                      value: currentSeconds.clamp(0, totalSeconds).toDouble(),
                      max: totalSeconds == 0 ? 1 : totalSeconds.toDouble(),
                      onChanged: (value) {
                        setState(() {
                          currentSeconds = value.toInt();
                        });
                      },
                      activeColor: Colors.white,
                      inactiveColor: Colors.grey,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatTime(currentSeconds),
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          formatTime(totalSeconds),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ▶️ CONTROLS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.skip_previous,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: prevSong,
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isPlaying = !isPlaying;

                        if (isPlaying) {
                          startTimer();
                        } else {
                          timer?.cancel();
                        }
                      });
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.black,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(
                      Icons.skip_next,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: nextSong,
                  ),
                ],
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/library');
                },
                child: const Text(
                  "Go to Library ❤️",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
