#!/usr/bin/env pwsh
# Chance Hardman
# Lab 9 - PowerShell Filemaker
# CS 3030 - Scripting Languages
# filemaker.ps1

# Verify commandline parameters
if ($args.Length -ne 3) {
    Write-Host "Usage: ./filemaker.ps1 <commandfile> <outputfile> <recordcount>"
    exit 1
}

$commandFile = $args[0]
$outputFile = $args[1]
$recordCount = 0

if (-not [int]::TryParse($args[2], [ref]$recordCount) -or $recordCount -le 0) {
    Write-Host "Error: recordcount must be a positive integer."
    exit 1
}

# Read the input command file
try {
    $inputCommands = Get-Content -Path $commandFile -ErrorAction Stop
}
catch {
    Write-Host "Error reading command file: $($_)"
    exit 1
}

# Create or clear the output file
try {
    New-Item -Path $outputFile -Force -ErrorAction Stop | Out-Null
}
catch {
    Write-Host "Error creating output file: $($_)"
    exit 1
}

# Preload files for WORD commands into a dictionary
$randomFiles = @{}

function Get-RandomWord($filename) {
    if (-not $randomFiles.ContainsKey($filename)) {
        try {
            $randomFiles[$filename] = Get-Content -Path $filename -ErrorAction Stop
        }
        catch {
            Write-Host "Error reading file ${filename}: $($_)"
            exit 1
        }
    }
    $words = $randomFiles[$filename]
    return $words | Get-Random
}

# Function to process escape sequences in a STRING command.
# It converts literal "\n" to an actual newline and "\t" to an actual tab.
function Process-EscapeSequences($string) {
    $string = $string -replace [regex]::Escape("\n"), "`n"
    $string = $string -replace [regex]::Escape("\t"), "`t"
    return $string
}

# Process HEADER commands once (if any)
foreach ($line in $inputCommands) {
    if ($line -match '^\s*HEADER\s+(.*)$') {
        # Extract header string enclosed in quotes
        $headerStr = $matches[1] -replace '^(["''])(.*)\1$', '$2'
        $headerStr = Process-EscapeSequences $headerStr
        Add-Content -Path $outputFile -Value $headerStr -NoNewline
    }
}

# Generate each record
for ($i = 0; $i -lt $recordCount; $i++) {
    # Dictionary to store random data for the current record
    $randomData = @{}
    # Accumulate the output for this record in a variable
    $recordContent = ""

    # Process each command for this record (skip HEADER commands)
    foreach ($line in $inputCommands) {
        if ($line -match '^\s*HEADER\s+') { continue }
        if ($line -match '^\s*(\w+)\s+(.*)$') {
            $command = $matches[1]
            $params = $matches[2]

            switch ($command.ToUpper()) {
                "STRING" {
                    # Extract the quoted string; no extra trimming
                    if ($params -match '^(["''])(.*)\1$') {
                        $str = $matches[2]
                    }
                    else {
                        $str = $params
                    }
                    # Process escape sequences so \n and \t become actual newline and tab
                    $recordContent += Process-EscapeSequences $str
                }
                "WORD" {
                    # Expected format: WORD label "filename"
                    if ($params -match '^\s*(\S+)\s+(["''])(.+?)\2\s*$') {
                        $label = $matches[1]
                        $filename = $matches[3]
                        $word = Get-RandomWord $filename
                        $randomData[$label] = $word
                        $recordContent += $word
                    }
                    else {
                        Write-Host "Error parsing WORD command: $line"
                        exit 1
                    }
                }
                "INTEGER" {
                    # Expected format: INTEGER label min max
                    if ($params -match '^\s*(\S+)\s+(\d+)\s+(\d+)\s*$') {
                        $label = $matches[1]
                        $min = [int]$matches[2]
                        $max = [int]$matches[3]
                        $num = Get-Random -Minimum $min -Maximum ($max + 1)
                        $randomData[$label] = $num
                        $recordContent += $num
                    }
                    else {
                        Write-Host "Error parsing INTEGER command: $line"
                        exit 1
                    }
                }
                "REFER" {
                    # Expected format: REFER label
                    $label = $params.Trim()
                    if ($randomData.ContainsKey($label)) {
                        $recordContent += $randomData[$label]
                    }
                    else {
                        Write-Host "Error: REFER command for undefined label '${label}'"
                        exit 1
                    }
                }
                default {
                    Write-Host "Unknown command: ${command}"
                    exit 1
                }
            }
        }
    }
    # Write the accumulated record to the output file exactly as processed.
    Add-Content -Path $outputFile -Value $recordContent -NoNewline
}

Write-Host "File created successfully with $recordCount records."
exit 0

