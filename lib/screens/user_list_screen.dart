import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/user_tile.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<User> _users = [];
  Set<int> _favoriteIds = {};
  bool _showFavoritesOnly = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final users = await ApiService.fetchUsers();
      final favorites = await StorageService.loadFavorites();

      setState(() {
        _users = users;
        _favoriteIds = favorites;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading users: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleFavorite(int userId) {
    setState(() {
      if (_favoriteIds.contains(userId)) {
        _favoriteIds.remove(userId);
      } else {
        _favoriteIds.add(userId);
      }
    });
    StorageService.saveFavorites(_favoriteIds);
  }

  void _toggleFilter() {
    setState(() {
      _showFavoritesOnly = !_showFavoritesOnly;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<User> displayedUsers = _showFavoritesOnly
        ? _users.where((user) => _favoriteIds.contains(user.id)).toList()
        : _users;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User List'),
        actions: [
          IconButton(
            icon: Icon(
              _showFavoritesOnly ? Icons.star : Icons.star_border,
              color: Colors.amber,
            ),
            onPressed: _toggleFilter,
            tooltip: _showFavoritesOnly ? 'Show All' : 'Show Favorites Only',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : displayedUsers.isEmpty
          ? const Center(child: Text('No users found.'))
          : ListView.builder(
        itemCount: displayedUsers.length,
        itemBuilder: (context, index) {
          final user = displayedUsers[index];
          final isFavorite = _favoriteIds.contains(user.id);
          return UserTile(
            user: user,
            isFavorite: isFavorite,
            onFavoriteToggle: () => _toggleFavorite(user.id),
          );
        },
      ),
    );
  }
}
