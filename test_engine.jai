// What the test engine needs from Jai, its coroutines and the ports of its inline functions.

// The engine runs each test as a coroutine that yields back to the app every frame. Here each is a thread, and only
// the app or the test runs at a time, handed over with two semaphores. Call from the app's main thread.
imgui_test_engine_coroutines :: () -> *TestCoroutineInterface {
    coroutine_app_context = context;
    return *coroutine_interface;
}

// GuiFunc and TestFunc are called from C, so they push this. It's the test's thread while TestFunc runs, else the app's.
imgui_test_engine_context :: () -> *#Context #c_call {
    if running_coroutine return *running_coroutine.thread_context;
    return *coroutine_app_context;
}

// IM_CHECK, without its return. Logs a failed check where it was made, and returns the result so the test can stop.
IM_CHECK :: (result: bool, expr: string, loc := #caller_location) -> bool {
    TestEngine_Check(temp_c_string(loc.fully_pathed_filename), "", xx loc.line_number, .None, result, temp_c_string(expr));
    return result;
}

// imgui_te_*.h's inline functions, which have no library symbol, with their C++ names and the C++ object first

TestEngine_GetResult :: (engine: *TestEngine) -> count_tested: s32, count_success: s32 {
    summary: TestEngineResultSummary;
    TestEngine_GetResultSummary(engine, *summary);
    return summary.CountTested, summary.CountSuccess;
}

IsEmpty :: (this: *TestRef) -> bool {
    return this.ID_ == 0 && (this.Path == null || this.Path[0] == 0);
}

IsError :: (this: *TestContext) -> bool {
    return this.TestOutput_.Status == .Error || this.Abort;
}

IsWarmUpGuiFrame :: (this: *TestContext) -> bool {
    return this.FrameCount < this.FirstTestFrameCount;
}

IsFirstGuiFrame :: (this: *TestContext) -> bool {
    return this.FirstGuiFrame;
}

IsFirstTestFrame :: (this: *TestContext) -> bool {
    return this.FrameCount == this.FirstTestFrameCount;
}

IsGuiFuncOnly :: (this: *TestContext) -> bool {
    return (this.RunFlags & .GuiFuncOnly) != 0;
}

MouseWheelX :: (this: *TestContext, dx: float) {
    this.MouseWheel(this, .{dx, 0});
}

MouseWheelY :: (this: *TestContext, dy: float) {
    this.MouseWheel(this, .{0, dy});
}

ScrollToX :: (this: *TestContext, ref: TestRef, scroll_x: float) {
    this.ScrollTo(this, ref, .X, scroll_x);
}

ScrollToY :: (this: *TestContext, ref: TestRef, scroll_y: float) {
    this.ScrollTo(this, ref, .Y, scroll_y);
}

ItemClick :: (this: *TestContext, ref: TestRef, button: MouseButton = .Left, flags := TestOpFlags.None) {
    this.ItemAction(this, .Click, ref, flags, cast(*void) cast(s64) button);
}

ItemDoubleClick :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .DoubleClick, ref, flags);
}

ItemCheck :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .Check, ref, flags);
}

ItemUncheck :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .Uncheck, ref, flags);
}

ItemOpen :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .Open, ref, flags);
}

ItemClose :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .Close, ref, flags);
}

ItemInput :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .Input, ref, flags);
}

ItemNavActivate :: (this: *TestContext, ref: TestRef, flags := TestOpFlags.None) {
    this.ItemAction(this, .NavActivate, ref, flags);
}

MenuClick :: (this: *TestContext, ref: TestRef) {
    this.MenuAction(this, .Click, ref);
}

MenuCheck :: (this: *TestContext, ref: TestRef) {
    this.MenuAction(this, .Check, ref);
}

MenuUncheck :: (this: *TestContext, ref: TestRef) {
    this.MenuAction(this, .Uncheck, ref);
}

MenuCheckAll :: (this: *TestContext, ref_parent: TestRef) {
    this.MenuActionAll(this, .Check, ref_parent);
}

MenuUncheckAll :: (this: *TestContext, ref_parent: TestRef) {
    this.MenuActionAll(this, .Uncheck, ref_parent);
}

#scope_file

#import "Thread";

Coroutine :: struct {
    thread: Thread;
    func: TestCoroutineMainFunc;
    data: *void;
    resume: Semaphore; // The app lets the test run
    yielded: Semaphore; // The test hands back, by yielding or finishing
    thread_context: #Context; // The test thread's own, for YieldFunc and imgui_test_engine_context
    finished: bool;
}

coroutine_interface := TestCoroutineInterface.{
    CreateFunc = coroutine_create,
    DestroyFunc = coroutine_destroy,
    RunFunc = coroutine_run,
    YieldFunc = coroutine_yield,
};

coroutine_app_context: #Context;
running_coroutine: *Coroutine; // Only one runs at a time, while the app waits for it

coroutine_create :: (func: TestCoroutineMainFunc, name: *u8, data: *void) -> TestCoroutineHandle #c_call {

    push_context coroutine_app_context {

        coroutine := New(Coroutine);
        coroutine.func = func;
        coroutine.data = data;
        init(*coroutine.resume);
        init(*coroutine.yielded);

        thread_init(*coroutine.thread, coroutine_thread_main);
        coroutine.thread.data = coroutine;
        thread_start(*coroutine.thread);

        return coroutine;
    }
}

// Waits for the first run, then runs the test to the end
coroutine_thread_main :: (thread: *Thread) -> s64 {

    coroutine := cast(*Coroutine) thread.data;
    coroutine.thread_context = context;

    wait_for(*coroutine.resume);
    coroutine.func(coroutine.data);

    coroutine.finished = true;
    signal(*coroutine.yielded);
    return 0;
}

// Runs the test until it yields or finishes. False once it's finished.
coroutine_run :: (handle: TestCoroutineHandle) -> bool #c_call {

    push_context coroutine_app_context {

        coroutine := cast(*Coroutine) handle;
        if coroutine.finished return false;

        running_coroutine = coroutine;
        signal(*coroutine.resume);
        wait_for(*coroutine.yielded);
        running_coroutine = null;

        return !coroutine.finished;
    }
}

// Called on the test's thread
coroutine_yield :: () #c_call {

    coroutine := running_coroutine;

    push_context coroutine.thread_context {
        signal(*coroutine.yielded);
        wait_for(*coroutine.resume);
    }
}

coroutine_destroy :: (handle: TestCoroutineHandle) #c_call {

    push_context coroutine_app_context {

        coroutine := cast(*Coroutine) handle;
        assert(coroutine.finished, "the test engine destroyed a coroutine that hasn't finished");

        thread_is_done(*coroutine.thread, -1);
        thread_deinit(*coroutine.thread);
        destroy(*coroutine.resume);
        destroy(*coroutine.yielded);
        free(coroutine);
    }
}
