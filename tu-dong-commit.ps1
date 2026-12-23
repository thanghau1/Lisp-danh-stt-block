# Tu dong commit va push file DSTTTBL.lsp len GitHub
param([switch]$Install)

$repoUrl = 'https://github.com/thanghau1/Lisp-danh-stt-block.git'
Set-Location -LiteralPath $PSScriptRoot

function Stop-WithMessage($msg) {
    Write-Host $msg -ForegroundColor Red
    Read-Host 'Nhan Enter de thoat'
    exit 1
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Stop-WithMessage 'May chua cai Git. Cai tai https://git-scm.com/download/win roi chay lai.'
}

if ($Install) {
    $link = Join-Path ([Environment]::GetFolderPath('Startup')) 'Tu dong commit DSTTTBL.lnk'
    $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
    $sc.TargetPath = 'powershell.exe'
    $sc.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '"'
    $sc.WorkingDirectory = $PSScriptRoot
    $sc.WindowStyle = 7
    $sc.Save()
    Write-Host 'Da cai tu chay khi dang nhap Windows.'
}

# Chi cho phep mot ban chay cung luc
$mutex = New-Object System.Threading.Mutex($false, 'TuDongCommitDSTTTBL')
if (-not $mutex.WaitOne(0)) {
    Write-Host 'Cong cu dang chay o cua so khac.'
    Start-Sleep 5
    exit 0
}

# Lan dau: noi thu muc nay voi repo tren GitHub
git rev-parse --verify -q origin/main *> $null
if ($LASTEXITCODE -ne 0) {
    if (-not (Test-Path -LiteralPath '.git')) { git init -q }
    git remote remove origin *> $null
    git remote add origin $repoUrl
    git fetch -q origin main
    if ($LASTEXITCODE -ne 0) { Stop-WithMessage 'Khong ket noi duoc GitHub. Kiem tra mang roi chay lai.' }
    git symbolic-ref HEAD refs/heads/main
    git reset -q origin/main
    git branch -q --set-upstream-to=origin/main
}

if (-not (git config user.name))  { git config user.name 'thanghau1' }
if (-not (git config user.email)) { git config user.email 'thanghau1@users.noreply.github.com' }

Write-Host 'Dang theo doi file DSTTTBL.lsp. Thu nho cua so nay, dung dong.' -ForegroundColor Green

while ($true) {
    if (git status --porcelain -- 'DSTTTBL.lsp') {
        Start-Sleep -Seconds 10   # cho luu file xong
        git add -A -- 'DSTTTBL.lsp'
        git commit -q -m ('Tu dong: cap nhat lisp ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
    }
    $ahead = git rev-list --count origin/main..HEAD
    if ([int]$ahead -gt 0) {
        git pull -q --rebase --autostash origin main
        if ($LASTEXITCODE -ne 0) {
            git rebase --abort *> $null
            Write-Host 'Chua dong bo duoc voi GitHub, se thu lai sau 1 phut.' -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        } else {
            git push -q origin main
            if ($LASTEXITCODE -eq 0) {
                Write-Host ((Get-Date -Format 'HH:mm:ss') + ' Da day len GitHub.')
            } else {
                Write-Host 'Day len GitHub that bai (kiem tra mang / dang nhap), se thu lai sau 1 phut.' -ForegroundColor Yellow
                Start-Sleep -Seconds 60
            }
        }
    }
    Start-Sleep -Seconds 5
}
