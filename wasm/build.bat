@echo off
REM Crunch (CRN) WASM Build Script for Windows
REM Usage: build.bat [dev|prod|clean]

setlocal EnableExtensions

set "BUILD_MODE=%~1"
if "%BUILD_MODE%"=="" set "BUILD_MODE=prod"

if "%BUILD_MODE%"=="clean" (
    echo Cleaning build directory...
    if exist build rmdir /s /q build
    echo Clean complete.
    exit /b 0
)

where emcc >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Emscripten is not activated.
    echo Please run: call third_party\emsdk\emsdk_env.bat
    exit /b 1
)

if "%BUILD_MODE%"=="dev" (
    echo Building Crunch WASM ^(DEVELOPMENT^)...
    set "OPT_FLAGS=-O0 -g4 -s ASSERTIONS=1 -s SAFE_HEAP=1"
) else (
    echo Building Crunch WASM ^(PRODUCTION^)...
    set "OPT_FLAGS=-O3 -flto"
)

if not exist build mkdir build

echo Compiling Crunch WASM module...
emcc ..\emscripten\crunch_lib.cpp ^
    -I..\inc ^
    -DPLATFORM_NACL ^
    %OPT_FLAGS% ^
    -s WASM=1 ^
    -s ALLOW_MEMORY_GROWTH=1 ^
    -s MODULARIZE=1 ^
    -s EXPORT_ES6=1 ^
    -s EXPORT_NAME=createCrunchModule ^
    -s EXPORTED_FUNCTIONS="[\"_malloc\",\"_free\",\"_crn_get_width\",\"_crn_get_height\",\"_crn_get_levels\",\"_crn_get_dxt_format\",\"_crn_get_bytes_per_block\",\"_crn_get_uncompressed_size\",\"_crn_decompress\"]" ^
    -s EXPORTED_RUNTIME_METHODS="[\"HEAPU8\"]" ^
    -s ENVIRONMENT="web,worker" ^
    -o build\crunch.js

if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Build failed.
    exit /b %ERRORLEVEL%
)

echo Build complete!
echo Generated:
echo   - build\crunch.js
echo   - build\crunch.wasm

endlocal
exit /b 0
