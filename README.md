# Filemaker: Test-Data Generator in PowerShell

A PowerShell version of a command-line tool that generates files of random, structured records from a small command language. Made for **CS 3030 – Scripting Languages** at Weber State University (Spring 2025, lab 9).

## What it does

`filemaker.ps1` reads a commands file and writes the requested number of records to an output file:

| Command | Effect |
| --- | --- |
| `HEADER "text"` | Writes a header line once at the top of the file |
| `STRING 'text'` | Writes literal text (supports escapes such as `\n` and `\t`) |
| `WORD label "file.txt"` | Picks a random line from a word list and remembers it under `label` |
| `INTEGER label min max` | Picks a random integer in range and remembers it under `label` |
| `REFER label` | Writes the value previously stored under `label` |

It validates its parameters and the files it opens, and exits with an error message when something is wrong.

## Run it

Requires [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell) (`pwsh`).

```powershell
./filemaker.ps1 lab9cmds2 people.csv 5
```

Usage: `./filemaker.ps1 <commandfile> <outputfile> <recordcount>`

The sample commands file builds name and email records from `firstnames.txt` and `surnames.txt`.

## Tech

PowerShell 7. The course-provided Cucumber/Aruba feature files are in `features/`.

