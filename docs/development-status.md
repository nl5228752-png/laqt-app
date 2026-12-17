# Development status

## Completed locally

- Added direct Gemini `generateContent` integration using
  `gemini-2.5-flash`; analysis results are saved to local SQLite.
- Added automatic analysis on save when a build-time key is configured, plus
  a retry action for saved items when analysis fails.
- Removed the Gemini key-entry UI. The key is provided at build time through
  `GEMINI_API_KEY`.
- Added `gemini_config.json` to the repository's ignore rules. Its local copy
  is currently empty and contains no API key.
- Updated Android build workflows to read the key from the GitHub Actions
  secret `GEMINI_API_KEY`, generate the ignored config on the runner, and pass
  it to Flutter builds without printing it.
- Added tests for Gemini request/response parsing and SQLite backup restore.
- No API key has been committed or included in source files.

## Deferred until the computer is available

- Put a newly rotated Gemini key in the local ignored `gemini_config.json`,
  or add it as the repository Actions secret `GEMINI_API_KEY`.
- Run Flutter tests and Android debug/release builds.
- Test a real Gemini connection and analyze a real text, then verify the
  generated title, summary, and tags are persisted in SQLite.
- Verify the Android APK manually on a device.

The current environment is Linux and has no working Flutter/Dart SDK; the
available Flutter checkout cannot download its Dart SDK in this environment.
Therefore no test, APK build, or real Gemini request has been claimed as
successful.

## Credential safety

The key previously shared in chat should be revoked and replaced. Do not add a
key value to `gemini_config.json` in a commit or upload it to GitHub. The
build-time key is embedded in the resulting APK and can be extracted by a
device owner; restricting and rotating the key is important.
