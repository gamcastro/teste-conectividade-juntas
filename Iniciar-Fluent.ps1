#Requires -Version 5.1
<#
    Teste de Conectividade das Juntas  -  MOCK / prototipo de interface
    -------------------------------------------------------------------
    Windows PowerShell 5.1 + WPF + WPF-UI (Fluent / Windows 11)

    Mesma informacao do Iniciar.ps1 e do Iniciar-Material.ps1, agora no
    estilo Fluent do Windows 11 (Mica, cantos arredondados, icones Fluent).
    SOMENTE interface. Nao executa ping, nao acessa a rede. Dados ficticios.

    Antes do primeiro uso, restaure as DLLs:
        .\Restaurar-Dependencias.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSCommandPath

# ---------------------------------------------------------------------------
# 1. Garante apartamento STA (necessario para WPF)
# ---------------------------------------------------------------------------
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Write-Host 'Reiniciando em modo STA...' -ForegroundColor Yellow
    $psExe = (Get-Process -Id $PID).Path
    if (-not $psExe) { $psExe = 'powershell.exe' }
    & $psExe -NoProfile -STA -ExecutionPolicy Bypass -File $PSCommandPath
    return
}

# ---------------------------------------------------------------------------
# 2. Assemblies do WPF
# ---------------------------------------------------------------------------
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml

# ---------------------------------------------------------------------------
# 3. DLL do WPF-UI
# ---------------------------------------------------------------------------
$LibDir = Join-Path $Root 'lib'
$Deps = , 'Wpf.Ui.dll'

foreach ($dll in $Deps) {
    $p = Join-Path $LibDir $dll
    if (-not (Test-Path $p)) {
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show(
            "Dependencia ausente: $dll`n`nExecute primeiro no PowerShell:`n    .\Restaurar-Dependencias.ps1",
            'Teste de Conectividade das Juntas', 'OK', 'Error') | Out-Null
        return
    }
    [void][System.Reflection.Assembly]::LoadFrom($p)
}

# Registra o esquema pack:// e mantem a aplicacao viva entre as janelas
if (-not [System.Windows.Application]::Current) {
    $null = New-Object System.Windows.Application
}
[System.Windows.Application]::Current.ShutdownMode = [System.Windows.ShutdownMode]::OnExplicitShutdown

# Aplica o tema Fluent (accent do sistema + Mica). Se falhar, o merge do
# ThemesDictionary no XAML ja garante um tema Light valido.
try {
    [Wpf.Ui.Appearance.ApplicationThemeManager]::Apply(
        [Wpf.Ui.Appearance.ApplicationTheme]::Light,
        [Wpf.Ui.Controls.WindowBackdropType]::Mica,
        $true)
} catch { }

# ---------------------------------------------------------------------------
# 4. Utilitarios
# ---------------------------------------------------------------------------
function Import-Xaml {
    param([Parameter(Mandatory)][string] $Path)
    $texto   = Get-Content -LiteralPath $Path -Raw
    $baseDir = (Split-Path -Parent $Path) + [IO.Path]::DirectorySeparatorChar
    $ctx = New-Object System.Windows.Markup.ParserContext
    $ctx.BaseUri = New-Object System.Uri($baseDir)
    return [System.Windows.Markup.XamlReader]::Parse($texto, $ctx)
}

function New-Logo {
    param([string] $Path)
    $bi = New-Object System.Windows.Media.Imaging.BitmapImage
    $bi.BeginInit()
    $bi.UriSource   = New-Object System.Uri($Path)
    $bi.CacheOption = 'OnLoad'
    $bi.EndInit()
    $bi.Freeze()
    return $bi
}

$LogoPath = Join-Path $Root 'assets\logo-eleicoes-2026.png'
$Logo     = New-Logo $LogoPath

# ---------------------------------------------------------------------------
# 5. Dados ficticios
# ---------------------------------------------------------------------------
$Tecnicos = @(
    'Arnóbio Mata de Araújo Júnior'
    'Elissandro Amorim Lima'
    'James Araújo Portela'
    'Danielle Souza Costa'
    'Geylson Jeffet da Costa Pereira'
    'Ronald Monteiro Nunes'
    'Hyagho Leonardo Ribeiro Duarte'
    'George André Melo Castro'
)
$Administrador = 'George André Melo Castro'

function New-Juntas {
    @(
        [pscustomobject]@{ Junta='1ª Zona';  Municipio='São Luís';    Ip='10.20.1.10'  }
        [pscustomobject]@{ Junta='7ª Zona';  Municipio='São Luís';    Ip='10.20.1.17'  }
        [pscustomobject]@{ Junta='17ª Zona'; Municipio='Imperatriz';  Ip='10.20.3.10'  }
        [pscustomobject]@{ Junta='14ª Zona'; Municipio='Caxias';      Ip='10.20.5.10'  }
        [pscustomobject]@{ Junta='9ª Zona';  Municipio='Timon';       Ip='10.20.6.10'  }
        [pscustomobject]@{ Junta='24ª Zona'; Municipio='Codó';        Ip='10.20.7.10'  }
        [pscustomobject]@{ Junta='13ª Zona'; Municipio='Bacabal';     Ip='10.20.8.10'  }
        [pscustomobject]@{ Junta='44ª Zona'; Municipio='Balsas';      Ip='10.20.9.10'  }
        [pscustomobject]@{ Junta='27ª Zona'; Municipio='Chapadinha';  Ip='10.20.10.10' }
        [pscustomobject]@{ Junta='20ª Zona'; Municipio='Santa Inês';  Ip='10.20.11.10' }
        [pscustomobject]@{ Junta='19ª Zona'; Municipio='Pinheiro';    Ip='10.20.12.10' }
        [pscustomobject]@{ Junta='55ª Zona'; Municipio='Açailândia';  Ip='10.20.13.10' }
    ) | ForEach-Object {
        $_ | Add-Member NoteProperty Status     'Nao testado' -PassThru |
             Add-Member NoteProperty Latencia   '-'           -PassThru |
             Add-Member NoteProperty Verificado '-'           -PassThru
    }
}

$Relatorios = @(
    [pscustomobject]@{ Data='27/08/2026 09:12'; Tecnico='Danielle Souza Costa';   Ok=11; Falha=1; Arquivo='conectividade_20260827.pdf' }
    [pscustomobject]@{ Data='20/08/2026 08:40'; Tecnico='Ronald Monteiro Nunes';  Ok=12; Falha=0; Arquivo='conectividade_20260820.pdf' }
    [pscustomobject]@{ Data='13/08/2026 14:05'; Tecnico='James Araújo Portela';   Ok=10; Falha=2; Arquivo='conectividade_20260813.pdf' }
)

# ---------------------------------------------------------------------------
# 6. Tela de login
# ---------------------------------------------------------------------------
$login = Import-Xaml (Join-Path $Root 'src\Login.Fluent.xaml')
$login.Icon = $Logo
$login.FindName('ImgLogo').Source = $Logo

$cmb = $login.FindName('CmbTecnico')
$cmb.ItemsSource = $Tecnicos
$btnEntrar = $login.FindName('BtnEntrar')

$cmb.Add_SelectionChanged({ $btnEntrar.IsEnabled = ($cmb.SelectedIndex -ge 0) })
$btnEntrar.Add_Click({
    $script:TecnicoAtual = [string] $cmb.SelectedItem
    $login.DialogResult = $true
})

if ($login.ShowDialog() -ne $true) { return }

# ---------------------------------------------------------------------------
# 7. Janela principal
# ---------------------------------------------------------------------------
$main = Import-Xaml (Join-Path $Root 'src\Main.Fluent.xaml')
$main.Icon = $Logo
$main.FindName('ImgLogoTopo').Source = $Logo
$main.FindName('TxtTecnico').Text    = $TecnicoAtual

$ehAdmin = ($TecnicoAtual -eq $Administrador)
if ($ehAdmin) {
    $main.FindName('ChipAdmin').Visibility = 'Visible'
    $main.FindName('BtnConfig').Visibility = 'Visible'
}

# ----- Navegacao entre paineis -----
$Paineis = @{
    Guia       = $main.FindName('PnlGuia')
    Teste      = $main.FindName('PnlTeste')
    Relatorios = $main.FindName('PnlRelatorios')
    Config     = $main.FindName('PnlConfig')
    Ajuda      = $main.FindName('PnlAjuda')
}
$NavBtns = @{
    Guia       = $main.FindName('BtnGuia')
    Teste      = $main.FindName('BtnTeste')
    Relatorios = $main.FindName('BtnRelatorios')
    Config     = $main.FindName('BtnConfig')
    Ajuda      = $main.FindName('BtnAjuda')
}
function Show-Painel {
    param([string] $Nome)
    foreach ($k in $Paineis.Keys) { $Paineis[$k].Visibility = 'Collapsed' }
    $Paineis[$Nome].Visibility = 'Visible'
    foreach ($k in $NavBtns.Keys) { $NavBtns[$k].Tag = $null }
    if ($NavBtns.ContainsKey($Nome)) { $NavBtns[$Nome].Tag = 'sel' }
}

$main.FindName('BtnGuia').Add_Click(      { Show-Painel 'Guia' })
$main.FindName('BtnTeste').Add_Click(     { Show-Painel 'Teste' })
$main.FindName('BtnRelatorios').Add_Click({ Show-Painel 'Relatorios' })
$main.FindName('BtnConfig').Add_Click(    { Show-Painel 'Config' })
$main.FindName('BtnAjuda').Add_Click(     { Show-Painel 'Ajuda' })
$main.FindName('BtnSair').Add_Click(      { $main.Close() })

# ----- Painel Teste de Conectividade (simulacao) -----
$grid    = $main.FindName('GridJuntas')
$prog    = $main.FindName('Prog')
$txtStat = $main.FindName('TxtStatusTeste')
$btnTdo  = $main.FindName('BtnTestarTudo')
$btnPar  = $main.FindName('BtnParar')
$grid.ItemsSource = New-Juntas

$btnTdo.Add_Click({
    $btnTdo.IsEnabled = $false
    $btnPar.IsEnabled = $true
    $prog.Visibility  = 'Visible'
    $txtStat.Text     = 'Simulando testes... (nenhum pacote de rede e enviado)'

    $script:SimTimer = New-Object System.Windows.Threading.DispatcherTimer
    $script:SimTimer.Interval = [TimeSpan]::FromSeconds(1.6)
    $script:SimTimer.Add_Tick({
        $script:SimTimer.Stop()
        foreach ($r in @($grid.ItemsSource)) {
            $r.Status = 'OK','OK','OK','OK','Latencia alta','Falha' | Get-Random
            $r.Latencia = if ($r.Status -eq 'Falha') { '-' } else { "$(Get-Random -Minimum 8 -Maximum 240) ms" }
            $r.Verificado = (Get-Date).ToString('dd/MM HH:mm:ss')
        }
        $grid.Items.Refresh()
        $prog.Visibility  = 'Collapsed'
        $btnTdo.IsEnabled = $true
        $btnPar.IsEnabled = $false
        $txtStat.Text = 'Simulacao concluida as ' + (Get-Date).ToString('HH:mm:ss') + '. Dados ficticios.'
    })
    $script:SimTimer.Start()
})

$btnPar.Add_Click({
    $prog.Visibility  = 'Collapsed'
    $btnTdo.IsEnabled = $true
    $btnPar.IsEnabled = $false
    $txtStat.Text     = 'Simulacao interrompida pelo usuario.'
})

$main.FindName('BtnExportar').Add_Click({
    [System.Windows.MessageBox]::Show('Mock: a exportacao de relatorio nao esta implementada nesta versao.',
        'Exportar', 'OK', 'Information') | Out-Null
})

# ----- Painel Relatorios -----
$main.FindName('ListaRelatorios').ItemsSource = $Relatorios
$main.FindName('BtnExportarPdf').Add_Click({
    [System.Windows.MessageBox]::Show('Mock: geracao de PDF nao implementada.',
        'Relatorios', 'OK', 'Information') | Out-Null
})

# ----- Painel Configuracoes -----
if ($ehAdmin) {
    $main.FindName('BtnSalvarConfig').Add_Click({
        [System.Windows.MessageBox]::Show('Mock: configuracoes nao sao persistidas nesta versao.',
            'Configuracoes', 'OK', 'Information') | Out-Null
    })
}

Show-Painel 'Guia'
$null = $main.ShowDialog()

[System.Windows.Application]::Current.Shutdown()
