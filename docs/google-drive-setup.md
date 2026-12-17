# Google Drive setup for Laqt

The app does not create Google Cloud resources or use a Google account on the
developer's behalf. The Android sign-in flow requests only the
`https://www.googleapis.com/auth/drive.appdata` scope. Backups are uploaded
manually, after the user enables the optional feature and enters a recovery
phrase.

## One-time Google Cloud setup

1. In a Google Cloud project you control, enable **Google Drive API**. Enabling
   the API does not create a paid service; Laqt uses the user's Drive storage
   and does not provision servers or other billable resources.
2. Configure **Google Auth Platform / OAuth consent screen** with the app name,
   support email, and developer contact email. While the app is in testing,
   add the Google accounts that should be able to sign in as test users. Add
   the scope `https://www.googleapis.com/auth/drive.appdata` to the app's data
   access configuration if Google Cloud asks you to declare requested scopes.
3. Create an **OAuth client ID** of type **Android**. Use application ID
   `com.laqt.app` and the SHA-1 fingerprint for the signing key:
   - For local debug builds, run `cd android && ./gradlew signingReport` and
     use the SHA-1 shown for the `debug` variant.
   - For a release, register the SHA-1 of the release signing key. If the app
     is distributed by Google Play App Signing, use the app-signing
     certificate SHA-1 shown in Play Console.
4. No OAuth client secret or `google-services.json` is required for this
   Android-only Google Sign-In setup. Do not put private credentials in the
   source repository.
5. Before distributing beyond configured test users, complete any OAuth
   verification or publishing steps Google requires for the consent screen
   and Drive app-data scope.

## Backup and recovery behavior

- The database is copied into a temporary SQLite snapshot; the live local
  database remains in place.
- The snapshot is encrypted on-device with AES-256-GCM. A key is derived from
  the user's recovery phrase with PBKDF2-HMAC-SHA256 (310,000 iterations).
- The recovery phrase must contain at least 12 characters. It is not stored
  on the device or in Drive. If it is lost, the backup cannot be decrypted.
- The encrypted file is stored in Drive's private `appDataFolder`, not in a
  user-visible folder. The app needs no permission to browse other Drive files.
- Restore merges rows into the local SQLite database. A matching item ID is
  updated; unrelated local items are retained.
- The app does not upload data on save or in the background. The user must
  explicitly enable the feature and press **Create encrypted backup now**.

## Device signing fingerprints

An Android OAuth client is bound to the exact package ID and signing
certificate. Debug and release builds usually have different SHA-1
fingerprints; register each certificate that will be used to run or distribute
the app. OAuth sign-in cannot be verified on a device until the matching
Android client is configured in your Google Cloud project.
