// Runs a test with the test engine. It clicks a button and checks the click count. Headless, so it needs no window or
// GPU. Writes test_engine_results.xml (JUnit) and exits with 1 when a test fails.
// Compile with "jai examples/test_engine.jai", run with "./examples/test_engine.exe".

#import "Basic";
#import,file "../module.jai"()(LOAD_TEST_ENGINE = true);

clicks := 0;

main :: () {

    ctx := CreateContext();

    io := GetIO();
    io.DisplaySize = .{1280, 720};
    io.DeltaTime = 1.0 / 60.0;
    io.IniFilename = null;
    io.BackendFlags_ |= .RendererHasTextures;

    engine := TestEngine_CreateContext();

    test_io := TestEngine_GetIO(engine);
    test_io.CoroutineFuncs = imgui_test_engine_coroutines();
    test_io.ConfigRunSpeed = .Fast;
    test_io.ConfigNoThrottle = true;
    test_io.ConfigSavedSettings = false;
    test_io.ConfigCaptureEnabled = false;
    test_io.ConfigLogToTTY = true;
    test_io.ConfigVerboseLevel = .Info;
    test_io.ConfigVerboseLevelOnError = .Debug;
    test_io.ExportResultsFilename = "test_engine_results.xml";
    test_io.ExportResultsFormat = .JUnitXml;

    test := TestEngine_RegisterTest(engine, "demo", "click_button", #file, #line);
    test.GuiFunc = click_button_gui;
    test.TestFunc = click_button_test;

    TestEngine_Start(engine, ctx);
    TestEngine_QueueTests(engine, .Tests);

    while !TestEngine_IsTestQueueEmpty(engine) || test_io.IsRunningTests {
        NewFrame();
        Render();
        mark_textures_handled(GetDrawData());
        TestEngine_PostSwap(engine);
    }

    tested, succeeded := TestEngine_GetResult(engine);
    print("% of % tests passed\n", succeeded, tested);

    TestEngine_Stop(engine);
    DestroyContext(ctx);
    TestEngine_DestroyContext(engine);

    if !tested || succeeded != tested exit(1);
}

click_button_gui :: (ctx: *TestContext) #c_call {
    push_context imgui_test_engine_context().* {
        Begin("Test Window", flags = .NoSavedSettings);
        if Button("Click me") clicks += 1;
        End();
    }
}

click_button_test :: (ctx: *TestContext) #c_call {
    push_context imgui_test_engine_context().* {
        ctx.SetRef(ctx, TestRef.{Path = "Test Window"});
        ItemClick(ctx, .{Path = "Click me"});
        ItemClick(ctx, .{Path = "Click me"});
        IM_CHECK(clicks == 2, "clicks == 2");
    }
}

// Headless, so the textures ImGui asks for count as made
mark_textures_handled :: (draw_data: *ImDrawData) {
    if !draw_data.Textures return;

    for i: 0..draw_data.Textures.Size - 1 {
        texture := draw_data.Textures.Data[i];
        if texture.Status == {
            case .WantCreate;  SetTexID(texture, 1); SetStatus(texture, .OK);
            case .WantUpdates; SetStatus(texture, .OK);
            case .WantDestroy; SetTexID(texture, ImTextureID_Invalid); SetStatus(texture, .Destroyed);
        }
    }
}
