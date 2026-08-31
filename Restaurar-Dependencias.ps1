#Requires -Version 5.1
<#
    Baixa do nuget.org as 3 DLLs necessarias para o mock e coloca em .\lib :
        MahApps.Metro.dll
        ControlzEx.dll
        Microsoft.Xaml.Behaviors.dll

    Fonte unica: https://api.nuget.org/v3-flatcontainer/  (repositorio oficial NuGet)
    Nada e instalado no sistema; os arquivos ficam apenas nesta pasta.
#>

[CmdletBinding()]
param(
    [switch] $Force
)

$ErrorActionPreference = 'Stop'
$Root   = Split-Path -Parent $PSCommandPath
$LibDir = Join-Path $Root 'lib'
$Tmp    = Join-Path $env:TEMP ('mah_restore_' + [guid]::NewGuid().ToString('N'))

New-Item -ItemType Directory -Path $LibDir -Force | Out-Null
New-Item -ItemType Directory -Path $Tmp    -Force | Out-Null

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem

$Pacotes = @(
    @{ Id = 'controlzex';                   Versao = '4.4.0';  Dll = 'ControlzEx.dll';               Tfms = @('net462','net45') }
    @{ Id = 'microsoft.xaml.behaviors.wpf'; Versao = '1.1.39'; Dll = 'Microsoft.Xaml.Behaviors.dll'; Tfms = @('net462','net45') }
    @{ Id = 'mahapps.metro';                Versao = '2.4.10'; Dll = 'MahApps.Metro.dll';            Tfms = @('net452','net47','net462') }
    # o pacote .material 4.11.0 traz o Core.dll junto no mesmo nupkg
    @{ Id = 'mahapps.metro.iconpacks.material'; Versao = '4.11.0'; Dll = 'MahApps.Metro.IconPacks.Core.dll';     Tfms = @('net47','net46','net45') }
    @{ Id = 'mahapps.metro.iconpacks.material'; Versao = '4.11.0'; Dll = 'MahApps.Metro.IconPacks.Material.dll'; Tfms = @('net47','net46','net45') }

    # --- MaterialDesignInXamlToolkit (versao Material do mock) ---
    @{ Id = 'materialdesigncolors';         Versao = '2.1.4';  Dll = 'MaterialDesignColors.dll';       Tfms = @('net472','net461','net452') }
    @{ Id = 'materialdesignthemes';         Versao = '4.9.0';  Dll = 'MaterialDesignThemes.Wpf.dll';   Tfms = @('net472','net461') }

    # --- WPF-UI (versao Fluent / Windows 11 do mock) ---
    @{ Id = 'wpf-ui';                       Versao = '3.0.5';  Dll = 'Wpf.Ui.dll';                    Tfms = @('net48','net472','net47') }
)

foreach ($p in $Pacotes) {
    $destDll = Join-Path $LibDir $p.Dll
    if ((Test-Path $destDll) -and -not $Force) {
        Write-Host ("[ok]    {0} ja existe (use -Force para rebaixar)" -f $p.Dll) -ForegroundColor DarkGray
        continue
    }

    $url  = "https://api.nuget.org/v3-flatcontainer/$($p.Id)/$($p.Versao)/$($p.Id).$($p.Versao).nupkg"
    $zip  = Join-Path $Tmp "$($p.Id).zip"
    $out  = Join-Path $Tmp $p.Id

    Write-Host ("[get]   {0} {1}" -f $p.Id, $p.Versao) -ForegroundColor Cyan
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $out)

    $achou = $null
    foreach ($tfm in $p.Tfms) {
        $cand = Join-Path $out ("lib\{0}\{1}" -f $tfm, $p.Dll)
        if (Test-Path $cand) { $achou = $cand; break }
    }
    if (-not $achou) {
        $achou = Get-ChildItem -Path $out -Recurse -Filter $p.Dll -ErrorAction SilentlyContinue |
                 Where-Object { $_.FullName -match '\\lib\\net4' } |
                 Select-Object -First 1 -ExpandProperty FullName
    }
    if (-not $achou) { throw "Nao encontrei $($p.Dll) dentro de $($p.Id) $($p.Versao)." }

    Copy-Item -LiteralPath $achou -Destination $destDll -Force
    Write-Host ("        -> lib\{0}" -f $p.Dll) -ForegroundColor Green
}

Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Dependencias prontas em: $LibDir" -ForegroundColor Green
Get-ChildItem $LibDir -Filter *.dll | Select-Object Name, Length | Format-Table -AutoSize
Write-Host "Agora rode:  .\Iniciar.ps1" -ForegroundColor Yellow
