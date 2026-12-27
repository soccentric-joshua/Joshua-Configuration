# Joshua-Configuration

## Overview

On-device configuration service: a C++17 engine library and the `webconfigd` daemon with a vanilla JavaScript web UI. It runs on Joshua embedded Linux devices and builds inside Docker.

## How it fits

![How Joshua-Configuration fits in](docs/diagrams/system.drawio.svg)

meta-joshua builds it into the device image. No runtime connection to another Joshua repository was confirmed in its code.

## Getting started

See [Getting started](docs/getting-started.md).

More detail: [Overview](docs/overview.md).

## License

Dual licensed: AGPL-3.0-only (see [LICENSE](LICENSE)), or a production license for closed-source products (contact info@soccentric.com). Third-party code keeps its own license.
