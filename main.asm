        format PE GUI 4.0
        entry WinMain
        
        include 'win32w.inc'
        include 'EQUATES\d3d9.inc'
        
ImageBase = $ - rva $
nil       = 0
        
proc DemoWindow.WindowProc uses ebx esi edi,\
     hWnd, uMsg, wParam, lParam
     cmp     [uMsg], WM_DESTROY
     je      .WMDestroy
.Default:
     invoke  DefWindowProc, [hWnd], [uMsg], [wParam], [lParam]
     jmp     .EndProc
.WMDestroy:
     invoke  PostQuitMessage, 0
     jmp     .Default
.EndProc:
     ret
endp
        
proc WinMain
     locals
        Msg             MSG
        pD3D            dd      ?
        pD3DDevice      dd      ?
        pVBuffer        dd      ?
        pBufData        dd      ?
     endl
     xor     ebx, ebx
     invoke  RegisterClassEx, DemoWindow.wcexClass
     xor     ebx, ebx
     ; as window:
    ; invoke  CreateWindowEx, ebx, szDemo, ebx, WS_OVERLAPPEDWINDOW or WS_VISIBLE,\
    ;                         ebx, ebx, 100, 100, ebx, ebx, ebx, ebx
    ; whole screen
    invoke  CreateWindowEx, ebx, szDemo, ebx, WS_POPUP or WS_MAXIMIZE or WS_VISIBLE,\
                        ebx, ebx, ebx, ebx, ebx, ebx, ebx, ebx
     mov     esi, eax
     invoke  Direct3DCreate9, D3D_SDK_VERSION
     mov     [pD3D], eax
     lea     edx, [pD3DDevice]
     comcall eax, IDirect3D9, CreateDevice, D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, esi,\
                                            D3DCREATE_HARDWARE_VERTEXPROCESSING, d3dppDemo,\
                                            edx 

     comcall    [pD3DDevice], IDirect3DDevice9, SetFVF, D3DFVF_XYZRHW   ;;;;;;;;;;;;;;;;;;;;;;
     comcall    [pD3DDevice], IDirect3DDevice9, SetRenderState, D3DRS_FILLMODE, D3DFILL_POINT
     comcall    [pD3DDevice], IDirect3DDevice9, SetRenderState, D3DRS_POINTSIZE, 5.0
     lea        edx, [pVBuffer]
     comcall    [pD3DDevice], IDirect3DDevice9, CreateVertexBuffer,\
                                           sizeof.TVertex * VertexCount, D3DUSAGE_WRITEONLY,\
                                           D3DFVF_XYZRHW, D3DPOOL_DEFAULT, edx, nil
     lea        edx, [pBufData]
     comcall    [pVBuffer], IDirect3DVertexBuffer9, Lock,\
                                             0, sizeof.TVertex * VertexCount, edx, D3DLOCK_DISCARD
     mov        ecx, sizeof.TVertex * VertexCount
     mov        esi, Quad
     mov        edi, [pBufData]
     rep movsb

     comcall    [pVBuffer], IDirect3DVertexBuffer9, Unlock

     comcall    [pD3DDevice], IDirect3DDevice9, SetStreamSource, 0, [pVBuffer], 0, sizeof.TVertex

.MsgLoop:
     lea     edi, [Msg]
     invoke  PeekMessage, edi, ebx, ebx, ebx, PM_REMOVE
     test    eax, eax
     jnz     .ProcessMessage

     mov eax, $00FAFF00
     comcall [pD3DDevice], IDirect3DDevice9, Clear, ebx, ebx, D3DCLEAR_TARGET, eax, ebx, ebx
     comcall [pD3DDevice], IDirect3DDevice9, BeginScene
     comcall    [pD3DDevice], IDirect3DDevice9, DrawPrimitive, D3DPT_TRIANGLELIST, 0, 2
     comcall [pD3DDevice], IDirect3DDevice9, EndScene
     comcall [pD3DDevice], IDirect3DDevice9, Present, ebx, ebx, ebx, ebx

     invoke  ShowCursor, ebx
     jmp     .MsgLoop
.ProcessMessage:
     cmp     [Msg.message], WM_QUIT
     je      .EndMsgLoop
     invoke  DispatchMessage, edi
     jmp     .MsgLoop
.EndMsgLoop:
     comcall    [pVBuffer], IDirect3DVertexBuffer9, Release
     comcall [pD3DDevice], IDirect3DDevice9, Release
     comcall [pD3D], IDirect3D9, Release
     invoke  ExitProcess, ebx
endp
        
data import
        library kernel32, 'kernel32.dll',\
                gdi32,    'gdi32.dll',\
                user32,   'user32.dll',\
                d3d9,     'd3d9.dll'
        
        include 'api\kernel32.inc'
        include 'api\gdi32.inc'
        include 'api\user32.inc'
        include 'API\d3d9.inc'
end data

     
DemoWindow.wcexClass      WNDCLASSEX      sizeof.WNDCLASSEX, CS_GLOBALCLASS,\
                                          DemoWindow.WindowProc, 0, 0, ImageBase,\
                                          0, 0, 0, nil, szDemo, 0
szDemo    du              'Demo', 0
d3dppDemo       D3DPRESENT_PARAMETERS   0, 0, D3DFMT_UNKNOWN, 0, D3DMULTISAMPLE_NONE,\
                                        0, D3DSWAPEFFECT_DISCARD, 0, TRUE, FALSE,\
                                        D3DFMT_UNKNOWN, 0, 0, 0

struct TVertex
       x        dd      ?
       y        dd      ?
       z        dd      ?
       rhw      dd      ?
ends

Quad            TVertex                 100.0, 100.0, 0.0, 1.0
                TVertex                 200.0, 100.0, 0.0, 1.0
                TVertex                 200.0, 200.0, 0.0, 1.0
                TVertex                 200.0, 200.0, 0.0, 1.0
                TVertex                 100.0, 200.0, 0.0, 1.0
                TVertex                 100.0, 100.0, 0.0, 1.0
VertexCount     = ($ - Quad) / sizeof.TVertex