# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
# Renders .github/demo.gif: `make demo`. It shows the README's Quick Start in
# the package that `make install-check` creates and builds, with real output.
Output .github/demo.gif
Set Shell "bash"
Set FontSize 18
Set Width 1200
Set Height 760
Set Padding 24
Set Theme "GitHub Dark"

Hide
Type "cd .build/install-check/latest/app && clear"
Enter
Show
Type "cat Sources/App/main.swift"
Enter
Sleep 4s
Type "swift run --skip-build App"
Enter
Sleep 7s
