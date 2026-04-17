import 'package:flutter/material.dart';
import '../data/favorite_songs.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  Widget build(BuildContext context) {
    final favorites = FavoriteSongs.favorites;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Your Library ❤️'),
        backgroundColor: Colors.black,
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                'No favorite songs yet 🎵',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final song = favorites[index];

                return ListTile(
                  leading: Image.network(
                    song.imageUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(
                    song.title,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    song.artist,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        FavoriteSongs.favorites.removeAt(index);
                      });
                    },
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/player',
                      arguments: {'songs': favorites, 'index': index},
                    );
                  },
                );
              },
            ),
    );
  }
}
