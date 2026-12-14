# URL Shortener QA

Python API tests for URL shortening, redirects, expiration, authentication and MongoDB persistence.

<p>
  <a href="https://buymeacoffee.com/lucky_1uck">
    <img src="https://img.shields.io/badge/Support_the_project-FFDD00?style=for-the-badge&amp;logo=buymeacoffee&amp;logoColor=black" alt="Support the project" width="260" height="40">
  </a>
</p>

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
