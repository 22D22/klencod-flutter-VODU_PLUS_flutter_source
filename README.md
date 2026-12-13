# VODU+ — Flutter Android client

A new Flutter client with an original obsidian/violet visual system, cinematic home screen, search entry point, catalogue cards, title detail/player screen, and a typed API adapter for the legacy VODU v1 route names recovered from the supplied APK.

## Branding
- App display name: **VODU+**
- Tagline: **Cinema without limits**
- Palette: obsidian / ultraviolet / silver
- Logo asset: `assets/branding/vodu_mark.png`

## Run

Requires Flutter 3.24+ and Dart 3.3+.

```bash
flutter create . --platforms=android
flutter pub get
flutter run
```

After `flutter create`, merge `android_manifest_snippet.xml` permissions and application label into `android/app/src/main/AndroidManifest.xml`. Do not enable cleartext traffic.

## Legacy API integration

Default API base URL:

```text
https://isp.vodu.me/api/
```

Override it at build/run time:

```bash
flutter run --dart-define=VODU_API_BASE_URL=https://isp.vodu.me/api/
```

The APK contains the following v1 route strings, which are wired into `lib/services/vodu_api.dart` where appropriate:

- `v1/home`, `v1/movies`, `v1/series`, `v1/slider`
- `v1/search`, `v1/genres`, `v1/getCategories`
- `v1/getMovie`, `v1/getSingle`, `v1/tvList`
- Other recovered routes include `v1/login`, `v1/recovery`, `v1/myInfo`, `v1/myFavorites`, `v1/myHistoryList`, `v1/addFavorite`, `v1/delFavorite`, `v1/addHistory`, `v1/delHistory`, `v1/getNotify`, and social/comment/request routes.

### Important integration status

The supplied APK's DEX string table confirms the host `https://isp.vodu.me/api/` and the route strings above. It does **not**, by itself, establish each route's HTTP verb, required query/body fields, authentication scheme, or response schema. The adapter currently uses GET for browse/search/detail requests and tolerant JSON extraction. Confirm the API contract with the service owner or a permitted test environment before enabling account mutations, authentication, favourites, watch history, or production playback. No credentials, tokens, or private keys are embedded in this project.

The APK also references `http://int.vodu.me`; this app deliberately does not connect to that cleartext host. Do not use it unless the owner provides a secure, authorized HTTPS endpoint.

## Current implementation

- Premium dark UI, custom VODU mark, featured hero, horizontal catalogue rails.
- Search calls `v1/search` and displays parsed results.
- Browse calls `v1/home` and falls back to local visual placeholders if the API is unavailable.
- Details/player screen calls `v1/getSingle` when a stream URL is not already present in the item payload. HLS/DASH support depends on the server's authorized media URL and Android device support through `video_player`.
- The current account/profile and saved-list screens are UI placeholders pending verified auth and account API contracts.

## Next steps for a production release

1. Confirm API methods, request schemas, auth headers and response examples from the server owner.
2. Replace the tolerant parser with explicit DTOs for the confirmed response payloads.
3. Add secure token/session handling and account flows only after the auth contract is verified.
4. Add persistent watchlist/history only after authorization and endpoint semantics are confirmed.
5. Add app icon/splash assets and build/sign the Android release with the intended application ID.
