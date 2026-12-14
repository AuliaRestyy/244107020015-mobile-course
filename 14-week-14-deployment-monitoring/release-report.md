# Week 14 - Deployment dan Monitoring

The released application is **week5_offline_notes (Offline Notes)** with the package name `com.example.week5_offline_notes`. The Firebase project used is `notes-beta-3108`.

## 1. Release Candidate

| Item | Value |
|---|---|
| Application version | 1.0.1 |
| Build number | 2 |
| Candidate commit | 4ed0d7f58a2b5964daa911a078b609dfb7a0d4f0 |
| Merge commit to main | 486d6a16370f2d30a1812a7b19dfe391d87bd945 (PR number 2) |
| Branch | feat/firebase-monitoring to main |
| Tag | v1.0.1-beta.1 |
| Main changes | Firebase Core, Crashlytics, and Analytics integration, global error handling, monitoring test buttons, and version update |
| Inspection time | December 13, 2026, around 13:25–13:47 WIB |

The version in pubspec.yaml is 1.0.1+2. The build number was not increased after the merge because the CI build 2 artifact was the one inspected and distributed. Build number 3 will only be used if there are code changes after distribution.

## 2. Tests and Checks

### 2.1 CI

| Run | Trigger | Commit | Result | Duration | URL |
|---|---|---|---|---|---|
| 3 | Pull request | 4ed0d7f | Success | 8m 31s | [https://github.com/AuliaRestyy/244107020015-mobile-course/actions/runs/49076584151](https://github.com/AuliaRestyy/244107020015-mobile-course/actions/runs/49076584151) |
| 4 | Push (merge) | 486d6a1 | Success | 9m 20s | [https://github.com/AuliaRestyy/244107020015-mobile-course/actions/runs/49077626995](https://github.com/AuliaRestyy/244107020015-mobile-course/actions/runs/49077626995) |

The test-and-build job ran the following steps: pub get, format check, analyze with fatal-infos, test with coverage, release APK build, release App Bundle build, and artifact upload.

There were only two GitHub warnings, and neither stopped the build. The warnings were about Node.js 20 being deprecated and setup-java version 4 no longer receiving updates.

![CI run after merging to main](screenshots/ci-run-main.png)

### 2.2 Local Checks

The checks were performed in the week5_offline_notes folder using Flutter 3.47.2 and Dart 3.13.2.

| Check | Result |
|---|---|
| Format check in lib, test, and integration_test folders | 63 files, no changes needed |
| Flutter analyze with fatal-infos | No issues found |
| Flutter test | All 66 tests passed |
| Release APK build | Success, app-release.apk size: 57.7 MB |

The local build failed once because the Gradle daemon stopped unexpectedly, possibly due to limited memory. After running it again with more available memory, the build completed successfully.

## 3. Build Artifacts

The release candidate was taken from the android-builds artifact in Run 4 (artifact ID 16661042301). The ZIP file was downloaded and stored outside the repository because GitHub artifacts are only available for 7 days.

| File | Size (bytes) | SHA-256 |
|---|---:|---|
| android-builds.zip | 88,436,433 | d2618c0d0711122a5007c96f03a2106452da2e07b1dafc69bf6c217f9940360d |
| flutter-apk/app-release.apk | 60,477,500 | 2bc9ff43eb61f3185c2610974152080ff236a4082b044c8e3c4f5e1ffda31bab |
| bundle/release/app-release.aab | 60,210,225 | 8c78d01352a92bc1371cb8af56581f3d3e5167cf4fc53269837d2bfa76810a6e |

The ZIP hash matches the digest shown by GitHub. This confirms that the file can be traced back to Run 4.

The APK contents were also checked. The package name is com.example.week5_offline_notes, versionCode is 2, versionName is 1.0.1, minSdk is 24, and targetSdk is 36.

The APK also contains the text notes-beta-3108, beta_feedback_sent, and Firebase Crashlytics code. This confirms that the Firebase configuration was included in the CI build. However, this is only static evidence and does not prove that events have reached the Firebase dashboard.

## 4. Monitoring Configuration

| Component | Location | Description |
|---|---|---|
| Firebase initialization | lib/main.dart | Only runs on Android, not on web or desktop |
| Flutter framework errors | FlutterError.onError | Sends errors to recordFlutterFatalError |
| Unhandled async errors | PlatformDispatcher.instance.onError | Sends errors to recordError with fatal set to true |
| Test buttons | Settings page | Three buttons, only active on Android |

Only one Analytics event is used.

| Event name | Parameter | When it is sent | Data not sent |
|---|---|---|---|
| beta_feedback_sent | screen_name with the value settings | When a monitoring test button on the Settings page is pressed | Note content, email, tokens, API keys, and user identity |

This event is only used to check whether Analytics is working. It is not used to measure user behavior.

## 5. Findings and Impact

| No. | Finding | Impact | Action |
|---|---|---|---|
| 1 | The release is still signed with a debug key | Cannot be uploaded to the Play Store, only suitable for internal distribution | Acceptable for beta testing. Create an upload key before using the Play Store release process |
| 2 | The application ID is still com.example | Rejected by Play Console | Change it to a unique ID and register the Android app again in Firebase |
| 3 | Telemetry only works on Android | iOS and web do not send crash reports or events | Recorded as a beta limitation |
| 4 | CI artifacts are only stored for 7 days | Release evidence may be lost | The ZIP file has been downloaded and stored outside the repository |
| 5 | Firebase API keys are included in google-services.json and firebase_options.dart | They are not server secrets, but they are visible in the repository | Do not store other secrets in the repository. Add backend access rules if more features are added |
| 6 | The test crash button is included in the beta build | Users may accidentally crash the application | Remove or hide it before wider distribution |

## 6. AI Usage

AI was used to help write the Firebase integration code. All report values, such as commit hashes, CI run durations, file sizes, and file hashes, were taken from command outputs and GitHub pages, not guessed by AI.

The code generated by the agent was reviewed and tested using analyze, test, and build commands before being used.

AI was not used to create any Firebase dashboard evidence or distribution evidence.

## 7. Reflection

1. **What evidence is needed before expanding beta distribution?**

   At minimum, there should be evidence that the application can be installed on tester devices, the main features work without crashes, and monitoring data appears on the dashboard with the correct application version.

   CI results alone are not enough because they only show that the code passed the checks and could be built. Tester reports with clear reproduction steps are also needed so that problems can be checked again.

2. **How do you decide whether to stop or continue a release?**

   The decision depends on how much a problem affects the main features. A crash when adding, editing, or deleting notes, or during synchronization, is enough reason to stop the release. Small problems outside the main features can be recorded for later fixes.

   Crashlytics data is only an early signal, especially when there are only a few testers. Stack traces and steps to reproduce the problem are still needed before making a decision.

   The reasons, evidence, and fixed version should be recorded so that every decision can be tracked.

3. **What data should not be sent to monitoring services?**

   User note content, email addresses, tokens, API keys, and personal identities should not be sent to monitoring services.

   The Analytics event in this application only contains the event name and screen name. Error reports only contain technical information.

   Logs and stack traces should also be checked before sharing them, including before sending them to AI.