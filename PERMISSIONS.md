# Permissions & Platform Capabilities

Request permissions only when the user invokes the feature that needs them. Explain the benefit before the OS prompt. The core expense tracker should work without camera, contacts, location, microphone, or broad storage access.

## Permission matrix

| Capability | Android | iOS | Required? | When to request |
|---|---|---|---|---|
| Internet/network | `INTERNET`, `ACCESS_NETWORK_STATE` | No runtime prompt | Required for cloud sync | Manifest/build configuration |
| Camera | `CAMERA` | `NSCameraUsageDescription` | Optional | When user taps Scan receipt |
| Photo library | Android Photo Picker; legacy media permission only if truly required | `NSPhotoLibraryUsageDescription` or picker-specific access as applicable | Optional | When user chooses receipt image |
| Notifications | Android 13+: `POST_NOTIFICATIONS` runtime | `UNUserNotificationCenter` authorization | Optional | When enabling reminders |
| Biometric | `USE_BIOMETRIC` where required by plugin | `NSFaceIDUsageDescription` if Face ID is used | Optional | When enabling app lock |
| Secure key storage | Usually no runtime permission | No runtime prompt | Optional implementation detail | No prompt |
| File export/share | Storage Access Framework / share sheet; avoid broad storage permission | Document picker/share sheet | Optional | When user exports |
| Exact alarms | Avoid unless essential; use inexact scheduling by default | Not applicable in same form | Usually not needed | Only if a genuinely exact alarm feature is approved |
| Location | Do not request for ordinary expense tracking | Do not request | Not needed | Only if a separately designed opt-in feature truly requires it |
| Contacts | Do not request | Do not request | Not needed | Not in MVP |
| Microphone | Do not request | Do not request | Not needed | Not in MVP |

## Android configuration guidance
Add only permissions used by implemented packages/features. Typical baseline:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```
Optional feature permissions, only when needed:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
```
Do not add `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `MANAGE_EXTERNAL_STORAGE`, contacts, location, microphone, SMS, call log, or phone permissions for the normal expense tracker. Prefer Android Photo Picker and Storage Access Framework. Verify merged manifests because dependencies may add permissions.

## iOS Info.plist guidance
Add usage descriptions only for features actually shipped:
- `NSCameraUsageDescription`: “ExpenseMate uses the camera only when you choose to scan or attach a receipt.”
- `NSPhotoLibraryUsageDescription`: “ExpenseMate lets you select a receipt image to attach to a transaction.”
- `NSFaceIDUsageDescription`: “Use Face ID to unlock ExpenseMate when you enable app lock.”

Notifications use the OS authorization flow; no Info.plist usage string is needed. Use the system photo picker where possible to avoid broad library access.

## Just-in-time UX
1. User taps Scan receipt.
2. Show a short explanation.
3. Request camera permission.
4. If denied, offer manual entry and a Settings link where appropriate.
5. If permanently denied, explain how to enable it; do not repeatedly prompt.

## Permission QA
- [ ] App launches and core expense tracking works with all optional permissions denied.
- [ ] Camera prompt appears only on receipt scan.
- [ ] Photo picker allows selecting one image without broad library access.
- [ ] Notification permission is requested only after user enables reminders.
- [ ] Biometric feature gracefully falls back to PIN/password.
- [ ] No unused permissions remain in merged Android manifest or iOS plist.
- [ ] Permission rationale accurately describes the feature.
