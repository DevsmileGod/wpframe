$siteFolder = 'C:\xampp\htdocs\wpframe-site'
$pluginSrc = 'C:\Users\Administrator\Documents\work\wpframe'
$pluginDest = Join-Path $siteFolder 'wp-content\plugins\wpframe'

if (-Not (Test-Path $siteFolder)) {
    throw "WordPress site folder not found: $siteFolder"
}

Write-Output "Copying plugin to $pluginDest"
if (-Not (Test-Path $pluginDest)) {
    New-Item -ItemType Directory -Path $pluginDest | Out-Null
}
Copy-Item -Path (Join-Path $pluginSrc '*') -Destination $pluginDest -Recurse -Force

$configSample = Join-Path $siteFolder 'wp-config-sample.php'
$configPath = Join-Path $siteFolder 'wp-config.php'
if (-Not (Test-Path $configSample)) {
    throw "wp-config-sample.php not found in $siteFolder"
}

Write-Output "Generating wp-config.php"
$configContent = Get-Content -Path $configSample -Raw

$saltUrl = 'https://api.wordpress.org/secret-key/1.1/salt/'
Write-Output "Fetching security salts from WordPress.org"
try {
    $saltResponse = Invoke-WebRequest -Uri $saltUrl -UseBasicParsing -ErrorAction Stop
    $saltLines = $saltResponse.Content.Trim()
} catch {
    Write-Output "Warning: Failed to fetch salts. Using placeholder keys."
    $saltLines = @(
        "define('AUTH_KEY',         'put your unique phrase here');",
        "define('SECURE_AUTH_KEY',  'put your unique phrase here');",
        "define('LOGGED_IN_KEY',    'put your unique phrase here');",
        "define('NONCE_KEY',        'put your unique phrase here');",
        "define('AUTH_SALT',        'put your unique phrase here');",
        "define('SECURE_AUTH_SALT', 'put your unique phrase here');",
        "define('LOGGED_IN_SALT',   'put your unique phrase here');",
        "define('NONCE_SALT',       'put your unique phrase here');",
        "define('AUTH_KEY',         'put your unique phrase here');",
        "define('SECURE_AUTH_KEY',  'put your unique phrase here');"
    ) -join "`n"
}

$configContent = $configContent -replace "define\( 'DB_NAME', '.*?' \);", "define( 'DB_NAME', 'wpframe_db' );"
$configContent = $configContent -replace "define\( 'DB_USER', '.*?' \);", "define( 'DB_USER', 'wpframe_user' );"
$configContent = $configContent -replace "define\( 'DB_PASSWORD', '.*?' \);", "define( 'DB_PASSWORD', 'wpframe_pass' );"
$configContent = $configContent -replace "define\( 'DB_HOST', '.*?' \);", "define( 'DB_HOST', 'localhost' );"

$pattern = "define\( 'AUTH_KEY'.*?define\( 'NONCE_SALT'.*?;"
$configContent = [Regex]::Replace($configContent, $pattern, $saltLines, [System.Text.RegularExpressions.RegexOptions]::Singleline)

$configContent = $configContent -replace "\$table_prefix = 'wp_';", '$table_prefix = ''wp_'';'

Set-Content -Path $configPath -Value $configContent -Encoding UTF8

Write-Output "Setting permissions and ensuring paths"

$wpCliPath = Join-Path $siteFolder 'wp-cli.phar'
if (-Not (Test-Path $wpCliPath)) {
    Write-Output "Downloading WP-CLI"
    Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar' -OutFile $wpCliPath -UseBasicParsing
}

$phpBinary = (Get-Command php).Source
Write-Output "Running WP-CLI core install"
& $phpBinary $wpCliPath core install --path=$siteFolder --url='http://localhost/wpframe-site' --title='WPFrame Local' --admin_user='admin' --admin_password='Admin@1234' --admin_email='admin@example.com' --skip-email

Write-Output "Setup complete. Visit http://localhost/wpframe-site to finish."
Write-Output "Admin: admin / Admin@1234"
