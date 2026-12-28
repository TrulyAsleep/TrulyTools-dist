# TrulyTools

One app for TrulyAsleep's tools for sim racing and flight sims. Install TrulyTools once, then add a
tool from its tab with a click. TrulyTools and its tools keep themselves up to date. Windows 10/11,
64-bit.

| Tab | Tool | |
|---|---|---|
| F1 25/26 P2P | **Push 2 Pass**: a voice race engineer for F1 25 and F1 26 | **Out now** |
| BeamNG DNF | **404 Driver Not Found**: a BeamNG.drive mod that drives your car to your map waypoint, or roams | Coming soon |
| MSFS25 AutoPilot | **MSFS AutoPilot**: flies the iniBuilds A350 gate to gate in Microsoft Flight Simulator 2024 | Coming soon |
| Assetto Corsa | **Formula Alpha Bots**: a race engineer on your radio in Assetto Corsa, in any car on any track | Coming soon |
| KSP Mission | **KSP Mission Control**: Kerbal Space Program rockets that fly themselves, shown like a launch webcast | Coming soon |
| F1 Blame | **Race Blame**: Formula 1 clashes, replayed from above | Coming soon |

## Install

Paste this into **Win + R** (or any PowerShell window) and press Enter:

```
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/TrulyAsleep/TrulyTools-dist/main/install.ps1 | iex"
```

It installs to `%LOCALAPPDATA%\Programs\TrulyTools` (no admin needed) and adds Start Menu and
Desktop shortcuts. The download is about 75 MB and self-contained: no .NET install needed.

TrulyTools updates itself, and so do the tools inside it. A new TrulyTools comes down in the
background and waits for you: the next start asks (**Update now** or **Not now**), or the amber
**UPDATE** chip at the top right restarts with it now. Running the line again also updates it.

TrulyTools checks its own files at every start, and every update before it goes in. If a file was
changed or is missing, a window says which and offers **Repair**.

Or download `TrulyTools-<version>.zip` from the [releases](../../releases), unzip it anywhere and
run `TrulyTools.exe`. A copy unzipped by hand doesn't update itself: it says when a new build is
out.

## First run

1. **SmartScreen:** the app isn't code-signed yet, so Windows may say *"Windows protected your
   PC"*. Click **More info**, then **Run anyway**.
2. Click a red tab, then **Install**. The tab turns green when the tool is ready. A gray tab is
   coming soon.
3. **WebView2:** Windows 11 has it built in, and most Windows 10 PCs have it from Edge. If
   TrulyTools says it's missing, it opens Microsoft's download page: install the Evergreen
   Bootstrapper, then start TrulyTools again.

## Help and feedback

**Support** (the question mark on the left) answers the common questions. For anything else, ask in
our Discord: https://discord.gg/3FGjsUzFFJ. It asks new people for a join key: TrulyTools shows yours on
its Discord page (the Discord button on the left), with the steps to get in.

If TrulyTools crashes, a window opens with what happened, your Windows account name taken out:
read it, then **Copy for Discord** and paste it there, or **Open folder** to attach the file.
**Settings > Report a problem** opens the same window any time. The files are in
`%LOCALAPPDATA%\TrulyTools\crashes`.

## Known gaps

- Tickets can't be sent from inside TrulyTools yet, so Support points to the Discord instead.
- **Discord sign-in** works, and shows your picture and your join key. Roles for each game aren't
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
