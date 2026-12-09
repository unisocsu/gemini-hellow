# גיבוי אוטומטי של כתב היד
# רץ כל 10 דקות: מוסיף, מבצע קומיט אם יש שינויים, ודוחף ל־origin/main.
# אם הדחיפה נדחית בגלל שינויים במרוחק — דורס אותם (force), לפי בקשת המשתמש.

$ErrorActionPreference = "Continue"
$repo = "C:\Users\NEO\gemini-hellow"
$log = Join-Path $env:TEMP "gemini-hellow-push.log"
$stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

Set-Location $repo

function Write-Log($text) {
    Add-Content -Path $log -Value "[$stamp] $text"
}

$changes = git status --porcelain
if ($changes) {
    git add -A
    $msg = "Manuscript checkpoint $stamp"
    git -c user.name="OpenCode Writer" -c user.email="writer@opencode.local" commit -m $msg 2>&1 | Out-File -FilePath $log -Append -Encoding utf8
    Write-Log "committed: $msg"
}

$ahead = git rev-list --count origin/main..HEAD 2>$null
if (-not $ahead) { $ahead = 0 }

if ([int]$ahead -gt 0) {
    git push --force origin main 2>&1 | Out-File -FilePath $log -Append -Encoding utf8
    if ($LASTEXITCODE -eq 0) {
        Write-Log "pushed $ahead commit(s) to origin/main"
    } else {
        Write-Log "push failed (exit $LASTEXITCODE)"
    }
} else {
    Write-Log "nothing to push"
}
