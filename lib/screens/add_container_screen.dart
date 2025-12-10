import 'dart:async';
import 'package:anached_denya/models/SmallButton.dart';
import 'package:anached_denya/models/button_screen.dart';
import 'package:anached_denya/models/widget_camel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AddContainerScreen extends StatefulWidget {
  final Map<String, dynamic>? songData;

  const AddContainerScreen({super.key, this.songData});

  @override
  State<AddContainerScreen> createState() => _AddContainerScreenState();
}

class _AddContainerScreenState extends State<AddContainerScreen> {
  final nameController = TextEditingController();
  final wordsController = TextEditingController();
  final notesController = TextEditingController();
  bool songAdded = false;
  String? songPath;

  final AudioPlayer audioPlayer = AudioPlayer();
  Duration total = Duration.zero;
  Duration position = Duration.zero;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();

    if (widget.songData != null) {
      nameController.text = widget.songData!['name'] ?? '';
      wordsController.text = widget.songData!['words'] ?? '';
      notesController.text = widget.songData!['notes'] ?? '';
      songPath = widget.songData!['songPath'];
      songAdded = songPath != null;
    }

    // ********* أهم جزء: Listeners *********
    audioPlayer.onDurationChanged.listen((Duration d) {
      if (mounted) setState(() => total = d);
    });

    audioPlayer.onPositionChanged.listen((Duration p) {
      if (mounted) setState(() => position = p);
    });

    audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          position = Duration.zero;
          isPlaying = false;
        });
      }
    });
  }

  Future<void> seekForward(int seconds) async {
    final target = position + Duration(seconds: seconds);
    await audioPlayer.seek(target);
  }

  Future<void> seekBackward(int seconds) async {
    final back = position - Duration(seconds: seconds);
    await audioPlayer.seek(back < Duration.zero ? Duration.zero : back);
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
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
            'أضــافـة أنـشودة',
            style: TextStyle(color: Colors.white, fontFamily: 'Kufam'),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 15),

            widgetKamel(
              names: 'أسم الأنشودة',
              controller: nameController,
              line: 1,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 30, right: 8, left: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 120, // تعديل حسب الحاجة
                        height: 30, // ارتفاع الزر
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF065F08),
                                Color(0xFF0B8F0F),
                                Color(0xFF065F08),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromARGB(144, 0, 0, 0),
                                offset: Offset(0, 0),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              String text = wordsController.text;
                              List<String> lines = text
                                  .split(RegExp(r'\n|\.'))
                                  .map((l) => l.trim())
                                  .where((l) => l.isNotEmpty)
                                  .toList();
                              wordsController.text = lines.join('\n');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.format_align_left,
                                  color: Colors.white,
                                  size: 10,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'تنسيق الكلمات',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Kufam',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const Text(
                        'كلمات الأنشودة',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 4, 83, 5),
                          fontFamily: 'Kufam',
                        ),
                      ),
                    ],
                  ),
                ),

                // صندوق النص أسفل السطر
                widgetKamel(names: '', controller: wordsController, line: 13),
              ],
            ),

            widgetKamel(names: "ملاحظات", controller: notesController, line: 5),
            const SizedBox(height: 20),

            // زر إضافة الأنشودة
            if (!songAdded)
              ButtonScreen(
                icon: Icons.music_note,
                title: "إضــــافـة   أنــــشودة",
                onPressed: () async {
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['mp3', 'wav', 'm4a'],
                  );

                  if (result != null && result.files.isNotEmpty) {
                    songPath = result.files.first.path!;
                    songAdded = true;

                    setState(() {});

                    // تشغيل الصوت
                    await audioPlayer.setSource(DeviceFileSource(songPath!));
                    await audioPlayer.resume();
                    setState(() => isPlaying = true);
                  }
                },
              ),

            // واجهة مشغل الصوت بعد الإضافة
            if (songAdded)
              Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 30,
                          color: const Color(0xFF0B8F0F),
                        ),
                        onPressed: () async {
                          if (isPlaying) {
                            await audioPlayer.pause();
                          } else {
                            await audioPlayer.setSource(
                              DeviceFileSource(songPath!),
                            );
                            await audioPlayer.resume();
                          }
                          setState(() => isPlaying = !isPlaying);
                        },
                      ),

                      Expanded(
                        child: Column(
                          children: [
                            SizedBox(height: 20),

                            Slider(
                              value: position.inSeconds.toDouble(),
                              max: total.inSeconds == 0
                                  ? 1
                                  : total.inSeconds.toDouble(),
                              min: 0,
                              activeColor: const Color(0xFF0B8F0F),
                              inactiveColor: const Color.fromARGB(
                                57,
                                11,
                                143,
                                15,
                              ),
                              onChanged: (value) async {
                                await audioPlayer.seek(
                                  Duration(seconds: value.toInt()),
                                );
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

                  const SizedBox(height: 15),

                  Row(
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
                ],
              ),

            // زر حفظ
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 15),
              child: ButtonScreen(
                icon: Icons.save,
                title: 'حــفـظ',
                onPressed: () async {
                  if (isPlaying) await audioPlayer.stop();

                  final newSong = {
                    'name': nameController.text,
                    'words': wordsController.text,
                    'notes': notesController.text,
                    'songPath': songPath,
                  };

                  Navigator.pop(context, newSong);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
