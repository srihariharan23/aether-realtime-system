import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'raid_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aether Event',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF121212),
        useMaterial3: true,
      ),
      home: const WorldEventScreen(),
    );
  }
}

class WorldEventScreen extends StatefulWidget {
  const WorldEventScreen({super.key});

  @override
  State<WorldEventScreen> createState() => _WorldEventScreenState();
}

class _WorldEventScreenState extends State<WorldEventScreen> {
  late RaidService raidService;
  late FirebaseFirestore firestore;
  Timer? timer;
  int countdownMs = 100000;
  bool isJoined = false;
  String joinMessage = '';

  final TextEditingController chatController = TextEditingController();
  final List<String> chatMessages = <String>[];

  @override
  void initState() {
    super.initState();
    firestore = FakeFirebaseFirestore();
    
    // Seed initial data for the Fake UI environment
    firestore.collection('events').doc('dragon_raid').set(<String, dynamic>{
      'slots_filled': 0,
      'max_slots': 15,
    });

    raidService = RaidService(firestore: firestore);

    timer = Timer.periodic(const Duration(milliseconds: 100), (Timer t) {
      if (mounted) {
        setState(() {
          countdownMs -= 100;
          if (countdownMs <= 0) {
            countdownMs = 0;
            t.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    chatController.dispose();
    super.dispose();
  }

  Future<void> onJoinRaid() async {
    final bool success = await raidService.joinRaid(userId: 'player_1');
    if (mounted) {
      setState(() {
        isJoined = success;
        joinMessage = success ? "Successfully joined!" : "Raid full!";
      });
    }
  }

  void onSendMessage() {
    if (chatController.text.isNotEmpty) {
      setState(() {
        chatMessages.add(chatController.text);
      });
      chatController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('World Event: Dragon Raid'),
        backgroundColor: Colors.deepPurple[900],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.deepPurple[800]?.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.deepPurpleAccent, width: 2),
              ),
              child: Column(
                children: <Widget>[
                  const Text(
                    'World Boss Spawns In:',
                    style: TextStyle(fontSize: 18, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(countdownMs / 1000).toStringAsFixed(1)}s',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                      shadows: <Shadow>[
                        Shadow(blurRadius: 10.0, color: Colors.red, offset: Offset(0, 0))
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isJoined ? Colors.green : Colors.redAccent,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: countdownMs > 0 && !isJoined ? onJoinRaid : null,
              child: Text(
                isJoined ? 'Joined Raid' : 'Join Raid (15 Slots)',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            if (joinMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Text(
                  joinMessage,
                  style: TextStyle(
                    color: isJoined ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 32),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Engagement Chat',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: chatMessages.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.deepPurpleAccent,
                            child: Icon(Icons.person, size: 16, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10.0),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple[800]?.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                chatMessages[index],
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: chatController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Command your allies...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.black45,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    onSubmitted: (_) => onSendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.deepPurpleAccent,
                  radius: 24,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: onSendMessage,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
