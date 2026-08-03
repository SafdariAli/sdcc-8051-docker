# SDCC Toolchain for Intel 8051 (MCS-51) on Alpine Linux

[![Docker Pulls](https://img.shields.io/docker/pulls/safdariali/sdcc-8051)](https://hub.docker.com/r/safdariali/sdcc-8051)
[![Docker Image Size](https://img.shields.io/docker/image-size/safdariali/sdcc-8051/latest)](https://hub.docker.com/r/safdariali/sdcc-8051)
[![License](https://img.shields.io/badge/license-MIT%20AND%20GPL-blue)](https://github.com/SafdariAli/sdcc-8051-docker/blob/main/LICENSE)

Lightweight Docker image providing the **SDCC (Small Device C Compiler)** toolchain optimized for **Intel MCS-51 (8051)** development on Alpine Linux.

## 📋 Table of Contents

- [Features](#-features)
- [Quick Start](#-quick-start)
- [Usage Examples](#-usage-examples)
- [Version Tags](#-version-tags)
- [GitHub Actions Integration](#-github-actions-integration)
- [Building from Source](#-building-from-source)
- [License](#-license)
- [Support](#-support)

## ✨ Features

- **Optimized for 8051**: Pre-configured for Intel MCS-51 compatible microcontrollers (CH55x, AT89, and others)
- **Extremely Lightweight**: Based on Alpine Linux, final image is only ~87 MB (~22 MB compressed)
- **CI/CD Ready**: Perfect for GitHub Actions and other automation pipelines
- **Self-Contained**: Includes `sdcc` and standard 8051 libraries pre-installed
- **Automatic Updates**: Daily builds with the latest SDCC snapshots

## 🚀 Quick Start

### Pull the image

```bash
docker pull safdariali/sdcc-8051:latest
```
### Check SDCC version

```bash
docker run --rm safdariali/sdcc-8051:latest sdcc --version
```

## 📖 Usage Examples
### 1. Compile a single C file
Mount your current directory to `/src` inside the container:

```bash
docker run --rm -v "$(pwd):/src" -w /src safdariali/sdcc-8051:latest sdcc -mmcs51 your_file.c
```

### 2. Compile for CH559L with specific start addresses

```bash
docker run --rm -v "$(pwd):/src" -w /src safdariali/sdcc-8051:latest sdcc -mmcs51 --code-loc 0x0000 --data-loc 0x0000 your_file.c
```

### 3. Convert IHX to HEX

```bash 
docker run --rm -v "$(pwd):/src" -w /src safdariali/sdcc-8051:latest packihx your_file.ihx > your_file.hex
```
### 4. Convert IHX to BIN

```bash
docker run --rm -v "$(pwd):/src" -w /src safdariali/sdcc-8051:latest sdobjcopy -I ihex -O binary your_file.ihx your_file.bin
```
### 5. Interactive shell for debugging

```bash
docker run --rm -it -v "$(pwd):/src" -w /src safdariali/sdcc-8051:latest /bin/sh
```

## 🏷️ Version Tags

| Tag                                    | Description                                      | Example                                                       |
|:---------------------------------------|:-------------------------------------------------|:--------------------------------------------------------------|
| `latest`                               | Latest stable build                              | `safdariali/sdcc-8051:latest`                                 |
| `YYYYMMDD-XXXXX-alpine-X.Y.Z`          | Full version with SDCC snapshot and Alpine version | `safdariali/sdcc-8051:20260715-16701-alpine-3.24.1`          |

**Note:** The full version tag is automatically generated and includes both SDCC snapshot and Alpine versions for precise tracking.

## 🔧 GitHub Actions Integration

### Use this image directly in your GitHub Actions workflow:

```yaml
name: Build with SDCC

on:
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    
    container:
      image: safdariali/sdcc-8051:latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Show SDCC version
        run: sdcc --version
      
      - name: Compile firmware
        run: |
          sdcc -mmcs51 -c main.c
          sdcc -mmcs51 main.rel
      
      - name: Convert to HEX
        run: packihx main.ihx > main.hex
      
      - name: Upload firmware
        uses: actions/upload-artifact@v4
        with:
          name: firmware
          path: |
            main.hex
            main.bin
```

## 🏗️ Building from Source

### Prerequisites
- Docker installed on your system

- Git (optional, for cloning)

### Clone the repository

```bash
git clone https://github.com/SafdariAli/sdcc-8051-docker.git
cd sdcc-8051-docker
```

### Build with custom versions
#### Build SDCC Docker image locally on Windows
```bash
.\build-sdcc-local.ps1 -SDCCVersion "20260715-16701" -AlpineVersion "3.24.1"
```

#### Build SDCC Docker image locally on Linux
```bash
./build-sdcc-local.sh --SDCCVersion "20260715-16701" --AlpineVersion "3.24.1"
```

### Run tests

```bash
docker run --rm safdariali/sdcc-8051:latest sdcc --version
docker run --rm safdariali/sdcc-8051:latest packihx
docker run --rm safdariali/sdcc-8051:latest sdobjcopy --help
```

## 📄 License

This repository contains two distinct parts with different licenses:

1. Packaging (Dockerfile, scripts, and documentation): Licensed under the MIT License.

2. SDCC Compiler and its runtime libraries: Licensed under the GNU General Public License (GPLv2/GPLv3).

For full details, please refer to the LICENSE file and the official SDCC project.

## 🤝 Support
- Maintainer: Mohammad Ali Safdari

- Email: m.ali.safdari [at] gmail [dot] com

- GitHub: SafdariAli

- Docker Hub: safdariali

- Issues: Feature requests and bug reports welcome via GitHub Issues

## 🌟 Show Your Support
If you find this image useful, please:

- ⭐ Star the GitHub repository

- 🐳 Pull the Docker image

- 📢 Share it with your team and friends

Happy Coding with SDCC! 🚀
