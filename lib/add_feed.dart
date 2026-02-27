import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:noviindus/bloc/add_feed/add_feed_bloc.dart';
import 'package:noviindus/bloc/add_feed/add_feed_event.dart';
import 'package:noviindus/bloc/add_feed/add_feed_state.dart';
import 'package:video_player/video_player.dart';

class AddFeedsScreen extends StatefulWidget {
  const AddFeedsScreen({super.key});

  @override
  State<AddFeedsScreen> createState() => _AddFeedsScreenState();
}

class _AddFeedsScreenState extends State<AddFeedsScreen> {
  VideoPlayerController? _videoController;
  String? currentVideoPath;
  final ImagePicker picker = ImagePicker();
  final TextEditingController descriptionController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AddFeedBloc>().add(AddFeedLoadEvent());
  }

  @override
  void dispose() {
    _videoController?.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo(File file) async {
    if (currentVideoPath == file.path) return;

    _videoController?.dispose();
    _videoController = VideoPlayerController.file(file);
    currentVideoPath = file.path;

    await _videoController!.initialize();
    setState(() {});
  }

  void showSnack(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            isError ? const Color(0xFFC70000) : Colors.green,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Future<void> pickVideo() async {
    final XFile? video =
        await picker.pickVideo(source: ImageSource.gallery);

    if (video == null) return;

    if (!video.path.endsWith(".mp4")) {
      showSnack("Only MP4 videos allowed");
      return;
    }

    context
        .read<AddFeedBloc>()
        .add(SelectVideoEvent(File(video.path)));
  }

  Future<void> pickImage() async {
    final XFile? image =
        await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    context
        .read<AddFeedBloc>()
        .add(SelectImageEvent(File(image.path)));
  }

  void submit(AddFeedState state) {
    if (state.selectedVideo == null) {
      showSnack("Please select video");
      return;
    }
    if (state.selectedImage == null) {
      showSnack("Please select thumbnail");
      return;
    }
    if (descriptionController.text.isEmpty) {
      showSnack("Description required");
      return;
    }
    if (state.selectedCategoryIds.isEmpty) {
      showSnack("Select at least one category");
      return;
    }

    context.read<AddFeedBloc>().add(
          SubmitFeedEvent(
            videoFile: state.selectedVideo!,
            imageFile: state.selectedImage!,
            desc: descriptionController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddFeedBloc, AddFeedState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          showSnack(state.errorMessage!);
          context.read<AddFeedBloc>().add(ClearFeedEvent());
        }

        if (state.isSuccess) {
          showSnack("Upload Successful", isError: false);

          descriptionController.clear();
          _videoController?.dispose();
          _videoController = null;
          currentVideoPath = null;

          context.read<AddFeedBloc>().add(ClearFeedEvent());
        }
      },
      builder: (context, state) {
        if (state.selectedVideo == null && _videoController != null) {
          _videoController?.dispose();
          _videoController = null;
          currentVideoPath = null;
        }

        if (state.selectedVideo != null) {
          _initializeVideo(state.selectedVideo!);
        }

        return Stack(
          children: [
            Scaffold(
              backgroundColor: const Color(0xFF0F0F0F),
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        context.read<AddFeedBloc>().add(ClearFeedEvent());
                      },
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          border:
                              Border.all(color: Colors.white),
                          borderRadius:
                              BorderRadius.circular(25),
                        ),
                        child: const Center(
                          child: Padding(
                            padding:
                                EdgeInsets.only(left: 5),
                            child: Icon(
                              Icons.arrow_back_ios,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Add Feed',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight:
                              FontWeight.bold),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => submit(state),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(25),
                          border: Border.all(
                            color: const Color.fromARGB(
                                176, 199, 0, 0),
                            width: 1,
                          ),
                          color:
                              const Color.fromARGB(
                                  47, 199, 0, 0),
                        ),
                        child: const Text(
                          "Share Post",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              body: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(
                          horizontal: 20),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),

                        GestureDetector(
                          onTap: () {
                            if (state.selectedVideo ==
                                null) {
                              pickVideo();
                            } else {
                              _videoController?.play();
                            }
                          },
                          child: state.selectedVideo !=
                                      null &&
                                  _videoController !=
                                      null &&
                                  _videoController!
                                      .value
                                      .isInitialized
                              ? ClipRRect(
                                  borderRadius:
                                      BorderRadius
                                          .circular(15),
                                  child: AspectRatio(
                                    aspectRatio:
                                        _videoController!
                                            .value
                                            .aspectRatio,
                                    child: Stack(
                                      alignment:
                                          Alignment
                                              .center,
                                      children: [
                                        VideoPlayer(
                                            _videoController!),
                                        if (!_videoController!
                                            .value
                                            .isPlaying)
                                          const Icon(
                                            Icons
                                                .play_circle_fill,
                                            size: 60,
                                            color: Colors
                                                .white70,
                                          ),
                                      ],
                                    ),
                                  ),
                                )
                              : _dashedContainer(
                                  height: 200,
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                    children:
                                        const [
                                      Icon(
                                        Icons
                                            .video_call_outlined,
                                        color: Colors
                                            .white54,
                                        size: 40,
                                      ),
                                      SizedBox(
                                          height: 15),
                                      Text(
                                        "Select a video from Gallery",
                                        style:
                                            TextStyle(
                                          color: Colors
                                              .white54,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),

                        const SizedBox(height: 20),

                        GestureDetector(
                          onTap: pickImage,
                          child: state.selectedImage !=
                                  null
                              ? ClipRRect(
                                  borderRadius:
                                      BorderRadius
                                          .circular(15),
                                  child: Image.file(
                                    state.selectedImage!,
                                    fit: BoxFit.cover,
                                    width:
                                        double.infinity,
                                  ),
                                )
                              : _dashedContainer(
                                  height: 110,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                    children:
                                        const [
                                      Icon(Icons
                                          .image_outlined,
                                          color: Colors
                                              .white54),
                                      SizedBox(
                                          width: 10),
                                      Text(
                                        "Add a Thumbnail",
                                        style:
                                            TextStyle(
                                          color: Colors
                                              .white54,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),

                        const SizedBox(height: 25),
                        const Text(
                          "Add Description",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight:
                                FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF161616),
                            borderRadius:
                                BorderRadius
                                    .circular(15),
                            border: Border.all(
                                color:
                                    Colors.white24),
                          ),
                          child: TextField(
                            maxLines: 5,
                            controller:
                                descriptionController,
                            style:
                                const TextStyle(
                                    color:
                                        Colors.white),
                            cursorColor:
                                Colors.red,
                            decoration:
                                const InputDecoration(
                              hintText:
                                  "Write something about your project...",
                              hintStyle:
                                  TextStyle(
                                      color: Colors
                                          .white38),
                              contentPadding:
                                  EdgeInsets.all(
                                      15),
                              border:
                                  InputBorder.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: state.categories
                              .map(
                                (category) =>
                                    GestureDetector(
                                  onTap: () {
                                    context
                                        .read<
                                            AddFeedBloc>()
                                        .add(
                                          UpdateSelectedCategoryEvent(
                                              id:
                                                  category
                                                      .id),
                                        );
                                  },
                                  child: Container(
                                    padding:
                                        const EdgeInsets
                                            .symmetric(
                                            horizontal:
                                                14,
                                            vertical:
                                                8),
                                    decoration:
                                        BoxDecoration(
                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                                  20),
                                      border: Border.all(
                                          color: const Color(
                                              0xFFC70000)),
                                      color: state
                                              .selectedCategoryIds
                                              .contains(
                                                  category
                                                      .id)
                                          ? const Color(
                                              0xFFC70000)
                                          : Colors
                                              .transparent,
                                    ),
                                    child: Text(
                                      category.title,
                                      style:
                                          const TextStyle(
                                              color: Colors
                                                  .white,
                                              fontSize:
                                                  11),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),

            state.isUploading
              ? Container(
                  color: const Color.fromARGB(101, 0, 0, 0),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                            value: state.uploadProgress),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                )
              : const SizedBox(),
          ],
        );
      },
    );
  }

  Widget _dashedContainer(
      {required double height,
      required Widget child}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius:
            BorderRadius.circular(15),
        border: Border.all(
          color: Colors.white24,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}