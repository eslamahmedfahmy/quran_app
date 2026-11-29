import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/model/audio_model.dart';
import 'package:quran_app/screens/quran/surah/surah_cubit/custom_build_surah.dart';
import 'package:quran_app/shared/component/constains.dart';
import 'package:quran_app/utills/errors/colors.dart';
import 'package:quran_app/widget/custom_app_bar.dart';

class AudioFile extends StatefulWidget {
  final int index;
  final AudioModel audioModel;
  final AudioPlayer advancedPlayer;
  const AudioFile({
    super.key,
    required this.advancedPlayer,
    required this.audioModel,
    required this.index,
  });

  @override
  State<AudioFile> createState() => _AudioFileState();
}

class _AudioFileState extends State<AudioFile> {
  Duration _duration = Duration();
  Duration _postion = Duration();
  //final String path ="https://download.quranicaudio.com/qdc/abdul_baset/murattal/1.mp3";
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _hasSource = false;
  bool isplaying = false;
  bool isPause = false;
  bool isLoop = false;
  bool isRepeat = false;
  final List<IconData> _icons = [
    Icons.play_circle_fill,
    Icons.pause_circle_filled,
  ];
  Color color = Colors.black;
  Color colorLoop = Colors.black;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final player = widget.advancedPlayer;
    _subs.add(
      player.onDurationChanged.listen((event) {
        if (mounted) setState(() => _duration = event);
      }),
    );
    _subs.add(
      player.onPositionChanged.listen((event) {
        if (mounted) setState(() => _postion = event);
      }),
    );
    _subs.add(
      player.onPlayerComplete.listen((event) {
        if (!mounted) return;
        setState(() {
          _postion = Duration.zero;
          isplaying = false;
          _hasSource = false;
          isRepeat = false;
        });
      }),
    );
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    widget.advancedPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(String audioPath) async {
    final player = widget.advancedPlayer;
    if (isplaying) {
      setState(() => isplaying = false);
      await player.pause();
      return;
    }
    setState(() => isplaying = true);
    try {
      if (_hasSource) {
        await player.resume();
      } else {
        await player.play(UrlSource(audioPath));
        _hasSource = true;
      }
    } catch (e) {
      debugPrint('Audio error: $e');
      if (!mounted) return;
      setState(() => isplaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not play the audio. Check your connection.'),
        ),
      );
    }
  }

  Widget btnStart(String audioPath) {
    return IconButton(
      padding: EdgeInsets.only(bottom: 10),
      onPressed: () => _togglePlay(audioPath),
      icon: isplaying
          ? Icon(_icons[1], size: 50, color: AppColor.iconColor1)
          : Icon(_icons[0], size: 50, color: AppColor.iconColor1),
    );
  }

  Widget loadAsset(String audioPath) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ///loop
        IconButton(
          onPressed: () {
            debugPrint("repeat");
            if (isLoop) {
              setState(() {
                isLoop = false;
                colorLoop = Colors.black;
                widget.advancedPlayer.setReleaseMode(ReleaseMode.stop);
              });
            } else {
              setState(() {
                isLoop = true;
                colorLoop = Colors.red;
              });
              widget.advancedPlayer.setReleaseMode(ReleaseMode.loop);
            }
          },
          icon: Icon(Icons.loop, color: colorLoop),
        ),
        IconButton(
          onPressed: () {
            setState(() {
              chageToSecond(_postion.inSeconds - 5);
            });
          },
          icon: Icon(Icons.first_page_rounded),
        ),
        btnStart(audioPath),
        IconButton(
          onPressed: () {
            setState(() {
              chageToSecond(_postion.inSeconds + 5);
            });
          },
          icon: Icon(Icons.last_page_sharp),
        ),

        //repeat
        IconButton(
          onPressed: () {
            /*
            debugPrint("repeat");
             if (isRepeat) {
                setState(() {
                  isRepeat = false;
                  color=Colors.black;
                  this.widget.advancedPlayer.setReleaseMode(ReleaseMode.stop);
                });
    
              } else {
                setState(() {
                  isRepeat = true;
                  color=Colors.blue;
                });
                this.widget.advancedPlayer.setReleaseMode(ReleaseMode.release);
    
              }
              */
            debugPrint("stop");
            if (isRepeat) {
              setState(() {
                isRepeat = false;
                color = Colors.black;
                _togglePlay(audioPath);
              });
            } else {
              setState(() {
                isRepeat = true;
                color = Colors.red;
                widget.advancedPlayer.stop();
                isplaying = false;
                _hasSource = false;
                _postion = Duration.zero;
              });
            }
          },
          icon: Icon(
            Icons.stop,
            color: isplaying == true ? Colors.black : color,
          ),
        ),
      ],
    );
  }

  Widget fastRate() {
    return IconButton(
      onPressed: () {
        widget.advancedPlayer.setPlaybackRate(1.5);
      },
      icon: Icon(Icons.plus_one),
    );
  }

  double get _sliderMax =>
      _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1;

  Widget slider() {
    return Slider(
      value: _postion.inSeconds.toDouble().clamp(0, _sliderMax),
      activeColor: AppColor.iconColor1,
      inactiveColor: Colors.grey,
      max: _sliderMax,
      min: 0,
      onChanged: (value) {
        setState(() {
          chageToSecond(value.toInt());
          value = value;
        });
      },
    );
  }

  void chageToSecond(int sec) {
    Duration newDuration = Duration(seconds: sec);
    widget.advancedPlayer.seek(newDuration);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        color: AppColor.mainColor,
        child: Column(
          children: [
            CustomAppBar(
              isDrawer: false,
              url: "assets/images/arrow.png",
              imageH: 22,
              onPress: () {
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                color: AppColor.paraColor.withValues(alpha: .4),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(_postion.toString().split(".")[0]),
                      Text(_duration.toString().split(".")[0]),
                    ],
                  ),
                  slider(),
                  loadAsset(widget.audioModel.audioFile.audioUrl),
                ],
              ),
            ),
            Expanded(
              child: CustomBuildSurah(
                arabic: quran[0],
                sura: widget.index - 1,
                suraName: arabicName[widget.index - 1]['name'],
                ayah: 0,
                isShowArrowBack: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
