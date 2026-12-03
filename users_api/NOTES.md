# Practice 12 notes

## Level 1 - packages

shared_preferences - flutter.dev (verified), last release Oct 2026, all 6 platforms, 160 points, issues are in the flutter/flutter repo and commits are regular, depends only on its own platform packages, BSD-3.

flutter_secure_storage - steenbakker.dev (verified, one maintainer, not Google), last release Sep 2026, all 6 platforms, 160 points, around 10 open issues and 1400+ commits, depends on its platform packages and meta, BSD-3.

path_provider - flutter.dev (verified), last release Jun 2026, android/ios/linux/macos/windows (no web), 160 points, issues in flutter/flutter, only its own platform packages, BSD-3.

image_picker - flutter.dev (verified), last release Oct 2026, all 6 platforms, 160 points, issues in flutter/flutter, only its own platform packages, Apache-2.0 / BSD-3.

permission_handler - baseflow.com (verified, company), last release Sep 2026, android/ios/web/windows only, 160 points, many open issues but still updated, depends on its platform packages and meta, MIT. On iOS it also needs macros in the Podfile.

url_launcher - flutter.dev (verified), last release Oct 2026, all 6 platforms, 160 points, issues in flutter/flutter, only its own platform packages, BSD-3.

I added them with one command:
flutter pub add shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher

pubspec.lock has http 1.6.0.

^1.2.0 means >=1.2.0 <2.0.0. So 1.2.0, 1.3.5, 1.6.0 are ok, but 1.1.0 and 2.0.0 are not. 2.0.0 is a new major version so it can break the API.

pubspec.lock is committed because it has the exact versions I tested with. Everyone who builds the app (teacher, teammates) gets the same versions, not some newer ones.

I tried http: 1.6.0 without the caret, after pub get it was pinned to exactly 1.6.0 and pub outdated showed newer versions as not resolvable. Then I put the caret back.

pub outdated: cupertino_icons is 1.0.9 but the latest is 2.0.0. It is not upgraded because pubspec has cupertino_icons: ^1.0.8, and the caret only allows <2.0.0, so 2.0.0 is a new major version and is refused. Another example is material_color_utilities: 0.13.0 vs 0.13.1, it can't be resolved because the flutter sdk pins it.

## Level 3 - token storage

If I saved the token with prefs.setString('token', ...) it would be just plain text:
- android: shared_prefs/FlutterSharedPreferences.xml in the app folder (or the datastore file for SharedPreferencesAsync), not encrypted
- ios: Library/Preferences/<bundle id>.plist

Who can read it: a backup of the phone (google backup, adb backup, itunes backup), a rooted/jailbroken phone, or someone with a cable using adb run-as on a debug build.

flutter_secure_storage uses Keychain on iOS and Keystore on Android so the key can't be copied out.

iOS surprise: Keychain data is not deleted when the app is uninstalled, so after reinstall the old token is still there. I fixed it with an "installed" flag in prefs (prefs are deleted on uninstall), if there is no flag I clear the token.

Android surprise: if the user removes the lock screen the keystore key can be deleted, then the token can't be decrypted and read throws. I catch the error, delete everything and the user is just signed out.

## Level 5 - permissions

Android: first Don't allow -> denied, second Don't allow -> permanentlyDenied, third tap no system dialog, my dialog shows and Open settings goes to the app settings.

iOS: it asks only once, so one No and it is already permanentlyDenied.

The 4th Photos state on iOS is limited (user selects only some photos).

launchUrl(Uri.parse('kbtu.edu.kz')) without https returns false and nothing opens. With https:// the browser opens.

# Practice 13 notes

## Level 1 - feature-first

lib/ was already split into core/ and features/ in Practice 12, so this practice only moved the widgets out of users_screen.dart (one class per file) and took package:http out of main.dart: ApiClient now creates its own http.Client by default, and tests pass a MockClient in through `client:`.

tool/check_layers.sh prints nothing. When I added `import 'package:http/http.dart' as http;` to users_screen.dart the app still compiled and ran, but the script printed the file. The compiler has no opinion about layers, the script does.

## Level 2 - interfaces and fakes

UserRepository is an abstract interface class with HttpUserRepository (real) and FakeUserRepository (two users, or NoConnectionException when fail is true). main.dart is the only place that chooses which one.

My Practice 11 UsersModel already took its repository through the constructor, so `UsersModel(FakeUserRepository(fail: true))` was writable. If the model had built its own `UserRepository(ApiClient(http.Client()...))` inside, the first line I could not write would be the arrange step: there is no way to hand it a fake, so the test would hit the real network.

## Level 4 - widgets, not methods

A widget can be const (skipped on rebuild), has its own rebuild scope and BuildContext, shows up by name in DevTools and can be pumped alone in a test. A _buildX() method is just a slice of its parent's build().

My users screen has no header or filter row of its own (the city filter lives in Settings), so I extracted LoadingView, StatusView, StaleBanner, UserList, UserTile, EmptyUsersView, UsersErrorView and CityFilter (from SettingsScreen).

## Level 5 - the planted lat bug

TODO: paste the full trace here.

- message: type 'double' is not a subtype of type 'String' in type cast
- first frame: #0 Geo.fromJson (package:users_api/features/users/user.dart:10:COLUMN) - `json['lat'] as String`
- path: Geo.fromJson -> Address.fromJson -> User.fromJson -> FakeUserRepository.getAll -> <asynchronous suspension> -> UsersModel.load
- data: address.geo.lat of user 1 (Leanne Graham) was a number, not a string

#0 is the right place to throw, because that is where the data first breaks the contract and the cast fails loudly. It is the wrong place to fix, because a model class should not guess what a broken server meant: the repository, the edge that talks to the world, maps it to BadResponseException so the screen shows the generic error instead of crashing.
