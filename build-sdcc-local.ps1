# ============================================================
# Script: build-sdcc-local.ps1
# Description: Build SDCC Docker image locally on Windows
# Usage: .\build-sdcc-local.ps1
#        .\build-sdcc-local.ps1 -SDCCVersion "20260715-16701" -AlpineVersion "3.24.1"
# ============================================================

param(
    [string]$SDCCVersion = "20260715-16701",
    [string]$AlpineVersion = "3.24.1"
)

# Configuration
$IMAGE_NAME = "safdariali/sdcc-8051"
$FULL_TAG = "${SDCCVersion}-alpine-${AlpineVersion}"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SDCC Docker Image Builder" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check Docker
Write-Host "Checking Docker installation..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Docker not found"
    }
    Write-Host "Docker found: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "Docker is not installed or not in PATH!" -ForegroundColor Red
    exit 1
}

# Build info
Write-Host ""
Write-Host "Build Configuration:" -ForegroundColor Yellow
Write-Host "  SDCC Version: $SDCCVersion" -ForegroundColor White
Write-Host "  Alpine Version: $AlpineVersion" -ForegroundColor White
Write-Host "  Full Tag: $FULL_TAG" -ForegroundColor White
Write-Host ""

# Check Dockerfile
Write-Host "Checking Dockerfile..." -ForegroundColor Yellow
if (!(Test-Path "Dockerfile")) {
    Write-Host "Dockerfile not found!" -ForegroundColor Red
    exit 1
}
Write-Host "Dockerfile found" -ForegroundColor Green

# Build
Write-Host ""
Write-Host "Building Docker image..." -ForegroundColor Yellow
Write-Host "This may take 15-20 minutes..." -ForegroundColor Yellow
Write-Host ""

docker build `
    --build-arg SDCC_SNAPSHOT="$SDCCVersion" `
    --build-arg ALPINE_VERSION="$AlpineVersion" `
    -t ${IMAGE_NAME}:"$FULL_TAG" `
    -t ${IMAGE_NAME}:latest `
    .

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Build completed successfully!" -ForegroundColor Green
    
    # Test
    Write-Host ""
    Write-Host "Testing the image..." -ForegroundColor Yellow
    
    Write-Host "  Testing SDCC..." -ForegroundColor Yellow
    docker run --rm ${IMAGE_NAME}:"$FULL_TAG" sdcc --version
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  SDCC test passed" -ForegroundColor Green
    } else {
        Write-Host "  SDCC test failed" -ForegroundColor Red
    }
    
    # Final info
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Image built successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Tags:" -ForegroundColor Yellow
    Write-Host "  $IMAGE_NAME`:$FULL_TAG" -ForegroundColor White
    Write-Host "  $IMAGE_NAME`:latest" -ForegroundColor White
    Write-Host ""
    Write-Host "To run:" -ForegroundColor Yellow
    Write-Host "  docker run --rm $IMAGE_NAME`:latest sdcc --version" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
    
} else {
    Write-Host ""
    Write-Host "Build failed!" -ForegroundColor Red
    exit 1
}