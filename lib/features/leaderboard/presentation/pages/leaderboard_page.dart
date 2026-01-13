import 'package:flutter/material.dart';
import 'package:motivationapp/core/theme/app_theme.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock Data
    final List<Map<String, dynamic>> users = List.generate(
      20,
      (index) => {
        'rank': index + 1,
        'name': "User ${index + 950}",
        'streak': 30 - index,
        'isMe': index == 5,
      },
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Leaderboard")),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Season ends in 2 days",
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                Chip(
                  label: const Text("Season 4"),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.light
                      ? Colors.white
                      : Colors.purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: Theme.of(context).brightness == Brightness.light
                          ? const Color.fromARGB(255, 131, 103, 136)
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  labelStyle: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.purple
                        : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  elevation: Theme.of(context).brightness == Brightness.light
                      ? 4
                      : 0,
                  shadowColor: Colors.purple.withOpacity(0.3),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).primaryColor.withOpacity(0.00),
                    Theme.of(context).scaffoldBackgroundColor.withOpacity(0.5),
                  ],
                ),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 12),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  final isMe = user['isMe'] as bool;
                  return Container(
                    margin: EdgeInsets.symmetric(
                      horizontal:
                          isMe &&
                              Theme.of(context).brightness == Brightness.light
                          ? 6
                          : 0,
                      vertical: isMe ? 6 : 0,
                    ),
                    decoration:
                        isMe && Theme.of(context).brightness == Brightness.light
                        ? BoxDecoration(
                            color: const Color.fromARGB(255, 143, 138, 230),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color.fromARGB(255, 127, 120, 237),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          )
                        : null,
                    child: Card(
                      color: isMe
                          ? (Theme.of(context).brightness == Brightness.light
                                ? Colors.transparent
                                : Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.2))
                          : null,
                      elevation:
                          isMe &&
                              Theme.of(context).brightness == Brightness.light
                          ? 0
                          : 4,
                      shadowColor: Colors.transparent,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: index < 3
                              ? Colors.amber
                              : Theme.of(context).colorScheme.surfaceVariant,
                          child: Text(
                            "${user['rank']}",
                            style: TextStyle(
                              color: index < 3
                                  ? Colors.white
                                  : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        title: Text(
                          user['name'],
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black,
                            fontWeight: isMe
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        trailing: Text(
                          "🔥 ${user['streak']}",
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
