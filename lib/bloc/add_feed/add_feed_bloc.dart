import 'package:bloc/bloc.dart';
import 'package:noviindus/api_services.dart';
import 'package:noviindus/bloc/add_feed/add_feed_event.dart';
import 'package:noviindus/bloc/add_feed/add_feed_state.dart';
import 'package:noviindus/models/category.dart';

class AddFeedBloc extends Bloc<AddFeedEvent, AddFeedState> {
  final ApiService apiService = ApiService();

  AddFeedBloc() : super(const AddFeedState()) {
    on<AddFeedLoadEvent>(_onLoadCategories);
    on<UpdateSelectedCategoryEvent>(_onUpdateCategory);
    on<SelectVideoEvent>(_onSelectVideo);
    on<SelectImageEvent>(_onSelectImage);
    on<SubmitFeedEvent>(_onSubmitFeed);
    on<ClearFeedEvent>(_onClearFeed);
  }

  Future<void> _onLoadCategories(
      AddFeedLoadEvent event,
      Emitter<AddFeedState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final CategoryResponse response =
          await apiService.getCategoryList();

      emit(state.copyWith(
        isLoading: false,
        categories: response.categories,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: "Failed to load categories",
      ));
    }
  }

  void _onUpdateCategory(
      UpdateSelectedCategoryEvent event,
      Emitter<AddFeedState> emit) {
    final updatedList = List<int>.from(state.selectedCategoryIds);

    if (updatedList.contains(event.id)) {
      updatedList.remove(event.id);
    } else {
      updatedList.add(event.id);
    }

    emit(state.copyWith(selectedCategoryIds: updatedList));
  }

  void _onSelectVideo(
      SelectVideoEvent event,
      Emitter<AddFeedState> emit) {
    emit(state.copyWith(selectedVideo: event.video));
  }

  void _onSelectImage(
      SelectImageEvent event,
      Emitter<AddFeedState> emit) {
    emit(state.copyWith(selectedImage: event.image));
  }

  Future<void> _onSubmitFeed(
      SubmitFeedEvent event,
      Emitter<AddFeedState> emit) async {
    try {
      final token = await apiService.getToken();
      if (token == null) {
        emit(state.copyWith(errorMessage: "User not authenticated"));
        return;
      }

      emit(state.copyWith(
        isUploading: true,
        uploadProgress: 0,
        clearError: true,
        clearSuccess: true,
      ));

      await apiService.uploadFeed(
        video: event.videoFile,
        image: event.imageFile,
        desc: event.desc,
        categories: state.selectedCategoryIds,
        token: token,
        onProgress: (progress) {
          emit(state.copyWith(
            isUploading: true,
            uploadProgress: progress,
          ));
        },
      );

      emit(state.copyWith(
        isUploading: false,
        isSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isUploading: false,
        errorMessage: "Upload failed. Please try again.",
      ));
    }
  }

  void _onClearFeed(
      ClearFeedEvent event,
      Emitter<AddFeedState> emit) {
    emit(state.copyWith(
      selectedVideo: null,
      selectedImage: null,
      selectedCategoryIds: [],
      uploadProgress: 0,
      isSuccess: false,
      clearError: true,
      removeImage: true,
      removeVideo: true,
    ));
  }
}