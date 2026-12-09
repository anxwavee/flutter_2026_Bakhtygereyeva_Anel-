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

```
[ERROR:flutter/runtime/dart_vm_initializer.cc(40)] Unhandled Exception: type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:10:35)
#1      new Address.fromJson (package:users_api/features/users/user.dart:40:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:104:24)
#3      FakeUserRepository.getAll (package:users_api/features/users/fake_user_repository.dart:60:49)
<asynchronous suspension>
#4      UsersModel.load (package:users_api/features/users/users_model.dart:24:17)
<asynchronous suspension>
```

- message: type 'double' is not a subtype of type 'String' in type cast
- first frame: #0 Geo.fromJson (package:users_api/features/users/user.dart:10:35) - `json['lat'] as String`
- path: Geo.fromJson -> Address.fromJson -> User.fromJson -> FakeUserRepository.getAll -> <asynchronous suspension> -> UsersModel.load
- data: address.geo.lat of user 1 (Leanne Graham) was a number, not a string

#0 is the right place to throw, because that is where the data first breaks the contract and the cast fails loudly. It is the wrong place to fix, because a model class should not guess what a broken server meant: the repository, the edge that talks to the world, maps it to BadResponseException so the screen shows the generic error instead of crashing.

# Practice 14 notes

## Level 1 - identity and version

applicationId and namespace are kz.anel.users. MainActivity moved to kotlin/kz/anel/users, because the manifest says .MainActivity, which is relative to the namespace.

compileSdk is 37 instead of flutter.compileSdkVersion (36), because permission_handler_android 14 compiles against SDK 37 and the build failed otherwise. minSdk, targetSdk, versionCode and versionName still come from flutter.*.

1.0.0+1: 1.0.0 is the versionName (CFBundleShortVersionString on iOS). It is for people, they see it in the store and in my About screen. +1 is the versionCode (CFBundleVersion). It is for the store, users never see it. The store only accepts an upload if the build number is bigger than the last one, so the +N half must change on every upload. The 1.0.0 half only changes when I want people to see a new version.

I tried versionCode = 1 hard-coded in Gradle with pubspec at +3: About still said (1), so the store would reject the upload as "version code 1 has already been used".

## Level 2 - signing

Keystore: /Users/anxwave/upload-keystore.jks, outside the repo. Backup: a copy on my USB stick. The password is not written anywhere in the repo.

Release signature (keytool -printcert says "Not a signed jar file" because the APK uses v2+ signing, so I used apksigner):
```
$ apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
Signer #1 certificate DN: CN=Anel Bakhtygereyeva, OU=KBTU, O=kz, L=KZ, ST=Almaty, C=ALA
Signer #1 certificate SHA-256 digest: 9a9c17c03cbeefcea4af7b1109717101d3664a18f89053e05adcb1bdd25a3fe8
```
It is my upload key (alias upload), not "Android Debug".

Installing the release APK over the debug build on the emulator failed with INSTALL_FAILED_UPDATE_INCOMPATIBLE (signatures do not match). Android really checks the key: an update must be signed with the same key, which is why a lost key means no more updates.

If I had committed the keystore, key.properties and the applicationId, a classmate could build any app with id kz.anel.users, sign it with my key, and Android would accept it as an update of my app: it would replace mine on the phone and get its data (token, prefs, photos). The store would also accept it from my account.

With Play App Signing, Google keeps the real app signing key and my key is only the upload key. If the upload key leaks or is lost, I ask Google to reset it and the app on people's phones is not affected. Without it, a lost key means I can never update the app, and a leaked key means anyone can.

Scrub a file from git history:
```
git filter-repo --invert-paths --path android/key.properties
git push origin --force --all
```
After that the key is still treated as leaked and replaced.

## Level 3 - environments

fromEnvironment is const: the compiler reads the value when the app is built and bakes it into the APK, so it cannot change while the app runs. A tester picking a host at runtime needs a normal value saved in shared_preferences and read at startup, so the developer switch cannot use fromEnvironment.

It must never be visible in a release build: a real user could point the app at any server (one that collects their token and data) or just break their own app. kDebugMode is a const false in release, so the tile is removed from the release build completely, not just hidden.

Release built without env/prod.json and with API_HOST=10.0.2.2:8080: 10.0.2.2 is the emulator's alias for my laptop, on a real phone it points nowhere, so the list was empty and About showed the host.

## Level 5 - release

Size: app-debug.apk = 177 MB, app-arm64-v8a-release.apk = 18.1 MB (armeabi-v7a 15.3 MB, x86_64 19.6 MB). The debug APK has the JIT VM, debug info and all ABIs in one file, the release one is AOT-compiled, obfuscated, minified and for one ABI only.

Without the symbols, an obfuscated crash log has no file or function names, only addresses like:
```
#00 abs 0000007a3c4f12a8 virt 00000000002d12a8 _kDartIsolateSnapshotInstructions+0x1c52a8
```
To turn it back into file names and lines:
```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```
The release About screen says 1.0.1 (2002), not (2): with --split-per-abi Flutter adds 1000 * ABI number to the versionCode (arm64-v8a = 2), so each ABI APK gets its own increasing code. The pubspec build number is still 2.

The symbols are kept with the APK of the same build in releases/1.0.1+2/, because they only match that exact build.

The .aab from flutter build appbundle cannot be installed on a phone, it is only for the store, which builds the APKs for each device from it.

