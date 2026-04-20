# Linux x64 Runnable Release

This directory contains a directly runnable patched build for `QuantumNous/new-api` on Linux x64.

Included files:

- `new-api-patched`: patched Linux executable with the real `web/dist` already embedded
- `start.sh`: start on the default port
- `start-3001.sh`: start on port `3001`
- `SOURCE.txt`: build source and verification notes

Usage:

1. Open a terminal in this directory.
2. Run `chmod +x ./new-api-patched ./start.sh ./start-3001.sh`
3. Run `./start.sh` or `./start-3001.sh`

Default URLs:

- `http://127.0.0.1:3000`
- `http://127.0.0.1:3001` when using `start-3001.sh`

Notes:

- The executable already contains the frontend, so no separate `web/dist` is required.
- On first run, the app will create its SQLite database in the same working directory.
- This package is intended for Linux x64.
