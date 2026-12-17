# Gemini API setup

No key is committed to this repository. There is no key-entry screen and no
backend. The app reads `GEMINI_API_KEY` as a Dart compile-time value from
`gemini_config.json`. The ignored file is present in a checkout with an empty
value; put a valid key in it locally before building. Do not commit it.

1. Replace the empty value in the local `gemini_config.json` with your own
   Google AI Studio key. Keep the file private and out of Git.

2. Restrict its file permissions (`chmod 600 gemini_config.json`).
3. Build or run with `--dart-define-from-file=gemini_config.json`.
4. GitHub Actions builds require the repository Actions secret
   `GEMINI_API_KEY`. The workflow writes that secret into the ignored config
   file on the ephemeral runner, then builds with that file. The secret itself
   is not stored in GitHub files. Until an authorized maintainer configures
   this Actions secret, CI builds will stop with a clear error.
5. The analysis action sends the item's text directly to Gemini over HTTPS.
   The item is stored in SQLite first; the returned title, summary and tags are
   then saved locally. If no key was provided at build time or the request
   fails, the item remains saved locally and can be retried from its details.

## Important key limitation

Keeping a key out of GitHub and source files does not keep it secret in the
distributed app. `--dart-define-from-file` embeds the value in the compiled
APK, and a user with access to that APK can extract or use the key. Android
Keystore cannot solve this for a fixed key shared by every installation: the
app must be able to recover and send the key to Google.

For the strongest practical protection without a backend, do not distribute
one shared key in a public APK. Restrict the key to the Gemini API and the
lowest practical quotas, monitor usage, and rotate it if exposed. A fixed
client-side key is suitable only when the owner accepts the extraction and
quota-abuse risk.

Requests use model `gemini-2.5-flash`, the `x-goog-api-key` header and Google's
HTTPS `generateContent` endpoint. A URL by itself is not fetched; the prompt
instructs Gemini not to invent content that was not provided.
