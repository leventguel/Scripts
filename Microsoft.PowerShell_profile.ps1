$env:PATH += "C:\Program Files\Emacs\emacs-29.4\bin\"
function emacs_shell { param([string]$path) if ($path) { emacs -nw $path }
else {emacs -nw}}
Set-Alias -Name edit -Value emacs_shell

function grep {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Pattern,
        
        [string]$Path = ".",
        
        [switch]$CaseInsensitive,
        
        [switch]$Recursive,
        
        [switch]$ShowLineNumbers
    )

    $options = @{ Pattern = $Pattern }

    if ($CaseInsensitive) { $options.Add("CaseSensitive", $false) }

    if (Test-Path $Path -PathType Leaf) {
        $options["Path"] = $Path
        $result = Select-String @options
    } else {
        if ($Recursive) { $options.Add("Recurse", $true) }
        $result = Get-ChildItem -Path $Path -File -Recurse:$Recursive | Select-String @options
    }

    foreach ($match in $result) {
        if ($ShowLineNumbers) {
            Write-Host "$($match.Path):$($match.LineNumber): " -NoNewline -ForegroundColor Cyan
        } else {
            Write-Host "$($match.Path): " -NoNewline -ForegroundColor Cyan
        }

        Write-Host "$($match.Line)" -ForegroundColor Yellow
    }
}

Set-Alias g grep

function Show-ImportantLogs {
    param(
        [int]$HoursBack = 24,
        [string]$ErrorId = ""
    )

    $timeLimit = (Get-Date).AddHours(-$HoursBack)

    $filter = @{ 
        LogName = "System", "Application", "Security", "Microsoft-Windows-WindowsUpdateClient/Operational"
        StartTime = $timeLimit
        Level = 1, 2, 3
    }

    # Retrieve logs
    $logs = Get-WinEvent -FilterHashtable $filter | Select-Object TimeCreated, ProviderName, Id, LevelDisplayName, Message

    # Filter by ErrorId if provided
    if ($ErrorId -and ($ErrorId -match "^[0-9A-Fa-f]+$")) {
        $numericId = [UInt32]("0x$ErrorId")
        Write-Host "Converted Error ID: $numericId" -ForegroundColor Green
        $logs = $logs | Where-Object { $_.Id -match $numericId }
    }

    if ($logs.Count -eq 0) {
        Write-Host "No logs found for the given criteria." -ForegroundColor Yellow
        return
    }

    foreach ($log in $logs) {
        # Assign colors based on severity
        $color = switch ($log.LevelDisplayName) {
            "Critical" { "Red" }
            "Error" { "DarkRed" }
            "Warning" { "Yellow" }
            Default { "White" }
        }

        Write-Host "$($log.TimeCreated) [$($log.LevelDisplayName)] $($log.ProviderName) (ID: $($log.Id))" -ForegroundColor Cyan
        Write-Host "$($log.Message)`n" -ForegroundColor $color
    }
}

function gradle { & "C:\gradle-8.14\bin\gradle.bat" $args }

function Switch-Gradle {
    param ([string]$version = "8.14")

    $gradlePath76 = "C:\gradle-7.6"
    $gradlePath82 = "C:\gradle-8.2"
    $gradlePath814 = "C:\gradle-8.14"

    # Remove existing Gradle paths from PATH
    $env:PATH = ($env:PATH -replace [regex]::Escape("$gradlePath76\bin;"), "")
    $env:PATH = ($env:PATH -replace [regex]::Escape("$gradlePath82\bin;"), "")
    $env:PATH = ($env:PATH -replace [regex]::Escape("$gradlePath814\bin;"), "")

    if ($version -eq "7.6") {
        if (Get-Command gradle -ErrorAction SilentlyContinue) {
            Remove-Item Function:\gradle
        }
        $env:GRADLE_HOME = $gradlePath76
        $env:PATH = "$gradlePath76\bin;" + $env:PATH
        function gradle { & "$gradlePath76\bin\gradle.bat" $args }
        Write-Host "✅ Switched to Gradle 7.6"
    } elseif ($version -eq "8.2") {
        if (Get-Command gradle -ErrorAction SilentlyContinue) {
            Remove-Item Function:\gradle
        }
        $env:GRADLE_HOME = $gradlePath814
        $env:PATH = "$gradlePath82\bin;" + $env:PATH
        function gradle { & "$gradlePath82\bin\gradle.bat" $args }
        Write-Host "✅ Switched to Gradle 8.2"
    } elseif ($version -eq "8.14") {
        if (Get-Command gradle -ErrorAction SilentlyContinue) {
            Remove-Item Function:\gradle
        }
        $env:GRADLE_HOME = $gradlePath814
        $env:PATH = "$gradlePath814\bin;" + $env:PATH
        function gradle { & "$gradlePath814\bin\gradle.bat" $args }
        Write-Host "✅ Switched to Gradle 8.14"
    } else {
        Write-Host "❌ Invalid Gradle version. Use '7.6', '8.2' or '8.14'."
    }
}

Set-Alias logs Show-ImportantLogs
Set-Alias which where.exe
# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# Be aware that if you are missing these lines from your profile, tab completion
# for `choco` will not function.
# See https://ch0.co/tab-completion for details.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}
