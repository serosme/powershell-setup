function Prompt {
    Write-Host ">" -NoNewline -ForegroundColor White
    return " "
}

function Reset-Notify {
    $key = "HKCU:\Control Panel\NotifyIconSettings"
    if (-not (Test-Path -LiteralPath $key -ErrorAction Stop)) { return }
    Remove-Item -LiteralPath $key -Recurse -ErrorAction Stop
    Stop-Process -Name explorer
}

function Set-Old-Context-Menu {
    $clsidPath = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    New-Item -Path $clsidPath -Force -ErrorAction Stop
    New-ItemProperty -Path $clsidPath -Name "(default)" -Value "" -PropertyType String -Force -ErrorAction Stop
    Stop-Process -Name explorer
}

function Set-New-Context-Menu {
    $key = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    if (-not (Test-Path -LiteralPath $key -ErrorAction Stop)) { return }
    Remove-Item -LiteralPath $key -Recurse -ErrorAction Stop
    Stop-Process -Name explorer
}

function Update-Scoop {
    if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
        Write-Warning "scoop not found, skipping Scoop update"
        return
    }
    foreach ($updateArgs in @('update'), @('update', '*')) {
        $failed = $false
        # Scoop can print ERROR via Write-Host and still exit with code 0.
        scoop @updateArgs 2>&1 6>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord] -or
                ($_ -is [System.Management.Automation.InformationRecord] -and "$_" -match '^ERROR ')) {
                $failed = $true
            }
            $_
        }
        if ($failed -or $LASTEXITCODE -ne 0) {
            Write-Warning "scoop $updateArgs failed, skipping cleanup"
            return
        }
    }
    scoop cleanup *
}

function z {
    if ($args.Count -eq 0) {
        Set-Location -LiteralPath $env:USERPROFILE\workspace
    }
    else {
        $target = $args[0].Trim()
        if (-not $target) {
            Set-Location -LiteralPath $env:USERPROFILE\workspace
        }
        elseif (Test-Path -LiteralPath $target -PathType Container) {
            Set-Location -LiteralPath $target
        }
        else {
            Write-Warning "Directory not found: $target"
        }
    }
}

function t {
    $target = Join-Path $env:USERPROFILE "workspace\tmp"
    New-Item -Path $target -ItemType Directory -Force | Out-Null
    Set-Location -LiteralPath $target
}

function gb {
    param(
        [string]$Path = ""
    )
    $target = $Path.Trim()
    if (-not $target) {
        $target = $pwd
    }
    if (Test-Path -LiteralPath $target -PathType Container) {
        wt -w 0 -p "Git Bash" -d "$target"
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "wt exited with code $LASTEXITCODE for: $target"
        }
    }
    else {
        Write-Warning "Directory not found: $target"
    }
}

function e {
    if ($args.Count -eq 0) {
        Invoke-Item -LiteralPath $env:USERPROFILE\workspace
    }
    else {
        $target = $args[0].Trim()
        if (-not $target) {
            Invoke-Item -LiteralPath $env:USERPROFILE\workspace
        }
        elseif (Test-Path -LiteralPath $target) {
            Invoke-Item -LiteralPath $target
        }
        else {
            Write-Warning "Path not found: $target"
        }
    }
}
