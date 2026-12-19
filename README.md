# powershell-setup

A Windows PowerShell 5.1 profile for navigating your workspace, launching Git Bash, updating Scoop apps and managing Explorer preferences. It sets a minimal `>` prompt.

## Choose an installation method

Use **Windows PowerShell 5.1** (`powershell.exe`). If you already have a checkout, skip the clone command. Keep the checkout in place with either method.

- [Link the profile](#link-the-profile) to use the repository script directly.
- [Load it from your profile](#load-it-from-your-profile) to keep your existing customizations.

```powershell
git clone https://github.com/serosme/powershell-setup.git "$env:USERPROFILE\workspace\repos\powershell-setup"
```

Set `$repo` to the checkout path and check whether your current profile is already linked.

```powershell
$repo = "$env:USERPROFILE\workspace\repos\powershell-setup"
$target = (Resolve-Path -LiteralPath "$repo\Microsoft.PowerShell_profile.ps1" -ErrorAction Stop).Path
$PROFILE
Get-Item -LiteralPath $PROFILE -Force -ErrorAction SilentlyContinue | Select-Object LinkType, Target
```

If the link already points to `$target`, skip to **Verify**. Otherwise choose
one method below. Keep the checkout in place after installation.

### Link the profile

Back up any existing profile or link. This leaves the target of an old
symbolic link in place. Save the printed backup path. If the rename fails,
resolve the error before continuing.

```powershell
if (Test-Path -LiteralPath $PROFILE) {
    $backup = "$PROFILE.$(Get-Date -Format yyyyMMdd-HHmmss).bak"
    Rename-Item -LiteralPath $PROFILE -NewName (Split-Path -Leaf $backup) -ErrorAction Stop
    Write-Host "Backup: $backup"
}
```

Create the link in the same session. If Windows requires administrator rights,
open Windows PowerShell as administrator under the same account and repeat
the checkout check before retrying.

```powershell
New-Item -ItemType Directory -Path (Split-Path -Parent $PROFILE) -Force | Out-Null
New-Item -ItemType SymbolicLink -Path $PROFILE -Target $target
```

If link creation failed and `$PROFILE` is still absent, you can restore the
backup from any Windows PowerShell session under the same account. List the
backups and paste the full path of the one you want at the prompt, without
surrounding quotes.

```powershell
Get-ChildItem -Path "$PROFILE.*.bak" | Select-Object -ExpandProperty FullName
$backup = Read-Host "Full path to the backup"
Move-Item -LiteralPath $backup -Destination $PROFILE -ErrorAction Stop
```

### Load it from your profile

Open your existing profile with `notepad.exe $PROFILE` and add this line once.
Adjust the path if needed. If the profile is a link, editing it changes its
target. Never add this line to the repository script itself.

```powershell
. "$env:USERPROFILE\workspace\repos\powershell-setup\Microsoft.PowerShell_profile.ps1"
```

Put the line first to let your own function definitions take precedence.
Put it last to use the repository's definitions, including its `>` prompt.

## Verify

Open Windows PowerShell in a new window or Windows Terminal tab. Expect the
`>` prompt unless your profile overrides it. Check all eight commands.

```powershell
Get-Command z, t, gb, e, Reset-Notify, Set-Old-Context-Menu, Set-New-Context-Menu, Update-Scoop
```

After edits or `git pull`, start a new session or run `. $PROFILE` to reload.
If loading fails, see [Troubleshooting](#troubleshooting).

## Everyday commands

Run `z` to enter your workspace, `t` for temporary files or `gb` to launch Git Bash here.

| Command                  | What it does                                                                                                                  |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `z`                      | Go to `$env:USERPROFILE\workspace`.                                                                                           |
| `z 'C:\My Projects'`     | Go to the specified directory.                                                                                                |
| `t`                      | Create `$env:USERPROFILE\workspace\tmp` if needed and go there.                                                               |
| `e`                      | Open `$env:USERPROFILE\workspace` in Explorer.                                                                                |
| `e .` or `e .\README.md` | Open a directory or file with its default application.                                                                        |
| `gb` or `gb C:\Projects` | Open Git Bash in the current or specified directory. Requires Git Bash, `wt` and a Windows Terminal profile named `Git Bash`. |
| `Update-Scoop`           | Update Scoop and installed apps, then remove old versions if no update error was detected. Requires Scoop.                    |

## Windows Explorer commands

These commands stop Explorer after a successful registry operation. If the
target key is absent, `Reset-Notify` and `Set-New-Context-Menu` return without
stopping Explorer. Open Explorer windows may close. Finish any file transfers
first.

| Command                | What it does                                             |
| ---------------------- | -------------------------------------------------------- |
| `Reset-Notify`         | Delete saved notification area icon preferences.         |
| `Set-Old-Context-Menu` | Enable the classic Windows 11 context menu override.     |
| `Set-New-Context-Menu` | Remove the override to restore the default context menu. |

## Troubleshooting

If PowerShell says scripts are disabled or the profile is not digitally
signed, check the effective [execution policy][policy] and each scope.

[policy]: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1

```powershell
Get-ExecutionPolicy
Get-ExecutionPolicy -List
```

If `MachinePolicy` or `UserPolicy` prevents the profile from loading, contact
your administrator. Group Policy takes precedence over `CurrentUser`.

- `AllSigned` requires a trusted signature. Sign this unsigned profile with
  a trusted code-signing certificate and re-sign it after edits.
- `Restricted` blocks all scripts. On a personal machine, review the profile
  first. To allow local scripts account-wide, run the command below and
  open a new session.

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

## Optional Windows Terminal settings

### Hide the startup banner

1. In Windows Terminal (`wt`), press **Ctrl+,** for **Settings** and select
   **Profiles → Windows PowerShell → General**.
2. Append a space and [`-NoLogo`](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_powershell_exe?view=powershell-5.1#-nologo)
   to the existing **Command line**, keeping the executable and arguments.
   Avoid `-NoProfile`, which skips the profile. For example, use
   `%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo`.
3. Select **Save** and open a new **Windows PowerShell** tab.

If you edit **settings.json** directly, find the Windows PowerShell entry in
`profiles.list` and add or update its [commandline](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/profile-general#command-line)
property. Keep the other properties in that entry. Escape each backslash
as `\\` in JSON and separate adjacent properties with a comma.

```text
"commandline": "%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe -NoLogo"
```
