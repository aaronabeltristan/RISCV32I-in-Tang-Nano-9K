# run_sim.ps1: compiles and runs one testbench
# Usage: .\run_sim.ps1 register_file_tb

param(
    # Testbench name (file sim/<name>.sv, file list sim/<name>.f)
    [Parameter(Mandatory=$true)]
    [string]
    $Testbench,

    # Output file name, defaults to the testbench name
    [string]
    $Output = $Testbench,

    # Waveform 
    [switch] $Waves
)

$ErrorActionPreference = "Stop"

try {
    # Testbench
    $tb = "sim/${Testbench}.sv"
    if (-not (Test-Path $tb)) {
        Write-Host "Testbench Not Found: $tb. Verify and Enter Again." -ForegroundColor Red
        exit 1
    }
    Write-Host "Testbench Found: $tb" -ForegroundColor Green

    # File list
    $flist = "sim/${Testbench}.f"
    if (Test-Path $flist) {
        $files = Get-Content $flist | Where-Object { $_.Trim() -and -not $_.Trim().StartsWith('#') }
    }
    else {
        $module = $Testbench -replace '_tb$', ''                       # regfile_tb -> regfile
        $rtlFile = Get-ChildItem -Path rtl -Recurse -Filter "$module.sv" | Select-Object -First 1
        if (-not $rtlFile) {
            Write-Host "No $flist and no rtl/**/$module.sv found" -ForegroundColor Red
            exit 1
        }
        $files = @($tb, $rtlFile.FullName)
        Write-Host "No file list; using $tb + $($rtlFile.Name)" -ForegroundColor Yellow
    }
    
    Write-Host "Using $($files.Count) files from ${flist}:" -ForegroundColor Blue
    $files | ForEach-Object { Write-Host "  - $(Split-Path $_ -Leaf)" -ForegroundColor Blue }

    # Output file
    $out = "build/${Output}.vvp"
    New-Item -ItemType Directory -Force -Path build | Out-Null

    # Compile
    Write-Host "Compiling for simulation -> $out" -ForegroundColor Green
    iverilog -g2012 -o $out @files
    if ($LASTEXITCODE -ne 0) {
        Write-Host "COMPILE FAILED" -ForegroundColor Red
        exit 1
    }

    # Run
    New-Item -ItemType Directory -Force -Path wform | Out-Null   # must exist before vvp
    Write-Host "Running simulation..." -ForegroundColor Green
    $simOut = vvp -n $out
    $simExit = $LASTEXITCODE
    $simOut | ForEach-Object { Write-Host $_ }

    # Open the waveform (pass or fail)
    if ($Waves) {
        $vcd = "wform/${Testbench}.vcd"
        if (Test-Path $vcd) { Start-Process gtkwave $vcd }
        else { Write-Host "No waveform at $vcd (check \$dumpfile in the testbench)" -ForegroundColor Yellow }
    }

    # Pass only if vvp exited cleanly AND the testbench printed a line starting with PASS
    if ($simExit -ne 0 -or -not ($simOut -match '^PASS')) {
        Write-Host "SIM FAILED" -ForegroundColor Red
        exit 1
    }
    Write-Host "SIM PASSED" -ForegroundColor Green
    exit 0
}
catch {
    Write-Host "Unexpected Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}