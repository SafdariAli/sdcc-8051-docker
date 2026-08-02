#!/bin/bash
# ============================================================
# Script: build-sdcc-local.sh
# Description: Build SDCC Docker image locally on Linux
# Usage: ./build-sdcc-local.sh
#        ./build-sdcc-local.sh --SDCCVersion "20260715-16701" --AlpineVersion "3.24.1"
# ============================================================
# Default values
SDCC_VERSION="20260715-16701"
ALPINE_VERSION="3.24.1"
# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --SDCCVersion)
            SDCC_VERSION="$2"
            shift 2
            ;;
        --AlpineVersion)
            ALPINE_VERSION="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "  --SDCCVersion VERSION    SDCC Snapshot Version (default: 20260715-16701)"
            echo "  --AlpineVersion VERSION  Alpine Version (default: 3.24.1)"
            echo "  -h, --help               Show this help"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use -h or --help for usage"
            exit 1
            ;;
    esac
done
# Configuration
IMAGE_NAME="safdariali/sdcc-8051"
FULL_TAG="${SDCC_VERSION}-alpine-${ALPINE_VERSION}"
# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
WHITE='\033[0;37m'
NC='\033[0m' # No Color
echo "========================================"
echo -e "${CYAN}SDCC Docker Image Builder${NC}"
echo "========================================"
echo ""
# Check Docker
echo -e "${YELLOW}Checking Docker installation...${NC}"
if command -v docker &> /dev/null; then
    dockerVersion=$(docker --version)
    echo -e "${GREEN}Docker found: $dockerVersion${NC}"
else
    echo -e "${RED}Docker is not installed or not in PATH!${NC}"
    echo "Please install Docker from: https://docs.docker.com/engine/install/"
    exit 1
fi
# Build info
echo ""
echo -e "${YELLOW}Build Configuration:${NC}"
echo "  SDCC Version: $SDCC_VERSION"
echo "  Alpine Version: $ALPINE_VERSION"
echo "  Full Tag: $FULL_TAG"
echo ""
# Check Dockerfile
echo -e "${YELLOW}Checking Dockerfile...${NC}"
if [ ! -f "Dockerfile" ]; then
    echo -e "${RED}Dockerfile not found!${NC}"
    exit 1
fi
echo -e "${GREEN}Dockerfile found${NC}"
# Build
echo ""
echo -e "${YELLOW}Building Docker image...${NC}"
echo -e "${YELLOW}This may take 15-20 minutes...${NC}"
echo ""
docker build \
    --build-arg SDCC_SNAPSHOT="$SDCC_VERSION" \
    --build-arg ALPINE_VERSION="$ALPINE_VERSION" \
    -t ${IMAGE_NAME}:"$FULL_TAG" \
    -t ${IMAGE_NAME}:latest \
    .
if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}Build completed successfully!${NC}"
    
    # Test
    echo ""
    echo -e "${YELLOW}Testing the image...${NC}"
    
    echo -e "${YELLOW}  Testing SDCC...${NC}"
    docker run --rm ${IMAGE_NAME}:"$FULL_TAG" sdcc --version
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}  SDCC test passed${NC}"
    else
        echo -e "${RED}  SDCC test failed${NC}"
    fi
    
    # Final info
    echo ""
    echo "========================================"
    echo -e "${GREEN}Image built successfully!${NC}"
    echo ""
    echo -e "${YELLOW}Tags:${NC}"
    echo "  ${IMAGE_NAME}:${FULL_TAG}"
    echo "  ${IMAGE_NAME}:latest"
    echo ""
    echo -e "${YELLOW}To run:${NC}"
    echo "  docker run --rm ${IMAGE_NAME}:latest sdcc --version"
    echo "========================================"
    
else
    echo ""
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi
