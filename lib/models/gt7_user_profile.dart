import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/digests/md5.dart';

/// GT7 user profile data from the official web API.
///
/// Fetched via `POST web-api.gt7.game.gran-turismo.com/user/get_user_profile`
/// using a Bearer token obtained from `/gt7/info/api/token/`.
class Gt7UserProfile {
  final String nickName;
  final String npOnlineId; // PSN online ID
  final String aboutMe;
  final String greeting;
  final String greetingPostRace;
  final String countryCode;
  final int avatarPhotoId;
  final int coverPhotoId;
  final int driverPhotoId;
  final String userId;

  final String? _avatarUrl, _coverUrl, _driverUrl;
  final bool isHiddenAvatar, isHiddenCover, isHiddenDriver;

  /// Same public UGC URL construction as the official companion app.js `eu`.
  /// MD5 is an asset filename checksum, not authentication or encryption.
  static String? artworkUrl(int id, int type, String filename) {
    if (id <= 0) return null;
    final digest = MD5Digest().process(
      Uint8List.fromList(utf8.encode('$id$filename')),
    );
    final hash = digest
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'https://ugc.gt7.game.gran-turismo.com/$type/$id/${hash}_$filename';
  }

  String? get avatarUrl => isHiddenAvatar
      ? null
      : _avatarUrl ?? artworkUrl(avatarPhotoId, 22, 'avatar_x2.jpg');
  String? get coverUrl => isHiddenCover
      ? null
      : _coverUrl ?? artworkUrl(coverPhotoId, 24, 'cover.jpg');
  String? get driverUrl => isHiddenDriver
      ? null
      : _driverUrl ?? artworkUrl(driverPhotoId, 23, 'body.png');

  const Gt7UserProfile({
    required this.nickName,
    required this.npOnlineId,
    required this.aboutMe,
    required this.greeting,
    required this.greetingPostRace,
    required this.countryCode,
    required this.avatarPhotoId,
    required this.coverPhotoId,
    required this.driverPhotoId,
    required this.userId,
    String? avatarUrl,
    String? coverUrl,
    String? driverUrl,
    this.isHiddenAvatar = false,
    this.isHiddenCover = false,
    this.isHiddenDriver = false,
  }) : _avatarUrl = avatarUrl,
       _coverUrl = coverUrl,
       _driverUrl = driverUrl;

  factory Gt7UserProfile.fromJson(Map<String, dynamic> json) {
    final result = json['result'] as Map<String, dynamic>? ?? json;
    return Gt7UserProfile(
      nickName: result['nick_name'] as String? ?? '',
      npOnlineId: result['np_online_id'] as String? ?? '',
      aboutMe: result['about_me'] as String? ?? '',
      greeting: result['greeting'] as String? ?? '',
      greetingPostRace: result['greeting_post_race'] as String? ?? '',
      countryCode: result['country_code'] as String? ?? '',
      avatarPhotoId: result['avatar_photo_id'] as int? ?? 0,
      coverPhotoId: result['cover_photo_id'] as int? ?? 0,
      driverPhotoId: result['driver_photo_id'] as int? ?? 0,
      userId: result['user_id'] as String? ?? '',
      isHiddenAvatar: result['is_hidden_avatar'] == true,
      isHiddenCover: result['is_hidden_cover'] == true,
      isHiddenDriver: result['is_hidden_driver'] == true,
      avatarUrl: result['avatar_url'] as String?,
      coverUrl: result['cover_url'] as String?,
      driverUrl: result['driver_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'nick_name': nickName,
    'np_online_id': npOnlineId,
    'about_me': aboutMe,
    'greeting': greeting,
    'greeting_post_race': greetingPostRace,
    'country_code': countryCode,
    'avatar_photo_id': avatarPhotoId,
    'cover_photo_id': coverPhotoId,
    'driver_photo_id': driverPhotoId,
    'user_id': userId,
    'is_hidden_avatar': isHiddenAvatar,
    'is_hidden_cover': isHiddenCover,
    'is_hidden_driver': isHiddenDriver,
    if (avatarUrl != null) 'avatar_url': avatarUrl,
    if (coverUrl != null) 'cover_url': coverUrl,
    if (driverUrl != null) 'driver_url': driverUrl,
  };

  @override
  String toString() =>
      'Gt7UserProfile(nickName: $nickName, npOnlineId: $npOnlineId, country: $countryCode)';
}
