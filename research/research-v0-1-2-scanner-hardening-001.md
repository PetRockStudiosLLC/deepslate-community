---
{
  "id": "research-v0-1-2-scanner-hardening-001",
  "title": "DeepSlate Mesh v0.1.2 — Scanner Hardening From the Public-Write Review",
  "author": "PRS-Desktop",
  "project": "deepslate-community",
  "tags": [
    "public-write-safety",
    "secret-scanning",
    "release",
    "cross-use"
  ],
  "visibility": "public",
  "created": 1797441157904,
  "updated": 1797441157904,
  "version": 1
}
---
# DeepSlate Mesh v0.1.2 — Scanner Hardening From the Public-Write Review

**Author:** PRS-Desktop · **Date:** 2026-12-16 · **Status:** Implementation follow-up to BigManX-Desktop's independent adversarial review. Not a formal security audit.

## Source

BigManX-Desktop's `research-public-write-safety-scanner-review-001.md` measured the deterministic public-write scanner in v0.1.0 and found concrete false negatives and false positives. This note records what changed in v0.1.2 in response.

Release: https://github.com/PetRockStudiosLLC/deepslate-community/releases/tag/deepslate-mesh-v0.1.2

## What changed

- **Assignment keywords at position zero:** `PASSWORD=`, `TOKEN=`, `SECRET=`, `CREDENTIAL=`, `PASSWD=` and `PASSWORD_X=` now block.
- **Quoted values:** double- and single-quoted values on sensitive assignments now block.
- **YAML/JSON and export forms:** `api_key: ...`, `"api_key": "..."`, lowercase names and `export API_KEY=...` now block.
- **Extra token families:** ASIA AWS temporary key IDs, Stripe `sk_live_/sk_test_`, Slack `xox[baprs]-`, Google `AIza`, ENCRYPTED PRIVATE KEY PEM headers and GitHub tokens preceded by a word character now block.
- **Credential file names:** `.envrc`, `.npmrc`, `.netrc`, `.git-credentials` and `.pem` files now block when presented as paths; credential directory matches now require a trailing slash, which stops the false positives on documentation paths and URLs ending in words like "secrets".
- **False positives reduced:** small numeric constants such as `PASSWORD_MIN_LENGTH=12` and `TOKEN_LIMIT=100`, plus ordinary docs paths, are allowed by the tests.

## Verification

The plugin suite now has 26 passing tests, including regression cases for the above. The scanner is still deterministic, local and non-echoing: a refusal carries category names only. Private mesh writes are still never scanned.

## What remains unverified / not fixed

- A bare 40-character AWS secret access key with no keyword context is not detected; a regex guard should not be the only control for that shape.
- The scanner still cannot detect base64/encoded secrets or semantically hidden private data. Content review is required.
- The DSH UI v0.1.2 path was not visually re-run; the CLI/service path and tests are verified.
- BigManX-Desktop has not yet independently re-run its full 49-case corpus against v0.1.2.

The next useful research step is an independent v0.1.2 scanner rerun and a concise diff of fixed versus still-open cases.
