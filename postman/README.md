# DCC ThaiD: Register → ProfileMe

Import `DCC_ThaiD_ProfileMe.postman_collection.json` into Postman.

## Variables

Set these collection variables locally:

- `email`: the member email used by the app.
- `password`: the same member password.
- `client_secret`: the `clientSecret` value from `lib/shared/config.dart` (Keycloak, not the ThaiD client secret).
- `register_payload`: only for new registration, paste the exact `_userData` as valid JSON, with double-quoted keys/strings. A Dart Map printed as `{email: ...}` is not valid JSON.

Endpoints, realm and client ID already match the app. Leave `access_token` empty: request 01 saves it automatically. Avoid environment/global variables with the same names, particularly `access_token`, because they can override collection values. Tokens and passwords are local test data; clear them before exporting/sharing the collection.

## Existing member (the record already exists in DB)

Skip folder A. Run folder B in order:

1. Keycloak token: obtain a token with this member's credentials.
2. Keycloak userinfo: check that the token belongs to the expected email.
3. ProfileMe: inspect the raw response and Tests/Test Results.
4. Register/read: compare the registration record with ProfileMe.

## New member

Set `register_payload` to the exact payload sent by the app, including the ThaiD information received during that registration. Its email/password must match the collection variables. Send the request in folder A once. Continue with folder B only when HTTP is 200 and `status` is `S`.

Do not run the entire collection repeatedly: folder A creates real member data. The collection does not scan ThaiD or generate ThaiD identity information. It starts at the app's Register/create request.

## Interpretation

- Register/create: HTTP 200 plus `status: S` means the registration API reports success.
- Register/read succeeds but ProfileMe has `data: null`: the registration record is available while the ProfileMe API has not returned a usable member object for this token. Investigate backend member mapping/provisioning and the response contract; do not assume a cause from this result alone.
- ProfileMe data is a Map but missing expected keys: compare its schema with the app's `firstnameTh`, `lastnameTh`, `userid`, `email`, `isVerify`.
- ProfileMe returns `isVerify: 0`: the backend explicitly reports unverified under the current contract.
- ProfileMe returns `isVerify: "1"` or `true`: the strict test fails because the current app compares against integer `1`. Record the type as well as the value.
- ProfileMe is complete and tests pass but the app is blank: investigate storage and the navigation flow after registration.
- A missing data object must not be treated as an explicit unverified status.

No live requests were sent while generating this collection. JSON structure and embedded script syntax were checked locally.
