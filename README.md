# TrulyTools (beta)

One app for Truly's game tools. Install TrulyTools once, then install any tool from its tabs with
a click; each tool keeps itself up to date. Windows 10/11, 64-bit.

| Tab | Tool | In this beta |
|---|---|---|
| F1 25/26 P2P | **Push 2 Pass**: a voice race engineer for F1 25 and F1 26 | Yes |
| BeamNG DNF | **404 Driver Not Found**: a BeamNG.drive mod that drives your car to your map waypoint, or roams | Yes |
| MSFS25 AutoPilot | Flies the iniBuilds A350 gate to gate in MSFS 2024 | Coming soon (gray tab) |
| Assetto Corsa | Setup automation for Assetto Corsa | Coming soon (gray tab) |

This is a beta for friends to test: expect rough edges, and tell Truly what you find.

## Install (or update)

Paste this into **Win + R** (or any PowerShell window) and press Enter:

```
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/TrulyAsleep/TrulyTools-dist/main/install.ps1 | iex"
```

It installs to `%LOCALAPPDATA%\Programs\TrulyTools` (no admin needed) and adds Start Menu and
Desktop shortcuts. The download is about 70 MB and self-contained: no .NET install needed.

TrulyTools updates itself, and so do the tools inside it. A new TrulyTools comes down in the
background and waits for you: the next start asks (**Update now** or **Not now**), or the amber
**UPDATE** chip at the top right restarts with it now. Running the line again also updates it. On
1.0.0-beta.1 or beta.2, run the line once more: self-updating starts with beta.3.

TrulyTools checks its own files at every start, and every update before it goes in. If a file was
changed or is missing, a window says which and offers **Repair**.

Or download `TrulyTools-<version>.zip` from the [releases](../../releases), unzip it anywhere and
run `TrulyTools.exe`. A copy unzipped by hand doesn't update itself: it says when a new build is
out.

## First run

1. **SmartScreen:** the app isn't code-signed yet, so Windows may say *"Windows protected your
   PC"*. Click **More info**, then **Run anyway**.
2. Click a red tab, then **Install**. The tab turns green when the tool is ready.
3. **WebView2:** Windows 11 has it built in, and most Windows 10 PCs have it from Edge. If
   TrulyTools says it's missing, it opens Microsoft's download page: install the Evergreen
   Bootstrapper, then start TrulyTools again.

## Feedback

Tell Truly in the Discord: https://discord.gg/3YCsQCaep9

If TrulyTools crashes, a window opens with what happened, your Windows account name taken out:
read it, then **Copy for Discord** and paste it there, or **Open folder** to attach the file.
**Settings > Report a problem** opens the same window any time. The files are in
`%LOCALAPPDATA%\TrulyTools\crashes`.

## Known gaps in this beta

- **Support** shows each tool's FAQ, but sending a ticket from the app isn't switched on yet. Use
  the Discord instead.
- **Discord sign-in** works and shows your picture. The Discord roles for each game aren't
  switched on yet.
- **Push 2 Pass:** don't run the standalone Push 2 Pass and the one in TrulyTools at the same
  time: both listen for the game's telemetry. The first start in TrulyTools copies your
  standalone settings and downloads; after that the two are separate.

## Uninstall

In TrulyTools: **Settings** (the gear on the left, on the Home Page) > **Uninstall TrulyTools**.
Or Windows Settings > Apps > Installed apps > **TrulyTools** > Uninstall, or run:

```
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/TrulyAsleep/TrulyTools-dist/main/uninstall.ps1 | iex"
```

The tools you installed, their settings and your Discord sign-in are kept in
`%LOCALAPPDATA%\TrulyTools` unless you tick the box in TrulyTools' Settings, or download
`uninstall.ps1` and run it with `-PurgeData`. A mod a tool put into a game stays in that game's mods
folder. To remove just one tool, use its **Uninstall** in Settings, or **Remove** on the Home Page.
