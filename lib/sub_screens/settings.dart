import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;
  bool suggestionNotifications = false;
  bool syncFavorites = true;
  bool suggestionCards = true;
  bool useWallpapers = true;
  bool connectWithHealth = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Notifications
          SwitchListTile(
            title: const Text('Notifications'),
            value: notificationsEnabled,
            onChanged: (value) {
              setState(() {
                notificationsEnabled = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Suggestion notifications'),
            value: suggestionNotifications,
            onChanged: (value) {
              setState(() {
                suggestionNotifications = value;
              });
            },
          ),

          const Divider(),
          const ListTile(title: Text('favourites')),

          // Sync Favorites
          SwitchListTile(
            title: const Text('Sync favorites'),
            value: syncFavorites,
            onChanged: (value) {
              setState(() {
                syncFavorites = value;
              });
            },
          ),


          // Use Wallpapers
          SwitchListTile(
            title: const Text('Use wallpapers'),
            subtitle: const Text(
                'Set your own wallpaper for each room.'),
            value: useWallpapers,
            onChanged: (value) {
              setState(() {
                useWallpapers = value;
              });
            },
          ),

        ],
      ),
    );
  }
}
