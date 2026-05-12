$site = 'C:\xampp\htdocs\wpframe-site'
$sample = Join-Path $site 'wp-config-sample.php'
$config = Join-Path $site 'wp-config.php'

if (-Not (Test-Path $sample)) {
    throw "Missing sample config: $sample"
}

$text = Get-Content -Path $sample -Raw

try {
    $saltResponse = Invoke-WebRequest -Uri 'https://api.wordpress.org/secret-key/1.1/salt/' -UseBasicParsing -ErrorAction Stop
    $saltLines = $saltResponse.Content.Trim()
} catch {
    Write-Warning "Failed to fetch WordPress salts. Using placeholder keys."
    $saltLines = @(
        "define('AUTH_KEY',         'put your unique phrase here');",
        "define('SECURE_AUTH_KEY',  'put your unique phrase here');",
        "define('LOGGED_IN_KEY',    'put your unique phrase here');",
        "define('NONCE_KEY',        'put your unique phrase here');",
        "define('AUTH_SALT',        'put your unique phrase here');",
        "define('SECURE_AUTH_SALT', 'put your unique phrase here');",
        "define('LOGGED_IN_SALT',   'put your unique phrase here');",
        "define('NONCE_SALT',       'put your unique phrase here');"
    ) -join "`n"
}

$text = $text -replace "define\( 'DB_NAME', '.*?' \);", "define( 'DB_NAME', 'wpframe_db' );"
$text = $text -replace "define\( 'DB_USER', '.*?' \);", "define( 'DB_USER', 'wpframe_user' );"
$text = $text -replace "define\( 'DB_PASSWORD', '.*?' \);", "define( 'DB_PASSWORD', 'wpframe_pass' );"
$text = $text -replace "define\( 'DB_HOST', '.*?' \);", "define( 'DB_HOST', 'localhost' );"

$pattern = "define\( 'AUTH_KEY'.*?define\( 'NONCE_SALT'.*?;"
$text = [Regex]::Replace($text, $pattern, $saltLines, [System.Text.RegularExpressions.RegexOptions]::Singleline)

[System.IO.File]::WriteAllText($config, $text, (New-Object System.Text.UTF8Encoding $false))
Write-Output "Generated wp-config.php at $config"
