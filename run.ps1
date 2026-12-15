param(
    [string]$JavaFxLib,
    [switch]$CompileOnly
)

$ErrorActionPreference = 'Stop'
if (-not $JavaFxLib) {
    if ($env:JAVAFX_HOME) {
        $JavaFxLib = Join-Path $env:JAVAFX_HOME 'lib'
    } elseif (Test-Path -LiteralPath 'C:\java') {
        $sdkJar = Get-ChildItem -LiteralPath 'C:\java' -Recurse -Filter 'javafx.controls.jar' -File |
            Select-Object -First 1
        if ($sdkJar) { $JavaFxLib = $sdkJar.DirectoryName }
    }
}
if (-not $JavaFxLib -or -not (Test-Path -LiteralPath (Join-Path $JavaFxLib 'javafx.media.jar'))) {
    throw 'Specify the JavaFX SDK lib directory with -JavaFxLib.'
}
$JavaFxLib = (Resolve-Path -LiteralPath $JavaFxLib).Path

$output = Join-Path $PSScriptRoot 'target/sdk-run'
$sources = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'src/main/java') -Recurse -Filter '*.java' -File |
    ForEach-Object FullName)
New-Item -ItemType Directory -Force -Path $output | Out-Null
& javac --release 17 -encoding UTF-8 --module-path $JavaFxLib --add-modules javafx.controls,javafx.media -d $output $sources
if ($LASTEXITCODE -ne 0) { throw 'Java compilation failed.' }
Copy-Item -Path (Join-Path $PSScriptRoot 'src/main/resources/*') -Destination $output -Recurse -Force

if (-not $CompileOnly) {
    $mysqlJar = Join-Path $env:USERPROFILE '.m2/repository/com/mysql/mysql-connector-j/26.10.0/mysql-connector-j-26.10.0.jar'
    $classpath = $output
    if (Test-Path -LiteralPath $mysqlJar) { $classpath = "$classpath;$mysqlJar" }
    Push-Location -LiteralPath $PSScriptRoot
    try {
        & java --module-path $JavaFxLib --add-modules javafx.controls,javafx.media -cp $classpath beginner.Main
        if ($LASTEXITCODE -ne 0) { throw 'JavaFX failed to run.' }
    } finally {
        Pop-Location
    }
}
