// imgui.h's inline functions, which have no library symbol. Ported by hand with their C++ names, the C++ object
// first. generate.jai lists every inline function it leaves out; obsolete ones and constructors aren't ported.

// ImVector

ImVector_reserve :: (v: *ImVector($T), new_capacity: s32) {
    if new_capacity <= v.Capacity return;

    new_data := cast(*T) MemAlloc(cast(u64) (new_capacity * size_of(T)));
    if v.Data {
        memcpy(new_data, v.Data, v.Size * size_of(T));
        MemFree(v.Data);
    }

    v.Data = new_data;
    v.Capacity = new_capacity;
}

ImVector_resize :: (v: *ImVector($T), new_size: s32) {
    if new_size > v.Capacity ImVector_reserve(v, ImVector_grow_capacity(v, new_size));
    v.Size = new_size;
}

ImVector_push_back :: (v: *ImVector($T), value: T) {
    if v.Size == v.Capacity ImVector_reserve(v, ImVector_grow_capacity(v, v.Size + 1));
    v.Data[v.Size] = value;
    v.Size += 1;
}

ImVector_grow_capacity :: (v: *ImVector($T), size: s32) -> s32 {
    new_capacity := ifx v.Capacity then v.Capacity + v.Capacity / 2 else 8;
    return ifx new_capacity > size then new_capacity else size;
}

// ImTextureRef, ImDrawCmd, ImTextureData

GetTexID :: (this: *ImTextureRef) -> ImTextureID {
    assert(!(this._TexData != null && this._TexID != ImTextureID_Invalid));
    return ifx this._TexData then this._TexData.TexID else this._TexID;
}

GetTexID :: (this: *ImDrawCmd) -> ImTextureID {
    tex_id := ifx this.TexRef._TexData then this.TexRef._TexData.TexID else this.TexRef._TexID;
    if this.TexRef._TexData != null assert(tex_id != ImTextureID_Invalid, "ImDrawCmd refers to an ImTextureData the backend didn't upload. The backend must call SetTexID() after handling ImTextureStatus.WantCreate.");
    return tex_id;
}

GetPixels :: (this: *ImTextureData) -> *void {
    assert(this.Pixels != null);
    return this.Pixels;
}

GetPixelsAt :: (this: *ImTextureData, x: s32, y: s32) -> *void {
    assert(this.Pixels != null);
    return this.Pixels + (x + y * this.Width) * this.BytesPerPixel;
}

GetSizeInBytes :: (this: *ImTextureData) -> s32 {
    return this.Width * this.Height * this.BytesPerPixel;
}

GetPitch :: (this: *ImTextureData) -> s32 {
    return this.Width * this.BytesPerPixel;
}

GetTexRef :: (this: *ImTextureData) -> ImTextureRef {
    return .{_TexData = this, _TexID = ImTextureID_Invalid};
}

GetTexID :: (this: *ImTextureData) -> ImTextureID {
    return this.TexID;
}

SetTexID :: (this: *ImTextureData, tex_id: ImTextureID) {
    this.TexID = tex_id;
}

SetStatus :: (this: *ImTextureData, status: ImTextureStatus) {
    this.Status = status;
    if status == .Destroyed && !this.WantDestroyNextFrame && this.Pixels != null this.Status = .WantCreate;
}

// ImGuiInputTextCallbackData

SelectAll :: (this: *InputTextCallbackData) {
    this.SelectionStart = 0;
    this.CursorPos = this.BufTextLen;
    this.SelectionEnd = this.BufTextLen;
}

SetSelection :: (this: *InputTextCallbackData, s: s32, e: s32) {
    assert(s >= 0 && s <= this.BufTextLen);
    assert(e >= 0 && e <= this.BufTextLen);
    this.SelectionStart = s;
    this.CursorPos = e;
    this.SelectionEnd = e;
}

ClearSelection :: (this: *InputTextCallbackData) {
    this.SelectionStart = this.BufTextLen;
    this.SelectionEnd = this.BufTextLen;
}

HasSelection :: (this: *InputTextCallbackData) -> bool {
    return this.SelectionStart != this.SelectionEnd;
}

// ImGuiPayload

Clear :: (this: *Payload) {
    this.SourceId = 0;
    this.SourceParentId = 0;
    this.Data = null;
    this.DataSize = 0;
    memset(this.DataType.data, 0, size_of(type_of(this.DataType)));
    this.DataFrameCount = -1;
    this.Preview = false;
    this.Delivery = false;
}

IsDataType :: (this: *Payload, type: string) -> bool {
    if this.DataFrameCount == -1 return false;
    return to_string(this.DataType.data) == type;
}

IsPreview :: (this: *Payload) -> bool {
    return this.Preview;
}

IsDelivery :: (this: *Payload) -> bool {
    return this.Delivery;
}

// ImGuiTextFilter, ImGuiStorage, ImGuiListClipper, ImGuiSelectionBasicStorage

Clear :: (this: *TextFilter) {
    this.InputBuf[0] = 0;
    this.Build(this);
}

IsActive :: (this: *TextFilter) -> bool {
    return this._Items.Size != 0;
}

Clear :: (this: *Storage) {
    if this.Data.Data MemFree(this.Data.Data);
    this.Data = .{};
}

IncludeItemByIndex :: (this: *ListClipper, item_index: s32) {
    this.IncludeItemsByIndex(this, item_index, item_index + 1);
}

GetStorageIdFromIndex :: (this: *SelectionBasicStorage, idx: s32) -> ID {
    return this.AdapterIndexToStorageId(this, idx);
}

// ImDrawListSplitter, ImDrawList

Clear :: (this: *ImDrawListSplitter) {
    this._Current = 0;
    this._Count = 1;
}

GetClipRectMin :: (this: *ImDrawList) -> ImVec2 {
    cr := this._ClipRectStack.Data[this._ClipRectStack.Size - 1];
    return .{cr.x, cr.y};
}

GetClipRectMax :: (this: *ImDrawList) -> ImVec2 {
    cr := this._ClipRectStack.Data[this._ClipRectStack.Size - 1];
    return .{cr.z, cr.w};
}

AddPolyline :: (this: *ImDrawList, points: *ImVec2, num_points: s32, col: ImU32, thickness: float, flags := ImDrawFlags.None) {
    this._AddPolyline(this, points, num_points, col, thickness, flags, FLOAT32_MAX);
}

PathClear :: (this: *ImDrawList) {
    this._Path.Size = 0;
}

PathLineTo :: (this: *ImDrawList, pos: ImVec2) {
    ImVector_push_back(*this._Path, pos);
}

PathLineToMergeDuplicate :: (this: *ImDrawList, pos: ImVec2) {
    if this._Path.Size == 0 || this._Path.Data[this._Path.Size - 1] != pos ImVector_push_back(*this._Path, pos);
}

PathFillConvex :: (this: *ImDrawList, col: ImU32, flags := ImDrawFlags.None) {
    this.AddConvexPolyFilled(this, this._Path.Data, this._Path.Size, col, flags);
    this._Path.Size = 0;
}

PathFillConcave :: (this: *ImDrawList, col: ImU32) {
    this.AddConcavePolyFilled(this, this._Path.Data, this._Path.Size, col);
    this._Path.Size = 0;
}

PathStroke :: (this: *ImDrawList, col: ImU32, thickness: float = 1.0, flags := ImDrawFlags.None) {
    this._AddPolyline(this, this._Path.Data, this._Path.Size, col, thickness, flags, FLOAT32_MAX);
    this._Path.Size = 0;
}

ChannelsSplit :: (this: *ImDrawList, count: s32) {
    this._Splitter.Split(*this._Splitter, this, count);
}

ChannelsMerge :: (this: *ImDrawList) {
    this._Splitter.Merge(*this._Splitter, this);
}

ChannelsSetCurrent :: (this: *ImDrawList, n: s32) {
    this._Splitter.SetCurrentChannel(*this._Splitter, this, n);
}

PrimWriteVtx :: (this: *ImDrawList, pos: ImVec2, uv: ImVec2, col: ImU32) {
    this._VtxWritePtr.pos = pos;
    this._VtxWritePtr.uv = uv;
    this._VtxWritePtr.col = col;
    this._VtxWritePtr += 1;
    this._VtxCurrentIdx += 1;
}

PrimWriteIdx :: (this: *ImDrawList, idx: ImDrawIdx) {
    this._IdxWritePtr.* = idx;
    this._IdxWritePtr += 1;
}

PrimVtx :: (this: *ImDrawList, pos: ImVec2, uv: ImVec2, col: ImU32) {
    PrimWriteIdx(this, cast(ImDrawIdx) this._VtxCurrentIdx);
    PrimWriteVtx(this, pos, uv, col);
}

// ImFontGlyphRangesBuilder, ImFontAtlas, ImFont

Clear :: (this: *ImFontGlyphRangesBuilder) {
    size_in_bytes :: (IM_UNICODE_CODEPOINT_MAX + 1) / 8;
    ImVector_resize(*this.UsedChars, size_in_bytes / size_of(ImU32));
    memset(this.UsedChars.Data, 0, size_in_bytes);
}

GetBit :: (this: *ImFontGlyphRangesBuilder, n: u64) -> bool {
    mask := cast(ImU32) 1 << (n & 31);
    return (this.UsedChars.Data[n >> 5] & mask) != 0;
}

SetBit :: (this: *ImFontGlyphRangesBuilder, n: u64) {
    mask := cast(ImU32) 1 << (n & 31);
    this.UsedChars.Data[n >> 5] |= mask;
}

AddChar :: (this: *ImFontGlyphRangesBuilder, c: ImWchar) {
    SetBit(this, c);
}

IsBuilt :: (this: *ImFontAtlas) -> bool {
    return this.Fonts.Size > 0 && this.TexIsBuilt;
}

IsLoaded :: (this: *ImFont) -> bool {
    return this.OwnerAtlas != null;
}

GetDebugName :: (this: *ImFont) -> *u8 {
    if this.Sources.Size return this.Sources.Data[0].Name.data;
    return "<unknown>";
}

// ImGuiViewport

GetCenter :: (this: *Viewport) -> ImVec2 {
    return .{this.Pos.x + this.Size.x * 0.5, this.Pos.y + this.Size.y * 0.5};
}

GetWorkCenter :: (this: *Viewport) -> ImVec2 {
    return .{this.WorkPos.x + this.WorkSize.x * 0.5, this.WorkPos.y + this.WorkSize.y * 0.5};
}
