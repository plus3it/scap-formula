# Agent Instructions

Before starting any task in this repository:

1. Run `make agents/sync`. It writes the shared Plus3 IT instructions for this repository's tardigrade-ci version to `.agents/plus3it/AGENTS.md`.
2. Read `.agents/plus3it/AGENTS.md` and follow it together with this file. If the sync fails, tell the user, and don't guess the conventions.

These rules always apply, even without the shared instructions:

- Don't push, open pull requests, publish releases, or apply infrastructure changes unless the user asks. List those steps for a person in your final report.
- Don't edit files under `.agents/plus3it/`; they are generated and overwritten by the sync.

@.agents/plus3it/AGENTS.md


## Repository-specific

### Purpose

This formula runs SCAP compliance scans with one of two drivers, `oscap` (OpenSCAP) or `scc` (SCAP Compliance Checker). The `scap:driver` grain or the `scap:lookup:driver` pillar selects the driver, and the grain wins. `scap` installs the driver, `scap.content` syncs the bundled guides to the minion (on Red Hat family systems, only that OS's `openscap/ssg-<product>-*` files unless the `scap:lookup:content:include_pat` pillar says otherwise), and `scap.scan` installs the driver, syncs the content, and runs the scan. The driver states are `scap.oscap`, `scap.oscap.scan`, `scap.scc`, and `scap.scc.scan`. `oscap` runs on Linux only and picks a datastream for RHEL, CentOS (Stream), AlmaLinux, Oracle Linux, Rocky Linux, and Amazon Linux 2023. `scc` runs on Windows and Red Hat family systems.

### Formula-specific files

- `scap/content/guides/openscap/`: generated ComplianceAsCode (SCAP Security Guide) content (`ssg-*.xml`) and the `build-content.log` of the last build. `LICENSE` in this directory is not generated.
- `scap/content/guides/disa/`: DISA STIG content (`stig-*.xml`) for Linux and Windows. No script in this repository builds it.
- `.github/workflows/dependabot_hack.yml`: never runs. Its `uses: ComplianceAsCode/content@v<version>` line lets Dependabot track ComplianceAsCode/content releases, and it pins the content version that gets built.
- `scripts/build_in_docker.sh`: reads the version from `dependabot_hack.yml`, builds the `scripts/Dockerfile` image with `SSG_VER`, and copies `/tmp/dist/` from the container into `scap/content/guides/openscap/`. It copies over existing files and does not delete files for products that are no longer built. Run it from the repository root, because it uses `.` as the build context.
- `scripts/Dockerfile`: Ubuntu build image with the ComplianceAsCode build tools. It runs `build_ssg_content.sh` during `docker build`. The `/scripts` Dependabot entry ignores major and minor updates of its `ubuntu` base image.
- `scripts/build_ssg_content.sh`: clones ComplianceAsCode/content, checks out `SSG_VER`, applies the Rocky Linux derivative patch, and copies RHEL controls and the `C2S` and `stig` profiles to the other targets when they are missing. Then it builds the product list at the top of the script with `cmake` and `ninja`. Change that list to add or remove products.
- `.mergify.yml`: approves all Dependabot pull requests but does not merge those whose title contains `ComplianceAsCode/content`. Those pull requests need the content rebuilt with `make content` and committed on the same branch before a person merges them.

### Deviations from the salt-formula profile

- The `Makefile` default goal is `content`, so a bare `make` builds the SCAP content in Docker. The `Makefile` also sets `SHELL := bash` and `.SHELLFLAGS := -eu -o pipefail -c`.
- Do not hand-edit the generated `ssg-*.xml` files or `build-content.log` in `scap/content/guides/openscap/`. Change `scripts/build_ssg_content.sh` or the version in `dependabot_hack.yml`, then rebuild with `make content` (needs Docker) and commit the output.
- `test.yml` runs only `scap.scan`. The test pillar picks the driver: `tests/pillar/test-oscap` (Linux) and `tests/pillar/test-scc` (Linux and Windows). Linux jobs run on EL 8 and 9, and Windows jobs on Windows Server 2019 and 2022.
