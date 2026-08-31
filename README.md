# Teste de Conectividade das Juntas — MOCK

Protótipo **somente de interface** (PowerShell 5.1 + WPF + MahApps.Metro).
Não executa ping, não abre portas, não acessa a rede. Todos os dados são fictícios.

## Como executar

1. Restaurar as DLLs (uma vez só, precisa de internet — baixa 3 pacotes do `nuget.org` para a pasta `lib\`):

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\Restaurar-Dependencias.ps1
   ```

2. Rodar o mock:

   ```powershell
   # Versao MahApps.Metro (estilo Metro)
   powershell -NoProfile -ExecutionPolicy Bypass -File .\Iniciar.ps1

   # Versao MaterialDesignInXamlToolkit (estilo Material)
   powershell -NoProfile -ExecutionPolicy Bypass -File .\Iniciar-Material.ps1

   # Versao WPF-UI (Fluent / Windows 11)
   powershell -NoProfile -ExecutionPolicy Bypass -File .\Iniciar-Fluent.ps1
   ```

## Estrutura

| Arquivo | Papel |
|---|---|
| `Iniciar.ps1` | Ponto de entrada (MahApps): carrega DLLs, XAML e liga os eventos. Força modo STA. |
| `Iniciar-Material.ps1` | Mesma lógica, versão **Material Design**. |
| `Iniciar-Fluent.ps1` | Mesma lógica, versão **WPF-UI (Fluent / Windows 11)**. |
| `Restaurar-Dependencias.ps1` | Baixa para `lib\`: MahApps.Metro, ControlzEx, Xaml.Behaviors, MahApps.Metro.IconPacks (Core+Material), MaterialDesignThemes, MaterialDesignColors, WPF-UI. |
| `src\Tema.xaml` / `src\Login.xaml` / `src\Main.xaml` | XAML da versão MahApps. |
| `src\Tema.Material.xaml` / `src\Login.Material.xaml` / `src\Main.Material.xaml` | XAML da versão Material Design. |
| `src\Tema.Fluent.xaml` / `src\Login.Fluent.xaml` / `src\Main.Fluent.xaml` | XAML da versão Fluent. |
| `assets\logo-eleicoes-2026.png` | Ícone / logotipo. |
| `lib\` | DLLs (geradas pelo script de restauração; não versionar). |

## Fluxo do mock

- **Login:** escolhe o técnico numa lista. Sem senha.
- **Menu:** Guia de Bordo · Teste de Conectividade · Relatórios · Ajuda.
- **Administrador** (`George André Melo Castro`): ganha o item **Configurações** e o selo no cabeçalho.
- **Teste de Conectividade:** botão "Testar tudo" faz uma *simulação* (status/latência aleatórios) só para dar vida à tela.

## Dependências (fixadas)

- MahApps.Metro `2.4.10` (linha 2.x, alvo .NET Framework 4.5.2)
- ControlzEx `4.4.0`
- Microsoft.Xaml.Behaviors.Wpf `1.1.39`

## Notas de implementação (PowerShell 5.1 + WPF)

- **STA obrigatório:** `Iniciar.ps1` se relança com `-STA` se necessário.
- **Sem `x:Class`:** o XAML é lido com `XamlReader.Parse` + `ParserContext.BaseUri`
  (por isso `Login.xaml`/`Main.xaml` referenciam `Tema.xaml` por caminho relativo).
- **`pack://`:** só funciona depois que as DLLs estão carregadas e após instanciar
  um `System.Windows.Application` uma vez.
- Os XAML usam entidades (`&#233;`) para acentos; `Iniciar.ps1` é salvo em UTF-8 com BOM.
