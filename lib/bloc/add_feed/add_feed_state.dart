import 'dart:io';
import 'package:noviindus/models/category.dart';

class AddFeedState {
  final bool isLoading;
  final bool isUploading;
  final double uploadProgress;
  final String? errorMessage;
  final bool isSuccess;

  final List<Category> categories;
  final List<int> selectedCategoryIds;
  final File? selectedVideo;
  final File? selectedImage;

  const AddFeedState({
    this.isLoading = false,
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.errorMessage,
    this.isSuccess = false,
    this.categories = const [],
    this.selectedCategoryIds = const [],
    this.selectedVideo,
    this.selectedImage,
  });

  AddFeedState copyWith({
    bool? isLoading,
    bool? isUploading,
    double? uploadProgress,
    String? errorMessage,
    bool? isSuccess,
    List<Category>? categories,
    List<int>? selectedCategoryIds,
    File? selectedVideo,
    File? selectedImage,
    bool clearError = false,
    bool clearSuccess = false,
    bool removeVideo = false,
    bool removeImage = false,
  }) {
    return AddFeedState(
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isSuccess: clearSuccess ? false : isSuccess ?? this.isSuccess,
      categories: categories ?? this.categories,
      selectedCategoryIds:
          selectedCategoryIds ?? this.selectedCategoryIds,
      selectedVideo:
        removeVideo ? null : selectedVideo ?? this.selectedVideo,
      selectedImage:
          removeImage ? null : selectedImage ?? this.selectedImage,
    );
  }
}