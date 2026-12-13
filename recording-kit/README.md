# Recording kit (Windows)

Everything needed to record a lesson so it can be edited automatically: OBS settings, and a small
click logger that remembers where you clicked (for the zoom-ins).

Files in this folder:

| File | What it is |
| --- | --- |
| `start-click-logger.bat` | Double-click this to start the click logger |
| `click-logger.ps1` | The click logger itself (plain text, you can open it in Notepad) |

Download both into one folder on your computer, for example `D:\Darslar\recording-kit`.

## 1. OBS setup (once)

Install OBS Studio 30 or newer from obsproject.com.

We record **one wide video**: the screen on the left half, your camera on the right half.
No plugins are needed, and the screen and camera can never get out of sync.

```
+----------------------------+----------------------------+
|  Screen (Excel)            |  Camera (you)              |
|  1920 x 1080               |  1920 x 1080               |
+----------------------------+----------------------------+
            one file: 3840 x 1080, 30 fps
```

**Before recording, set the screen you record to 1920 × 1080** (Windows Settings → Display →
Display resolution). Scaling (125%, 150%) can stay as it is.

### Settings → Video

| Setting | Value |
| --- | --- |
| Base (Canvas) Resolution | `3840x1080` (type it in) |
| Output (Scaled) Resolution | `3840x1080` |
| Common FPS Values | `30` |

### Settings → Output (Output Mode: **Advanced**) → Recording tab

| Setting | Value |
| --- | --- |
| Type | Standard |
| Recording Path | a folder with plenty of space, e.g. `D:\Darslar\Xom` |
| Recording Format | `MKV` (safe if the computer crashes) |
| Audio Track | `1` only |
| Video Encoder | NVIDIA card: `NVIDIA NVENC H.264` · AMD: `AMD HW H.264` · Intel: `QuickSync H.264` · none of these: `x264` |
| Rate Control | `CQP`, CQ Level `18` (x264: `CRF` 18, CPU preset `veryfast`) |
| Keyframe Interval | `2 s` |

Do not lower the quality to make files smaller. A 15-minute lesson will be about 3–6 GB; that is fine.

### Settings → Advanced → Recording

- Filename Formatting: **leave the default** (it contains the start time, which is used for syncing).
- Tick **Automatically remux to MP4**.

### Settings → Audio

- Sample Rate: `48 kHz`
- Desktop Audio: `Disabled` (no notification sounds in the lesson)
- Mic/Auxiliary Audio: your microphone
- No audio filters needed; sound is cleaned during editing.

### Settings → Hotkeys

- Start Recording: `Ctrl+Shift+F12`, Stop Recording: `Ctrl+Shift+F12` (Excel does not use this).

### The scene

Create one scene called `Dars` with two sources:

1. **Display Capture**
    - Display: the screen where Excel is
    - Capture Method: `Windows 10 (1903 and up)`
    - Capture Cursor: ticked
    - Right-click → Transform → Edit Transform: Position `0, 0`, Bounding Box Type
      `Scale to inner bounds`, Bounding Box Size `1920 x 1080`
2. **Video Capture Device** (your camera)
    - Resolution/FPS Type: `Custom`, Resolution `1920x1080`, FPS `30`
    - Edit Transform: Position `1920, 0`, Bounding Box Type `Scale to outer bounds`,
      Bounding Box Size `1920 x 1080`, tick `Crop to Bounding Box`

**Microphone level:** in the Audio Mixer, the bar should reach the yellow part (around −12 dB) when
you speak normally, and never the red part.

**Camera framing:** your head in the middle, with space above and on both sides, so a round crop
does not cut your chin or hair. Plain background, light in front of you.

## 2. Every recording

1. Double-click `start-click-logger.bat`. A black window says "Click logger ishlayapti".
2. In OBS, start recording (`Ctrl+Shift+F12`).
3. Look at the camera and **clap once**.
4. Teach the lesson. On a mistake: say **"qaytadan"**, pause 3 seconds, repeat the sentence.
5. Stop recording in OBS.
6. Click the logger window and press **Q** (or close it).
7. Send both files for that lesson:
    - the video from your OBS folder (`.mp4`)
    - the click log from `recording-kit\loglar` (`clicks_….csv`)

The two file names contain the start time; for the same lesson they are within a minute of each other.

## 3. First: a 30-second test

Do this once before lesson 1.1:

1. Start the logger, start OBS, clap.
2. Click cells A1, B2 and C3, saying each cell's name out loud.
3. Type any short formula in a cell and press Enter.
4. Stop OBS, press Q in the logger, send both files.

This checks that the logger works on your computer and that the zooms land on the right cells.

## Good to know

- **Privacy:** the logger saves the mouse position and *that* a key was pressed, never *which* key.
  No text or passwords are stored. Close it when you are not recording.
- **"Running scripts is disabled" / blue Windows warning:** the `.bat` file allows only this one
  script to run. If Windows shows "Windows protected your PC", choose More info → Run anyway.
  If your antivirus blocks it, tell Claude.
- **Syncing:** the logger stores the exact clock time of every click. OBS stores the start time in
  the file name, and the editing step fine-tunes the match by comparing clicks with the moments the
  screen changes. You don't need to do anything for this.
