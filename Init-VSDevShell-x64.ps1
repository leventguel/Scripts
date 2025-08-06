if (Test-Path "$env:VSINSTALLDIR\VC\Auxiliary\Build\vcvars64.bat") {
    & "$env:VSINSTALLDIR\VC\Auxiliary\Build\vcvars64.bat"
    $env:PATH = "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Tools\MSVC\14.43.34808\bin\HostX64\x64;" + $env:PATH
    Write-Output "x64 environment initialized."
} else {
    Write-Output "Visual Studio variables not set."
}