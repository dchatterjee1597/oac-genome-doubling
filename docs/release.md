# Release checks and Pages handoff

## Local verification

Work in a disposable copy of the reviewed distribution. The R demonstration refreshes its own results. Keep existing analytical runs separate. Only the synthetic fixtures, the finished site and public files are needed. See the [reproduction guide](../REPRODUCIBILITY.md) for the R and Python tests.

Use Python 3.12, Git, R with the standard packages, Node 24, Playwright 1.62.1 and Chrome. Install the Python dependencies from requirements-private.txt. Install Playwright in a separate tools directory with `npm install --prefix <tools> --ignore-scripts playwright@1.62.1` and set NODE_PATH to its node_modules directory. Set OAC_CHROME to the browser executable. The release verifier needs only Python and Git.

```sh
python -B publication/release.py
python -B tests/test_release.py
Rscript --vanilla scripts/demo.R
Rscript --vanilla tests/run.R
python -B tests/test_private.py
node publication/test-site.cjs
python -B publication/release.py
```

The [checks workflow](../.github/workflows/checks.yml) uses read-only repository permissions on Ubuntu 24.04. It uses the runner's Chrome and distribution R packages, so their versions can vary. It runs on pushes, pull requests and manual requests. It does not need the human research data, private publication tools or any research credentials.

The [manifest](../publication/release.json) records SHA-256 for every reviewed file except itself. The verifier checks Git-visible paths, byte equality, local documentation links and the six allowed site files, including ignored extras on disk. Do not treat a hash as permission to share. Review diffs to the manifest and verifier independently. For an intentional update, review the affected files and update their digest entries only after review. Never auto-accept drift in CI.

## Publication boundary

1. Obtain clearance for the exact materials and explicit authorisation to publish. Review the [credits](../CONTRIBUTIONS.md), [data boundaries](../DATA_AVAILABILITY.md) and [rights notice](../LICENSE). Start with a clean copy of the approved distribution alone. Inspect the staged file list before the first commit.
2. After a repository and address have been authorised, update README browser links to the real project address, retaining the slide fragments. Review and recheck that change. GitHub's file viewer shows HTML source. Keep the PDF links relative.
3. Select GitHub Actions as the Pages source. Protect main and the github-pages environment. Restrict deployment to main and configure reviewer approval where available. See [GitHub's Pages workflow guide](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).
4. The [Pages workflow](../.github/workflows/pages.yml) has only a manual trigger. Leave APPROVED_PAGES_SHA unset until release is expressly authorised. For an approved release set the repository variable to the complete reviewed main SHA, choose main and enter that same SHA when starting the workflow. A mismatch skips the release. Verify the deploy job actually ran. Clear the variable after use.
5. Only site/ is packaged. Check the project URL, slide 27 deep link, both PDF downloads, synthetic explorers and mobile reading mode on the hosted version. Compare hosted PDF hashes to the approved manifest. If needed, disable Pages and review the last known good revision before a new release. Taking down Pages alone does not remove files from a public repository.
