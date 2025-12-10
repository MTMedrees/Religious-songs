import 'package:anached_denya/screens/add_container_screen.dart';
import 'package:flutter/material.dart';
import 'package:anached_denya/models/SmallButton.dart';
import 'package:anached_denya/models/widget_camel.dart';
import 'package:audioplayers/audioplayers.dart';

class EditContainerScreen extends StatefulWidget {
  final Map<String, dynamic> songData;

  const EditContainerScreen({super.key, required this.songData});

  @override
  State<EditContainerScreen> createState() => _EditContainerScreenState();
}

class _EditContainerScreenState extends State<EditContainerScreen> {
  late TextEditingController nameController;
  late TextEditingController wordsController;
  late TextEditingController notesController;

  final AudioPlayer audioPlayer = AudioPlayer();
  Duration total = Duration.zero;
  Duration position = Duration.zero;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.songData['name']);
    wordsController = TextEditingController(text: widget.songData['words']);
    notesController = TextEditingController(text: widget.songData['notes']);

    audioPlayer.onDurationChanged.listen((d) {
      if (!mounted) return;
      setState(() => total = d);
    });

    audioPlayer.onPositionChanged.listen((p) {
      if (!mounted) return;
      setState(() => position = p);
    });

    audioPlayer.onPlayerComplete.listen((event) {
      if (!mounted) return;
      setState(() {
        isPlaying = false;
        position = Duration.zero;
      });
    });
  }

  Future<void> seekForward(int seconds) async {
    final current = await audioPlayer.getCurrentPosition() ?? Duration.zero;
    final target = current + Duration(seconds: seconds);
    audioPlayer.seek(target);
  }

  Future<void> seekBackward(int seconds) async {
    final current = await audioPlayer.getCurrentPosition() ?? Duration.zero;
    final target = current - Duration(seconds: seconds);
    audioPlayer.seek(target < Duration.zero ? Duration.zero : target);
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return "$m:$s";
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    nameController.dispose();
    wordsController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final songPath = widget.songData['songPath'];

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF065F08),
                Color.fromARGB(211, 9, 124, 13),
                Color(0xFF065F08),
              ],
            ),
          ),
        ),
        title: const Center(
          child: Text(
            'الـتـفـاصــيـل',
            style: TextStyle(color: Colors.white, fontFamily: 'Kufam'),
          ),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () async {
              // افتح صفحة الإضافة (اللي بتعمل تحرير هنا) وانتظر النتيجة
              final updatedSong = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddContainerScreen(
                    songData: {
                      'name': nameController.text,
                      'words': wordsController.text,
                      'notes': notesController.text,
                      'songPath': songPath,
                    },
                  ),
                ),
              );

              // اذا رجعت بيانات محدثة حدث الشاشة وارجع النتيجة للـ HomeScreen
              if (updatedSong != null) {
                setState(() {
                  nameController.text = updatedSong['name'] ?? '';
                  wordsController.text = updatedSong['words'] ?? '';
                  notesController.text = updatedSong['notes'] ?? '';
                });

                // ارجع النتيجة للي فتح صفحة التفاصيل (HomeScreen)
                Navigator.pop(context, updatedSong);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 15),
            widgetKamel(
              names: 'أسم الأنشودة',
              controller: nameController,
              line: 1,
              readOnly: true,
            ),
            widgetKamel(
              names: 'كلمات الأنشودة',
              controller: wordsController,
              line: 15,
              readOnly: true,
            ),
            widgetKamel(
              names: 'ملاحظات',
              controller: notesController,
              line: 4,
              readOnly: true,
            ),

            if (songPath != null) ...[
              const SizedBox(height: 10),

              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: IconButton(
                      icon: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 30,
                        color: const Color(0xFF0B8F0F),
                      ),
                      onPressed: () async {
                        if (isPlaying) {
                          await audioPlayer.pause();
                        } else {
                          await audioPlayer.play(DeviceFileSource(songPath));
                        }
                        setState(() => isPlaying = !isPlaying);
                      },
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Slider(
                          value: position.inSeconds.toDouble(),
                          max: total.inSeconds.toDouble() == 0
                              ? 1
                              : total.inSeconds.toDouble(),
                          min: 0,
                          activeColor: const Color(0xFF0B8F0F),
                          inactiveColor: const Color.fromARGB(57, 11, 143, 15),
                          onChanged: (value) async {
                            final newPos = Duration(seconds: value.toInt());
                            await audioPlayer.seek(newPos);
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 15),
                              child: Text(
                                _formatDuration(position),
                                style: const TextStyle(
                                  color: Color(0xFF0B8F0F),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: Text(
                                _formatDuration(total),
                                style: const TextStyle(
                                  color: Color(0xFF0B8F0F),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SmallButton(
                      icon: Icons.fast_rewind,
                      number: '10',
                      onPressed: () => seekBackward(10),
                    ),
                    SmallButton(
                      icon: Icons.fast_rewind,
                      number: '5',
                      iconSize: 18,
                      height: 40,
                      onPressed: () => seekBackward(5),
                    ),
                    SmallButton(
                      icon: Icons.fast_forward,
                      number: '5',
                      iconSize: 18,
                      height: 40,
                      onPressed: () => seekForward(5),
                    ),
                    SmallButton(
                      icon: Icons.fast_forward,
                      number: '10',
                      onPressed: () => seekForward(10),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
