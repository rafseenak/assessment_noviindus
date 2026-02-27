import 'dart:io';

abstract class AddFeedEvent {}

class AddFeedLoadEvent extends AddFeedEvent {}

class UpdateSelectedCategoryEvent extends AddFeedEvent {
  final int id;
  UpdateSelectedCategoryEvent({required this.id});
}

class SelectVideoEvent extends AddFeedEvent {
  final File video;
  SelectVideoEvent(this.video);
}

class SelectImageEvent extends AddFeedEvent {
  final File image;
  SelectImageEvent(this.image);
}

class SubmitFeedEvent extends AddFeedEvent {
  final File videoFile;
  final File imageFile;
  final String desc;

  SubmitFeedEvent({
    required this.videoFile,
    required this.imageFile,
    required this.desc,
  });
}

class ClearFeedEvent extends AddFeedEvent {}