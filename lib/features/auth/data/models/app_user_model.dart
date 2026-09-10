import 'package:supabase_flutter/supabase_flutter.dart' show User;
import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    super.email,
    super.displayName,
    super.avatarUrl,
  });

  factory AppUserModel.fromSupabaseUser(User user) {
    final Map<String, dynamic> meta = user.userMetadata ?? const <String, dynamic>{};
    return AppUserModel(
      id: user.id,
      email: user.email,
      displayName: meta['display_name'] as String? ?? meta['full_name'] as String?,
      avatarUrl: meta['avatar_url'] as String?,
    );
  }
}
