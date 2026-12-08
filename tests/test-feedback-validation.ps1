$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$validator = Join-Path $repoRoot "scripts\validate-feedback-json.ps1"
$sampleValid = Join-Path $repoRoot "examples\sample-feedback-export.json"

Write-Output "[TEST 1] Validating sample-feedback-export.json..."
$out = & $validator -JsonPath $sampleValid | ConvertFrom-Json
if (-not $out.valid -or $out.count -ne 2) {
  throw "Expected valid=true and count=2, got valid=$($out.valid), count=$($out.count)"
}
Write-Output "PASS: Valid JSON accepted (count=$($out.count))."

Write-Output "[TEST 2] Rejecting SQL injection payload..."
$tmpBad = Join-Path $env:TEMP "oh_test_sqli.json"
'{"schema":"oh_feedback_v1.2","items":[{"opportunity_id":"bad; DROP TABLE oh_feedback;--","vote":"up"}]}' | Set-Content -Path $tmpBad -Encoding UTF8
$blocked = $false
try {
  & $validator -JsonPath $tmpBad | Out-Null
} catch {
  $blocked = $true
  Write-Output "PASS: Malicious payload blocked ($($_.Exception.Message))."
} finally {
  Remove-Item $tmpBad -Force -ErrorAction SilentlyContinue
}
if (-not $blocked) {
  throw "FAIL: Malicious payload was not blocked."
}

Write-Output "[TEST 3] Rejecting invalid schema..."
$tmpSchema = Join-Path $env:TEMP "oh_test_schema.json"
'{"schema":"wrong_schema","items":[]}' | Set-Content -Path $tmpSchema -Encoding UTF8
$schemaBlocked = $false
try {
  & $validator -JsonPath $tmpSchema | Out-Null
} catch {
  $schemaBlocked = $true
  Write-Output "PASS: Invalid schema blocked ($($_.Exception.Message))."
} finally {
  Remove-Item $tmpSchema -Force -ErrorAction SilentlyContinue
}
if (-not $schemaBlocked) {
  throw "FAIL: Invalid schema was not blocked."
}

Write-Output "ALL TESTS PASSED."
