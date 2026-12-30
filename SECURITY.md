<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Security Policy

## Supported versions

Only the newest `0.0.x` release gets fixes.

## Reporting a vulnerability

Report it privately through
[GitHub Security Advisories](https://github.com/sebastienrousseau/SwiftCoreWave/security/advisories/new),
or by email to [security@sebastienrousseau.com](mailto:security@sebastienrousseau.com).
Include the version, the impact and the steps to reproduce it. Do not open a
public issue.

This project is maintained by one person, as time allows, so no response time
is promised. A confirmed vulnerability is fixed in a new release, whose notes
say so.

## What counts

SwiftCoreWave is a library that reads audio and prepares waveforms. Input that makes it crash, hang or read
outside its memory is a vulnerability wherever that input may come from someone
else: the WAV parser, the header validator, the decimator and the level meter. Decoding of compressed formats is done by the operating system.
