


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/favorites_controller.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favController = Provider.of<FavoritesController>(context);

    return Scaffold(
      appBar: AppBar(title:  Center(child: Text("Favorites"))),
      body: favController.favorites.isEmpty
          ?  Center(child: Text("No favorites yet"))
          : ListView.builder(
              itemCount: favController.favorites.length,
              itemBuilder: (context, index) {
                final fav = favController.favorites[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Card(
                    child: ListTile(
                      title: Text(fav['name']),
                      trailing: IconButton(
                        icon:  Icon(Icons.delete),
                        onPressed: () {
                          favController.removeFavorite(fav['name']);
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
