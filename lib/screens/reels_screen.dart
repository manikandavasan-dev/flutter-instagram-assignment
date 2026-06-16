import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/reel_widget.dart';
import '../services/auth_service.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final List<String> reelUsers = [
    "junior_vasan",
    "gowtham01",
    "kumaran1779",
    "haji_07",
    "raj_001",
  ];
  List<String> videos = [];
  late Box reelsBox;
  String currentUser = '';
  final AuthService authService = AuthService();

  List<int> likes = [0, 0, 0, 0, 0];

  List<bool> isLiked = [false, false, false, false, false];

  List<List<String>> globalComments = [[], [], [], [], []];

  @override
  void initState() {
    super.initState();

    currentUser = authService.getCurrentUser() ?? 'default';
    reelsBox = Hive.box('reels');

    if (reelsBox.get('videoPaths') == null) {
      reelsBox.put('videoPaths', [
        'assets/videos/video1.mp4',
        'assets/videos/video2.mp4',
        'assets/videos/video3.mp4',
        'assets/videos/video4.mp4',
        'assets/videos/video5.mp4',
      ]);
    }

    videos = List<String>.from(reelsBox.get('videoPaths'));

    for (int i = 0; i < videos.length; i++) {
      likes[i] = reelsBox.get('global_likes_$i', defaultValue: 0);

      isLiked[i] = reelsBox.get(
        'isLiked_${currentUser}_$i',
        defaultValue: false,
      );

      globalComments[i] = List<String>.from(
        reelsBox.get('global_comments_$i', defaultValue: []),
      );
    }
  }

  void _toggleLike(int index) {
    setState(() {
      isLiked[index] = !isLiked[index];

      if (isLiked[index]) {
        likes[index]++;
      } else {
        if (likes[index] > 0) {
          likes[index]--;
        }
      }

      reelsBox.put('global_likes_$index', likes[index]);
      reelsBox.put('isLiked_${currentUser}_$index', isLiked[index]);
    });
  }

  void showCommentDialog(int index) {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey.shade900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Add Comment",
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Enter Comment",
              hintStyle: TextStyle(color: Colors.grey.shade500),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade700),
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blue.shade700),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() {
                    globalComments[index].add(controller.text);
                  });

                  reelsBox.put('global_comments_$index', globalComments[index]);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Send"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: videos.isEmpty
          ? const Center(
              child: Text(
                "No videos found",
                style: TextStyle(color: Colors.white),
              ),
            )
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: videos.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    ReelWidget(videoPath: videos[index]),

                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.7),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 30,
                      left: 15,
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.grey,
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            reelUsers[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white, width: 1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "Follow",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Positioned(
                      right: 15,
                      bottom: 120,
                      child: Column(
                        children: [
                          Column(
                            children: [
                              IconButton(
                                icon: Icon(
                                  isLiked[index]
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isLiked[index]
                                      ? Colors.red
                                      : Colors.white,
                                  size: 38,
                                ),
                                onPressed: () => _toggleLike(index),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              Text(
                                likes[index].toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),

                          Column(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.comment,
                                  color: Colors.white,
                                  size: 38,
                                ),
                                onPressed: () => showCommentDialog(index),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              Text(
                                globalComments[index].length.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),

                          Column(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.share,
                                  color: Colors.white,
                                  size: 38,
                                ),
                                onPressed: () {
                                  Share.share(
                                    "Check out this reel! 🔥\n\nCreated with Flutter",
                                  );
                                },
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const Text(
                                "Share",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
