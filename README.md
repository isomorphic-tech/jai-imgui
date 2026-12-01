# jai-imgui

Jai bindings for the docking branch of [Dear ImGui](https://github.com/ocornut/imgui/tree/docking). We are currently at tag `v1.93.1-docking`, with [Dear ImGui Test Engine](https://github.com/ocornut/imgui_test_engine) at commit `d701d63`.

These bindings are generated using Bindings Generator, except for very few basic things (e.g. Vec2) where we use Jai types instead, which can be seen in `module.jai`.

Bindings have the following done:

- Dear ImGui is built as static and dynamic library from source (`jai generate.jai - -compile`) and bindings are generated
- Official SDL3 GPU backend is built as a static library from source (`jai generate.jai - -backend_sdl3_gpu3`) and bindings are generated.
- Official FreeType support is added as a static library compiled from source (`jai generate.jai - -freetype`) against the FreeType 2.15.0 headers in `src/include/freetype-2.15.0`, and bindings are generated.
- Dear ImGui is built using `#define IMGUI_USE_WCHAR32`, which converts `ImWchar` from 16->32 bits and allows you to use any unicode characters above 0xFFFF (e.g., many emojis).
- `ImGui` prefix removed (e.g., `ImGuiStyle` becomes `Style`)
- `imgui_internal.h` is bound too (`jai generate.jai - -internal`), loaded with `#import "Imgui"(INTERNAL = true)`.
- Dear ImGui Test Engine is built with ImGui into its own library (`jai generate.jai - -test_engine`), loaded with `#import "Imgui"(TEST_ENGINE = true)`.
- Inline functions have no library symbol, so `generate.jai` lists them and the useful ones are ported by hand in `inline.jai` and `test_engine.jai`, with their C++ names and the C++ object first (e.g. `PathLineTo(draw_list, pos)`). `imgui_internal.h`'s inline functions aren't ported.

Bindings for official ImGui backends can be found in the `backends` folder, and FreeType in the `misc/freetype` folder.

The SDL3 headers we are using to build the SDL3 backend are `SDL v3.2.14`. You can find SDL3 bindings for jai [here](github.com/overlord-systems/jai-sdl3).

## Usage

Check out `tests/test.jai` for a complete working example that uses the `sdl3_gpu3` backend and FreeType. Compile using `jai tests/test.jai` and then run with `./tests/test.exe`.

`tests/test_engine.jai` runs a test headless: it clicks a button, checks the click count, writes JUnit XML and exits with 1 on failure. Compile using `jai tests/test_engine.jai` and run from `tests/`.

FreeType is off by default. To use it, put [jai-freetype](https://github.com/isomorphic-tech/jai-freetype) in `tests/modules/Freetype` and set `USE_FREETYPE :: true` in `tests/test.jai`.

The Dear ImGui bindings are available for Windows x64, MacOS x64/ARM64, and Linux x64.

Backend support:

- `sdl3_gpu3`: Windows x64, MacOS x64/ARM64, and Linux x64

PRs welcome to add support for more platforms and backends!

## Updating Bindings

Note: If you want to compile with `- -compile`, or generate a backend, [Clang](https://llvm.org) must be installed and in your path.
Note: Steps 1 to 3 are only if you want to update the Dear ImGui version.

1. Clone this repo, then delete the `src/imgui` folder
2. Clone Dear ImGui into `src/`
3. Checkout to the `docking` branch or any branch/commit you want
4. Run `jai generate.jai` to generate new bindings. If you want to rebuild binaries as well, do `jai generate.jai - -compile`.
5. Regenerate bindings using `jai generate.jai - -backend_sdl3_gpu3`. You must run once per backend.
   1. If you want to update SDL3 headers, replace the `src/SDL3` folder with the new `include` folder from the [SDL3 repo](https://github.com/libsdl-org/SDL).
6. Regenerate FreeType bindings using `jai generate.jai - -freetype`.
7. Regenerate the internal bindings using `jai generate.jai - -internal`, and the test engine with `jai generate.jai - -test_engine`.
8. Add `-checks` to any of these to have the bindings assert every struct's size and offsets match clang's, then compile something that imports them. Regenerate without it before committing.

### MacOS Note

When generating MacOS bindings, for some reason the generator can't find the library name for procedures and so almost nothing gets generated.

To make it work, we make the generator output bindings with the library name as '__UnknownLib', and then
we read the file, replace `#foreign __UnknownLib` with `#foreign imgui_sdl3_gpu3`, and `#elsewhere __UnknownLib` with `#elsewhere imgui_sdl3_gpu3`.

Its a dirty hack, but it works :) The test engine's bindings get the same treatment.

## Backends

We support using `generate.jai` to generate static libraries of ImGui backends. These generated libraries include *only* the backend code.

Since backend libraries do *not* include the main ImGui library, to use them your program must link to both the main Dear ImGui library and then, if you want to use a backend, to also link to the backend(s) of choice. Each backend has its own bindings file.

Currently the only supported backend is SDL3+SDL_GPU3, but it should be relatively easy to add more (check the `compile_and_generate_bindings_backend_sdl3_gpu3` procedure in `generate.jai` to see how its done and how you might do more).

To compile a backend and then generate ImGui bindings and backend bindings: `jai generate.jai - -backend_sdl3_gpu3`.

Supported backends:

- `sdl3_gpu3`

## Test Engine

Dear ImGui Test Engine has its own license, in `src/imgui_test_engine/LICENSE.txt`. It's free for individuals, open source projects, and companies under US$2M turnover, and paid otherwise.

The engine runs each test as a coroutine. `test_engine_coroutines()` gives the engine coroutines made of threads, one per test, so tests are plain Jai procedures. Test and GUI functions are called from C, so they start with `push_context test_engine_context().*`.

## Credits

The generator `generate.jai` is based on the ImGui module shipped with the jai compiler version `beta 0.2.012`, built 11 May 2025.
