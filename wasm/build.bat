@echo off
REM Crunch (CRN) WASM Build Script for Windows
REM Usage: build.bat [dev|prod|clean]

setlocal EnableExtensions EnableDelayedExpansion
set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%" >nul

set "BUILD_MODE=%~1"
if "%BUILD_MODE%"=="" set "BUILD_MODE=prod"

if "%BUILD_MODE%"=="clean" (
    echo Cleaning build directory...
    if exist build rmdir /s /q build
    echo Clean complete.
    popd >nul
    exit /b 0
)

where emcc >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Emscripten is not activated.
    echo Please run: call third_party\emsdk\emsdk_env.bat
    popd >nul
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

set "SOURCE_LIST=build\crunch_sources.rsp"
> "%SOURCE_LIST%" echo ../emscripten/crunch_lib.cpp
for %%F in (
    crn_arealist.cpp
    crn_assert.cpp
    crn_checksum.cpp
    crn_colorized_console.cpp
    crn_command_line_params.cpp
    crn_comp.cpp
    crn_console.cpp
    crn_core.cpp
    crn_data_stream.cpp
    crn_mipmapped_texture.cpp
    crn_dxt1.cpp
    crn_dxt5a.cpp
    crn_dxt.cpp
    crn_dxt_endpoint_refiner.cpp
    crn_dxt_fast.cpp
    crn_dxt_hc_common.cpp
    crn_dxt_hc.cpp
    crn_dxt_image.cpp
    crn_dynamic_string.cpp
    crn_file_utils.cpp
    crn_find_files.cpp
    crn_hash.cpp
    crn_hash_map.cpp
    crn_huffman_codes.cpp
    crn_image_utils.cpp
    crnlib.cpp
    crn_math.cpp
    crn_mem.cpp
    crn_pixel_format.cpp
    crn_platform.cpp
    crn_prefix_coding.cpp
    crn_qdxt1.cpp
    crn_qdxt5.cpp
    crn_rand.cpp
    crn_resample_filters.cpp
    crn_resampler.cpp
    crn_ryg_dxt.cpp
    crn_sparse_bit_array.cpp
    crn_stb_image.cpp
    crn_strutils.cpp
    crn_symbol_codec.cpp
    crn_texture_file_types.cpp
    crn_threaded_resampler.cpp
    crn_timer.cpp
    crn_utils.cpp
    crn_value.cpp
    crn_vector.cpp
    crn_zeng.cpp
    crn_texture_comp.cpp
    crn_texture_conversion.cpp
    crn_dds_comp.cpp
    crn_lzma_codec.cpp
    crn_ktx_texture.cpp
    crn_etc.cpp
    crn_rg_etc1.cpp
    crn_miniz.cpp
    crn_jpge.cpp
    crn_jpgd.cpp
    lzma_7zBuf2.cpp
    lzma_7zBuf.cpp
    lzma_7zCrc.cpp
    lzma_7zFile.cpp
    lzma_7zStream.cpp
    lzma_Alloc.cpp
    lzma_Bcj2.cpp
    lzma_Bra86.cpp
    lzma_Bra.cpp
    lzma_BraIA64.cpp
    lzma_LzFind.cpp
    lzma_LzmaDec.cpp
    lzma_LzmaEnc.cpp
    lzma_LzmaLib.cpp
) do (
    >> "%SOURCE_LIST%" echo ../crnlib/%%F
)

echo Compiling Crunch WASM module...
emcc @"%SOURCE_LIST%" ^
    -I..\inc ^
    -I..\crnlib ^
    -DPLATFORM_NACL ^
    -DCRNLIB_ANSI_CPLUSPLUS=1 ^
    -D_7ZIP_ST=1 ^
    -std=gnu++03 ^
    %OPT_FLAGS% ^
    -s WASM=1 ^
    -s ALLOW_MEMORY_GROWTH=1 ^
    -s MODULARIZE=1 ^
    -s EXPORT_ES6=1 ^
    -s EXPORT_NAME=createCrunchModule ^
    -s EXPORTED_FUNCTIONS="[\"_malloc\",\"_free\",\"_crn_get_width\",\"_crn_get_height\",\"_crn_get_levels\",\"_crn_get_dxt_format\",\"_crn_get_bytes_per_block\",\"_crn_get_uncompressed_size\",\"_crn_decompress\",\"_crn_encode_rgba\",\"_crn_free_data\"]" ^
    -s EXPORTED_RUNTIME_METHODS="[\"HEAPU8\"]" ^
    -s ENVIRONMENT="web,worker" ^
    -o build\crunch.js

if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Build failed.
    popd >nul
    exit /b %ERRORLEVEL%
)

echo Build complete!
echo Generated:
echo   - build\crunch.js
echo   - build\crunch.wasm

popd >nul
endlocal
exit /b 0
