$h = @{ 'User-Agent' = 'opencode' }
for ($i = 0; $i -lt 15; $i++) {
    try {
        $a = Invoke-RestMethod -Uri 'https://api.github.com/repos/ydxvxdinc-art/ydx-script-vault/actions/runs?per_page=1' -Headers $h -TimeoutSec 25
        $r = $a.workflow_runs[0]
        Write-Output "check=$i status=$($r.status) conclusion=$($r.conclusion) sha=$($r.head_sha.Substring(0,7))"
        if ($r.status -eq 'completed') { break }
    } catch { Write-Output "check=$i rate-limited" }
    Start-Sleep -Seconds 2
}
