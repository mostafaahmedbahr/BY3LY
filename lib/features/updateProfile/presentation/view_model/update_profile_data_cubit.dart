import 'package:by3ly/core/extensions/log.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:by3ly/features/profile/data/models/profile_data_model.dart';
import 'package:by3ly/features/updateProfile/data/models/update_profile_data_model.dart';
import 'package:by3ly/features/updateProfile/data/repos/update_profile_data_repo.dart';
import 'package:by3ly/features/updateProfile/presentation/view_model/update_profile_data_states.dart';

class UpdateProfileDataCubit extends Cubit<UpdateProfileDataStates> {
  UpdateProfileDataCubit(this.updateProfileDataRepos)
    : super(UpdateProfileDataInitState());

  static UpdateProfileDataCubit get(BuildContext context) =>
      BlocProvider.of<UpdateProfileDataCubit>(context);

  final UpdateProfileDataRepos updateProfileDataRepos;

  UpdateProfileDataModel? updateProfileDataModel;

  final ImagePicker picker = ImagePicker();
  File? profileImage;

  final TextEditingController nameCon = TextEditingController();
  final TextEditingController emailCon = TextEditingController();
  final TextEditingController phoneCon = TextEditingController();

  /// Phone as loaded from the profile, to tell "cleared" from "never set".
  String _originalPhone = '';

  Future<void> updateProfileData({
    required File? image,
    required String? fullName,
    required String? email,
    required String? phoneNumber,
  }) async {
    emit(UpdateProfileDataLoadingState());
    final name = fullName?.trim();
    final mail = email?.trim();
    final phone = phoneNumber?.trim() ?? '';
    // An emptied field is otherwise skipped, so the old phone would stay on
    // the server: send an explicit empty value when the user cleared it.
    final phoneCleared = phone.isEmpty && _originalPhone.isNotEmpty;

    final Map<String, dynamic> formMap;
    try {
      formMap = {
        if (image != null)
          "image": await MultipartFile.fromFile(
            image.path,
            filename: image.path.split('/').last,
          ),
        if (name != null && name.isNotEmpty) "name": name,
        if (mail != null && mail.isNotEmpty) "email": mail,
        if (phone.isNotEmpty || phoneCleared) "phone": phone,
      };
    } catch (e) {
      // The picked file can disappear from the picker's cache; without this
      // the state would stay Loading and the Save button stay disabled.
      logWarning("Error reading picked image: $e");
      profileImage = null;
      emit(UpdateProfileDataErrorState(e.toString()));
      return;
    }

    if (formMap.isEmpty) {
      emit(UpdateProfileDataErrorState('nothingToSend'));
      return;
    }

    FormData formData = FormData.fromMap(formMap);
    var result = await updateProfileDataRepos.updateProfileData(data: formData);
    if (isClosed) return;
    return result.fold(
      (failure) {
        emit(UpdateProfileDataErrorState(failure.errMessage));
      },
      (data) {
        updateProfileDataModel = data;
        profileImage = null;
        emit(UpdateProfileDataSuccessState(data));
      },
    );
  }

  Future<void> uploadProfilePicture() async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        profileImage = File(pickedFile.path);
        emit(UploadImageSuccessState());
      }
    } catch (e) {
      logWarning("Error picking image: $e");
      emit(UploadImageErrorState());
    }
  }

  void clearProfileImage() {
    profileImage = null;
    emit(ClearImageSuccessState());
  }

  void initControllers(ProfileModel profile) {
    final user = profile.data?.user;
    nameCon.text = user?.name ?? '';
    emailCon.text = user?.email ?? '';
    phoneCon.text = user?.phone ?? '';
    _originalPhone = phoneCon.text.trim();
  }

  @override
  Future<void> close() {
    nameCon.dispose();
    emailCon.dispose();
    phoneCon.dispose();
    return super.close();
  }
}
