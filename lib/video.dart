import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoWidget extends StatefulWidget {
  final String profileImage;
  final String userName;
  final String timeAgo;
  final String thumbnail;
  final String description;
  final String video;

  const VideoWidget({
    super.key,
    required this.profileImage,
    required this.userName,
    required this.timeAgo,
    required this.thumbnail,
    required this.description,
    required this.video,
  });

  @override
  State<VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<VideoWidget>
    with AutomaticKeepAliveClientMixin {
  VideoPlayerController? _controller;
  bool isInitialized = false;
  bool showVideo = false;

  @override
  bool get wantKeepAlive => false;

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video),
    );
    await _controller!.initialize();

    setState(() {
      isInitialized = true;
    });

    _controller!.play();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void toggleVideo() async {
    if (!showVideo) {
      setState(() {
        showVideo = true;
      });
      await _initializeVideo();
    } else {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color.fromARGB(197, 255, 255, 255),
                radius: 22,
                backgroundImage: widget.profileImage.isNotEmpty
                    ? NetworkImage(widget.profileImage)
                    : null,
                child: widget.profileImage.isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.userName,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(widget.timeAgo,
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          GestureDetector(
            onTap: toggleVideo,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: showVideo && isInitialized
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(_controller!),
                          if (!_controller!.value.isPlaying)
                            const Icon(Icons.play_circle_fill,
                                size: 60, color: Colors.white70),
                        ],
                      )
                    : Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.network(widget.thumbnail,
                              fit: BoxFit.cover,
                              width: double.infinity),
                          const Icon(Icons.play_circle_fill,
                              size: 60, color: Colors.white),
                        ],
                      ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(widget.description,
              style: const TextStyle(fontSize: 15, height: 1.4)),
        ],
      ),
    );
  }
}