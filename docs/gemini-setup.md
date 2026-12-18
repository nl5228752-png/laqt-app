# Gemini API setup

The app has no backend. Add a Google AI Studio key in **Settings → Gemini API
key**, then save it on the device. You can test the connection separately.
The key is stored using the platform's secure storage. Saved keys take
precedence over a build-time key; removing a saved key falls back to the
build-time value if one is configured. The saved key is excluded from Android
cloud backups and device transfers; enter it again on a new or reinstalled app.

For development or managed builds, an optional `GEMINI_API_KEY` may be passed
through the ignored local `gemini_config.json` using
`--dart-define-from-file=gemini_config.json`. Keep the file private and out of
Git. GitHub Actions also accepts the `GEMINI_API_KEY` repository secret, but
does not require it to build.

The analysis action sends the item's text directly to Gemini over HTTPS. The
item is stored in SQLite first; the returned title, summary and tags are then
saved locally. If no key is configured or a request fails, the item remains
saved locally and can be retried from its details.

## Important key limitation

Secure storage protects a user-entered key while it is stored on the device,
but not while the app is using it. A user with control of the device or app can
still extract or use the key. `--dart-define-from-file` also embeds a
build-time key in the APK. Android Keystore cannot make either client-side key
secret from the device owner.

For the strongest practical protection without a backend, do not distribute
one shared key in a public APK. Restrict the key to the Gemini API and the
lowest practical quotas, monitor usage, and rotate it if exposed. A fixed
client-side key is suitable only when the owner accepts the extraction and
quota-abuse risk.

Requests use model `gemini-2.5-flash`, the `x-goog-api-key` header and Google's
HTTPS `generateContent` endpoint. A URL by itself is not fetched; the prompt
instructs Gemini not to invent content that was not provided.
