# DbDbDeep 설치와 업데이트 (Windows x64)
# 실행: irm https://raw.githubusercontent.com/lima1016/DbDbDeep-releases/main/install.ps1 | iex
& {
  $ErrorActionPreference = 'Stop'
  # 진행 막대를 그리면 Windows PowerShell 5.1의 다운로드가 몇 배 느려진다.
  $ProgressPreference = 'SilentlyContinue'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $releases = 'https://github.com/lima1016/DbDbDeep-releases/releases'

  if (-not [Environment]::Is64BitOperatingSystem) { throw '64비트 Windows에서만 설치할 수 있습니다.' }
  # 사용 중인 앱을 교체하지 않도록 내려받기 전에 확인한다.
  if (Get-Process -Name DbDbDeep -ErrorAction SilentlyContinue) { throw 'DbDbDeep이 켜져 있습니다. 앱을 끈 뒤 다시 실행해 주세요.' }

  $temp = Join-Path ([IO.Path]::GetTempPath()) ('dbdbdeep-' + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $temp | Out-Null
  try {
    # 받는 도중 새 버전이 나와도 섞이지 않게 버전을 먼저 정한다.
    $latest = Join-Path $temp 'latest.json'
    Invoke-WebRequest -UseBasicParsing "$releases/latest/download/latest.json" -OutFile $latest
    $version = ([IO.File]::ReadAllText($latest) | ConvertFrom-Json).version
    if ($version -notmatch '^\d+\.\d+\.\d+$') { throw '최신 버전을 확인하지 못했습니다.' }

    Write-Host "DbDbDeep $version 내려받는 중"
    $setup = Join-Path $temp 'DbDbDeep-setup.exe'
    $sums = Join-Path $temp 'SHA256SUMS.txt'
    Invoke-WebRequest -UseBasicParsing "$releases/download/v$version/SHA256SUMS.txt" -OutFile $sums
    Invoke-WebRequest -UseBasicParsing "$releases/download/v$version/DbDbDeep-setup.exe" -OutFile $setup
    $line = @([IO.File]::ReadAllLines($sums) | Where-Object { $_ -match '^[0-9a-f]{64}  DbDbDeep-setup\.exe$' })
    if ($line.Count -ne 1 -or (Get-FileHash $setup -Algorithm SHA256).Hash -ne $line[0].Substring(0, 64)) {
      throw '내려받은 파일이 게시된 파일과 달라 설치하지 않았습니다. 다시 시도해 주세요.'
    }

    Write-Host "DbDbDeep $version 설치 창에서 계속해 주세요."
    # 인자 없이 실행해야 자체 설치 창이 열린다. '바로 열기'로 실행한 앱은 기다리지 않는다.
    $installer = Start-Process -FilePath $setup -PassThru
    $installer.WaitForExit()
    if ($installer.ExitCode -ne 0) { throw "설치를 끝내지 못했습니다. (코드 $($installer.ExitCode))" }
  } finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
  }
}
