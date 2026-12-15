<div align="center">
  <h1>URL Shortener QA</h1>
  <p><strong>🧪 Test link creation, redirects, expiry, authentication and MongoDB persistence with Python.</strong></p>
  <p>
    <a href="#compatibility">⚠️ Compatibility</a> ·
    <a href="#install">📥 Install</a> ·
    <a href="#view-results">📊 Results</a> ·
    <a href="https://github.com/Sunagatov/URL-Shortener/tree/development/backend">🔗 Current API</a> ·
    <a href="https://github.com/Sunagatov/URL-Shortener-QA/issues">🐛 Issues</a>
  </p>
  <p>
    <a href="requirements.txt"><img alt="Python" src="https://img.shields.io/badge/Python-245CA6?style=flat-square"></a>
    <a href="pytest.ini"><img alt="pytest" src="https://img.shields.io/badge/pytest-106C70?style=flat-square"></a>
  </p>
  <p>
    <a href="https://github.com/Sunagatov/URL-Shortener-QA/releases/latest"><img src="https://img.shields.io/github/v/release/Sunagatov/URL-Shortener-QA?style=flat-square&amp;logo=github&amp;label=Release" alt="Latest release"></a>
    <a href="https://github.com/users/Sunagatov/packages/container/package/url-shortener-qa"><img src="https://img.shields.io/badge/GHCR-Linux%20AMD64-2563A5?style=flat-square&amp;logo=docker&amp;logoColor=white" alt="Linux AMD64 container packages"></a>
  </p>
  <p>
    <a href="https://buymeacoffee.com/lucky_1uck">
      <img src="https://img.shields.io/badge/Support_the_project-FFDD00?style=for-the-badge&amp;logo=buymeacoffee&amp;logoColor=black" alt="Support the project" width="260" height="40">
    </a>
  </p>
</div>

<a name="release-files"></a>

## 📦 Release downloads

[Release notes and files](https://github.com/Sunagatov/URL-Shortener-QA/releases/latest) · [Image digests](https://github.com/Sunagatov/URL-Shortener-QA/releases/download/v2026.12.15/images.lock.json) · [SHA256SUMS](https://github.com/Sunagatov/URL-Shortener-QA/releases/download/v2026.12.15/SHA256SUMS)

[Linux AMD64 image](https://github.com/users/Sunagatov/packages/container/package/url-shortener-qa)

```sh
docker pull ghcr.io/sunagatov/url-shortener-qa:2026.12.15
docker run --rm --network none -e MONGODB_URI=mongodb://127.0.0.1:1 ghcr.io/sunagatov/url-shortener-qa:2026.12.15
```

Run the collection check above without an API or database. To run test cases, configure `HOST`, `MONGODB_URI` and `MONGODB_DATABASE` for a disposable environment and pass `-o addopts= API/TEST` after the image name. The fixtures write data. Redirect expectations follow the legacy API.

## 🧭 Choose a test path

| Goal | Start here | What to check |
| --- | --- | --- |
| Inspect the suite without a running API | [Collect tests](#check-collection-without-running-fixtures) | pytest lists test cases without executing fixtures |
| Check a newly created link | [Creation tests](API/TEST/test_create_short_url.py) | Compare the returned link with the submitted URL |
| Investigate a redirect | [Redirect tests](API/TEST/test_redirection_to_original_url.py) | Check for a confirmation page before expecting HTTP 302 |
| Check time limits | [Expiry tests](API/TEST/test_expiration_time.py) | Compare the expiry settings with your local deployment |

Use a disposable API and database for the last three checks. Review the host and database settings before running any fixtures.

## Compatibility

The [current backend](https://github.com/Sunagatov/URL-Shortener/tree/development/backend)
and this test suite have different defaults. Before running tests, point
[`configs.py`](configs.py) at a disposable local deployment. The checked-in
host and database name are for an older deployment.

The [redirect tests](API/TEST/test_redirection_to_original_url.py) expect an
immediate HTTP 302. The [current redirect handler](https://github.com/Sunagatov/URL-Shortener/blob/development/backend/src/main/kotlin/com/zufar/urlshortener/urls/controller/UrlRedirectController.kt)
can return an HTTP 200 confirmation page first. The suite creates links
anonymously, which triggers this check by default. Record the backend revision
and redirect policy when interpreting failures.

## Test areas

- Creating short URLs and rejecting invalid inputs.
- Redirecting to original URLs and handling redirect loops.
- Expiration and short-link uniqueness.
- Positive and negative sign-in/sign-up cases.
- Database assertions and cleanup of created records.

**Stack:** Python · pytest · Requests · PyMongo · PyHamcrest · Allure

## Install

Use Python 3.12 in a virtual environment with the [pinned dependencies](requirements.txt).

```bash
python -m venv .venv
# macOS/Linux:
source .venv/bin/activate
# Windows PowerShell instead: .venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

## Configure

Use a dedicated API and MongoDB test environment: fixtures create accounts and
short links, then delete records during cleanup.

| Setting | Location | Purpose |
| --- | --- | --- |
| `HOST` | `configs.py` | API origin, e.g. `http://localhost:8080`. The [clients](API/FRAMEWORK/api_endpoints) append `/api/v1/…`. |
| `MONGODB_DATABASE` | `configs.py` | Match the backend database name (default `urlshortener`) |
| `MONGODB_COLLECTION_URL` | `configs.py` | URL collection (`url_mappings`) |
| `MONGODB_COLLECTION_USER` | `configs.py` | User collection (`user_details`) |
| `MONGODB_URI` | Environment or local `.env` | MongoDB connection string |

The fixtures load `.env` using python-dotenv and require `MONGODB_URI` during
test collection. The API and database must describe the same test deployment.
Use the MongoDB port published by your [local setup](https://github.com/Sunagatov/URL-Shortener#develop-modules-directly).
The root Compose stack uses port `27017` and the backend-only stack defaults to
`27018`. Keep credentials out of commits.

## Check collection without running fixtures

The [CI check](.github/workflows/environment.yml) installs the dependencies and
collects tests without connecting to a live service. To repeat collection locally
from the repository root in a POSIX shell, run

```sh
MONGODB_URI=mongodb://127.0.0.1:1 PYTHON_DOTENV_DISABLED=1 python -m pytest -o addopts= --collect-only -qq API/TEST
```

## Run

Use your disposable API and database settings for a real test run.

```bash
python -m pytest API/TEST
```

[pytest.ini](pytest.ini) configures Allure output in `allure-results`, two retries
and a five-second retry delay. For a smaller run, pass a test file or use `-k`.

## View results

Install the [Allure CLI](https://allurereport.org/docs/v2/install/)
separately, then serve the existing result directory:

```bash
allure serve allure-results
```

## Structure

- [API/TEST](API/TEST): test cases and data-cleanup fixtures.
- [API/FRAMEWORK](API/FRAMEWORK): endpoint clients, assertions, MongoDB access and tools.
- [API/DATA](API/DATA): positive and negative test inputs.
