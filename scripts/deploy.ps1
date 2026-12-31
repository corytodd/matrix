Get-Content (Join-Path $PSScriptRoot "../.env") | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
        [System.Environment]::SetEnvironmentVariable($Matches[1].Trim(), $Matches[2].Trim())
    }
}

$Remote = "$($env:USER)@$($env:HOST)"
$Dest = $env:DEST
$Sha = git rev-parse HEAD

ssh $Remote "mkdir -p $Dest/caddy/sites $Dest/caddy/static $Dest/tuwunel $Dest/coturn $Dest/livekit"
scp docker-compose.yml "${Remote}:${Dest}/docker-compose.yml"
scp caddy/Caddyfile "${Remote}:${Dest}/caddy/Caddyfile" 2>$null
scp caddy/static/key.asc "${Remote}:${Dest}/caddy/static/key.asc"
scp tuwunel/tuwunel.toml "${Remote}:${Dest}/tuwunel/tuwunel.toml"
scp coturn/turnserver.conf "${Remote}:${Dest}/coturn/turnserver.conf"
scp livekit/livekit.yaml "${Remote}:${Dest}/livekit/livekit.yaml"
scp server/99-matrix.conf "${Remote}:/tmp/99-matrix.conf"

ssh $Remote "cd $Dest && GIT_SHA=$Sha docker compose up -d --pull always --remove-orphans"
