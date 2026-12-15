import 'package:by3ly/core/extensions/log.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../lang/locale_keys.dart';
import '../../data/models/settings_model.dart';
import '../../data/models/update_settings_request.dart';
import '../../data/repos/privacy_repo.dart';
import 'privacy_states.dart';

/// The privacy settings form: contact method, contact phone and the
/// new-products notification flag. Provided app-wide, so the form is
/// reloaded from the server each time the page opens.
class PrivacyCubit extends Cubit<PrivacyStates> {
  PrivacyCubit(this.privacyRepo) : super(PrivacyInitialState());

  static PrivacyCubit get(BuildContext context) =>
      BlocProvider.of<PrivacyCubit>(context);

  final PrivacyRepo privacyRepo;

  /// The contact methods shown before the first `GET settings` response.
  static const List<String> defaultContactMethods = ['chat', 'phone', 'both'];

  // ----- Loaded settings -----

  Settings? _settings;

  /// The settings as last loaded or saved; null before the first load.
  Settings? get settings => _settings;

  bool _isLoading = false;

  Future<void> getSettings() async {
    if (_isLoading) return;
    _isLoading = true;
    emit(GetSettingsLoadingState());

    final result = await privacyRepo.getSettings();
    _isLoading = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning('PrivacyCubit getSettings failed: ${failure.errMessage}');
        emit(GetSettingsErrorState(failure.errMessage));
      },
      (model) {
        final loaded = model.data?.settings;
        if (model.status != true || loaded == null) {
          emit(
            GetSettingsErrorState(
              model.message ?? LocaleKeys.settingsLoadFailed.tr(),
            ),
          );
          return;
        }
        _applySettings(loaded);
        emit(GetSettingsSuccessState());
      },
    );
  }

  // ----- Form -----

  final TextEditingController phoneController = TextEditingController();

  bool notifyNewProducts = true;

  String? _selectedContactMethod;

  /// The contact methods the backend offers, in its display order, or
  /// [defaultContactMethods] until they are loaded.
  List<String> get contactMethodValues {
    final values = _settings?.contactMethods
        ?.map((method) => method.value?.trim() ?? '')
        .where((value) => value.isNotEmpty)
        .toList();
    return (values == null || values.isEmpty) ? defaultContactMethods : values;
  }

  /// The selected method, or the first one offered when the selection is
  /// missing or no longer offered.
  String get selectedContactMethod {
    final values = contactMethodValues;
    final selected = _selectedContactMethod;
    return values.contains(selected) ? selected! : values.first;
  }

  void selectContactMethod(String value) {
    _selectedContactMethod = value;
    emit(PrivacyContactMethodChangedState());
  }

  void changeNotifyNewProducts(bool value) {
    notifyNewProducts = value;
    emit(PrivacyNotifyNewProductsChangedState());
  }

  void _applySettings(Settings value) {
    _settings = value;
    _selectedContactMethod = value.contactMethod;
    notifyNewProducts = value.notifyNewProducts ?? true;
    phoneController.text = value.contactPhone ?? '';
  }

  // ----- Save -----

  bool _isSaving = false;

  /// True while a save is in flight; a second one is ignored meanwhile.
  bool get isSaving => _isSaving;

  Future<void> saveSettings() async {
    if (_isSaving) return;
    _isSaving = true;
    emit(UpdateSettingsLoadingState());

    final result = await privacyRepo.updateSettings(
      UpdateSettingsRequest(
        contactMethod: selectedContactMethod,
        contactPhone: phoneController.text.trim(),
        notifyNewProducts: notifyNewProducts,
        storeName: _settings?.storeName,
        storeAddress: _settings?.storeAddress,
      ),
    );

    _isSaving = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning('PrivacyCubit saveSettings failed: ${failure.errMessage}');
        emit(UpdateSettingsErrorState(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(
            UpdateSettingsErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        final updated = model.data?.settings;
        if (updated != null) _applySettings(updated);
        emit(UpdateSettingsSuccessState(model.message));
      },
    );
  }

  @override
  Future<void> close() {
    phoneController.dispose();
    return super.close();
  }
}
