//
// This file was auto-generated using the following command:
//
// jai generate.jai - -step test_engine
//
#scope_file
FILE :: void;
#scope_export



IMGUI_CAPTURE_DEFAULT_VIDEO_PARAMS_FOR_FFMPEG :: "-hide_banner -loglevel error -r $FPS -f rawvideo -pix_fmt rgba -s $WIDTHx$HEIGHT -i - -threads 0 -y -preset ultrafast -pix_fmt yuv420p -crf 20 $OUTPUT";

ItemErrorFrame :: (col: ImU32) -> void #foreign imgui_test_engine "?ItemErrorFrame@ImGui@@YAXI@Z";

// Str support for InputText()
InputText :: (label: *u8, str: *Str, flags: InputTextFlags = .None, callback: InputTextCallback = null, user_data: *void = null) -> bool #foreign imgui_test_engine "?InputText@ImGui@@YA_NPEBDPEAVStr@@HP6AHPEAUImGuiInputTextCallbackData@@@ZPEAX@Z";
InputTextWithHint :: (label: *u8, hint: *u8, str: *Str, flags: InputTextFlags = .None, callback: InputTextCallback = null, user_data: *void = null) -> bool #foreign imgui_test_engine "?InputTextWithHint@ImGui@@YA_NPEBD0PEAVStr@@HP6AHPEAUImGuiInputTextCallbackData@@@ZPEAX@Z";
InputTextMultiline :: (label: *u8, str: *Str, size: *ImVec2, flags: InputTextFlags = .None, callback: InputTextCallback = null, user_data: *void = null) -> bool #foreign imgui_test_engine "?InputTextMultiline@ImGui@@YA_NPEBDPEAVStr@@AEBUImVec2@@HP6AHPEAUImGuiInputTextCallbackData@@@ZPEAX@Z";
InputTextMultiline :: (label: *u8, str: *Str, size: ImVec2 = ImVec2.{0, 0}, flags: InputTextFlags = .None, callback: InputTextCallback = null, user_data: *void = null) -> bool #no_context {
    return InputTextMultiline(label, str, *size, flags, callback, user_data);
}

// Splitter
Splitter :: (id: *u8, value_1: *float, value_2: *float, axis: s32, anchor: s32 = 0, min_size_0: float = -1.0, min_size_1: float = -1.0) -> bool #foreign imgui_test_engine "?Splitter@ImGui@@YA_NPEBDPEAM1HHMM@Z";

// Misc
FindFontByPrefix :: (name: *u8) -> *ImFont #foreign imgui_test_engine "?FindFontByPrefix@ImGui@@YAPEAUImFont@@PEBD@Z";

// Capture function which needs to be provided by user application
ScreenCaptureFunc :: #type (viewport_id: ID, x: s32, y: s32, w: s32, h: s32, pixels: *u32, user_data: *void) -> bool #c_call;

// [Internal]
// Helper class for simple bitmap manipulation (not particularly efficient!)
CaptureImageBuf :: struct {
    Width:  s32;
    Height: s32;
    Data:   *u32; // RGBA8

    Clear :: (this: *CaptureImageBuf) -> void #cpp_method #foreign imgui_test_engine "?Clear@ImGuiCaptureImageBuf@@QEAAXXZ";
    CreateEmpty :: (this: *CaptureImageBuf, w: s32, h: s32) -> void #cpp_method #foreign imgui_test_engine "?CreateEmpty@ImGuiCaptureImageBuf@@QEAAXHH@Z";
    SaveFile :: (this: *CaptureImageBuf, filename: *u8) -> bool #cpp_method #foreign imgui_test_engine "?SaveFile@ImGuiCaptureImageBuf@@QEAA_NPEBD@Z";
    RemoveAlpha :: (this: *CaptureImageBuf) -> void #cpp_method #foreign imgui_test_engine "?RemoveAlpha@ImGuiCaptureImageBuf@@QEAAXXZ";
}

CaptureFlags :: enum_flags u32 {
    None                :: 0x0;
    StitchAll           :: 0x1;
    IncludeOtherWindows :: 0x2;
    IncludePopups       :: 0x4;
    HideMouseCursor     :: 0x8;
    Instant             :: 0x10;
    NoSave              :: 0x20;

    ImGuiCaptureFlags_None                :: None;
    ImGuiCaptureFlags_StitchAll           :: StitchAll;
    ImGuiCaptureFlags_IncludeOtherWindows :: IncludeOtherWindows;
    ImGuiCaptureFlags_IncludePopups       :: IncludePopups;
    ImGuiCaptureFlags_HideMouseCursor     :: HideMouseCursor;
    ImGuiCaptureFlags_Instant             :: Instant;
    ImGuiCaptureFlags_NoSave              :: NoSave;
}

// Our types
CaptureArgs :: struct {
    InFlags:           CaptureFlags = .None; // Flags for customizing behavior of screenshot tool.
    InCaptureWindows:  ImVector(*Window); // Windows to capture. All other windows will be hidden. May be used with InCaptureRect to capture only some windows in specified rect.
    InCaptureRect:     ImRect; // Screen rect to capture. Does not include padding.
    InPadding:         float = 16.0; // Extra padding at the edges of the screenshot. Ensure that there is available space around capture rect horizontally, also vertically if ImGuiCaptureFlags_StitchAll is not used.
    InOutputFile:      [256] u8; // Output will be saved to a file if InOutputImageBuf is nullptr.
    InOutputImageBuf:  *CaptureImageBuf = null; // _OR_ Output will be saved to image buffer if specified.
    InRecordFPSTarget: s32 = 30; // FPS target for recording videos.
    InSizeAlign:       s32 = 0; // Resolution alignment (0 = auto, 1 = no alignment, >= 2 = align width/height to be multiple of given value)

    OutImageSize:      ImVec2; // Produced image size.
}

CaptureStatus :: enum s32 {
    InProgress :: 0;
    Done       :: 1;
    Error      :: 2;

    ImGuiCaptureStatus_InProgress :: InProgress;
    ImGuiCaptureStatus_Done       :: Done;
    ImGuiCaptureStatus_Error      :: Error;
}

CaptureWindowData :: struct {
    Window_:          *Window;
    BackupRect:       ImRect;
    PosDuringCapture: ImVec2;
}

// Implements functionality for capturing images
CaptureContext :: struct {
    ScreenCaptureFunc_:            ScreenCaptureFunc = null; // Graphics backend specific function that captures specified portion of framebuffer and writes RGBA data to `pixels` buffer.
    ScreenCaptureUserData:         *void = null; // Custom user pointer which is passed to ScreenCaptureFunc. (Optional)
    VideoCaptureEncoderPath:       *u8 = null; // Video encoder path (not owned, stored externally).
    VideoCaptureEncoderPathSize:   s32 = 0; // Optional. Set in order to edit this parameter from UI.
    VideoCaptureEncoderParams:     *u8 = null; // Video encoder params (not owned, stored externally).
    VideoCaptureEncoderParamsSize: s32 = 0; // Optional. Set in order to edit this parameter from UI.
    GifCaptureEncoderParams:       *u8 = null; // Video encoder params for GIF output (not owned, stored externally).
    GifCaptureEncoderParamsSize:   s32 = 0; // Optional. Set in order to edit this parameter from UI.

    _CaptureRect:                  ImRect; // Viewport rect that is being captured.
    _CapturedWindowRect:           ImRect; // Top-left corner of region that covers all windows included in capture. This is not same as _CaptureRect.Min when capturing explicitly specified rect.
    _ChunkNo:                      s32 = 0; // Number of chunk that is being captured when capture spans multiple frames.
    _FrameNo:                      s32 = 0; // Frame number during capture process that spans multiple frames.
    _MouseRelativeToWindowPos:     ImVec2; // Mouse cursor position relative to captured window (when _StitchAll is in use).
    _HoveredWindow:                *Window = null; // Window which was hovered at capture start.
    _CaptureBuf:                   CaptureImageBuf; // Output image buffer.
    _CaptureArgs:                  *CaptureArgs = null; // Current capture args. Set only if capture is in progress.
    _WindowsData:                  ImVector(CaptureWindowData); // Backup windows that will have their rect modified and restored. args->InCaptureWindows can not be used because popups may get closed during capture and no longer appear in that list.

    _VideoRecording                := false; // Flag indicating that video recording is in progress.
    _VideoLastFrameTime:           float64 = 0; // Time when last video frame was recorded.
    _VideoEncoderPipe:             *FILE = null; // File writing to stdin of video encoder process.

    _BackupMouseDrawCursor         := false; // Initial value of g.IO.MouseDrawCursor
    _BackupDisplayWindowPadding:   ImVec2; // Backup padding. We set it to {0, 0} during capture.
    _BackupDisplaySafeAreaPadding: ImVec2; // Backup padding. We set it to {0, 0} during capture.

    // These functions should be called from appropriate context hooks. See ImGui::AddContextHook() for more info.
    // (ImGuiTestEngine automatically calls that for you, so this only apply to independently created instance)
    PreNewFrame :: (this: *CaptureContext) -> void #cpp_method #foreign imgui_test_engine "?PreNewFrame@ImGuiCaptureContext@@QEAAXXZ";
    PreRender :: (this: *CaptureContext) -> void #cpp_method #foreign imgui_test_engine "?PreRender@ImGuiCaptureContext@@QEAAXXZ";
    PostRender :: (this: *CaptureContext) -> void #cpp_method #foreign imgui_test_engine "?PostRender@ImGuiCaptureContext@@QEAAXXZ";

    // Update capturing. If this function returns true then it should be called again with same arguments on the next frame.
    CaptureUpdate :: (this: *CaptureContext, args: *CaptureArgs) -> CaptureStatus #cpp_method #foreign imgui_test_engine "?CaptureUpdate@ImGuiCaptureContext@@QEAA?AW4ImGuiCaptureStatus@@PEAUImGuiCaptureArgs@@@Z";
    RestoreBackedUpData :: (this: *CaptureContext) -> void #cpp_method #foreign imgui_test_engine "?RestoreBackedUpData@ImGuiCaptureContext@@QEAAXXZ";
    ClearState :: (this: *CaptureContext) -> void #cpp_method #foreign imgui_test_engine "?ClearState@ImGuiCaptureContext@@QEAAXXZ";

    // Begin video capture. Call CaptureUpdate() every frame afterwards until it returns false.
    BeginVideoCapture :: (this: *CaptureContext, args: *CaptureArgs) -> void #cpp_method #foreign imgui_test_engine "?BeginVideoCapture@ImGuiCaptureContext@@QEAAXPEAUImGuiCaptureArgs@@@Z";
    EndVideoCapture :: (this: *CaptureContext) -> void #cpp_method #foreign imgui_test_engine "?EndVideoCapture@ImGuiCaptureContext@@QEAAXXZ";
    IsCapturingVideo :: (this: *CaptureContext) -> bool #cpp_method #foreign imgui_test_engine "?IsCapturingVideo@ImGuiCaptureContext@@QEAA_NXZ";
    IsCapturing :: (this: *CaptureContext) -> bool #cpp_method #foreign imgui_test_engine "?IsCapturing@ImGuiCaptureContext@@QEAA_NXZ";
}

// Implements UI for capturing images
// (when using ImGuiTestEngine scripting API you may not need to use this at all)
CaptureToolUI :: struct {
    SnapGridSize:              float = 32.0; // Size of the grid cell for "snap to grid" functionality.
    OutputLastFilename:        [256] u8; // File name of last captured file.
    VideoCaptureExtension:     *u8 = null; // Video file extension (e.g. ".gif" or ".mp4")
    VideoCaptureExtensionSize: s32 = 0; // Optional. Set in order to edit this parameter from UI.

    _CaptureArgs:              CaptureArgs; // Capture args
    _StateIsPickingWindow      := false;
    _StateIsCapturing          := false;
    _SelectedWindows:          ImVector(ID);
    _OutputFileTemplate:       [256] u8; //
    _FileCounter:              s32 = 0; // Counter which may be appended to file name when saving. By default, counting starts from 1. When done this field holds number of saved files.

    // Public
    Constructor :: (this: *CaptureToolUI) -> void #cpp_method #foreign imgui_test_engine "??0ImGuiCaptureToolUI@@QEAA@XZ";
    ShowCaptureToolWindow :: (this: *CaptureToolUI, _context: *CaptureContext, p_open: *bool = null) -> void #cpp_method #foreign imgui_test_engine "?ShowCaptureToolWindow@ImGuiCaptureToolUI@@QEAAXPEAUImGuiCaptureContext@@PEA_N@Z";

    // [Internal]
    _CaptureWindowPicker :: (this: *CaptureToolUI, args: *CaptureArgs) -> void #cpp_method #foreign imgui_test_engine "?_CaptureWindowPicker@ImGuiCaptureToolUI@@QEAAXPEAUImGuiCaptureArgs@@@Z";
    _CaptureWindowsSelector :: (this: *CaptureToolUI, _context: *CaptureContext, args: *CaptureArgs) -> void #cpp_method #foreign imgui_test_engine "?_CaptureWindowsSelector@ImGuiCaptureToolUI@@QEAAXPEAUImGuiCaptureContext@@PEAUImGuiCaptureArgs@@@Z";
    _SnapWindowsToGrid :: (this: *CaptureToolUI, cell_size: float) -> void #cpp_method #foreign imgui_test_engine "?_SnapWindowsToGrid@ImGuiCaptureToolUI@@QEAAXM@Z";
    _InitializeOutputFile :: (this: *CaptureToolUI) -> bool #cpp_method #foreign imgui_test_engine "?_InitializeOutputFile@ImGuiCaptureToolUI@@QEAA_NXZ";
    _ShowEncoderConfigFields :: (this: *CaptureToolUI, _context: *CaptureContext) -> bool #cpp_method #foreign imgui_test_engine "?_ShowEncoderConfigFields@ImGuiCaptureToolUI@@QEAA_NPEAUImGuiCaptureContext@@@Z";
}

//-------------------------------------------------------------------------
// Forward Declarations
//-------------------------------------------------------------------------
TestEngine :: struct {}

TestInputs :: struct {}

// Stored in ImGuiTestContext: where we are currently running GuiFunc or TestFunc
TestActiveFunc :: enum s32 {
    None         :: 0;
    GuiFunc      :: 1;
    TestFunc     :: 2;
    TeardownFunc :: 3;

    ImGuiTestActiveFunc_None         :: None;
    ImGuiTestActiveFunc_GuiFunc      :: GuiFunc;
    ImGuiTestActiveFunc_TestFunc     :: TestFunc;
    ImGuiTestActiveFunc_TeardownFunc :: TeardownFunc;
}

// Test group: this is mostly used to categorize tests in our testing UI. (Stored in ImGuiTest)
TestGroup :: enum s32 {
    Unknown :: -1;
    Tests   :: 0;
    Perfs   :: 1;
    COUNT   :: 2;

    ImGuiTestGroup_Unknown :: Unknown;
    ImGuiTestGroup_Tests   :: Tests;
    ImGuiTestGroup_Perfs   :: Perfs;
    ImGuiTestGroup_COUNT   :: COUNT;
}

TestRunSpeed :: enum s32 {
    Fast      :: 0;
    Normal    :: 1;
    Cinematic :: 2;
    COUNT     :: 3;

    ImGuiTestRunSpeed_Fast      :: Fast;
    ImGuiTestRunSpeed_Normal    :: Normal;
    ImGuiTestRunSpeed_Cinematic :: Cinematic;
    ImGuiTestRunSpeed_COUNT     :: COUNT;
}

// Test status (stored in ImGuiTest)
TestStatus :: enum s32 {
    Unknown   :: 0;
    Success   :: 1;
    Queued    :: 2;
    Running   :: 3;
    Error     :: 4;
    Suspended :: 5;
    COUNT     :: 6;

    ImGuiTestStatus_Unknown   :: Unknown;
    ImGuiTestStatus_Success   :: Success;
    ImGuiTestStatus_Queued    :: Queued;
    ImGuiTestStatus_Running   :: Running;
    ImGuiTestStatus_Error     :: Error;
    ImGuiTestStatus_Suspended :: Suspended;
    ImGuiTestStatus_COUNT     :: COUNT;
}

TestVerboseLevel :: enum s32 {
    Silent  :: 0;
    Error   :: 1;
    Warning :: 2;
    Info    :: 3;
    Debug   :: 4;
    Trace   :: 5;
    COUNT   :: 6;

    ImGuiTestVerboseLevel_Silent  :: Silent;
    ImGuiTestVerboseLevel_Error   :: Error;
    ImGuiTestVerboseLevel_Warning :: Warning;
    ImGuiTestVerboseLevel_Info    :: Info;
    ImGuiTestVerboseLevel_Debug   :: Debug;
    ImGuiTestVerboseLevel_Trace   :: Trace;
    ImGuiTestVerboseLevel_COUNT   :: COUNT;
}

//-------------------------------------------------------------------------
// Types
//-------------------------------------------------------------------------
TestEngineExportFormat :: enum s32 {
    None     :: 0;
    JUnitXml :: 1;

    ImGuiTestEngineExportFormat_None     :: None;
    ImGuiTestEngineExportFormat_JUnitXml :: JUnitXml;
}

// Flags (stored in ImGuiTest)
TestFlags :: enum_flags s32 {
    None               :: 0x0;
    NoGuiWarmUp        :: 0x1;
    NoAutoFinish       :: 0x2;
    NoRecoveryWarnings :: 0x4;

    ImGuiTestFlags_None               :: None;
    ImGuiTestFlags_NoGuiWarmUp        :: NoGuiWarmUp;
    ImGuiTestFlags_NoAutoFinish       :: NoAutoFinish;
    ImGuiTestFlags_NoRecoveryWarnings :: NoRecoveryWarnings;
}

// Flags for IM_CHECK* macros.
TestCheckFlags :: enum_flags s32 {
    None          :: 0x0;
    SilentSuccess :: 0x1;

    ImGuiTestCheckFlags_None          :: None;
    ImGuiTestCheckFlags_SilentSuccess :: SilentSuccess;
}

// Flags for ImGuiTestContext::Log* functions.
TestLogFlags :: enum_flags s32 {
    None     :: 0x0;
    NoHeader :: 0x1;

    ImGuiTestLogFlags_None     :: None;
    ImGuiTestLogFlags_NoHeader :: NoHeader;
}

TestRunFlags :: enum_flags s32 {
    None               :: 0x0;
    GuiFuncDisable     :: 0x1;
    GuiFuncOnly        :: 0x2;
    NoSuccessMsg       :: 0x4;
    EnableRawInputs    :: 0x8;
    RunFromGui         :: 0x10;
    RunFromCommandLine :: 0x20;

    NoError            :: 0x400;
    ShareVars          :: 0x800;
    ShareTestContext   :: 0x1000;

    ImGuiTestRunFlags_None               :: None;
    ImGuiTestRunFlags_GuiFuncDisable     :: GuiFuncDisable;
    ImGuiTestRunFlags_GuiFuncOnly        :: GuiFuncOnly;
    ImGuiTestRunFlags_NoSuccessMsg       :: NoSuccessMsg;
    ImGuiTestRunFlags_EnableRawInputs    :: EnableRawInputs;
    ImGuiTestRunFlags_RunFromGui         :: RunFromGui;
    ImGuiTestRunFlags_RunFromCommandLine :: RunFromCommandLine;

    ImGuiTestRunFlags_NoError            :: NoError;
    ImGuiTestRunFlags_ShareVars          :: ShareVars;
    ImGuiTestRunFlags_ShareTestContext   :: ShareTestContext;
}

TestEngineResultSummary :: struct {
    CountTested:  s32 = 0; // Number of tests executed
    CountSuccess: s32 = 0; // Number of tests succeeded
    CountInQueue: s32 = 0; // Number of tests remaining in queue (e.g. aborted, crashed)
}

// Functions (generally called via IM_CHECK() macros)
TestEngine_Check :: (file: *u8, func: *u8, line: s32, flags: TestCheckFlags, result: bool, expr: *u8) -> bool #foreign imgui_test_engine "?ImGuiTestEngine_Check@@YA_NPEBD0HH_N0@Z";
TestEngine_CheckOpStr :: (file: *u8, func: *u8, line: s32, flags: TestCheckFlags, op: *u8, lhs_desc: *u8, lhs_value: *u8, rhs_desc: *u8, rhs_value: *u8, out_result: *bool) -> bool #foreign imgui_test_engine "?ImGuiTestEngine_CheckOpStr@@YA_NPEBD0HH00000PEA_N@Z";
TestEngine_Error_CFormat :: (file: *u8, func: *u8, line: s32, flags: TestCheckFlags, fmt: *u8, __args: ..Any) -> bool #foreign imgui_test_engine "?ImGuiTestEngine_Error@@YA_NPEBD0HH0ZZ";
TestEngine_Error :: (file: *u8, func: *u8, line: s32, flags: TestCheckFlags, fmt: string, __args: ..Any) -> bool {
    push_allocator(temp);
    formatted_text_builder: String_Builder;
    print_to_builder(*formatted_text_builder, fmt, ..__args);
    append(*formatted_text_builder, "\0");
    formatted_text := builder_to_string(*formatted_text_builder);
    return TestEngine_Error_CFormat(file, func, line, flags, "%s", formatted_text.data);
} @PrintLike
TestEngine_AssertLog :: (expr: *u8, file: *u8, function: *u8, line: s32) -> void #foreign imgui_test_engine "?ImGuiTestEngine_AssertLog@@YAXPEBD00H@Z";
TestEngine_GetTempStringBuilder :: () -> *TextBuffer #foreign imgui_test_engine "?ImGuiTestEngine_GetTempStringBuilder@@YAPEAUImGuiTextBuffer@@XZ";

// Functions: Initialization
TestEngine_CreateContext :: () -> *TestEngine #foreign imgui_test_engine "?ImGuiTestEngine_CreateContext@@YAPEAUImGuiTestEngine@@XZ";
TestEngine_DestroyContext :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_DestroyContext@@YAXPEAUImGuiTestEngine@@@Z";
TestEngine_Start :: (engine: *TestEngine, ui_ctx: *ImGuiContext) -> void #foreign imgui_test_engine "?ImGuiTestEngine_Start@@YAXPEAUImGuiTestEngine@@PEAUImGuiContext@@@Z";
TestEngine_Stop :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_Stop@@YAXPEAUImGuiTestEngine@@@Z";
TestEngine_PreSwap :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_PreSwap@@YAXPEAUImGuiTestEngine@@@Z";
TestEngine_PostSwap :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_PostSwap@@YAXPEAUImGuiTestEngine@@@Z";
TestEngine_GetIO :: (engine: *TestEngine) -> *TestEngineIO #foreign imgui_test_engine "?ImGuiTestEngine_GetIO@@YAAEAUImGuiTestEngineIO@@PEAUImGuiTestEngine@@@Z";

TestEngine_RegisterTest :: (engine: *TestEngine, category: *u8, name: *u8, src_file: *u8 = null, src_line: s32 = 0) -> *Test #foreign imgui_test_engine "?ImGuiTestEngine_RegisterTest@@YAPEAUImGuiTest@@PEAUImGuiTestEngine@@PEBD11H@Z";
TestEngine_UnregisterTest :: (engine: *TestEngine, test: *Test) -> void #foreign imgui_test_engine "?ImGuiTestEngine_UnregisterTest@@YAXPEAUImGuiTestEngine@@PEAUImGuiTest@@@Z";
TestEngine_UnregisterAllTests :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_UnregisterAllTests@@YAXPEAUImGuiTestEngine@@@Z";

// Functions: Main
TestEngine_QueueTest :: (engine: *TestEngine, test: *Test, run_flags: TestRunFlags = .None) -> void #foreign imgui_test_engine "?ImGuiTestEngine_QueueTest@@YAXPEAUImGuiTestEngine@@PEAUImGuiTest@@H@Z";
TestEngine_QueueTests :: (engine: *TestEngine, group: TestGroup, filter: *u8 = null, run_flags: TestRunFlags = .None) -> void #foreign imgui_test_engine "?ImGuiTestEngine_QueueTests@@YAXPEAUImGuiTestEngine@@W4ImGuiTestGroup@@PEBDH@Z";
TestEngine_TryAbortEngine :: (engine: *TestEngine) -> bool #foreign imgui_test_engine "?ImGuiTestEngine_TryAbortEngine@@YA_NPEAUImGuiTestEngine@@@Z";
TestEngine_AbortCurrentTest :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_AbortCurrentTest@@YAXPEAUImGuiTestEngine@@@Z";
TestEngine_FindTestByName :: (engine: *TestEngine, category: *u8, name: *u8) -> *Test #foreign imgui_test_engine "?ImGuiTestEngine_FindTestByName@@YAPEAUImGuiTest@@PEAUImGuiTestEngine@@PEBD1@Z";

// Functions: Status Queries
// FIXME: Clarify API to avoid function calls vs raw bools in ImGuiTestEngineIO
TestEngine_IsTestQueueEmpty :: (engine: *TestEngine) -> bool #foreign imgui_test_engine "?ImGuiTestEngine_IsTestQueueEmpty@@YA_NPEAUImGuiTestEngine@@@Z";
TestEngine_IsUsingSimulatedInputs :: (engine: *TestEngine) -> bool #foreign imgui_test_engine "?ImGuiTestEngine_IsUsingSimulatedInputs@@YA_NPEAUImGuiTestEngine@@@Z";
TestEngine_GetResultSummary :: (engine: *TestEngine, out_results: *TestEngineResultSummary) -> void #foreign imgui_test_engine "?ImGuiTestEngine_GetResultSummary@@YAXPEAUImGuiTestEngine@@PEAUImGuiTestEngineResultSummary@@@Z";
TestEngine_GetTestList :: (engine: *TestEngine, out_tests: *ImVector(*Test)) -> void #foreign imgui_test_engine "?ImGuiTestEngine_GetTestList@@YAXPEAUImGuiTestEngine@@PEAU?$ImVector@PEAUImGuiTest@@@@@Z";
TestEngine_GetTestQueue :: (engine: *TestEngine, out_tests: *ImVector(TestRunTask)) -> void #foreign imgui_test_engine "?ImGuiTestEngine_GetTestQueue@@YAXPEAUImGuiTestEngine@@PEAU?$ImVector@UImGuiTestRunTask@@@@@Z";

// Functions: Crash Handling
// Ensure past test results are properly exported even if application crash during a test.
TestEngine_InstallDefaultCrashHandler :: () -> void #foreign imgui_test_engine "?ImGuiTestEngine_InstallDefaultCrashHandler@@YAXXZ";
TestEngine_CrashHandler :: () -> void #foreign imgui_test_engine "?ImGuiTestEngine_CrashHandler@@YAXXZ";

// Function to capture raw serial log (otherwise you can peek into Output.Log of individual tests)
TestEngineLogFunc :: #type (engine: *TestEngine, test_ctx: *TestContext, level: TestVerboseLevel, message: *u8, user_data: *void) -> void #c_call;

// Function bound to right-clicking on a test and selecting "Open source" in the UI
// - Easy: you can make this function call OS shell to "open" the file (e.g. ImOsOpenInShell() helper).
// - Better: bind this function to a custom setup which can pass line number to a text editor (e.g. see 'imgui_test_suite/tools/win32_open_with_sublime.cmd' example)
TestEngineSrcFileOpenFunc :: #type (filename: *u8, line_no: s32, user_data: *void) -> void #c_call;

TestEngineIO :: struct {
    CoroutineFuncs:               *TestCoroutineInterface = null; // (Required) Coroutine functions (see imgui_te_coroutines.h)
    SrcFileOpenFunc:              TestEngineSrcFileOpenFunc = null; // (Optional) To open source files from test engine UI (otherwise default to open file in shell)
    ScreenCaptureFunc_:           ScreenCaptureFunc = null; // (Optional) To capture graphics output (application _MUST_ call ImGuiTestEngine_PostSwap() function after swapping is framebuffer)
    SrcFileOpenUserData:          *void = null; // (Optional) User data for SrcFileOpenFunc
    ScreenCaptureUserData:        *void = null; // (Optional) User data for ScreenCaptureFunc

    ConfigSavedSettings           := true; // Load/Save settings in main context .ini file.
    ConfigRunSpeed:               TestRunSpeed = .Fast; // Run tests in fast/normal/cinematic mode
    ConfigStopOnError             := false; // Stop queued tests on test error
    ConfigBreakOnError            := false; // Break debugger on test error by calling IM_DEBUG_BREAK()
    ConfigKeepGuiFunc             := false; // Keep test GUI running at the end of the test
    ConfigRestoreFocusAfterTests  := true; // Restore focus back after running tests
    ConfigCaptureEnabled          := true; // Master enable flags for capturing and saving captures. Disable to avoid e.g. lengthy saving of large PNG files.
    ConfigCaptureOnError          := false;
    ConfigNoThrottle              := false; // Disable vsync for performance measurement or fast test running
    ConfigMouseDrawCursor         := true; // Enable drawing of Dear ImGui software mouse cursor when running tests
    ConfigFixedDeltaTime:         float = 0.0; // Use fixed delta time instead of calculating it from wall clock
    PerfStressAmount:             s32 = 1; // Integer to scale the amount of items submitted in test
    GitBranchName:                [64] u8; // e.g. fill in branch name (e.g. recorded in perf samples .csv)

    // Options: Logging
    ConfigVerboseLevel:           TestVerboseLevel = .Warning;
    ConfigVerboseLevelOnError:    TestVerboseLevel = .Info;
    ConfigLogToTTY                := false; // Output log entries to TTY (in addition to Test Engine UI)
    ConfigLogToDebugger           := false; // Output log entries to Debugger (in addition to Test Engine UI)
    ConfigLogToFunc:              TestEngineLogFunc = null; // Hook for logging of full serial log (vs peeking into ImGuiTest->Output.Log for a single test)
    ConfigLogToFuncUserData:      *void = null;

    MouseSpeed:                   float = 600.0; // Mouse speed (pixel/second) when not running in fast mode
    MouseWobble:                  float = 0.25; // (0.0f..1.0f) How much wobble to apply to the mouse (pixels per pixel of move distance) when not running in fast mode
    ScrollSpeed:                  float = 1400.0; // Scroll speed (pixel/second) when not running in fast mode
    TypingSpeed:                  float = 20.0; // Char input speed (characters/second) when not running in fast mode
    ActionDelayShort:             float = 0.15; // Time between short actions
    ActionDelayStandard:          float = 0.4; // Time between most actions

    VideoCaptureEncoderPath:      [256] u8; // Video encoder executable path, e.g. "path/to/ffmpeg.exe".
    VideoCaptureEncoderParams:    [256] u8; // Video encoder parameters for .MP4 captures, e.g. see IMGUI_CAPTURE_DEFAULT_VIDEO_PARAMS_FOR_FFMPEG
    GifCaptureEncoderParams:      [512] u8; // Video encoder parameters for .GIF captures, e.g. see IMGUI_CAPTURE_DEFAULT_GIF_PARAMS_FOR_FFMPEG
    VideoCaptureExtension:        [8] u8; // Video file extension (default, may be overridden by test).

    ConfigWatchdogWarning:        float = 30.0; // Warn when a test exceed this time (in second)
    ConfigWatchdogKillTest:       float = 60.0; // Attempt to stop running a test when exceeding this time (in second)
    ConfigWatchdogKillApp:        float = FLOAT32_MAX; // Stop application when exceeding this time (in second)

    // Options: Export
    // While you can manually call ImGuiTestEngine_Export(), registering filename/format here ensure the crash handler will always export if application crash.
    ExportResultsFilename:        *u8 = null;
    ExportResultsFormat:          TestEngineExportFormat = .None;

    CheckDrawDataIntegrity        := false; // Check ImDrawData integrity (buffer count, etc.). Currently cheap but may become a slow operation.

    // Output: State of test engine
    IsRunningTests                := false;
    IsRequestingMaxAppSpeed       := false; // When running in fast mode: request app to skip vsync or even skip rendering if it wants
    IsCapturing                   := false; // Capture is in progress
}

// Information about a given item or window, result of an ItemInfo() or WindowInfo() query
TestItemInfo :: struct {
    ID_:             ID = 0; // Item ID
    DebugLabel:      [32] u8; // Shortened/truncated label for debugging and convenience purpose
    Window_:         *Window = null; // Item Window
    __bitfield:      u32;
    /* 
        NavLayer: u32; /* 1 bits */ // Nav layer of the item (ImGuiNavLayer)
        FramesMoving: u32; /* 3 bits */
        FramesNotMoving: u32; /* 3 bits */
        Depth: s32; /* 16 bits */ // Depth from requested parent id. 0 == ID is immediate child of requested parent id.;
    */

    TimestampMain:   s32; // Timestamp of main result (all fields)
    TimestampStatus: s32; // Timestamp of StatusFlags
    ParentID:        ID = 0; // Item Parent ID (value at top of the ID stack)
    RectFull:        ImRect = .{}; // Item Rectangle
    RectClipped:     ImRect = .{}; // Item Rectangle (clipped with window->ClipRect at time of item submission)
    ItemFlags_:      ItemFlags = .None; // Item flags

    StatusFlags:     ItemStatusFlags = .None; // Item Status flags (fully updated for some items only, compare TimestampStatus to FrameCount)
}

set_NavLayer :: (fields: *TestItemInfo, value: bool) {
    if value fields.__bitfield |= 1 << 0;
    else     fields.__bitfield &= ~cast(u32)(1 << 0);
}
get_NavLayer :: (fields: TestItemInfo) -> bool {
    return (fields.__bitfield & (1 << 0)) != 0;
}

set_FramesMoving :: (fields: *TestItemInfo, value: u32) {
    MASK0: u32 : (0b111 << 1);
    fields.__bitfield = (fields.__bitfield & ~MASK0) | ((value << 1) & MASK0);
}
get_FramesMoving :: (fields: TestItemInfo) -> u32 {
    return ((fields.__bitfield & (0b111 << 1)) >> 1);
}

set_FramesNotMoving :: (fields: *TestItemInfo, value: u32) {
    MASK0: u32 : (0b111 << 4);
    fields.__bitfield = (fields.__bitfield & ~MASK0) | ((value << 4) & MASK0);
}
get_FramesNotMoving :: (fields: TestItemInfo) -> u32 {
    return ((fields.__bitfield & (0b111 << 4)) >> 4);
}

set_Depth :: (fields: *TestItemInfo, value: s32) {
    MASK0: u32 : (0b1111_1111_1111_1111 << 7);
    fields.__bitfield = (fields.__bitfield & ~MASK0) | (((cast,no_check(u32) value) << 7) & MASK0);
}
get_Depth :: (fields: TestItemInfo) -> s32 {
    return (cast,no_check(s32) ((fields.__bitfield & (0b1111_1111_1111_1111 << 7)) >> 7));
}


// Result of an GatherItems() query
TestItemList :: struct {
    Pool: ImPool(TestItemInfo);
}

//-------------------------------------------------------------------------
// ImGuiTestLog: store textual output of one given Test.
//-------------------------------------------------------------------------
TestLogLineInfo :: struct {
    Level:      TestVerboseLevel;
    LineOffset: s32;
}

TestLog :: struct {
    Buffer:        TextBuffer;
    LineInfo:      ImVector(TestLogLineInfo);
    CountPerLevel: [6] s32;

    Clear :: (this: *TestLog) -> void #cpp_method #foreign imgui_test_engine "?Clear@ImGuiTestLog@@QEAAXXZ";

    // Extract log contents filtered per log-level.
    // Output:
    // - If 'buffer != nullptr': all extracted lines are appended to 'buffer'. Use 'buffer->c_str()' on your side to obtain the text.
    // - Return value: number of lines extracted (should be equivalent to number of '\n' inside buffer->c_str()).
    // - You may call the function with buffer == nullptr to only obtain a count without getting the data.
    // Verbose levels are inclusive:
    // - To get ONLY Error:                     Use level_min == ImGuiTestVerboseLevel_Error, level_max = ImGuiTestVerboseLevel_Error
    // - To get ONLY Error and Warnings:        Use level_min == ImGuiTestVerboseLevel_Error, level_max = ImGuiTestVerboseLevel_Warning
    // - To get All Errors, Warnings, Debug...  Use level_min == ImGuiTestVerboseLevel_Error, level_max = ImGuiTestVerboseLevel_Trace
    ExtractLinesForVerboseLevels :: (this: *TestLog, level_min: TestVerboseLevel, level_max: TestVerboseLevel, out_buffer: *TextBuffer) -> s32 #cpp_method #foreign imgui_test_engine "?ExtractLinesForVerboseLevels@ImGuiTestLog@@QEAAHW4ImGuiTestVerboseLevel@@0PEAUImGuiTextBuffer@@@Z";

    // [Internal]
    UpdateLineOffsets :: (this: *TestLog, engine_io: *TestEngineIO, level: TestVerboseLevel, start: *u8) -> void #cpp_method #foreign imgui_test_engine "?UpdateLineOffsets@ImGuiTestLog@@QEAAXPEAUImGuiTestEngineIO@@W4ImGuiTestVerboseLevel@@PEBD@Z";
}

//-------------------------------------------------------------------------
// ImGuiTest
//-------------------------------------------------------------------------
TestGuiFunc :: #type (ctx: *TestContext) -> void #c_call;
TestTestFunc :: #type (ctx: *TestContext) -> void #c_call;

// Wraps a placement new of a given type (where 'buffer' is the allocated memory)
TestVarsConstructor :: #type (buffer: *void) -> void #c_call;
TestVarsPostConstructor :: #type (ctx: *TestContext, ptr: *void, fn: *void) -> void #c_call;
TestVarsDestructor :: #type (ptr: *void) -> void #c_call;

// Storage for the output of a test run
TestOutput :: struct {
    Status:    TestStatus = .Unknown;
    Log:       TestLog;
    StartTime: ImU64 = 0;
    EndTime:   ImU64 = 0;
}

//-------------------------------------------------------------------------
// Forward Declarations
//-------------------------------------------------------------------------
Test :: struct {
    Category:                  *u8 = null; // Literal, not owned
    Name:                      *u8 = null; // Literal, generally not owned unless NameOwned=true
    Group:                     TestGroup = .Unknown; // Coarse groups: 'Tests' or 'Perf'
    NameOwned                  := false; //
    ArgVariant:                s32 = 0; // User parameter. Generally we use it to run variations of a same test by sharing GuiFunc/TestFunc
    Flags:                     TestFlags = cast(TestFlags).None; // See ImGuiTestFlags_
    GuiFunc:                   TestGuiFunc = null; // GUI function (optional if your test are running over an existing GUI application)
    TestFunc:                  TestTestFunc = null; // Test driving function
    TeardownFunc:              TestTestFunc = null; // Teardown driving function, executed after TestFunc _regardless_ of TestFunc failing.
    UserData:                  *void = null; // General purpose user data (if assigning capturing lambdas on GuiFunc/TestFunc you may not need to use this)

    SourceFile:                *u8 = null; // __FILE__
    SourceLine:                s32 = 0; // __LINE__
    SourceLineEnd:             s32 = 0; // end of line (when calculated by ImGuiTestEngine_StartCalcSourceLineEnds())

    // Last Test Output/Status
    // (this is the only part that may change after registration)
    Output:                    TestOutput;

    // User variables (which are instantiated when running the test)
    // Setup after test registration with SetVarsDataType<>(), access instance during test with GetVars<>().
    // This is mostly useful to communicate between GuiFunc and TestFunc. If you don't use both you may not want to use it!
    VarsSize:                  u64 = 0;
    VarsConstructor:           TestVarsConstructor = null;
    VarsPostConstructor:       TestVarsPostConstructor = null; // To override constructor default (in case the default are problematic on the first GuiFunc frame)
    VarsPostConstructorUserFn: *void = null;
    VarsDestructor:            TestVarsDestructor = null;

    Destructor :: (this: *Test) -> void #cpp_method #foreign imgui_test_engine "??1ImGuiTest@@QEAA@XZ";

    SetOwnedName :: (this: *Test, name: *u8) -> void #cpp_method #foreign imgui_test_engine "?SetOwnedName@ImGuiTest@@QEAAXPEBD@Z";
}

// Stored in test queue
TestRunTask :: struct {
    Test_:    *Test = null;
    RunFlags: TestRunFlags = cast(TestRunFlags).None;
}

TestGatherTask :: struct {}

// Weak reference to an Item/Window given an hashed ID _or_ a string path ID.
// This is most often passed as argument to function and generally has a very short lifetime.
// Documentation: https://github.com/ocornut/imgui_test_engine/wiki/Named-References
// (SUGGESTION: add those constructors to "VA Step Filter" (Visual Assist) or a .natstepfilter file (Visual Studio) so they are skipped by F11 (StepInto)
TestRef :: struct {
    ID_:  ID; // Pre-hashed ID
    Path: *u8; // Relative or absolute path (string pointed to, not owned, as our lifetime is very short)
}

// Debug helper to output a string showing the Path, ID or Debug Label based on what is available (some items only have ID as we couldn't find/store a Path)
// (The size is arbitrary, this is only used for logging info the user/debugger)
TestRefDesc :: struct {
    Buf: [80] u8;

    Constructor :: (this: *TestRefDesc, ref: *TestRef) -> void #cpp_method #foreign imgui_test_engine "??0ImGuiTestRefDesc@@QEAA@AEBUImGuiTestRef@@@Z";
    Constructor :: (this: *TestRefDesc, ref: TestRef) #no_context {
        Constructor(this, *ref);
    }
    Constructor :: (this: *TestRefDesc, ref: *TestRef, item: *TestItemInfo) -> void #cpp_method #foreign imgui_test_engine "??0ImGuiTestRefDesc@@QEAA@AEBUImGuiTestRef@@AEBUImGuiTestItemInfo@@@Z";
    Constructor :: (this: *TestRefDesc, ref: TestRef, item: TestItemInfo) #no_context {
        Constructor(this, *ref, *item);
    }
}

// Named actions. Generally you will call the named helpers e.g. ItemClick(). This is used by shared/low-level functions such as ItemAction().
TestAction :: enum s32 {
    Unknown     :: 0;
    Hover       :: 1;
    Click       :: 2;
    DoubleClick :: 3;
    Check       :: 4;
    Uncheck     :: 5;
    Open        :: 6;
    Close       :: 7;
    Input       :: 8;
    NavActivate :: 9;
    COUNT       :: 10;

    ImGuiTestAction_Unknown     :: Unknown;
    ImGuiTestAction_Hover       :: Hover;
    ImGuiTestAction_Click       :: Click;
    ImGuiTestAction_DoubleClick :: DoubleClick;
    ImGuiTestAction_Check       :: Check;
    ImGuiTestAction_Uncheck     :: Uncheck;
    ImGuiTestAction_Open        :: Open;
    ImGuiTestAction_Close       :: Close;
    ImGuiTestAction_Input       :: Input;
    ImGuiTestAction_NavActivate :: NavActivate;
    ImGuiTestAction_COUNT       :: COUNT;
}

// Generic flags for many ImGuiTestContext functions
// Some flags are only supported by a handful of functions. Check function headers for list of supported flags.
TestOpFlags :: enum_flags s32 {
    None               :: 0x0;
    NoCheckHoveredId   :: 0x2;
    NoError            :: 0x4;
    NoFocusWindow      :: 0x8;
    NoAutoUncollapse   :: 0x10;
    NoAutoOpenFullPath :: 0x20;
    NoYield            :: 0x40;
    IsSecondAttempt    :: 0x80;
    MoveToEdgeL        :: 0x100;
    MoveToEdgeR        :: 0x200;
    MoveToEdgeU        :: 0x400;
    MoveToEdgeD        :: 0x800;
    NoScroll           :: 0x1000;
    NoWaitWhenMoving   :: 0x2000;

    ImGuiTestOpFlags_None               :: None;
    ImGuiTestOpFlags_NoCheckHoveredId   :: NoCheckHoveredId;
    ImGuiTestOpFlags_NoError            :: NoError;
    ImGuiTestOpFlags_NoFocusWindow      :: NoFocusWindow;
    ImGuiTestOpFlags_NoAutoUncollapse   :: NoAutoUncollapse;
    ImGuiTestOpFlags_NoAutoOpenFullPath :: NoAutoOpenFullPath;
    ImGuiTestOpFlags_NoYield            :: NoYield;
    ImGuiTestOpFlags_IsSecondAttempt    :: IsSecondAttempt;
    ImGuiTestOpFlags_MoveToEdgeL        :: MoveToEdgeL;
    ImGuiTestOpFlags_MoveToEdgeR        :: MoveToEdgeR;
    ImGuiTestOpFlags_MoveToEdgeU        :: MoveToEdgeU;
    ImGuiTestOpFlags_MoveToEdgeD        :: MoveToEdgeD;
    ImGuiTestOpFlags_NoScroll           :: NoScroll;
    ImGuiTestOpFlags_NoWaitWhenMoving   :: NoWaitWhenMoving;
}

// Advanced filtering for ItemActionAll()
TestActionFilter :: struct {
    MaxDepth:              s32;
    MaxPasses:             s32;
    MaxItemCountPerDepth:  *s32;
    RequireAllStatusFlags: ItemStatusFlags;
    RequireAnyStatusFlags: ItemStatusFlags;
}

// Helper struct to store various query-able state of an item.
// This facilitate interactions between GuiFunc and TestFunc, since those state are frequently used.
TestGenericItemStatus :: struct {
    RetValue:             s32; // return value
    Hovered:              s32; // result of IsItemHovered()
    HoveredAllowDisabled: s32; // result of IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)
    Active:               s32; // result of IsItemActive()
    Focused:              s32; // result of IsItemFocused()
    Clicked:              s32; // result of IsItemClicked()
    Visible:              s32; // result of IsItemVisible()
    Edited:               s32; // result of IsItemEdited()
    Activated:            s32; // result of IsItemActivated()
    Deactivated:          s32; // result of IsItemDeactivated()
    DeactivatedAfterEdit: s32; // result of IsItemDeactivatedAfterEdit()
}

// Generic structure with various storage fields.
// This is useful for tests to quickly share data between GuiFunc and TestFunc without creating custom data structure.
// If those fields are not enough: using test->SetVarsDataType<>() + ctx->GetVars<>() it is possible to store custom data.
TestGenericVars :: struct {
    // Generic storage with a bit of semantic to make user/test code look neater
    Step:            s32;
    Count:           s32;
    DockId:          ID;
    OwnerId:         ID;
    WindowSize:      ImVec2;
    WindowFlags_:    WindowFlags;
    TableFlags_:     TableFlags;
    PopupFlags_:     PopupFlags;
    InputTextFlags_: InputTextFlags;
    Status:          TestGenericItemStatus;
    Cond_:           Cond;
    ShowWindow1:     bool;
    ShowWindow2:     bool;
    UseClipper:      bool;
    UseViewports:    bool;
    UseMixedValue:   bool;
    Width:           float;
    Pos:             ImVec2;
    Pivot:           ImVec2;
    ItemSize:        ImVec2;
    Color1:          ImVec4;
    Color2:          ImVec4;

    // Generic unnamed storage
    Int1:            s32;
    // Generic unnamed storage
    Int2:            s32;
    // Generic unnamed storage
    IntArray:        [10] s32;
    Float1:          float;
    Float2:          float;
    FloatArray:      [10] float;
    Bool1:           bool;
    Bool2:           bool;
    BoolArray:       [10] bool;
    Id:              ID;
    IdArray:         [10] ID;
    Str1:            [256] u8;
    Str2:            [256] u8;
}

//-------------------------------------------------------------------------
// [SECTION] ImGuiTestContext
// Context for a running ImGuiTest
// This is the interface that most tests will interact with.
//-------------------------------------------------------------------------
TestContext :: struct #type_info_none {
    GenericVars:             TestGenericVars; // Generic variables holder for convenience.
    UserVars:                *void = null; // Access using ctx->GetVars<Type>(). Setup with test->SetVarsDataType<>().

    UiContext:               *ImGuiContext = null; // UI context
    EngineIO:                *TestEngineIO = null; // Test Engine IO/settings
    Test_:                   *Test = null; // Test currently running
    TestOutput_:             *TestOutput = null; // Test output (generally == &Test->Output while executing TestFunc)
    OpFlags:                 TestOpFlags = cast(TestOpFlags).None; // Flags affecting all operation (supported: ImGuiTestOpFlags_NoAutoUncollapse)
    PerfStressAmount:        s32 = 0; // Convenience copy of engine->IO.PerfStressAmount
    FrameCount:              s32 = 0; // Test frame count (restarts from zero every time)
    FirstTestFrameCount:     s32 = 0; // First frame where TestFunc is running (after warm-up frame). This is generally -1 or 0 depending on whether we have warm up enabled
    FirstGuiFrame            := false;
    HasDock                  := false; // #ifdef IMGUI_HAS_DOCK expressed in an easier to test value
    CaptureArgs_:            *CaptureArgs = null; // Capture settings used by ctx->Capture*() functions

    //-------------------------------------------------------------------------
    // [Internal Fields]
    //-------------------------------------------------------------------------
    Engine:                  *TestEngine = null;
    Inputs:                  *TestInputs = null;
    RunFlags:                TestRunFlags = cast(TestRunFlags).None;
    ActiveFunc:              TestActiveFunc = .None; // None/GuiFunc/TestFunc
    RunningTime:             float64 = 0.0; // Amount of wall clock time the Test has been running. Used by safety watchdog.
    ActionDepth:             s32 = 0; // Nested depth of ctx-> function calls (used to decorate log)
    CaptureCounter:          s32 = 0; // Number of captures
    ErrorCounter:            s32 = 0; // Number of errors (generally this maxxes at 1 as most functions will early out)
    Abort                    := false;
    PerfRefDt:               float64 = -1.0;
    PerfIterations:          s32 = 400; // Number of frames for PerfCapture() measurements
    RefStr:                  [256] u8; // Reference window/path over which all named references are based
    RefID:                   ID = 0; // Reference ID over which all named references are based
    RefWindowID:             ID = 0; // ID of a window that contains RefID item
    InputMode:               InputSource = .Mouse; // Prefer interacting with mouse/keyboard/gamepad
    TempString:              ImVector(u8);
    Clipboard:               ImVector(u8); // Private clipboard for the test instance
    ForeignWindowsToHide:    ImVector(*Window);
    DummyItemInfoNull:       TestItemInfo; // Storage for ItemInfoNull()
    CachedLinesPrintedToTTY  := false;

    // Main control
    Finish :: (this: *TestContext, status: TestStatus = .Success) -> void #cpp_method #foreign imgui_test_engine "?Finish@ImGuiTestContext@@QEAAXW4ImGuiTestStatus@@@Z";
    RunChildTest :: (this: *TestContext, test_name: *u8, flags: TestRunFlags = .None) -> TestStatus #cpp_method #foreign imgui_test_engine "?RunChildTest@ImGuiTestContext@@QEAA?AW4ImGuiTestStatus@@PEBDH@Z";

    // Debugging
    SuspendTestFunc :: (this: *TestContext, file: *u8 = null, line: s32 = 0) -> bool #cpp_method #foreign imgui_test_engine "?SuspendTestFunc@ImGuiTestContext@@QEAA_NPEBDH@Z";

    // Logging
    LogEx_CFormat :: (this: *TestContext, level: TestVerboseLevel, flags: TestLogFlags, fmt: *u8, __args: ..Any) -> void #cpp_method #foreign imgui_test_engine "?LogEx@ImGuiTestContext@@QEAAXW4ImGuiTestVerboseLevel@@HPEBDZZ";
    LogEx :: (this: *TestContext, level: TestVerboseLevel, flags: TestLogFlags, fmt: string, __args: ..Any) {
        push_allocator(temp);
        formatted_text_builder: String_Builder;
        print_to_builder(*formatted_text_builder, fmt, ..__args);
        append(*formatted_text_builder, "\0");
        formatted_text := builder_to_string(*formatted_text_builder);
        LogEx_CFormat(this, level, flags, "%s", formatted_text.data);
    } @PrintLike

    LogToTTY :: (this: *TestContext, level: TestVerboseLevel, message: *u8, message_end: *u8 = null) -> void #cpp_method #foreign imgui_test_engine "?LogToTTY@ImGuiTestContext@@QEAAXW4ImGuiTestVerboseLevel@@PEBD1@Z";
    LogToTTY :: (this: *TestContext, level: TestVerboseLevel, message: string) #no_context {
        LogToTTY(this, level, message.data, message.data + message.count);
    }
    LogToDebugger :: (this: *TestContext, level: TestVerboseLevel, message: *u8) -> void #cpp_method #foreign imgui_test_engine "?LogToDebugger@ImGuiTestContext@@QEAAXW4ImGuiTestVerboseLevel@@PEBD@Z";
    LogDebug_CFormat :: (this: *TestContext, fmt: *u8, __args: ..Any) -> void #cpp_method #foreign imgui_test_engine "?LogDebug@ImGuiTestContext@@QEAAXPEBDZZ";
    LogDebug :: (this: *TestContext, fmt: string, __args: ..Any) {
        push_allocator(temp);
        formatted_text_builder: String_Builder;
        print_to_builder(*formatted_text_builder, fmt, ..__args);
        append(*formatted_text_builder, "\0");
        formatted_text := builder_to_string(*formatted_text_builder);
        LogDebug_CFormat(this, "%s", formatted_text.data);
    } @PrintLike
    LogInfo_CFormat :: (this: *TestContext, fmt: *u8, __args: ..Any) -> void #cpp_method #foreign imgui_test_engine "?LogInfo@ImGuiTestContext@@QEAAXPEBDZZ";
    LogInfo :: (this: *TestContext, fmt: string, __args: ..Any) {
        push_allocator(temp);
        formatted_text_builder: String_Builder;
        print_to_builder(*formatted_text_builder, fmt, ..__args);
        append(*formatted_text_builder, "\0");
        formatted_text := builder_to_string(*formatted_text_builder);
        LogInfo_CFormat(this, "%s", formatted_text.data);
    } @PrintLike
    LogWarning_CFormat :: (this: *TestContext, fmt: *u8, __args: ..Any) -> void #cpp_method #foreign imgui_test_engine "?LogWarning@ImGuiTestContext@@QEAAXPEBDZZ";
    LogWarning :: (this: *TestContext, fmt: string, __args: ..Any) {
        push_allocator(temp);
        formatted_text_builder: String_Builder;
        print_to_builder(*formatted_text_builder, fmt, ..__args);
        append(*formatted_text_builder, "\0");
        formatted_text := builder_to_string(*formatted_text_builder);
        LogWarning_CFormat(this, "%s", formatted_text.data);
    } @PrintLike
    LogError_CFormat :: (this: *TestContext, fmt: *u8, __args: ..Any) -> void #cpp_method #foreign imgui_test_engine "?LogError@ImGuiTestContext@@QEAAXPEBDZZ";
    LogError :: (this: *TestContext, fmt: string, __args: ..Any) {
        push_allocator(temp);
        formatted_text_builder: String_Builder;
        print_to_builder(*formatted_text_builder, fmt, ..__args);
        append(*formatted_text_builder, "\0");
        formatted_text := builder_to_string(*formatted_text_builder);
        LogError_CFormat(this, "%s", formatted_text.data);
    } @PrintLike
    LogBasicUiState :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?LogBasicUiState@ImGuiTestContext@@QEAAXXZ";
    LogItemList :: (this: *TestContext, list: *TestItemList) -> void #cpp_method #foreign imgui_test_engine "?LogItemList@ImGuiTestContext@@QEAAXPEAUImGuiTestItemList@@@Z";

    // Yield, Timing
    Yield :: (this: *TestContext, count: s32 = 1) -> void #cpp_method #foreign imgui_test_engine "?Yield@ImGuiTestContext@@QEAAXH@Z";
    Sleep :: (this: *TestContext, time_in_second: float) -> void #cpp_method #foreign imgui_test_engine "?Sleep@ImGuiTestContext@@QEAAXM@Z";
    SleepShort :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?SleepShort@ImGuiTestContext@@QEAAXXZ";
    SleepStandard :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?SleepStandard@ImGuiTestContext@@QEAAXXZ";
    SleepNoSkip :: (this: *TestContext, time_in_second: float, framestep_in_second: float) -> void #cpp_method #foreign imgui_test_engine "?SleepNoSkip@ImGuiTestContext@@QEAAXMM@Z";

    // Base Reference
    // - ItemClick("Window/Button")                --> click "Window/Button"
    // - SetRef("Window"), ItemClick("Button")     --> click "Window/Button"
    // - SetRef("Window"), ItemClick("/Button")    --> click "Window/Button"
    // - SetRef("Window"), ItemClick("//Button")   --> click "/Button"
    // - SetRef("//$FOCUSED"), ItemClick("Button") --> click "Button" in focused window.
    // See https://github.com/ocornut/imgui_test_engine/wiki/Named-References about using ImGuiTestRef in all ImGuiTestContext functions.
    // Note: SetRef() may take multiple frames to complete if specified ref is an item id.
    // Note: SetRef() ignores current reference, so they are always absolute path.
    SetRef :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?SetRef@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    SetRef :: (this: *TestContext, window: *Window) -> void #cpp_method #foreign imgui_test_engine "?SetRef@ImGuiTestContext@@QEAAXPEAUImGuiWindow@@@Z";
    GetRef :: (this: *TestContext) -> TestRef #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?GetRef@ImGuiTestContext@@QEAA?AUImGuiTestRef@@XZ";

    // Windows
    // - Use WindowInfo() to access path to child windows, since the paths are internally mangled.
    // - SetRef(WindowInfo("Parent/Child")->Window) --> set ref to child window.
    WindowInfo :: (this: *TestContext, window_ref: TestRef, flags: TestOpFlags = cast(TestOpFlags).None) -> TestItemInfo #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?WindowInfo@ImGuiTestContext@@QEAA?AUImGuiTestItemInfo@@UImGuiTestRef@@H@Z";
    WindowClose :: (this: *TestContext, window_ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?WindowClose@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    WindowCollapse :: (this: *TestContext, window_ref: TestRef, collapsed: bool) -> void #cpp_method #foreign imgui_test_engine "?WindowCollapse@ImGuiTestContext@@QEAAXUImGuiTestRef@@_N@Z";
    WindowFocus :: (this: *TestContext, window_ref: TestRef, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?WindowFocus@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    WindowBringToFront :: (this: *TestContext, window_ref: TestRef, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?WindowBringToFront@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    WindowMove :: (this: *TestContext, window_ref: TestRef, pos: ImVec2, pivot: ImVec2 = .{0.0, 0.0}, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?WindowMove@ImGuiTestContext@@QEAAXUImGuiTestRef@@UImVec2@@1H@Z";
    WindowResize :: (this: *TestContext, window_ref: TestRef, sz: ImVec2) -> void #cpp_method #foreign imgui_test_engine "?WindowResize@ImGuiTestContext@@QEAAXUImGuiTestRef@@UImVec2@@@Z";
    WindowTeleportToMakePosVisible :: (this: *TestContext, window_ref: TestRef, pos_in_window: ImVec2) -> bool #cpp_method #foreign imgui_test_engine "?WindowTeleportToMakePosVisible@ImGuiTestContext@@QEAA_NUImGuiTestRef@@UImVec2@@@Z";
    GetWindowByRef :: (this: *TestContext, window_ref: TestRef) -> *Window #cpp_method #foreign imgui_test_engine "?GetWindowByRef@ImGuiTestContext@@QEAAPEAUImGuiWindow@@UImGuiTestRef@@@Z";

    // Popups
    PopupCloseOne :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?PopupCloseOne@ImGuiTestContext@@QEAAXXZ";
    PopupCloseAll :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?PopupCloseAll@ImGuiTestContext@@QEAAXXZ";
    PopupGetWindowID :: (this: *TestContext, ref: TestRef) -> ID #cpp_method #foreign imgui_test_engine "?PopupGetWindowID@ImGuiTestContext@@QEAAIUImGuiTestRef@@@Z";

    // Get hash for a decorated ID Path.
    // Note: for windows you may use WindowInfo()
    GetID :: (this: *TestContext, ref: TestRef) -> ID #cpp_method #foreign imgui_test_engine "?GetID@ImGuiTestContext@@QEAAIUImGuiTestRef@@@Z";
    GetID :: (this: *TestContext, ref: TestRef, seed_ref: TestRef) -> ID #cpp_method #foreign imgui_test_engine "?GetID@ImGuiTestContext@@QEAAIUImGuiTestRef@@0@Z";

    // Miscellaneous helpers
    GetPosOnVoid :: (this: *TestContext, viewport: *Viewport) -> ImVec2 #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?GetPosOnVoid@ImGuiTestContext@@QEAA?AUImVec2@@PEAUImGuiViewport@@@Z";
    GetWindowTitlebarPoint :: (this: *TestContext, window_ref: TestRef) -> ImVec2 #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?GetWindowTitlebarPoint@ImGuiTestContext@@QEAA?AUImVec2@@UImGuiTestRef@@@Z";
    GetMainMonitorWorkPos :: (this: *TestContext) -> ImVec2 #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?GetMainMonitorWorkPos@ImGuiTestContext@@QEAA?AUImVec2@@XZ";
    GetMainMonitorWorkSize :: (this: *TestContext) -> ImVec2 #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?GetMainMonitorWorkSize@ImGuiTestContext@@QEAA?AUImVec2@@XZ";

    // Screenshot/Video Captures
    CaptureReset :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?CaptureReset@ImGuiTestContext@@QEAAXXZ";
    CaptureSetExtension :: (this: *TestContext, ext: *u8) -> void #cpp_method #foreign imgui_test_engine "?CaptureSetExtension@ImGuiTestContext@@QEAAXPEBD@Z";
    CaptureAddWindow :: (this: *TestContext, ref: TestRef) -> bool #cpp_method #foreign imgui_test_engine "?CaptureAddWindow@ImGuiTestContext@@QEAA_NUImGuiTestRef@@@Z";
    CaptureScreenshotWindow :: (this: *TestContext, ref: TestRef, capture_flags: s32 = 0) -> void #cpp_method #foreign imgui_test_engine "?CaptureScreenshotWindow@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    CaptureScreenshot :: (this: *TestContext, capture_flags: s32 = 0) -> bool #cpp_method #foreign imgui_test_engine "?CaptureScreenshot@ImGuiTestContext@@QEAA_NH@Z";
    CaptureBeginVideo :: (this: *TestContext) -> bool #cpp_method #foreign imgui_test_engine "?CaptureBeginVideo@ImGuiTestContext@@QEAA_NXZ";
    CaptureEndVideo :: (this: *TestContext) -> bool #cpp_method #foreign imgui_test_engine "?CaptureEndVideo@ImGuiTestContext@@QEAA_NXZ";

    // Mouse inputs
    MouseMove :: (this: *TestContext, ref: TestRef, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?MouseMove@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    MouseMoveToPos :: (this: *TestContext, pos: ImVec2) -> void #cpp_method #foreign imgui_test_engine "?MouseMoveToPos@ImGuiTestContext@@QEAAXUImVec2@@@Z";
    MouseTeleportToPos :: (this: *TestContext, pos: ImVec2, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?MouseTeleportToPos@ImGuiTestContext@@QEAAXUImVec2@@H@Z";
    MouseClick :: (this: *TestContext, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?MouseClick@ImGuiTestContext@@QEAAXH@Z";
    MouseClickMulti :: (this: *TestContext, button: MouseButton, count: s32) -> void #cpp_method #foreign imgui_test_engine "?MouseClickMulti@ImGuiTestContext@@QEAAXHH@Z";
    MouseDoubleClick :: (this: *TestContext, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?MouseDoubleClick@ImGuiTestContext@@QEAAXH@Z";
    MouseDown :: (this: *TestContext, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?MouseDown@ImGuiTestContext@@QEAAXH@Z";
    MouseUp :: (this: *TestContext, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?MouseUp@ImGuiTestContext@@QEAAXH@Z";
    MouseLiftDragThreshold :: (this: *TestContext, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?MouseLiftDragThreshold@ImGuiTestContext@@QEAAXH@Z";
    MouseDragWithDelta :: (this: *TestContext, delta: ImVec2, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?MouseDragWithDelta@ImGuiTestContext@@QEAAXUImVec2@@H@Z";
    MouseWheel :: (this: *TestContext, delta: ImVec2) -> void #cpp_method #foreign imgui_test_engine "?MouseWheel@ImGuiTestContext@@QEAAXUImVec2@@@Z";

    MouseMoveToVoid :: (this: *TestContext, viewport: *Viewport = null) -> void #cpp_method #foreign imgui_test_engine "?MouseMoveToVoid@ImGuiTestContext@@QEAAXPEAUImGuiViewport@@@Z";
    MouseClickOnVoid :: (this: *TestContext, button: MouseButton = .Left, viewport: *Viewport = null) -> void #cpp_method #foreign imgui_test_engine "?MouseClickOnVoid@ImGuiTestContext@@QEAAXHPEAUImGuiViewport@@@Z";
    FindHoveredWindowAtPos :: (this: *TestContext, pos: *ImVec2) -> *Window #cpp_method #foreign imgui_test_engine "?FindHoveredWindowAtPos@ImGuiTestContext@@QEAAPEAUImGuiWindow@@AEBUImVec2@@@Z";
    FindHoveredWindowAtPos :: (this: *TestContext, pos: ImVec2) -> *Window #no_context {
        return FindHoveredWindowAtPos(this, *pos);
    }
    FindExistingVoidPosOnViewport :: (this: *TestContext, viewport: *Viewport, out: *ImVec2) -> bool #cpp_method #foreign imgui_test_engine "?FindExistingVoidPosOnViewport@ImGuiTestContext@@QEAA_NPEAUImGuiViewport@@PEAUImVec2@@@Z";

    // Mouse inputs: Viewports
    // - This is automatically called by SetRef() and any mouse action taking an item reference (e.g. ItemClick("button"), MouseClick("button"))
    // - But when using raw position directy e.g. MouseMoveToPos() / MouseTeleportToPos() without referring to the parent window before, this needs to be set.
    MouseSetViewport :: (this: *TestContext, window: *Window) -> void #cpp_method #foreign imgui_test_engine "?MouseSetViewport@ImGuiTestContext@@QEAAXPEAUImGuiWindow@@@Z";
    MouseSetViewportID :: (this: *TestContext, viewport_id: ID) -> void #cpp_method #foreign imgui_test_engine "?MouseSetViewportID@ImGuiTestContext@@QEAAXI@Z";

    // Keyboard inputs
    KeyDown :: (this: *TestContext, key_chord: KeyChord) -> void #cpp_method #foreign imgui_test_engine "?KeyDown@ImGuiTestContext@@QEAAXH@Z";
    KeyUp :: (this: *TestContext, key_chord: KeyChord) -> void #cpp_method #foreign imgui_test_engine "?KeyUp@ImGuiTestContext@@QEAAXH@Z";
    KeyPress :: (this: *TestContext, key_chord: KeyChord, count: s32 = 1) -> void #cpp_method #foreign imgui_test_engine "?KeyPress@ImGuiTestContext@@QEAAXHH@Z";
    KeyHold :: (this: *TestContext, key_chord: KeyChord, time: float) -> void #cpp_method #foreign imgui_test_engine "?KeyHold@ImGuiTestContext@@QEAAXHM@Z";
    KeySetEx :: (this: *TestContext, key_chord: KeyChord, is_down: bool, time: float) -> void #cpp_method #foreign imgui_test_engine "?KeySetEx@ImGuiTestContext@@QEAAXH_NM@Z";
    KeyChars :: (this: *TestContext, chars: *u8) -> void #cpp_method #foreign imgui_test_engine "?KeyChars@ImGuiTestContext@@QEAAXPEBD@Z";
    KeyCharsAppend :: (this: *TestContext, chars: *u8) -> void #cpp_method #foreign imgui_test_engine "?KeyCharsAppend@ImGuiTestContext@@QEAAXPEBD@Z";
    KeyCharsAppendEnter :: (this: *TestContext, chars: *u8) -> void #cpp_method #foreign imgui_test_engine "?KeyCharsAppendEnter@ImGuiTestContext@@QEAAXPEBD@Z";
    KeyCharsReplace :: (this: *TestContext, chars: *u8) -> void #cpp_method #foreign imgui_test_engine "?KeyCharsReplace@ImGuiTestContext@@QEAAXPEBD@Z";
    KeyCharsReplaceEnter :: (this: *TestContext, chars: *u8) -> void #cpp_method #foreign imgui_test_engine "?KeyCharsReplaceEnter@ImGuiTestContext@@QEAAXPEBD@Z";

    // Navigation inputs
    // FIXME: Need some redesign/refactoring:
    // - This was initially intended to: replace mouse action with keyboard/gamepad
    // - Abstract keyboard vs gamepad actions
    // However this is widely inconsistent and unfinished at this point.
    SetInputMode :: (this: *TestContext, input_mode: InputSource) -> void #cpp_method #foreign imgui_test_engine "?SetInputMode@ImGuiTestContext@@QEAAXW4ImGuiInputSource@@@Z";
    NavMoveTo :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?NavMoveTo@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    NavActivate :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?NavActivate@ImGuiTestContext@@QEAAXXZ";
    NavInput :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?NavInput@ImGuiTestContext@@QEAAXXZ";

    // Scrolling
    ScrollTo :: (this: *TestContext, ref: TestRef, axis: Axis, scroll_v: float, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?ScrollTo@ImGuiTestContext@@QEAAXUImGuiTestRef@@W4ImGuiAxis@@MH@Z";

    ScrollToTop :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ScrollToTop@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    ScrollToBottom :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ScrollToBottom@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    ScrollToPos :: (this: *TestContext, window_ref: TestRef, pos_v: float, axis: Axis, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?ScrollToPos@ImGuiTestContext@@QEAAXUImGuiTestRef@@MW4ImGuiAxis@@H@Z";
    ScrollToPosX :: (this: *TestContext, window_ref: TestRef, pos_x: float) -> void #cpp_method #foreign imgui_test_engine "?ScrollToPosX@ImGuiTestContext@@QEAAXUImGuiTestRef@@M@Z";
    ScrollToPosY :: (this: *TestContext, window_ref: TestRef, pos_y: float) -> void #cpp_method #foreign imgui_test_engine "?ScrollToPosY@ImGuiTestContext@@QEAAXUImGuiTestRef@@M@Z";
    ScrollToItem :: (this: *TestContext, ref: TestRef, axis: Axis, flags: TestOpFlags = cast(TestOpFlags).None) -> void #cpp_method #foreign imgui_test_engine "?ScrollToItem@ImGuiTestContext@@QEAAXUImGuiTestRef@@W4ImGuiAxis@@H@Z";
    ScrollToItemX :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ScrollToItemX@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    ScrollToItemY :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ScrollToItemY@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    ScrollToTabItem :: (this: *TestContext, tab_bar: *TabBar, tab_id: ID) -> void #cpp_method #foreign imgui_test_engine "?ScrollToTabItem@ImGuiTestContext@@QEAAXPEAUImGuiTabBar@@I@Z";

    // Low-level queries
    // - ItemInfo queries never returns nullptr! Instead they return an empty instance (info->IsEmpty(), info->ID == 0) and set contexted as errored.
    // - You can use ImGuiTestOpFlags_NoError to do a query without marking context as errored. This is what ItemExists() does.
    ItemInfo :: (this: *TestContext, ref: TestRef, flags: TestOpFlags = cast(TestOpFlags).None) -> TestItemInfo #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?ItemInfo@ImGuiTestContext@@QEAA?AUImGuiTestItemInfo@@UImGuiTestRef@@H@Z";
    ItemInfoOpenFullPath :: (this: *TestContext, ref: TestRef, flags: TestOpFlags = cast(TestOpFlags).None) -> TestItemInfo #cpp_method #cpp_return_type_is_non_pod #foreign imgui_test_engine "?ItemInfoOpenFullPath@ImGuiTestContext@@QEAA?AUImGuiTestItemInfo@@UImGuiTestRef@@H@Z";
    ItemInfoHandleWildcardSearch :: (this: *TestContext, wildcard_prefix_start: *u8, wildcard_prefix_end: *u8, wildcard_suffix_start: *u8) -> ID #cpp_method #foreign imgui_test_engine "?ItemInfoHandleWildcardSearch@ImGuiTestContext@@QEAAIPEBD00@Z";

    GatherItems :: (this: *TestContext, out_list: *TestItemList, parent: TestRef, depth: s32 = -1) -> void #cpp_method #foreign imgui_test_engine "?GatherItems@ImGuiTestContext@@QEAAXPEAUImGuiTestItemList@@UImGuiTestRef@@H@Z";

    // Item/Widgets manipulation
    ItemAction :: (this: *TestContext, action: TestAction, ref: TestRef, flags: TestOpFlags = .None, action_arg: *void = null) -> void #cpp_method #foreign imgui_test_engine "?ItemAction@ImGuiTestContext@@QEAAXW4ImGuiTestAction@@UImGuiTestRef@@HPEAX@Z";

    // Item/Widgets: Batch actions over an entire scope
    ItemActionAll :: (this: *TestContext, action: TestAction, ref_parent: TestRef, filter: *TestActionFilter = null) -> void #cpp_method #foreign imgui_test_engine "?ItemActionAll@ImGuiTestContext@@QEAAXW4ImGuiTestAction@@UImGuiTestRef@@PEBUImGuiTestActionFilter@@@Z";
    ItemOpenAll :: (this: *TestContext, ref_parent: TestRef, depth: s32 = -1, passes: s32 = -1) -> void #cpp_method #foreign imgui_test_engine "?ItemOpenAll@ImGuiTestContext@@QEAAXUImGuiTestRef@@HH@Z";
    ItemCloseAll :: (this: *TestContext, ref_parent: TestRef, depth: s32 = -1, passes: s32 = -1) -> void #cpp_method #foreign imgui_test_engine "?ItemCloseAll@ImGuiTestContext@@QEAAXUImGuiTestRef@@HH@Z";

    // Item/Widgets: Helpers to easily set a value
    ItemInputValue :: (this: *TestContext, ref: TestRef, v: s32) -> void #cpp_method #foreign imgui_test_engine "?ItemInputValue@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    ItemInputValue :: (this: *TestContext, ref: TestRef, f: float) -> void #cpp_method #foreign imgui_test_engine "?ItemInputValue@ImGuiTestContext@@QEAAXUImGuiTestRef@@M@Z";
    ItemInputValue :: (this: *TestContext, ref: TestRef, str: *u8) -> void #cpp_method #foreign imgui_test_engine "?ItemInputValue@ImGuiTestContext@@QEAAXUImGuiTestRef@@PEBD@Z";

    // Item/Widgets: Helpers to easily read a value by selecting Slider/Drag/Input text, copying it and parsing it.
    // - This requires the item to be selectable (we will later provide helpers that works in more general manner)
    // - (this temporarily use the internal test clipboard, but original clipboard value is restored afterwards)
    // See https://github.com/ocornut/imgui_test_engine/wiki/Automation-API#accessing-your-data
    ItemReadAsInt :: (this: *TestContext, ref: TestRef) -> s32 #cpp_method #foreign imgui_test_engine "?ItemReadAsInt@ImGuiTestContext@@QEAAHUImGuiTestRef@@@Z";
    ItemReadAsFloat :: (this: *TestContext, ref: TestRef) -> float #cpp_method #foreign imgui_test_engine "?ItemReadAsFloat@ImGuiTestContext@@QEAAMUImGuiTestRef@@@Z";
    ItemReadAsScalar :: (this: *TestContext, ref: TestRef, data_type: DataType, out_data: *void, flags: TestOpFlags = cast(TestOpFlags).None) -> bool #cpp_method #foreign imgui_test_engine "?ItemReadAsScalar@ImGuiTestContext@@QEAA_NUImGuiTestRef@@HPEAXH@Z";
    ItemReadAsString :: (this: *TestContext, ref: TestRef) -> *u8 #cpp_method #foreign imgui_test_engine "?ItemReadAsString@ImGuiTestContext@@QEAAPEBDUImGuiTestRef@@@Z";
    ItemReadAsString :: (this: *TestContext, ref: TestRef, out_buf: *u8, out_buf_size: u64) -> u64 #cpp_method #foreign imgui_test_engine "?ItemReadAsString@ImGuiTestContext@@QEAA_KUImGuiTestRef@@PEAD_K@Z";

    // Item/Widgets: Status query
    ItemExists :: (this: *TestContext, ref: TestRef) -> bool #cpp_method #foreign imgui_test_engine "?ItemExists@ImGuiTestContext@@QEAA_NUImGuiTestRef@@@Z";
    ItemIsChecked :: (this: *TestContext, ref: TestRef) -> bool #cpp_method #foreign imgui_test_engine "?ItemIsChecked@ImGuiTestContext@@QEAA_NUImGuiTestRef@@@Z";
    ItemIsOpened :: (this: *TestContext, ref: TestRef) -> bool #cpp_method #foreign imgui_test_engine "?ItemIsOpened@ImGuiTestContext@@QEAA_NUImGuiTestRef@@@Z";
    ItemIsVisible :: (this: *TestContext, ref: TestRef) -> bool #cpp_method #foreign imgui_test_engine "?ItemIsVisible@ImGuiTestContext@@QEAA_NUImGuiTestRef@@@Z";
    ItemMakeVisible :: (this: *TestContext, ref: TestRef, flags: TestOpFlags) -> void #cpp_method #foreign imgui_test_engine "?ItemMakeVisible@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    ItemVerifyCheckedIfAlive :: (this: *TestContext, ref: TestRef, checked: bool) -> void #cpp_method #foreign imgui_test_engine "?ItemVerifyCheckedIfAlive@ImGuiTestContext@@QEAAXUImGuiTestRef@@_N@Z";

    // Item/Widgets: Drag and Mouse operations
    ItemHold :: (this: *TestContext, ref: TestRef, time: float) -> void #cpp_method #foreign imgui_test_engine "?ItemHold@ImGuiTestContext@@QEAAXUImGuiTestRef@@M@Z";
    ItemHoldForFrames :: (this: *TestContext, ref: TestRef, frames: s32) -> void #cpp_method #foreign imgui_test_engine "?ItemHoldForFrames@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    ItemDragOverAndHold :: (this: *TestContext, ref_src: TestRef, ref_dst: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ItemDragOverAndHold@ImGuiTestContext@@QEAAXUImGuiTestRef@@0@Z";
    ItemDragAndDrop :: (this: *TestContext, ref_src: TestRef, ref_dst: TestRef, button: MouseButton = .Left) -> void #cpp_method #foreign imgui_test_engine "?ItemDragAndDrop@ImGuiTestContext@@QEAAXUImGuiTestRef@@0H@Z";
    ItemDragToPos :: (this: *TestContext, ref_src: TestRef, pos: *ImVec2) -> void #cpp_method #foreign imgui_test_engine "?ItemDragToPos@ImGuiTestContext@@QEAAXUImGuiTestRef@@AEBUImVec2@@@Z";
    ItemDragToPos :: (this: *TestContext, ref_src: TestRef, pos: ImVec2) #no_context {
        ItemDragToPos(this, ref_src, *pos);
    }
    ItemDragWithDelta :: (this: *TestContext, ref_src: TestRef, pos_delta: *ImVec2) -> void #cpp_method #foreign imgui_test_engine "?ItemDragWithDelta@ImGuiTestContext@@QEAAXUImGuiTestRef@@AEBUImVec2@@@Z";
    ItemDragWithDelta :: (this: *TestContext, ref_src: TestRef, pos_delta: ImVec2) #no_context {
        ItemDragWithDelta(this, ref_src, *pos_delta);
    }

    // Helpers for Tab Bars widgets
    TabClose :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?TabClose@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    TabBarCompareOrder :: (this: *TestContext, tab_bar: *TabBar, tab_order: **u8) -> bool #cpp_method #foreign imgui_test_engine "?TabBarCompareOrder@ImGuiTestContext@@QEAA_NPEAUImGuiTabBar@@PEAPEBD@Z";

    // Helpers for MenuBar and Menus widgets
    // - e.g. MenuCheck("File/Options/Enable grid"); // Access menu in current ref window.
    // - e.g. MenuClick("//Window/File/Quit");       // Access menu in another window.
    MenuAction :: (this: *TestContext, action: TestAction, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?MenuAction@ImGuiTestContext@@QEAAXW4ImGuiTestAction@@UImGuiTestRef@@@Z";
    MenuActionAll :: (this: *TestContext, action: TestAction, ref_parent: TestRef) -> void #cpp_method #foreign imgui_test_engine "?MenuActionAll@ImGuiTestContext@@QEAAXW4ImGuiTestAction@@UImGuiTestRef@@@Z";

    // Helpers for Combo Boxes
    ComboClick :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ComboClick@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    ComboClickAll :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?ComboClickAll@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";

    // Helpers for Tables
    TableOpenContextMenu :: (this: *TestContext, ref: TestRef, column_n: s32 = -1) -> void #cpp_method #foreign imgui_test_engine "?TableOpenContextMenu@ImGuiTestContext@@QEAAXUImGuiTestRef@@H@Z";
    TableClickHeader :: (this: *TestContext, ref: TestRef, label: *u8, key_mods: KeyChord = 0) -> SortDirection #cpp_method #foreign imgui_test_engine "?TableClickHeader@ImGuiTestContext@@QEAA?AW4ImGuiSortDirection@@UImGuiTestRef@@PEBDH@Z";
    TableSetColumnEnabled :: (this: *TestContext, ref: TestRef, column_n: s32, enabled: bool) -> void #cpp_method #foreign imgui_test_engine "?TableSetColumnEnabled@ImGuiTestContext@@QEAAXUImGuiTestRef@@H_N@Z";
    TableSetColumnEnabled :: (this: *TestContext, ref: TestRef, label: *u8, enabled: bool) -> void #cpp_method #foreign imgui_test_engine "?TableSetColumnEnabled@ImGuiTestContext@@QEAAXUImGuiTestRef@@PEBD_N@Z";
    TableResizeColumn :: (this: *TestContext, ref: TestRef, column_n: s32, width: float) -> void #cpp_method #foreign imgui_test_engine "?TableResizeColumn@ImGuiTestContext@@QEAAXUImGuiTestRef@@HM@Z";
    TableResizeColumn :: (this: *TestContext, ref: TestRef, label: *u8, width: float) -> void #cpp_method #foreign imgui_test_engine "?TableResizeColumn@ImGuiTestContext@@QEAAXUImGuiTestRef@@PEBDM@Z";
    TableGetSortSpecs :: (this: *TestContext, ref: TestRef) -> *TableSortSpecs #cpp_method #foreign imgui_test_engine "?TableGetSortSpecs@ImGuiTestContext@@QEAAPEBUImGuiTableSortSpecs@@UImGuiTestRef@@@Z";

    ViewportPlatform_SetWindowPos :: (this: *TestContext, viewport: *Viewport, pos: *ImVec2) -> void #cpp_method #foreign imgui_test_engine "?ViewportPlatform_SetWindowPos@ImGuiTestContext@@QEAAXPEAUImGuiViewport@@AEBUImVec2@@@Z";
    ViewportPlatform_SetWindowPos :: (this: *TestContext, viewport: *Viewport, pos: ImVec2) #no_context {
        ViewportPlatform_SetWindowPos(this, viewport, *pos);
    }
    ViewportPlatform_SetWindowSize :: (this: *TestContext, viewport: *Viewport, size: *ImVec2) -> void #cpp_method #foreign imgui_test_engine "?ViewportPlatform_SetWindowSize@ImGuiTestContext@@QEAAXPEAUImGuiViewport@@AEBUImVec2@@@Z";
    ViewportPlatform_SetWindowSize :: (this: *TestContext, viewport: *Viewport, size: ImVec2) #no_context {
        ViewportPlatform_SetWindowSize(this, viewport, *size);
    }
    ViewportPlatform_SetWindowFocus :: (this: *TestContext, viewport: *Viewport) -> void #cpp_method #foreign imgui_test_engine "?ViewportPlatform_SetWindowFocus@ImGuiTestContext@@QEAAXPEAUImGuiViewport@@@Z";
    ViewportPlatform_CloseWindow :: (this: *TestContext, viewport: *Viewport) -> void #cpp_method #foreign imgui_test_engine "?ViewportPlatform_CloseWindow@ImGuiTestContext@@QEAAXPEAUImGuiViewport@@@Z";

    DockClear_CFormat :: (this: *TestContext, window_name: *u8, __args: ..Any) -> void #cpp_method #foreign imgui_test_engine "?DockClear@ImGuiTestContext@@QEAAXPEBDZZ";
    DockClear :: (this: *TestContext, window_name: string, __args: ..Any) {
        push_allocator(temp);
        formatted_text_builder: String_Builder;
        print_to_builder(*formatted_text_builder, window_name, ..__args);
        append(*formatted_text_builder, "\0");
        formatted_text := builder_to_string(*formatted_text_builder);
        DockClear_CFormat(this, "%s", formatted_text.data);
    } @PrintLike
    DockInto :: (this: *TestContext, src_id: TestRef, dst_id: TestRef, split_dir: Dir = .None, is_outer_docking := false, flags: TestOpFlags = .None) -> void #cpp_method #foreign imgui_test_engine "?DockInto@ImGuiTestContext@@QEAAXUImGuiTestRef@@0W4ImGuiDir@@_NH@Z";
    UndockNode :: (this: *TestContext, dock_id: ID) -> void #cpp_method #foreign imgui_test_engine "?UndockNode@ImGuiTestContext@@QEAAXI@Z";
    UndockWindow :: (this: *TestContext, window_name: *u8) -> void #cpp_method #foreign imgui_test_engine "?UndockWindow@ImGuiTestContext@@QEAAXPEBD@Z";
    WindowIsUndockedOrStandalone :: (this: *TestContext, window: *Window) -> bool #cpp_method #foreign imgui_test_engine "?WindowIsUndockedOrStandalone@ImGuiTestContext@@QEAA_NPEAUImGuiWindow@@@Z";
    DockIdIsUndockedOrStandalone :: (this: *TestContext, dock_id: ID) -> bool #cpp_method #foreign imgui_test_engine "?DockIdIsUndockedOrStandalone@ImGuiTestContext@@QEAA_NI@Z";
    DockNodeHideTabBar :: (this: *TestContext, node: *DockNode, hidden: bool) -> void #cpp_method #foreign imgui_test_engine "?DockNodeHideTabBar@ImGuiTestContext@@QEAAXPEAUImGuiDockNode@@_N@Z";

    // Performances Measurement (use along with Dear ImGui Perf Tool)
    PerfCalcRef :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?PerfCalcRef@ImGuiTestContext@@QEAAXXZ";
    PerfCapture :: (this: *TestContext, category: *u8 = null, test_name: *u8 = null, csv_file: *u8 = null) -> void #cpp_method #foreign imgui_test_engine "?PerfCapture@ImGuiTestContext@@QEAAXPEBD00@Z";

    // Obsoleted 2022/10/11
    GetIDByInt :: (this: *TestContext, n: s32) -> ID #cpp_method #foreign imgui_test_engine "?GetIDByInt@ImGuiTestContext@@QEAAIH@Z";
    GetIDByInt :: (this: *TestContext, n: s32, seed_ref: TestRef) -> ID #cpp_method #foreign imgui_test_engine "?GetIDByInt@ImGuiTestContext@@QEAAIHUImGuiTestRef@@@Z";
    GetIDByPtr :: (this: *TestContext, p: *void) -> ID #cpp_method #foreign imgui_test_engine "?GetIDByPtr@ImGuiTestContext@@QEAAIPEAX@Z";
    GetIDByPtr :: (this: *TestContext, p: *void, seed_ref: TestRef) -> ID #cpp_method #foreign imgui_test_engine "?GetIDByPtr@ImGuiTestContext@@QEAAIPEAXUImGuiTestRef@@@Z";

    // [Internal]
    _ScrollVerifyScrollMax :: (this: *TestContext, ref: TestRef) -> void #cpp_method #foreign imgui_test_engine "?_ScrollVerifyScrollMax@ImGuiTestContext@@QEAAXUImGuiTestRef@@@Z";
    _MakeAimingSpaceOverPos :: (this: *TestContext, viewport: *Viewport, over_window: *Window, over_pos: *ImVec2) -> void #cpp_method #foreign imgui_test_engine "?_MakeAimingSpaceOverPos@ImGuiTestContext@@QEAAXPEAUImGuiViewport@@PEAUImGuiWindow@@AEBUImVec2@@@Z";
    _MakeAimingSpaceOverPos :: (this: *TestContext, viewport: *Viewport, over_window: *Window, over_pos: ImVec2) #no_context {
        _MakeAimingSpaceOverPos(this, viewport, over_window, *over_pos);
    }
    _ForeignWindowsHideOverPos :: (this: *TestContext, pos: *ImVec2, ignore_list: **Window) -> void #cpp_method #foreign imgui_test_engine "?_ForeignWindowsHideOverPos@ImGuiTestContext@@QEAAXAEBUImVec2@@PEAPEAUImGuiWindow@@@Z";
    _ForeignWindowsHideOverPos :: (this: *TestContext, pos: ImVec2, ignore_list: **Window) #no_context {
        _ForeignWindowsHideOverPos(this, *pos, ignore_list);
    }
    _ForeignWindowsUnhideAll :: (this: *TestContext) -> void #cpp_method #foreign imgui_test_engine "?_ForeignWindowsUnhideAll@ImGuiTestContext@@QEAAXXZ";
}

// Functions
TestEngine_ShowTestEngineWindows :: (engine: *TestEngine, p_open: *bool) -> void #foreign imgui_test_engine "?ImGuiTestEngine_ShowTestEngineWindows@@YAXPEAUImGuiTestEngine@@PEA_N@Z";
TestEngine_OpenSourceFile :: (engine: *TestEngine, source_filename: *u8, source_line_no: s32) -> void #foreign imgui_test_engine "?ImGuiTestEngine_OpenSourceFile@@YAXPEAUImGuiTestEngine@@PEBDH@Z";

//-------------------------------------------------------------------------
// Functions
//-------------------------------------------------------------------------
TestEngine_PrintResultSummary :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_PrintResultSummary@@YAXPEAUImGuiTestEngine@@@Z";

TestEngine_Export :: (engine: *TestEngine) -> void #foreign imgui_test_engine "?ImGuiTestEngine_Export@@YAXPEAUImGuiTestEngine@@@Z";
TestEngine_ExportEx :: (engine: *TestEngine, format: TestEngineExportFormat, filename: *u8) -> void #foreign imgui_test_engine "?ImGuiTestEngine_ExportEx@@YAXPEAUImGuiTestEngine@@W4ImGuiTestEngineExportFormat@@PEBD@Z";

Str :: struct {}

//-----------------------------------------------------------------------------
// Hashing Helpers
//-----------------------------------------------------------------------------
ImHashDecoratedPath :: (str: *u8, str_end: *u8 = null, seed: ID = 0) -> ID #foreign imgui_test_engine "?ImHashDecoratedPath@@YAIPEBD0I@Z";
ImHashDecoratedPath :: (str: string, seed: ID = 0) -> ID #no_context {
    return ImHashDecoratedPath(str.data, str.data + str.count, seed);
}
ImFindNextDecoratedPartInPath :: (str: *u8, str_end: *u8 = null) -> *u8 #foreign imgui_test_engine "?ImFindNextDecoratedPartInPath@@YAPEBDPEBD0@Z";
ImFindNextDecoratedPartInPath :: (str: string) -> *u8 #no_context {
    return ImFindNextDecoratedPartInPath(str.data, str.data + str.count);
}

//-----------------------------------------------------------------------------
// File/Directory Helpers
//-----------------------------------------------------------------------------
ImFileExist :: (filename: *u8) -> bool #foreign imgui_test_engine "?ImFileExist@@YA_NPEBD@Z";
ImFileDelete :: (filename: *u8) -> bool #foreign imgui_test_engine "?ImFileDelete@@YA_NPEBD@Z";
ImFileCreateDirectoryChain :: (path: *u8, path_end: *u8 = null) -> bool #foreign imgui_test_engine "?ImFileCreateDirectoryChain@@YA_NPEBD0@Z";
ImFileCreateDirectoryChain :: (path: string) -> bool #no_context {
    return ImFileCreateDirectoryChain(path.data, path.data + path.count);
}
ImFileFindInParents :: (sub_path: *u8, max_parent_count: s32, output: *Str) -> bool #foreign imgui_test_engine "?ImFileFindInParents@@YA_NPEBDHPEAVStr@@@Z";
ImFileLoadSourceBlurb :: (filename: *u8, line_no_start: s32, line_no_end: s32, out_buf: *TextBuffer) -> bool #foreign imgui_test_engine "?ImFileLoadSourceBlurb@@YA_NPEBDHHPEAUImGuiTextBuffer@@@Z";

// Those are strictly string manipulation functions
ImPathFindFilename :: (path: *u8, path_end: *u8 = null) -> *u8 #foreign imgui_test_engine "?ImPathFindFilename@@YAPEBDPEBD0@Z";
ImPathFindFilename :: (path: string) -> *u8 #no_context {
    return ImPathFindFilename(path.data, path.data + path.count);
}
ImPathFindExtension :: (path: *u8, path_end: *u8 = null) -> *u8 #foreign imgui_test_engine "?ImPathFindExtension@@YAPEBDPEBD0@Z";
ImPathFindExtension :: (path: string) -> *u8 #no_context {
    return ImPathFindExtension(path.data, path.data + path.count);
}
ImPathFixSeparatorsForCurrentOS :: (buf: *u8) -> void #foreign imgui_test_engine "?ImPathFixSeparatorsForCurrentOS@@YAXPEAD@Z";

//-----------------------------------------------------------------------------
// String Helpers
//-----------------------------------------------------------------------------
ImStrReplace :: (s: *Str, find: *u8, repl: *u8) -> void #foreign imgui_test_engine "?ImStrReplace@@YAXPEAVStr@@PEBD1@Z";
ImStrchrRangeWithEscaping :: (str: *u8, str_end: *u8, find_c: u8) -> *u8 #foreign imgui_test_engine "?ImStrchrRangeWithEscaping@@YAPEBDPEBD0D@Z";
ImStrchrRangeWithEscaping :: (str: string, find_c: u8) -> *u8 #no_context {
    return ImStrchrRangeWithEscaping(str.data, str.data + str.count, find_c);
}
ImStrXmlEscape :: (s: *Str) -> void #foreign imgui_test_engine "?ImStrXmlEscape@@YAXPEAVStr@@@Z";
ImStrBase64Encode :: (src: *u8, dst: *u8, length: s32) -> s32 #foreign imgui_test_engine "?ImStrBase64Encode@@YAHPEBEPEADH@Z";
ImStrTrimTrailingZeroesFromFloat :: (buf: *u8, buf_end: *u8) -> void #foreign imgui_test_engine "?ImStrTrimTrailingZeroesFromFloat@@YAXPEAD0@Z";
ImStrTrimTrailingZeroesFromFloat :: (buf: string) #no_context {
    ImStrTrimTrailingZeroesFromFloat(buf.data, buf.data + buf.count);
}

//-----------------------------------------------------------------------------
// Parsing Helpers
//-----------------------------------------------------------------------------
ImParseExtractArgcArgvFromCommandLine :: (out_argc: *s32, out_argv: ***u8, cmd_line: *u8) -> void #foreign imgui_test_engine "?ImParseExtractArgcArgvFromCommandLine@@YAXPEAHPEAPEAPEBDPEBD@Z";
ImParseFindIniSection :: (ini_config: *u8, header: *u8, result: *ImVector(u8)) -> bool #foreign imgui_test_engine "?ImParseFindIniSection@@YA_NPEBD0PEAU?$ImVector@D@@@Z";

//-----------------------------------------------------------------------------
// Time Helpers
//-----------------------------------------------------------------------------
ImTimeGetInMicroseconds :: () -> u64 #foreign imgui_test_engine "?ImTimeGetInMicroseconds@@YA_KXZ";
ImTimestampToISO8601 :: (timestamp_us: u64, out_date: *Str) -> void #foreign imgui_test_engine "?ImTimestampToISO8601@@YAX_KPEAVStr@@@Z";

//-----------------------------------------------------------------------------
// Threading Helpers
//-----------------------------------------------------------------------------
ImThreadSleepInMilliseconds :: (ms: s32) -> void #foreign imgui_test_engine "?ImThreadSleepInMilliseconds@@YAXH@Z";
ImThreadSetCurrentThreadDescription :: (description: *u8) -> void #foreign imgui_test_engine "?ImThreadSetCurrentThreadDescription@@YAXPEBD@Z";

// All the pointers are expect to be literals/persistent
ImBuildInfo :: struct {
    Type:     *u8 = "";
    Cpu:      *u8 = "";
    OS:       *u8 = "";
    Compiler: *u8 = "";
    Date:     [32] u8; // "YYYY-MM-DD"
    Time:     *u8 = "";
}

ImBuildGetCompilationInfo :: () -> *ImBuildInfo #foreign imgui_test_engine "?ImBuildGetCompilationInfo@@YAPEBUImBuildInfo@@XZ";
ImBuildFindGitBranchName :: (git_repo_path: *u8, branch_name: *Str) -> bool #foreign imgui_test_engine "?ImBuildFindGitBranchName@@YA_NPEBDPEAVStr@@@Z";

//-----------------------------------------------------------------------------
// Operating System Helpers
//-----------------------------------------------------------------------------
ImOsConsoleStream :: enum s32 {
    StandardOutput :: 0;
    StandardError  :: 1;

    ImOsConsoleStream_StandardOutput :: StandardOutput;
    ImOsConsoleStream_StandardError  :: StandardError;
}

ImOsConsoleTextColor :: enum s32 {
    Black        :: 0;
    White        :: 1;
    BrightWhite  :: 2;
    BrightRed    :: 3;
    BrightGreen  :: 4;
    BrightBlue   :: 5;
    BrightYellow :: 6;

    ImOsConsoleTextColor_Black        :: Black;
    ImOsConsoleTextColor_White        :: White;
    ImOsConsoleTextColor_BrightWhite  :: BrightWhite;
    ImOsConsoleTextColor_BrightRed    :: BrightRed;
    ImOsConsoleTextColor_BrightGreen  :: BrightGreen;
    ImOsConsoleTextColor_BrightBlue   :: BrightBlue;
    ImOsConsoleTextColor_BrightYellow :: BrightYellow;
}

ImOsCreateProcess :: (cmd_line: *u8) -> bool #foreign imgui_test_engine "?ImOsCreateProcess@@YA_NPEBD@Z";
ImOsPOpen :: (cmd_line: *u8, mode: *u8) -> *FILE #foreign imgui_test_engine "?ImOsPOpen@@YAPEAU_iobuf@@PEBD0@Z";
ImOsPClose :: (fp: *FILE) -> void #foreign imgui_test_engine "?ImOsPClose@@YAXPEAU_iobuf@@@Z";
ImOsOpenInShell :: (path: *u8) -> void #foreign imgui_test_engine "?ImOsOpenInShell@@YAXPEBD@Z";
ImOsIsDebuggerPresent :: () -> bool #foreign imgui_test_engine "?ImOsIsDebuggerPresent@@YA_NXZ";
ImOsOutputDebugString :: (message: *u8) -> void #foreign imgui_test_engine "?ImOsOutputDebugString@@YAXPEBD@Z";
ImOsConsoleSetTextColor :: (stream: ImOsConsoleStream, color: ImOsConsoleTextColor) -> void #foreign imgui_test_engine "?ImOsConsoleSetTextColor@@YAXW4ImOsConsoleStream@@W4ImOsConsoleTextColor@@@Z";

TableGetHeaderID :: (table: *ImGuiTable, column: *u8, instance_no: s32 = 0) -> ID #foreign imgui_test_engine "?TableGetHeaderID@@YAIPEAUImGuiTable@@PEBDH@Z";
TableGetHeaderID :: (table: *ImGuiTable, column_n: s32, instance_no: s32 = 0) -> ID #foreign imgui_test_engine "?TableGetHeaderID@@YAIPEAUImGuiTable@@HH@Z";
TableDiscardInstance :: (table_id: ID) -> void #foreign imgui_test_engine "?TableDiscardInstance@@YAXI@Z";
TableDiscardSettings :: (table_id: ID) -> void #foreign imgui_test_engine "?TableDiscardSettings@@YAXI@Z";
TableDiscardInstanceAndSettings :: (table_id: ID) -> void #foreign imgui_test_engine "?TableDiscardInstanceAndSettings@@YAXI@Z";

// Settings
SaveIniSettingsToVector :: (out: *ImVector(u8)) -> void #foreign imgui_test_engine "?SaveIniSettingsToVector@@YAXPEAU?$ImVector@D@@@Z";

// DrawData functions
DrawDataVerifyMatchingBufferCount :: (draw_data: *ImDrawData) -> void #foreign imgui_test_engine "?DrawDataVerifyMatchingBufferCount@@YAXPEAUImDrawData@@@Z";

//-----------------------------------------------------------------------------
// Helper: maintain/calculate moving average
//-----------------------------------------------------------------------------
ImMovingAverage :: struct(TYPE: Type) {
    // Internal Fields
    Samples:    ImVector(TYPE);
    Accum:      TYPE;
    Idx:        s32;
    FillAmount: s32;
}

//-----------------------------------------------------------------------------
// Helper: Simple/dumb CSV parser
//-----------------------------------------------------------------------------
CsvParser :: struct {
    Columns: s32 = 0; // Number of columns in CSV file.
    Rows:    s32 = 0; // Number of rows in CSV file.

    _Data:   *u8 = null; // CSV file data.
    _Index:  ImVector(*u8); // CSV table: _Index[row * _Columns + col].

    Load :: (this: *CsvParser, file_name: *u8) -> bool #cpp_method #foreign imgui_test_engine "?Load@ImGuiCsvParser@@QEAA_NPEBD@Z";
    Clear :: (this: *CsvParser) -> void #cpp_method #foreign imgui_test_engine "?Clear@ImGuiCsvParser@@QEAAXXZ";
}

// An arbitrary handle used internally to represent coroutines (nullptr indicates no handle)
TestCoroutineHandle :: *void;

// A coroutine main function
TestCoroutineMainFunc :: #type (data: *void) -> void #c_call;

// Coroutine support interface
// Your app needs to return and implement this.
// You can '#define IMGUI_TEST_ENGINE_ENABLE_COROUTINE_STDTHREAD_IMPL 1' in your imconfig file to use a default implementation using std::thread
// Documentation: https://github.com/ocornut/imgui_test_engine/wiki/Setting-Up
TestCoroutineInterface :: struct {
    // Create a new coroutine
    CreateFunc:  #type (func: TestCoroutineMainFunc, name: *u8, data: *void) -> TestCoroutineHandle #c_call;

    // Destroy a coroutine (which must have completed first)
    DestroyFunc: #type (handle: TestCoroutineHandle) -> void #c_call;

    // Run a coroutine until it yields or finishes, returning false if finished
    RunFunc:     #type (handle: TestCoroutineHandle) -> bool #c_call;

    // Yield from a coroutine back to the caller, preserving coroutine state
    YieldFunc:   #type () -> void #c_call;
}

#scope_file

#import "Basic"; // For print_to_builder

imgui_test_engine :: #library,no_dll "../windows/ImGui_test_engine.static";
