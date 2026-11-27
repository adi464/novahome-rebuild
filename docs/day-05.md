# Day 5 - Integration basics

Date: Fri 27 Nov 2026 (workbook Day 5)
Org: novahome-official · Method: source-first (VS Code -> dry run -> deploy)

## Learn
- REST API: a URL you call with GET/POST; it answers with JSON and a status code (200 = OK).
- External Credential = HOW to authenticate. Named Credential = WHERE to call (URL).
- A permission set gives a user access to the External Credential's principal.
- Code uses "callout:Name/path", so URLs and secrets never sit in code.

## Hands-on
0. Removed old pre-built items (NovaHome_Mock_API Named + External Credential,
   NovaHome_Integration_Access permission set) after unassigning the permission set.
1. External Credential NovaHome_Mock_API - protocol Custom (public API, no secret),
   named principal NovaHome_Mock_Principal.
2. Named Credential NovaHome_Mock_API -> https://jsonplaceholder.typicode.com (Secured Endpoint).
3. Permission set NovaHome_Integration_Access -> access to NovaHome_Mock_API-NovaHome_Mock_Principal.
4. Anonymous Apex scripts/day05-callout.apex: GET callout:NovaHome_Mock_API/users/1.

## Result
| Test | Result |
|---|---|
| Callout WITHOUT the permission set | Blocked: "We couldn't access the credential(s)" |
| Callout WITH NovaHome_Integration_Access | 200 OK - id=1, name=Leanne Graham, email=Sincere@april.biz, city=Gwenborough |

Evidence: docs/day05-callout-result.txt, docs/screenshots/day05/

## Problems I hit and fixed
- "NoAuthentication" is not a valid External Credential protocol -> used "Custom".
- The permission set failed in the same dry run only because its External Credential failed.
- A permission set can't be deleted while assigned -> removed the assignment first.

## What I learned
- Access to an external system is controlled by permissions, just like data (Day 3).
- Always dry-run first: it caught the protocol error before anything changed in the org.