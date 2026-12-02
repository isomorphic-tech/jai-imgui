// LOAD_INTERNAL_API adds imgui_internal.h. LOAD_TEST_ENGINE links ImGui built with the test engine and implies LOAD_INTERNAL_API.
// Program parameters, so the main program sets them once (#import "Imgui"()(LOAD_INTERNAL_API = true)) and every
// other import of the module gets the same.
#module_parameters () (LOAD_INTERNAL_API := false, LOAD_TEST_ENGINE := false);

ImVec2      :: Vector2;
ImVec4      :: Vector4;
ImColor     :: Vector4;

ImVector :: struct (T: Type) {
    Size: s32;
    Capacity: s32;
    Data: *T;
}

ImDrawCallback :: #type (parent_list: *ImDrawList, cmd: *ImDrawCmd) #c_call;

// imgui.h: #define ImDrawCallback_ResetRenderState (ImDrawCallback)(-8). The generator can't cast an integer to a
// procedure, so it's here.
ImDrawCallback_ResetRenderState :: (0xFFFF_FFFF_FFFF_FFF8).(*void).(ImDrawCallback);

#load "inline.jai";
#if LOAD_TEST_ENGINE #load "test_engine.jai";

// [Internal] Used for small stacks
ImSmallStack_ :: struct (T: Type, Capacity: s32, SZ_T: Type = u16) {
    LocalData: [Capacity] T;
    Size: SZ_T;
}

#scope_module

#import "Basic";
#import "Math";

#if OS == .WINDOWS {

    // Internal is a superset of the core bindings, since it fills in structs imgui.h only forward declares
    #if LOAD_INTERNAL_API || LOAD_TEST_ENGINE {
        #load "internal/windows.jai";
    } else {
        #load "windows/windows.jai";
    }

    #if LOAD_TEST_ENGINE {
        #load "test_engine/windows.jai";

        // The test engine's std::this_thread::sleep_for, from the static C++ runtime that matches libcmt
        #library,system,link_always "libcpmt";
    }

    // Note: Check imconfig.h for a full list of compilation flags and the resulting
    // changes in features and system libraries required

    // Needed by imgui unless ImGui is compiled with IMGUI_DISABLE_WIN32_DEFAULT_CLIPBOARD_FUNCS"
    #library,system,link_always "user32";

    // Needed by imgui unless ImGui is compiled with IMGUI_DISABLE_DEFAULT_SHELL_FUNCTIONS
    #library,system,link_always "shell32";
} else {

    #if LOAD_INTERNAL_API || LOAD_TEST_ENGINE {
        #load "internal/unix.jai";
    } else {
        #load "unix.jai";
    }

    #if LOAD_TEST_ENGINE {
        #load "test_engine/unix.jai";

        // The test engine uses std::chrono. Linux names the versioned file, since distros keep plain libstdc++.so in
        // GCC's own folder, which the linker doesn't search.
        #if OS == .MACOS  #library,system,link_always "libc++";
        #if OS == .LINUX  #library,system,link_always "libstdc++.so.6";
    }

    #if OS == .LINUX  #library,system,link_always "libm";
}
