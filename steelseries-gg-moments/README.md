# SteelSeries GG Moments crash fix: "Oops! Something went wrong" when scrubbing a clip

Unofficial fix for the error screen that appears when you drag the cursor along the timeline of a clip in the Moments editor.

## Symptoms

- You open a clip in the SteelSeries GG Moments editor and drag the cursor (playhead) quickly along the timeline.
- The editor closes and shows "Oops! Something went wrong." In French: "Oups ! Quelque chose s'est mal passé."
- The underlying error is React error 185, "Maximum update depth exceeded".

Tested on SteelSeries GG 126.0.0, Windows 11, on one PC.

## Apply the fix

1. Download this folder.
2. Open PowerShell in it and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\fix.ps1
```

3. Accept the administrator prompt, then close and reopen the GG window.

Add `-Status` to check whether the fix is in place, or `-Restore` to put the original code back.

A GG update overwrites the fix, so run the script again afterwards. If SteelSeries has changed this code, the script stops without modifying anything.

## Cause

On every mouse position, the player calls `requestRefresh` to refresh the GIFs added to the clip, even when there are none. The editor resets that flag immediately. During a fast drag, React counts more than 50 nested updates and stops with error 185.

The fix requests the refresh only when the clip contains at least one GIF. It replaces 51 characters in `resources\app.asar` and keeps the file size identical.

## Measurements

Simulated mouse, 240 positions per second:

| Version | Result |
|---|---|
| Original | crashed after 1.53 s, then after 0.19 s |
| Fixed | no crash in 20 s (4,800 positions) |

## Known limit

A clip with a GIF added in the editor may still crash. This case has not been tested.

## En français

Ce script corrige l'écran « Oups ! » de l'éditeur Moments quand on tire le curseur dans la frise d'un clip. Lancez la commande ci-dessus, acceptez la demande administrateur, puis rouvrez GG. `-Restore` remet le code d'origine.
