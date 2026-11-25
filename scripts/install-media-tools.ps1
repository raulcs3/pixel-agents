$ErrorActionPreference = "Stop"

$workspace = Split-Path -Parent $PSScriptRoot
$project = Join-Path $workspace "godot_office"
$tools = Join-Path $project "tools"
$mediaTools = Join-Path $tools "media\ffmpeg"
$ffmpegBin = Join-Path $mediaTools "bin"
$requirements = Join-Path $PSScriptRoot "requirements-media.txt"
$pythonCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $pythonCmd) { throw "Python no está disponible en PATH. Instala Python 3.14 para el entorno aislado de medios." }

$ffmpegExe = Join-Path $ffmpegBin "ffmpeg.exe"
if (-not (Test-Path -LiteralPath $ffmpegExe)) {
	if (Test-Path -LiteralPath $mediaTools) {
		throw "Ya existe $mediaTools pero no contiene ffmpeg.exe. Revisa esa carpeta antes de continuar; el instalador no la sobrescribe."
	}
	$downloadRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("pixel-agents-media-" + [Guid]::NewGuid().ToString("N"))
	New-Item -ItemType Directory -Path $downloadRoot | Out-Null
	try {
		$archive = Join-Path $downloadRoot "ffmpeg-release-essentials.zip"
		$checksumFile = Join-Path $downloadRoot "ffmpeg-release-essentials.zip.sha256"
		$archiveUrl = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
		Invoke-WebRequest -Uri ($archiveUrl + ".sha256") -OutFile $checksumFile
		Invoke-WebRequest -Uri $archiveUrl -OutFile $archive
		$expected = ([System.IO.File]::ReadAllText($checksumFile).Trim() -split '\s+')[0].ToLowerInvariant()
		if ($expected -notmatch '^[0-9a-f]{64}$') { throw "El servidor de descargas no devolvió un SHA-256 válido." }
		$actual = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
		if ($actual -ne $expected) { throw "FFmpeg no superó la comprobación SHA-256." }
		$expanded = Join-Path $downloadRoot "expanded"
		Expand-Archive -LiteralPath $archive -DestinationPath $expanded
		$ffmpegSource = Get-ChildItem -LiteralPath $expanded -Filter "ffmpeg.exe" -File -Recurse | Select-Object -First 1
		if (-not $ffmpegSource) { throw "El paquete no contiene ffmpeg.exe." }
		$sourceBin = $ffmpegSource.Directory.FullName
		New-Item -ItemType Directory -Path $ffmpegBin -Force | Out-Null
		foreach ($name in @("ffmpeg.exe", "ffprobe.exe", "ffplay.exe")) {
			$source = Join-Path $sourceBin $name
			if (Test-Path -LiteralPath $source) { Copy-Item -LiteralPath $source -Destination $ffmpegBin }
		}
		if (-not (Test-Path -LiteralPath $ffmpegExe)) { throw "No se pudo instalar ffmpeg.exe." }
	} finally {
		if (Test-Path -LiteralPath $downloadRoot) { Remove-Item -LiteralPath $downloadRoot -Recurse -Force }
	}
} else {
	Write-Host "FFmpeg ya está instalado; se conserva la instalación existente."
}

$venv = Join-Path $tools "clipper-venv"
$venvPython = Join-Path $venv "Scripts\python.exe"
$godotIgnore = Join-Path $tools ".gdignore"
if (-not (Test-Path -LiteralPath $godotIgnore)) { New-Item -ItemType File -Path $godotIgnore | Out-Null }
$modelCache = Join-Path $project "models\faster-whisper"
New-Item -ItemType Directory -Path $modelCache -Force | Out-Null
$modelIgnore = Join-Path (Split-Path -Parent $modelCache) ".gdignore"
if (-not (Test-Path -LiteralPath $modelIgnore)) { New-Item -ItemType File -Path $modelIgnore | Out-Null }
if (-not (Test-Path -LiteralPath $venvPython)) {
	& $pythonCmd.Source -m venv $venv
	if ($LASTEXITCODE -ne 0) { throw "No se pudo crear el entorno Python aislado." }
}

& $venvPython -m pip install --disable-pip-version-check -r $requirements
if ($LASTEXITCODE -ne 0) { throw "No se pudieron instalar las dependencias locales de Clipper." }
& $ffmpegExe -version | Select-Object -First 1
& (Join-Path $ffmpegBin "ffprobe.exe") -version | Select-Object -First 1
& $venvPython -c "import av, ctranslate2, faster_whisper; print('Faster-Whisper', faster_whisper.__version__); print('CTranslate2', ctranslate2.__version__); print('PyAV', av.__version__)"
if ($LASTEXITCODE -ne 0) { throw "La comprobación de Faster-Whisper falló." }
Write-Host "Entorno local de Clipper listo. FFmpeg: $ffmpegBin; Python: $venv"
