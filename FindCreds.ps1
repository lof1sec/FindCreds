Write-Output ""
Write-Output "::::: FindCreds: Windows Password Searcher :::::"
Write-Output "by Lof1 ;)"
Write-Output ""
Write-Output ""

# File Extensions
$extensions = @(".txt", ".vba", ".py", ".ini", ".cfg", ".config", ".xml", ".ps1", ".php", ".aspx", ".asp")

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

# Configuration
$searchPath = "C:\"  # Change as needed...
$excludePaths = @(
    "c:\windows\systemapps\",
    "c:\windows\system32\",
    "c:\windows\syswow64\",
    "c:\windows\winsxs\",
    "c:\windows\microsoft.net\",
    "c:\program files (x86)\dotnet\packs\",
    "c:\program files (x86)\reference assemblies\",
    "c:\program files\dotnet\packs\",
    "c:\program files\reference assemblies\"
)
$dirExcludes = @("c:\windows\winsxs", "c:\windows\systemapps")
$outputFile = "FindCreds_Results.txt"
$fileNames = @("plum.sqlite","unattend.xml")

# Reset output file
if (Test-Path $outputFile) { Remove-Item $outputFile }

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

$files = Get-ChildItem -Path $searchPath -File -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "Checking $($files.Count) files for password patterns and specific names..."

foreach ($file in $files) {
    if (Is-ExcludedPath $file.FullName $excludePaths) { continue }

    if ($fileNames -contains $file.Name.ToLower()) {
        Write-Host "[+] Found Interesting file: $($file.FullName)" -ForegroundColor Cyan
        "[+] Found Interesting file: $($file.FullName)" | Out-File -FilePath $outputFile -Append
    }

    if ($extensions -contains $file.Extension.ToLower()) {
        try {
            $matches = Select-String -Path $file.FullName -Pattern $keywords -AllMatches -ErrorAction Stop
            foreach ($match in $matches) {
                foreach ($submatch in $match.Matches) {
                    $result = "`n[+] Possible password found in: $($file.FullName)`n    Line $($match.LineNumber) >> $($submatch.Value)"
                    $result | Tee-Object -FilePath $outputFile -Append
                }
            }
        } catch { 
            continue 
        }
    }
}

# Search Directories
Write-Host "Scanning filesystem for script directories..."

$directories = Get-ChildItem -Path $searchPath -Directory -Recurse -Force -ErrorAction SilentlyContinue

foreach ($dir in $directories) {
    if (($dir.Name -ieq "scripts" -or $dir.Name -ieq "script") -and -not (Is-ExcludedPath $dir.FullName $dirExcludes)) {
        $msg = "[+] Script Folder Found: $($dir.FullName)"
        Write-Host $msg -ForegroundColor Yellow
        $msg | Out-File -FilePath $outputFile -Append
    }
}

Write-Host "`n[+] Scan complete. Results saved to $outputFile" -ForegroundColor Green
