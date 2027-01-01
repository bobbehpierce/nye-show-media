# NYE 2026 Show Media Auto-Sync (`nye-show-media`)

## Quick Show-Night Downloads
- **[Download NYE Countdown App (`NYE_Countdown_Portable.zip`)](https://drive.google.com/file/d/14ONnubrmQ2IJQHhQDWCZ8WoSlDin4scs/view?usp=drivesdk)** *(128 MB portable Windows `.exe` — extract & run `NYE Countdown.exe`)*
- **[Download Standalone 1080p Noir TV Loop MP4](https://raw.githubusercontent.com/bobbehpierce/nye-show-media/main/tv/NYE_TV_KissMeInParis_Noir_1080p_30s.mp4)**

---

Zero-login public media dropbox for **NYE Mapper v2.0** (`Mapper.exe`).

## Folder Structure (1:1 Master Canvas)
```text
media/
├── panel_b/
│   ├── layers/       # RGBA .png (Normal) + #000000 .mp4/.webm (Screen/Additive)
│   ├── alternates/   # ALT_01..ALT_10
│   └── stingers/     # STING_01..STING_10
├── cafe_wall/
│   ├── layers/
│   ├── alternates/
│   └── stingers/
├── alley_wall/
│   ├── layers/
│   ├── alternates/
│   └── stingers/
└── any_wall/
    ├── layers/
    ├── alternates/
    └── stingers/
```

## Push Renders & Regenerate `manifest.json` (Blender MCP Agent One-Liner)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "D:\Users\bobbe\OneDrive\Pictures\Graphic Design\Blender\Projects\Studio\Personal\NYE_Mapper\nye-show-media\push_media.ps1" -Message "Auto-push NYE renders"
```
`Mapper.exe v2.0` polls `https://raw.githubusercontent.com/bobbehpierce/nye-show-media/main/manifest.json` every **15 seconds** (default ON), resolves the live `main` commit SHA to bypass Fastly's 300s branch cache, atomically downloads changed SHA-256 files into `NYE_Show_Portable\media\`, and hot-swaps WebGL2 textures live without resetting warps, edge blends, masks, or layer offsets.
