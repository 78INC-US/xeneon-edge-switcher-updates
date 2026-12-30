# Xeneon Edge App Switcher updates

[Download the Windows installer](Xeneon-Edge-App-Switcher-Setup-1.0.22.0.exe) to install the switcher with automatic update prompts for the first time. To see the currently advertised version, open [latest.txt](latest.txt).

Version 1.0.17 and newer check at startup and every 30 seconds while running. End users can also choose **Options → Update** to check immediately. The installer runs only after they accept the prompt.

## Publish a new build

Use a setup EXE with an assembly version higher than the current version in this repository. Put the publishing script and installer in a local folder. With Git for Windows signed into an account that can push to this repository, run:

```powershell
.\Publish-Xeneon-Edge-Update.ps1 -SetupPath .\Xeneon-Edge-App-Switcher-Setup.exe
```

The script pushes the versioned installer and its SHA-256 checksum to the main branch in one commit.
