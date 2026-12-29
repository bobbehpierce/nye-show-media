# NYE 2026 Show Media Auto-Sync (`nye-show-media`)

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

## Push Renders & Regenerate `manifest.json`
```powershell
powershell -ExecutionPolicy Bypass -File .\push_media.ps1
```
