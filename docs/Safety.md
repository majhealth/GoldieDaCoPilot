# Security and testing
The install ZIP contains only a TOC and Lua source. The addon stores settings, route traces, local loot and run records in per-character WoW saved variables. It can read locally available tracker data. It does not require a sign-in. Do not share saved data in issue reports.

Check the release SHA-256 against the downloaded file. A matching checksum verifies the file matches the published build. It cannot establish that software is bug-free.

The Python test harness in the repository uses Lupa with Lua 5.1 support. Run `python tests/check.py` from the repository root. Checks cover route phases, simulated alerts, item permissions, pack deficits, entry windows, simulated sales, and protections. A simulation does not replace live combat testing.

Use a minimal reproducible report. For sensitive issues, contact the maintainer privately rather than publishing personal data.
