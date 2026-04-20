# Windows x64 Runnable Release

This directory contains a directly runnable patched build for `QuantumNous/new-api` on Windows x64.

Included files:

- `new-api-patched.exe`: patched executable with the real `web/dist` already embedded
- `start.cmd`: start on the default port
- `start-3001.cmd`: start on port `3001`
- `SOURCE.txt`: build source and verification notes

Usage:

1. Open this directory in Windows Explorer or a terminal.
2. Double-click `start.cmd` or `start-3001.cmd`.
3. Open the web console in your browser.

Default URLs:

- `http://127.0.0.1:3000`
- `http://127.0.0.1:3001` when using `start-3001.cmd`

Notes:

- The executable already contains the frontend, so no separate `web/dist` is required.
- On first run, the app will create its SQLite database in the same working directory.
- This package is intended for Windows x64.
