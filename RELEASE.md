# Release & Store Readiness

## Before release
- Set app name, package ID, version, launcher icon, splash.
- Configure production Supabase project and redirect URLs.
- Apply all SQL migrations and verify RLS.
- Remove debug logs and test credentials.
- Configure signing securely outside source control.
- Test release build on physical Android devices and iOS simulators/devices.
- Verify privacy policy, terms, support contact, and data deletion instructions.
- Complete store privacy/data safety disclosures accurately.
- Include screenshots for onboarding, dashboard, transactions, budgets, reports, and settings.
- Check app size and startup time.
- Verify permission declarations match actual features.

## Android
```bash
flutter analyze
flutter test
flutter build appbundle --release
```

## iOS
```bash
flutter analyze
flutter test
flutter build ios --release
```

Use current official Flutter and store documentation for signing and submission steps. Never commit signing keys or provisioning secrets.
