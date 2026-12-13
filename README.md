# InvisiText: AI-Assisted Redaction Review System for Sample Notices

ITT632 Mobile Cloud Computing · Option 4 · Intermediate

Protect information before you share. This Flutter Android app helps a reviewer find and mask personal names, email addresses and phone numbers in **fictional notices only**.

## Run on Laptop C

Use the existing Flutter installation (project environment Flutter 3.47.7, Dart 3.13.5, Android SDK 37). Open the project root in Android Studio. Enable USB debugging, connect the phone and approve the computer on the phone. From PowerShell in this directory run

```powershell
flutter doctor
flutter pub get
flutter devices
flutter run
```

If multiple targets appear, use `flutter run -d DEVICE_ID` with the Android ID from the device list. For a debug installer run `flutter build apk --debug`. Look in `build/app/outputs/flutter-apk/app-debug.apk`.

## Connect and demonstrate

1. Keep Laptop A online with its existing Docker, Ollama, Open WebUI and Tailscale services. Laptop B can check connectivity independently. The phone needs internet and Tailscale access to the private hostname even when USB debugging works.
2. Open **Server Settings**. Verify the trusted HTTPS base URL `https://pwincess.tail805941.ts.net` without an API suffix. Enter your own Open WebUI API token privately without the Bearer prefix. Use model `gemma4:e2b`.
3. **Test Connection** sends an authenticated GET to `/api/models` and checks for an exact model ID in data. This tests access and availability. Run analysis separately to check inference. **Save Settings** applies the fields for this session. Back discards unsaved edits.
4. Tap **New Review**, then **Load Sample Notice**. Paste replaces the field. Choose categories, then **Analyze Notice**. Allow up to 180 seconds.
5. Inspect each exact match against the original. All start unchecked. Select individual occurrences or use **Select All** and **Deselect All**. Confirm to compare both versions. Zero selections leave the text unchanged.
6. **Edit Review** retains selections. **Edit Notice** discards matches and requires fresh analysis. **Start New Review** opens a blank form. Check the preview manually before copying.

## Data flow and contract

The phone sends an authenticated HTTPS POST to `/api/chat/completions` with JSON headers, runtime model, stream false and temperature 0.1. The system message specifies the detection schema. The user message contains a JSON-encoded string with this structure

```json
{"text":"Contact Aina Rahman at aina@example.com or 012-000 0000.","mask_types":["name","email","phone"]}
```

Laptop A performs inference. The client decodes the outer response and separately decodes `choices[0].message.content`. Example expected content

```json
{"redactions":[{"exact_text":"Aina Rahman","type":"name"},{"exact_text":"aina@example.com","type":"email"},{"exact_text":"012-000 0000","type":"phone"}]}
```

Validation, review and replacement happen locally. One enclosing Markdown JSON fence is accepted. A JSON object must contain a redactions array. Every entry must be an object with string fields, a nonblank literal exact_text and a selected lowercase type. Any invalid entry, invented text, conflicting classification or overlap rejects the entire result. An empty array is valid and still requires manual review.

Identical suggestions are collapsed before expanding every case-sensitive literal occurrence, including substrings inside longer words. Each occurrence has its own checkbox. Dart UTF-16 start and exclusive end offsets refer to the unchanged original. The processor verifies bounds, contents and non-overlap, then replaces approved ranges right to left so earlier offsets remain valid.

## Code map

- `lib/main.dart` creates the app and session service. `lib/ui.dart` holds Material 3 styling and shared controls.
- `lib/models/` defines runtime settings, categories and occurrences.
- `lib/screens/` contains home, settings, notice entry, review and preview.
- `lib/services/gemma_service.dart` handles authenticated HTTP, timeout, outer decoding and safe errors.
- `lib/utils/` separates model validation from local masking.
- `test/` contains unit tests and a widget workflow using mocked HTTP only.

## Verification

```powershell
dart format lib test
flutter analyze
flutter test
```

| Case | Expected result |
|---|---|
| Sample, approve all | Contact [NAME] at [EMAIL] or [PHONE]. |
| Aina Rahman will lead the workshop. Please contact Aina Rahman at aina@example.com. | Approve first name and email only to get [NAME] will lead the workshop. Please contact Aina Rahman at [EMAIL]. |
| The campus library will close at 5 PM on Friday. | {"redactions":[]} leaves the text unchanged |
| Invented or case-altered text | Reject |
| Unsupported address or unselected type | Reject |
| Malformed JSON | Invalid model result |
| HTTP 401 or 403 | Check token in settings |
| Timeout or unreachable host | Connectivity advice and retry |
| Only email approved | Contact Aina Rahman at [EMAIL] or 012-000 0000. |
| Duplicates or overlaps | One item per distinct location, reject conflicts |

### Failure demonstrations

- **Connectivity** — Disconnect Tailscale on the phone while using the private hostname. Analyze the sample. Expect advice about Laptop A, internet and Tailscale. Reconnect and retry.
- **Authentication** — Use a deliberately invalid dummy token with the trusted server and test the connection. A 401 or 403 prompts a token check. Restore the correct token privately and save.
- **Invalid model result** — Run `flutter test test/widget_test.dart`. This widget test submits the sample, checks that malformed model content produces the invalid-result message, taps Retry and approves a match from the second response. To inspect the error in Android Studio, run that test in debug mode with a breakpoint at the Retry step. Run `flutter test test/redaction_test.dart` for invalid entries. These demonstrations use test fixtures only and require no changes to Laptop A.

## Privacy limits

Use fictional data only. The full original is transmitted even if only one category is chosen. Server-side retention depends on the remote deployment. Only use a trusted endpoint. TLS verification stays enabled and HTTP redirects are disabled. The app keeps credentials in process memory without persistent storage. Backgrounding may keep that process alive. Never include tokens in screenshots, recordings, logs or source control. Clipboard history, keyboards and screen capture may expose input or output. Exact matching cannot establish that a suggestion is semantically correct or that detection is complete. Review missed data and false positives before sharing.
