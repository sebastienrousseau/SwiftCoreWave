<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Contributing

1. Open an issue before a change to the public API.
2. Fork, and branch from `main`.
3. Keep the library free of renderers and new packages, and its results the
   same on every platform. Add a test that fails without your change.
4. Run `make check` ([DEVELOPMENT.md](DEVELOPMENT.md) says what it needs). On
   Linux, `swift test` and `make hygiene` are enough; CI runs the rest.
5. Sign off your commits (`git commit -s`) and open a pull request.

By contributing you agree that your work is licensed under Apache-2.0 or MIT,
at the user's option. The [code of conduct](CODE_OF_CONDUCT.md) applies.
