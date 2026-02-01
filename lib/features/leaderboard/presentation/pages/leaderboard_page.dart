import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/leaderboard_provider.dart';
import '../../../seasons/domain/services/season_service.dart';
import '../../../../injection_container.dart' as di;

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  @override
  void initState() {
    super.initState();
    // Load leaderboard on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeaderboardProvider>().loadLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leaderboard")),
      body: Consumer<LeaderboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.users.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.users.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadLeaderboard(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final users = provider.users;

          return RefreshIndicator(
            onRefresh: () => provider.refreshLeaderboard(),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Builder(
                        builder: (context) {
                          final seasonService = di.sl<SeasonService>();
                          final daysRemaining =
                              seasonService.getDaysRemaining();
                          return Text(
                            "Season ends in $daysRemaining day${daysRemaining != 1 ? 's' : ''}",
                            style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          );
                        },
                      ),
                      Builder(
                        builder: (context) {
                          final seasonService = di.sl<SeasonService>();
                          final seasonNumber = seasonService.getCurrentSeason();
                          return Chip(
                            label: Text("Season $seasonNumber"),
                            backgroundColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.white
                                    : Colors.purple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? const Color.fromARGB(255, 131, 103, 136)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            labelStyle: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? Colors.purple
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            elevation:
                                Theme.of(context).brightness == Brightness.light
                                    ? 4
                                    : 0,
                            shadowColor: Colors.purple.withOpacity(0.3),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: users.isEmpty
                      ? const Center(
                          child: Text(
                            'No users yet. Complete habits to join the leaderboard!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.00),
                                Theme.of(context)
                                    .scaffoldBackgroundColor
                                    .withOpacity(0.5),
                              ],
                            ),
                          ),
                          child: ListView.builder(
                            padding: const EdgeInsets.only(top: 12),
                            itemCount: users.length,
                            itemBuilder: (context, index) {
                              final user = users[index];
                              final isMe = user.isMe;
                              return Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: isMe &&
                                          Theme.of(context).brightness ==
                                              Brightness.light
                                      ? 6
                                      : 0,
                                  vertical: isMe ? 6 : 0,
                                ),
                                decoration: isMe &&
                                        Theme.of(context).brightness ==
                                            Brightness.light
                                    ? BoxDecoration(
                                        color: const Color.fromARGB(
                                            255, 143, 138, 230),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color.fromARGB(
                                              255, 127, 120, 237),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Theme.of(
                                              context,
                                            )
                                                .colorScheme
                                                .primary
                                                .withOpacity(0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      )
                                    : null,
                                child: Card(
                                  color: isMe
                                      ? (Theme.of(context).brightness ==
                                              Brightness.light
                                          ? Colors.transparent
                                          : Theme.of(
                                              context,
                                            )
                                              .colorScheme
                                              .primary
                                              .withOpacity(0.2))
                                      : null,
                                  elevation: isMe &&
                                          Theme.of(context).brightness ==
                                              Brightness.light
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
                                          : Theme.of(context)
                                              .colorScheme
                                              .surfaceVariant,
                                      child: Text(
                                        "${user.rank}",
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
                                      user.name,
                                      style: TextStyle(
                                        color: isMe
                                            ? Colors.white
                                            : Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.color,
                                        fontWeight: isMe
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    trailing: Text(
                                      "🔥 ${user.streak}",
                                      style:
                                          const TextStyle(color: Colors.orange),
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
        },
      ),
    );
  }
}
