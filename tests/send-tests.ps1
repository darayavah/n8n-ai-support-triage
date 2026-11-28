# Replays the sample tickets against a local n8n instance.
# Usage: .\tests\send-tests.ps1 [-BaseUrl http://localhost:5678]
param([string]$BaseUrl = 'http://localhost:5678')

Get-ChildItem -Path $PSScriptRoot -Filter '[1-4]-*.json' | Sort-Object Name | ForEach-Object {
    $body = Get-Content $_.FullName -Raw -Encoding UTF8
    $r = Invoke-RestMethod -Method Post -Uri "$BaseUrl/webhook/support-triage" -ContentType 'application/json' -Body $body
    Write-Host ("{0,-32} -> {1}" -f $_.Name, $r.message)
}
# 5-chaos-gold-outage.json targets the "chaos" copy (invalid model id) on /webhook/support-triage-chaos
# to exercise the LLM-failure fallback; that copy is not part of the exported workflow.
