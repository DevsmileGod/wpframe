$site = 'C:\xampp\htdocs\wpframe-site'
if (-not (Test-Path $site)) {
    New-Item -ItemType Directory -Path $site | Out-Null
}
Set-Location $site
$zip = Join-Path $site 'latest.zip'
Write-Output "Downloading WordPress to $zip"
Invoke-WebRequest -Uri 'https://wordpress.org/latest.zip' -OutFile $zip
Write-Output "Extracting WordPress"
Expand-Archive -Path $zip -DestinationPath $site -Force
Write-Output "Moving WordPress files"
Get-ChildItem -Path (Join-Path $site 'wordpress') | ForEach-Object { Move-Item -Path $_.FullName -Destination $site -Force }
Remove-Item -Path $zip -Force
Remove-Item -Path (Join-Path $site 'wordpress') -Recurse -Force
$mysql = 'C:\xampp\mysql\bin\mysql.exe'
$sql = "CREATE DATABASE IF NOT EXISTS wpframe_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE USER IF NOT EXISTS 'wpframe_user'@'localhost' IDENTIFIED BY 'wpframe_pass'; GRANT ALL PRIVILEGES ON wpframe_db.* TO 'wpframe_user'@'localhost'; FLUSH PRIVILEGES;"
Write-Output "Creating database wpframe_db and user wpframe_user"
& $mysql -u root -e $sql
Write-Output "WordPress download and DB setup complete"
