[CmdletBinding()]
Param(
    [Parameter(Position=0)]
    [string]$SearchPath = "C:\",

    [Parameter(Position=1)]
    [string]$OutputFile = "FindCreds_Results.txt",

    [Parameter()]
    [string[]]$Extensions = @(".txt", ".vba", ".py", ".ini", ".cfg", ".config", ".xml", ".ps1", ".php", ".aspx", ".asp", ".json", ".yml", ".yaml"),

    [Parameter()]
    [string[]]$ExcludePaths = @(
        "c:\windows\systemapps\",
        "c:\windows\system32\",
        "c:\windows\syswow64\",
        "c:\windows\winsxs\",
        "c:\windows\microsoft.net\",
        "c:\program files (x86)\dotnet\packs\",
        "c:\program files (x86)\reference assemblies\",
        "c:\program files\dotnet\packs\",
        "c:\program files\reference assemblies\"
    ),

    [Parameter()]
    [string[]]$DirExcludes = @("c:\windows\winsxs", "c:\windows\systemapps"),

    [Parameter()]
    [string[]]$FileNames = @("plum.sqlite","unattend.xml")
)

Write-Output ""
Write-Output "::::: FindCreds: Windows Password Searcher :::::"
Write-Output "by Lof1 ;)"
Write-Output ""
Write-Output ""

# Regular expression for password
$keywords = @(
    '(?i)<pass.+</pass>',
    '(?i)<passwo?r?d.+</passwo?r?d>',
    '(?i)<passwo?r?d>\n\s+<value>.+</value>',
    "(?i)passwo?r?d'?\s?=\s?'?[^'\;\)\s\(\)\{\}]{6,50}",
    '(?i)passwo?r?d"?\s?=\s?"?[^"\;\)\s\(\)\{\}]{6,50}',
    "(?i)passwo?r?d'?\s?:\s?'?[^'\;\)\s\(\)\{\}]{6,50}",
    '(?i)passwo?r?d"?\s?:\s?"?[^"\;\)\s\(\)\{\}]{6,50}',
    '(?i)passwo?r?d"?>\s?"?[^"\s\;\)\<\(\)\{\}]{6,50}',
    "(?i)passwo?r?d'?>\s?'?[^'\s\;\)\<\(\)\{\}]{6,50}",
    '(?i)textmode\s?=\s?"?passwo?r?d',
    "(?i)textmode\s?=\s?'?passwo?r?d",
    "(?i)<add.+passwo?r?d.+value.+/>",
    "(?i)<.{3,30}passwo?r?d.{1,30}value.+/\w+>"
)

# Reset output file
if (Test-Path $OutputFile) { Remove-Item $OutputFile }

# Helper function to check if path is excluded
function Is-ExcludedPath {
    param([string]$path, [string[]]$excludeList)
    $lowerPath = $path.ToLower()
    foreach ($exclusion in $excludeList) {
        if ($lowerPath.StartsWith($exclusion)) { return $true }
    }
    return $false
}

# Search Files
Write-Host "Scanning filesystem for files (this may take a while)..."

$files = Get-ChildItem -Path $SearchPath -File -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "Checking $($files.Count) files for password patterns and specific names..."

foreach ($file in $files) {
    if (Is-ExcludedPath $file.FullName $ExcludePaths) { continue }

    if ($FileNames -contains $file.Name.ToLower()) {
        Write-Host "[+] Found Interesting file: $($file.FullName)" -ForegroundColor Cyan
        "[+] Found Interesting file: $($file.FullName)" | Out-File -FilePath $OutputFile -Append
    }

    if ($Extensions -contains $file.Extension.ToLower()) {
        try {
            $matches = Select-String -Path $file.FullName -Pattern $keywords -AllMatches -ErrorAction Stop
            foreach ($match in $matches) {
                foreach ($submatch in $match.Matches) {
                    $result = "`n[+] Possible password found in: $($file.FullName)`n    Line $($match.LineNumber) >> $($submatch.Value)"
                    $result | Tee-Object -FilePath $OutputFile -Append
                }
            }
        } catch { 
            continue 
        }
    }
}

# Search Directories
Write-Host "Scanning filesystem for script directories..."

$directories = Get-ChildItem -Path $SearchPath -Directory -Recurse -Force -ErrorAction SilentlyContinue

foreach ($dir in $directories) {
    if (($dir.Name -ieq "scripts" -or $dir.Name -ieq "script") -and -not (Is-ExcludedPath $dir.FullName $DirExcludes)) {
        $msg = "[+] Script Folder Found: $($dir.FullName)"
        Write-Host $msg -ForegroundColor Yellow
        $msg | Out-File -FilePath $OutputFile -Append
    }
}

Write-Host "`n[+] Scan complete. Results saved to $OutputFile" -ForegroundColor Green
