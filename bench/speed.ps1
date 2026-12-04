param([int]$Port = 18086, [string]$LongFile = '', [int]$MaxTokens = 700)
$ErrorActionPreference = 'Stop'
$NL = [Environment]::NewLine
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$tests = [ordered]@{
  code  = 'Write a Python LRU cache class with get, put and a short usage example.'
  prose = 'Write a 300-word story about a lighthouse keeper who finds a strange radio signal.'
  edit  = 'Rewrite this file in full, adding type hints and docstrings to every function. Output only the code.' + $NL + $NL + (Get-Content (Join-Path $here 'edit-src.py') -Raw)
}
if ($LongFile) {
  $tests['long'] = 'Here is a code base:' + $NL + $NL + (Get-Content $LongFile -Raw) + $NL + $NL + 'Explain the architecture, then write a new function that fits it, with tests.'
}
foreach ($k in $tests.Keys) {
  $out = @()
  foreach ($n in 1..2) {
    $body = @{ model = 'bench'; messages = @(@{ role = 'user'; content = $tests[$k] }); max_tokens = $MaxTokens; temperature = 0; chat_template_kwargs = @{ enable_thinking = $false } } | ConvertTo-Json -Depth 5
    $r = Invoke-RestMethod "http://127.0.0.1:$Port/v1/chat/completions" -Method Post -Body $body -ContentType 'application/json; charset=utf-8' -TimeoutSec 900
    $acc = if ($r.timings.draft_n) { ' acc ' + [math]::Round(100 * $r.timings.draft_n_accepted / $r.timings.draft_n) + '%' } else { '' }
    $out += ('{0} tok/s{1}' -f [math]::Round($r.timings.predicted_per_second, 1), $acc)
  }
  '{0,-6} {1}' -f $k, ($out -join ' | ')
}
