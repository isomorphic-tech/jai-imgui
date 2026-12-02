# jai-imgui

Jai bindings for the docking branch of [Dear ImGui](https://github.com/ocornut/imgui/tree/docking). We are currently at tag `v1.93.1-docking`, with [Dear ImGui Test Engine](https://github.com/ocornut/imgui_test_engine) at commit `d701d63`.

These bindings are generated using Bindings Generator, except for very few basic things (e.g. Vec2) where we use Jai types instead, which can be seen in `module.jai`.

Bindings have the following done:

- `jai generate.jai` builds every library from source and generates every binding below, each step in its own child process.
- Dear ImGui is built as static and dynamic library.
- Official SDL3 GPU backend is built as a static library.
- Official FreeType support is added as a static library compiled against the FreeType 2.15.0 headers in `src/include/freetype-2.15.0`.
- Dear ImGui is built using `#define IMGUI_USE_WCHAR32`, which converts `ImWchar` from 16->32 bits and allows you to use any unicode characters above 0xFFFF (e.g., many emojis).
- `ImGui` prefix removed (e.g., `ImGuiStyle` becomes `Style`)
- `imgui_internal.h` is bound too, loaded with `#import "Imgui"()(LOAD_INTERNAL_API = true)`, a program parameter the main program sets once.
- Dear ImGui Test Engine is built with ImGui into its own library, loaded with `#import "Imgui"()(LOAD_TEST_ENGINE = true)`.
- Inline functions have no library symbol, so `generate.jai` lists them and the useful ones are ported by hand in `inline.jai` and `test_engine.jai`, with their C++ names and the C++ object first (e.g. `PathLineTo(draw_list, pos)`). `imgui_internal.h`'s inline functions aren't ported.

Bindings for official ImGui backends can be found in the `backends` folder, and FreeType in the `misc/freetype` folder.

The SDL3 headers we are using to build the SDL3 backend are `SDL v3.2.14`. You can find SDL3 bindings for jai [here](github.com/overlord-systems/jai-sdl3).

## Usage

Check out `examples/test.jai` for a complete working example that uses the `sdl3_gpu3` backend and FreeType. Compile using `jai examples/test.jai` and then run with `./examples/test.exe`.

`examples/test_engine.jai` runs a test headless: it clicks a button, checks the click count, writes JUnit XML and exits with 1 on failure. Compile using `jai examples/test_engine.jai` and run from `examples/`.

FreeType is off by default. To use it, put [jai-freetype](https://github.com/isomorphic-tech/jai-freetype) in `examples/modules/Freetype` and set `USE_FREETYPE :: true` in `examples/test.jai`.

The Dear ImGui bindings are available for Windows x64, MacOS x64/ARM64, and Linux x64.

Backend support:

- `sdl3_gpu3`: Windows x64, MacOS x64/ARM64, and Linux x64

PRs welcome to add support for more platforms and backends!

## Updating Bindings

Note: Generating needs [Clang](https://llvm.org) installed and in your path.
Note: Steps 1 to 3 are only if you want to update the Dear ImGui version.

1. Clone this repo, then delete the `src/imgui` folder
2. Clone Dear ImGui into `src/`
3. Checkout to the `docking` branch or any branch/commit you want
4. Run `jai generate.jai` to build the libraries and generate the bindings. Run on each OS.
   1. If you want to update SDL3 headers, replace the `src/SDL3` folder with the new `include` folder from the [SDL3 repo](https://github.com/libsdl-org/SDL).
5. `jai generate.jai - -step <name>` runs one step: `core`, `internal`, `backend_sdl3_gpu3`, `freetype` or `test_engine`. `-debug` builds debug libraries and `-no_demo` leaves the demo out.
6. Add `-checks` to have the bindings assert every struct's size and offsets match clang's, then compile something that imports them. Regenerate without it before committing.

### MacOS Note

When generating MacOS bindings, for some reason the generator can't find the library name for procedures and so almost nothing gets generated.

To make it work, we make the generator output bindings with the library name as '__UnknownLib', and then
we read the file, replace `#foreign __UnknownLib` with `#foreign imgui_sdl3_gpu3`, and `#elsewhere __UnknownLib` with `#elsewhere imgui_sdl3_gpu3`.

Its a dirty hack, but it works :) The test engine's bindings get the same treatment.

## Backends

We support using `generate.jai` to generate static libraries of ImGui backends. These generated libraries include *only* the backend code.

Since backend libraries do *not* include the main ImGui library, to use them your program must link to both the main Dear ImGui library and then, if you want to use a backend, to also link to the backend(s) of choice. Each backend has its own bindings file.

Currently the only supported backend is SDL3+SDL_GPU3, but it should be relatively easy to add more (check the `compile_and_generate_bindings_backend_sdl3_gpu3` procedure in `generate.jai` to see how its done and how you might do more).

To build and generate only the backend: `jai generate.jai - -step backend_sdl3_gpu3`.

Supported backends:

- `sdl3_gpu3`

## Test Engine

Dear ImGui Test Engine has its own license, in `src/imgui_test_engine/LICENSE.txt`. It's free for individuals, open source projects, and companies under US$2M turnover, and paid otherwise.

The engine runs each test as a coroutine. `imgui_test_engine_coroutines()` gives the engine coroutines made of threads, one per test, so tests are plain Jai procedures. Test and GUI functions are called from C, so they start with `push_context imgui_test_engine_context().*`.

## Credits

The generator `generate.jai` is based on the ImGui module shipped with the jai compiler version `beta 0.2.012`, built 11 May 2025.
