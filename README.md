# VAB

VAB is a Telugu-first app for the people of Vemuru Constituency. It has English and Hindi options and a blue-and-white design.

- **App code:** `lib/main.dart` (Flutter, which builds the Android and iPhone versions from one codebase)
- **Words in 3 languages:** the `texts` list near the top of `lib/main.dart`
- **Automatic builds:** every time code is saved to `main`, GitHub builds a new APK (see the **Actions** tab). It appears on the **Releases** page as `VAB.apk`.

> The signing key in `keystore/` is for **testing only**. Before the app goes to the public, it will be replaced by a private key kept in GitHub Secrets.
