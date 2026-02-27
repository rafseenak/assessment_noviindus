import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_bloc.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_event.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_state.dart';
import 'package:noviindus/models/my_feed.dart';
import 'package:noviindus/video.dart';

class MyFeed extends StatefulWidget {
  const MyFeed({super.key});

  @override
  State<MyFeed> createState() => _MyFeedState();
}

class _MyFeedState extends State<MyFeed> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    context.read<MyFeedBloc>().add(MyFeedLoadEvent());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<MyFeedBloc>().add(MyFeedLoadMoreEvent());
      }
    });
  }

  String timeAgo(DateTime createdAt) {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) return "Today";
    if (difference.inDays == 1) return "1 day ago";
    if (difference.inDays < 7) return "${difference.inDays} days ago";

    final weeks = (difference.inDays / 7).floor();
    if (difference.inDays < 30) {
      return weeks == 1 ? "1 week ago" : "$weeks weeks ago";
    }

    final months = (difference.inDays / 30).floor();
    if (difference.inDays < 365) {
      return months == 1 ? "1 month ago" : "$months months ago";
    }

    final years = (difference.inDays / 365).floor();
    return years == 1 ? "1 year ago" : "$years years ago";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(25)
                ),
                child: const Center(
                  child: Padding(
                    padding: EdgeInsets.only(left: 5),
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 12
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'My Feed',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold
              )
            )
          ]
        )
      ),
      body: BlocBuilder<MyFeedBloc, MyFeedState>(
        builder: (context, state) {
          if (state is MyFeedLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MyFeedError) {
            return Center(child: Text(state.message));
          }

          if (state is MyFeedLoaded) {
            return ListView.builder(
              controller: _scrollController,
              itemCount: state.isLoadingMore
                  ? state.posts.length + 1
                  : state.posts.length,
              itemBuilder: (context, index) {
                if (index >= state.posts.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final FeedPost post = state.posts[index];

                return VideoWidget(
                  profileImage: post.user.image ?? '',
                  userName: post.user.name ?? 'User',
                  timeAgo: timeAgo(DateTime.parse(post.createdAt)),
                  thumbnail: post.image,
                  description: post.description,
                  video: post.video,
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}