import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'favorite_provider.dart';

class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final favorite = context.watch<FavoriteProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Favoritos'),
      ),
      body: favorite.favoritos.isEmpty
          ? const Center(
              child: Text('Você ainda não favoritou nenhuma propriedade.'),
            )
          : ListView(
              children: favorite.favoritos.map((p) {
                return ListTile(
                  leading: Image.network(
                    p.urlImagem,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                  title: Text(p.local),
                  subtitle: Text(
                    '${p.host} • ★ ${p.avaliacao}\n${p.dates} • R\$${p.total}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.redAccent),
                    onPressed: () => favorite.removeFavorite(p),
                  ),
                );
              }).toList(),
            ),
    );
  }
}
