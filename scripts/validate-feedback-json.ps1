param(
  [Parameter(Mandatory=$true)][string]$JsonPath
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $JsonPath)) {
  throw "Arquivo não encontrado: $JsonPath"
}

$raw = Get-Content -Path $JsonPath -Raw -Encoding UTF8
$payload = $raw | ConvertFrom-Json

if ($payload.schema -ne "oh_feedback_v1.2") {
  throw "Schema inválido: esperado 'oh_feedback_v1.2', recebido '$($payload.schema)'"
}

if (-not ($payload.items -is [System.Array])) {
  throw "Campo 'items' deve ser um array."
}

$validVotes = @("up", "down", $null, "")
$validAppStatus = @("none", "applied", "interview", "rejected", "offer")
$validated = @()

foreach ($item in $payload.items) {
  $id = [string]$item.opportunity_id
  if ($id -notmatch '^[a-zA-Z0-9_\-]{6,120}$') {
    throw "opportunity_id inválido: $id"
  }
  $vote = $item.vote
  if ($vote -notin $validVotes) {
    throw "vote inválido para $id : $vote"
  }
  $appStatus = if ($null -eq $item.application_status -or $item.application_status -eq "") { "none" } else { [string]$item.application_status }
  if ($appStatus -notin $validAppStatus) {
    throw "application_status inválido para $id : $appStatus"
  }
  $comment = if ($null -eq $item.comment) { "" } else { [string]$item.comment }
  if ($comment.Length -gt 500) {
    $comment = $comment.Substring(0, 500)
  }
  $updatedAt = [string]$item.updated_at
  if ($updatedAt -notmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}') {
    $updatedAt = (Get-Date).ToString("yyyy-MM-ddTHH:mm:sszzz")
  }

  $validated += [PSCustomObject]@{
    opportunity_id     = $id
    vote               = if ($vote -eq "") { $null } else { $vote }
    is_favorite        = if ([bool]$item.is_favorite) { 1 } else { 0 }
    is_viewed          = if ([bool]$item.is_viewed) { 1 } else { 0 }
    application_status = $appStatus
    comment            = $comment
    updated_at         = $updatedAt
  }
}

[PSCustomObject]@{
  valid      = $true
  schema     = $payload.schema
  count      = $validated.Count
  items      = $validated
} | ConvertTo-Json -Depth 5
