import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_messages.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/usecases/delete_business_logo.dart';
import '../../domain/usecases/get_business_profile.dart';
import '../../domain/usecases/update_business_profile.dart';
import '../../domain/usecases/upload_business_logo.dart';
import 'business_profile_state.dart';

/// Drives the business-profile settings screen. Depends only on use cases
/// (see CLAUDE.md §Flutter-1), never on the repository or data source.
class BusinessProfileCubit extends Cubit<BusinessProfileState> {
  BusinessProfileCubit(
    this._getProfile,
    this._updateProfile,
    this._uploadLogo,
    this._deleteLogo,
  ) : super(const BusinessProfileLoading());

  final GetBusinessProfile _getProfile;
  final UpdateBusinessProfile _updateProfile;
  final UploadBusinessLogo _uploadLogo;
  final DeleteBusinessLogo _deleteLogo;

  Future<void> load(String businessId) async {
    emit(const BusinessProfileLoading());
    final result = await _getProfile(businessId);
    result.fold(
      (f) => emit(BusinessProfileLoadFailure(
        mapFailureToMessage(f, fallback: 'Could not load your business profile.'),
      )),
      (p) => emit(BusinessProfileReady(p)),
    );
  }

  Future<void> save(String businessId, BusinessProfile edited) async {
    final current = state;
    if (current is! BusinessProfileReady || current.saving) return;

    emit(BusinessProfileReady(current.profile, saving: true));
    final result = await _updateProfile(
      UpdateBusinessProfileParams(
        businessId: businessId,
        payload: edited.toUpdatePayload(),
      ),
    );
    result.fold(
      (f) => emit(BusinessProfileReady(
        current.profile,
        saveError:
            mapFailureToMessage(f, fallback: 'Could not save your changes.'),
      )),
      (p) => emit(BusinessProfileReady(p, justSaved: true)),
    );
  }

  Future<void> uploadLogo(
    String businessId, {
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    final current = state;
    if (current is! BusinessProfileReady || current.logoBusy) return;

    emit(BusinessProfileReady(current.profile, logoBusy: true));
    final result = await _uploadLogo(
      UploadBusinessLogoParams(
        businessId: businessId,
        fileName: fileName,
        contentType: contentType,
        bytes: bytes,
      ),
    );
    result.fold(
      (f) => emit(BusinessProfileReady(
        current.profile,
        logoError: mapFailureToMessage(f, fallback: 'Could not upload the logo.'),
      )),
      (String logoUrl) => emit(
        BusinessProfileReady(current.profile.copyWith(logoUrl: logoUrl)),
      ),
    );
  }

  Future<void> removeLogo(String businessId) async {
    final current = state;
    if (current is! BusinessProfileReady || current.logoBusy) return;

    emit(BusinessProfileReady(current.profile, logoBusy: true));
    final result = await _deleteLogo(businessId);
    result.fold(
      (f) => emit(BusinessProfileReady(
        current.profile,
        logoError: mapFailureToMessage(f, fallback: 'Could not remove the logo.'),
      )),
      (_) => emit(
        BusinessProfileReady(current.profile.copyWith(clearLogo: true)),
      ),
    );
  }
}
