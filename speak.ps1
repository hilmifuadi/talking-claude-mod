# Speaks UTF-8 stdin with Fish Audio.
# With -Resolve, stdin is a preset number, voice id or name, and "id|label" is printed.
# Env: FISH_API_KEY (required), TALK_VOICES (optional "id0,id1,..."), FISH_MODEL (optional).
param([switch]$Resolve)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$file = Join-Path $env:TEMP "talk-$PID.mp3"

function Get-Setting($name) {
  $value = [Environment]::GetEnvironmentVariable($name, 'Process')
  if (-not $value) { $value = [Environment]::GetEnvironmentVariable($name, 'User') }
  $value
}

try {
  $text = (New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)).ReadToEnd().Trim()
  $key = Get-Setting 'FISH_API_KEY'
  if (-not $key) { throw 'FISH_API_KEY is not set' }
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $headers = @{ Authorization = "Bearer $key" }

  if ($Resolve) {
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    if ($text -match '^\d$') {
      $presets = @("$(Get-Setting 'TALK_VOICES')" -split ',' | ForEach-Object { $_.Trim() })
      $id = $presets[[int]$text]
      if ($text -eq '0') { "$id|default voice" }
      elseif ($id) { "$id|preset $text" }
      else { throw "preset $text is empty, add it to TALK_VOICES" }
    } elseif ($text -match '^[0-9a-fA-F]{32}$') {
      "$text|voice $text"
    } else {
      $url = 'https://api.fish.audio/model?sort_by=task_count&page_size=1&title=' + [Uri]::EscapeDataString($text)
      $hit = (Invoke-RestMethod -Uri $url -Headers $headers).items | Select-Object -First 1
      if (-not $hit) { throw "no voice called '$text'" }
      "$($hit._id)|`"$($hit.title)`" ($($hit._id))"
    }
    exit 0
  }

  $body = @{ text = $text; format = 'mp3' }
  if ($env:TALK_STYLE) {
    # [cue] plus a higher temperature carries the style
    $body.text = "[$env:TALK_STYLE] $text"
    $body.temperature = 0.85
  }
  if ($env:TALK_VOICE) { $body.reference_id = $env:TALK_VOICE }
  # listed at $0 on the Fish Audio pricing page (December 2026)
  $headers.model = Get-Setting 'FISH_MODEL'
  if (-not $headers.model) { $headers.model = 's3-pro-free' }

  # one retry for a dropped connection or a busy server; a 4xx would only fail again
  foreach ($attempt in 1, 2) {
    try {
      Invoke-WebRequest -UseBasicParsing -Method Post -Uri 'https://api.fish.audio/v1/tts' `
        -Headers $headers -ContentType 'application/json' `
        -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json $body))) `
        -TimeoutSec 50 -OutFile $file
      break
    } catch {
      $status = [int]$_.Exception.Response.StatusCode
      if ($attempt -eq 2 -or ($status -ge 400 -and $status -lt 500 -and $status -ne 429)) { throw }
      Start-Sleep -Seconds 1
    }
  }

  Add-Type -Name Mci -Namespace Win -MemberDefinition '[DllImport("winmm.dll", CharSet = CharSet.Unicode)] public static extern int mciSendString(string c, System.Text.StringBuilder r, int n, IntPtr h);'
  function Send-Mci($command) {
    $code = [Win.Mci]::mciSendString($command, $null, 0, [IntPtr]::Zero)
    if ($code -ne 0) { throw "could not play audio (MCI $code)" }
  }

  # A sleeping speaker or headset swallows the first word, so wake it with near silence.
  # shortcut: fixed 700 ms, make it a setting if some device needs longer
  $samples = 5600
  $wav = New-Object IO.MemoryStream
  $w = New-Object IO.BinaryWriter($wav)
  $w.Write([char[]]'RIFF'); $w.Write([int](36 + $samples * 2)); $w.Write([char[]]'WAVEfmt ')
  $w.Write([int]16); $w.Write([int16]1); $w.Write([int16]1); $w.Write([int]8000); $w.Write([int]16000)
  $w.Write([int16]2); $w.Write([int16]16); $w.Write([char[]]'data'); $w.Write([int]($samples * 2))
  for ($i = 0; $i -lt $samples; $i++) { $w.Write([int16]($i % 2)) }
  $wav.Position = 0

  Send-Mci "open `"$file`" type mpegvideo alias a"
  (New-Object Media.SoundPlayer $wav).PlaySync()
  Send-Mci 'play a wait'
  Send-Mci 'close a'
} catch {
  [Console]::Error.WriteLine($_.Exception.Message)
  exit 1
} finally {
  Remove-Item $file -ErrorAction SilentlyContinue
}
