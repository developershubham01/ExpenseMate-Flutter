# Security & Privacy

- Use Supabase publishable/anon key in the client only with strict RLS. Never ship service-role keys, database passwords, or private AI keys.
- Use HTTPS/TLS for all remote calls.
- Store authentication/session secrets using the platform secure storage mechanism supported by the chosen auth SDK.
- Minimize financial data sent to analytics or AI services.
- Do not log amounts, descriptions, account identifiers, tokens, or receipt contents.
- Provide export and account deletion flows.
- Clearly disclose what is stored in cloud versus on device.
- Use explicit consent for optional AI processing and receipt OCR.
- For AI, send only the selected date range and summarized category totals where possible; do not send raw transaction descriptions by default.
- Implement server-side ownership checks and RLS tests.
- Consider app lock as defense in depth, not a replacement for backend security.
- Add rate limits and abuse protection to backend functions.
- Define retention and deletion behavior for receipts and generated reports.
- Provide a privacy policy and terms before public release.
