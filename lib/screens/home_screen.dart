import 'package:flutter/material.dart';
import '../models/song.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final List<Song> songs = [
    Song(
      id: '1',
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      imageUrl:
          'https://i.scdn.co/image/ab67616d0000b2738863bc11d2aa12b54f5aeb36',
      duration: '3:20',
    ),
    Song(
      id: '2',
      title: 'Shape of You',
      artist: 'Ed Sheeran',
      imageUrl:
          'https://i.scdn.co/image/ab67616d0000b273ba5db46f4b838ef6027e6f96',
      duration: '3:53',
    ),
    Song(
      id: '3',
      title: 'Stay',
      artist: 'The Kid LAROI',
      imageUrl:
          'https://i.scdn.co/image/ab67616d0000b2734b2304e5b9a1e014d6f49b5d',
      duration: '2:21',
    ),
    Song(
      id: '4',
      title: 'Levitating',
      artist: 'Dua Lipa',
      imageUrl:
          'https://i.scdn.co/image/ab67616d0000b273bd26eda1ddd7c33f3b9b8c66',
      duration: '3:23',
    ),
    Song(
      id: '5',
      title: 'Peaches',
      artist: 'Justin Bieber',
      imageUrl:
          'https://i.scdn.co/image/ab67616d0000b273e6f407c7f3a0ec98845e4431',
      duration: '3:18',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.black,
        title: const Text(
          'My Music',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/library');
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];

          return GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/player',
                arguments: {'songs': songs, 'index': index},
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Hero(
                    tag: song.id,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[800],
                          child: const Icon(
                            Icons.music_note,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Tên bài + ca sĩ
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          song.artist,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Duration
                  Text(
                    song.duration,
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),

                  const SizedBox(width: 8),

                  const Icon(
                    Icons.play_circle_outline,
                    color: Colors.white,
                    size: 28,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
