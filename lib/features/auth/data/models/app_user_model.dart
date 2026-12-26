import 'package:supabase_flutter/supabase_flutter.dart' show User, UserIdentity;
import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    super.email,
    super.displayName,
    super.avatarUrl,
    super.providers,
    super.mustChangePassword,
  });

  factory AppUserModel.fromSupabaseUser(User user) {
    final Map<String, dynamic> meta = user.userMetadata ?? const <String, dynamic>{};
    final List<String> providers = (user.identities ?? const <UserIdentity>[])
        .map((UserIdentity i) => i.provider)
        .toList(growable: false);
    return AppUserModel(
      id: user.id,
      email: user.email,
      displayName: meta['display_name'] as String? ?? meta['full_name'] as String?,
      avatarUrl: meta['avatar_url'] as String?,
      providers: providers,
      mustChangePassword: meta['must_change_password'] == true,
    );
  }
}
