import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/models/gt7_user_profile.dart';

void main() {
  final payload = <String, dynamic>{
    'user_id': 'account',
    'avatar_photo_id': 21111529820279920,
    'driver_photo_id': 21251688920020707,
    'cover_photo_id': 21392457593372327,
  };
  test('matches all three artwork URLs rendered by the official GT7 site', () {
    final p = Gt7UserProfile.fromJson(payload);
    expect(
      p.avatarUrl,
      'https://ugc.gt7.game.gran-turismo.com/22/21111529820279920/bc5f3fbfb397d7c932dac44bd506c7cf_avatar_x2.jpg',
    );
    expect(
      p.driverUrl,
      'https://ugc.gt7.game.gran-turismo.com/23/21251688920020707/cf829f70a5c454d7a278ba8a560d7328_body.png',
    );
    expect(
      p.coverUrl,
      'https://ugc.gt7.game.gran-turismo.com/24/21392457593372327/f0456be619cc30dae9261a2664910a43_cover.jpg',
    );
    final restored = Gt7UserProfile.fromJson(p.toJson());
    expect(restored.driverUrl, p.driverUrl);
  });
  test('hidden and absent artwork stays unavailable', () {
    final hidden = Gt7UserProfile.fromJson({
      ...payload,
      'is_hidden_avatar': true,
      'is_hidden_driver': true,
      'is_hidden_cover': true,
    });
    expect(hidden.avatarUrl, isNull);
    expect(hidden.coverUrl, isNull);
    expect(hidden.driverUrl, isNull);
    expect(Gt7UserProfile.fromJson(hidden.toJson()).avatarUrl, isNull);
    final empty = Gt7UserProfile.fromJson({});
    expect(empty.avatarUrl, isNull);
    expect(empty.driverUrl, isNull);
    expect(empty.coverUrl, isNull);
  });
  test('changed and cleared photo IDs never reuse old URLs', () {
    final old = Gt7UserProfile.fromJson(payload);
    final changed = Gt7UserProfile.fromJson({
      ...payload,
      'avatar_photo_id': 21111529820279921,
    });
    expect(changed.avatarUrl, isNot(old.avatarUrl));
    expect(
      Gt7UserProfile.fromJson({...payload, 'avatar_photo_id': 0}).avatarUrl,
      isNull,
    );
  });
}
