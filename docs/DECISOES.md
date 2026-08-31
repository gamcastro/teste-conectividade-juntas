# Registro de decisões — Mock "Teste de Conectividade das Juntas"

> Documento para retomar o contexto em outra máquina/sessão. O chat que originou
> este projeto **não** vai no repositório; o que importa está aqui.
> Última atualização: 2026-08-31.

---

## 1. Objetivo

Protótipo de interface (**mock**) da ferramenta de verificação de conectividade
das Juntas Eleitorais — TRE-MA. Serve para validar layout e fluxo com a equipe
**antes** de escrever a lógica real.

**O mock NÃO faz:** ping, teste de porta, acesso a rede, autenticação real,
persistência. Todos os dados são fictícios e o botão "Testar tudo" só sorteia
status aleatórios para dar vida à tela.

## 2. Stack

- **Windows PowerShell 5.1** (.NET Framework 4.8) + **WPF**, carregado via
  `XamlReader.Parse` (sem `x:Class`, sem compilação).
- Interface montada em XAML; eventos ligados no `.ps1` via `.Add_Click({...})`
  e `FindName`.
- **Três versões visuais** foram construídas para comparação (decisão do usuário):

| Launcher | Biblioteca | Estilo | Observação |
|---|---|---|---|
| `Iniciar.ps1` | MahApps.Metro 2.4.10 (+ IconPacks.Material 4.11.0) | "Metro" (Win8) | Mais maduro/estável com PowerShell; foi o que ficou "pronto" com menos esforço |
| `Iniciar-Material.ps1` | MaterialDesignInXamlToolkit 4.9.0 | Google Material | Mais componentes prontos e identidade própria |
| `Iniciar-Fluent.ps1` | WPF-UI 3.0.5 | Fluent / Windows 11 (Mica) | Fica igual ao Windows 11; Mica só aparece no Win11 |

### Comparação resumida (para a conversa com a equipe)

- **Metro**: baixo esforço, visual de ~2013, poucos componentes. Escolha "segura".
- **Material**: maior biblioteca de UI, movimento embutido, cara de app (não de Windows).
- **Fluent**: integra-se ao Windows 11 (accent do sistema, dark mode, Mica). Mais
  sensível no deploy sob PS 5.1.

Nenhuma versão foi "eleita" ainda — aguardando decisão.

## 3. Estrutura

```
Iniciar.ps1 / Iniciar-Material.ps1 / Iniciar-Fluent.ps1   -> pontos de entrada
Restaurar-Dependencias.ps1                                 -> baixa DLLs para lib/
README.md
docs/DECISOES.md                                           -> este arquivo
assets/logo-eleicoes-2026.png
src/
  Tema.xaml         Login.xaml         Main.xaml           -> versão MahApps
  Tema.Material.xaml Login.Material.xaml Main.Material.xaml -> versão Material
  Tema.Fluent.xaml   Login.Fluent.xaml  Main.Fluent.xaml   -> versão Fluent
lib/   (NÃO versionado — recriado pelo Restaurar-Dependencias.ps1)
```

## 4. Dependências (fixadas) e como restaurar

`lib/` está no `.gitignore`. Depois de clonar:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Restaurar-Dependencias.ps1
```

Baixa de `api.nuget.org` (fonte oficial NuGet) para `lib/`:

| Pacote | Versão | DLL | TFM usado |
|---|---|---|---|
| MahApps.Metro | 2.4.10 | MahApps.Metro.dll | net452 |
| ControlzEx | 4.4.0 | ControlzEx.dll | net462 |
| Microsoft.Xaml.Behaviors.Wpf | 1.1.39 | Microsoft.Xaml.Behaviors.dll | net462 |
| MahApps.Metro.IconPacks.Material | 4.11.0 | MahApps.Metro.IconPacks.Material.dll + **.Core.dll** (vem no mesmo nupkg) | net47 |
| MaterialDesignColors | 2.1.4 | MaterialDesignColors.dll | net472 |
| MaterialDesignThemes | 4.9.0 | MaterialDesignThemes.Wpf.dll | net472 |
| WPF-UI | 3.0.5 | Wpf.Ui.dll | net472 (não tem `net48` no pacote; sem dependências extras) |

## 5. Como rodar

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Iniciar.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Iniciar-Material.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Iniciar-Fluent.ps1
```

Fluxo: login (escolhe técnico, sem senha) → janela principal. Entrar como
**George André Melo Castro** ativa o perfil administrador (item "Configurações"
+ selo no cabeçalho).

## 6. Pegadinhas técnicas resolvidas (PS 5.1 + WPF via XamlReader)

1. **STA obrigatório.** `powershell.exe` e o ISE já são STA; o console do VS Code
   é MTA. Cada `Iniciar*.ps1` se relança com `-STA` se necessário.

2. **`ShutdownMode = OnExplicitShutdown`.** Ao criar `New-Object System.Windows.Application`
   para registrar o esquema `pack://`, o padrão `OnLastWindowClose` derruba o
   dispatcher quando o login fecha → a janela principal não abre. Corrigido
   setando `ShutdownMode` logo após criar o Application e chamando
   `Application.Current.Shutdown()` no fim.

3. **`DispatcherTimer` em escopo de script.** O handler de `Tick` roda depois que
   o escopo do handler de `Click` já saiu; `$timer` local vira `$null` →
   "não é possível chamar método em expressão nula". Solução: `$script:SimTimer`.

4. **`.ps1` em UTF-8 com BOM.** Os launchers têm nomes/cidades com acento
   (Arnóbio, São Luís, Açailândia...). Sem BOM, o PS 5.1 lê como ANSI e corrompe.
   Os XAML usam entidades (`&#233;`) e são ASCII puro.

5. **`XamlReader.Parse` + `ParserContext.BaseUri`.** Necessário para o
   `<ResourceDictionary Source="Tema.*.xaml" />` relativo resolver. Referências
   `pack://` das bibliotecas são absolutas e funcionam direto.

6. **Comentários XAML não podem conter `--`.** `<!-- ---------- -->` quebra o
   parser. Trocado por `<!-- Painel: X -->`.

7. **MahApps IconPacks 4.11.0**: o `.Core.dll` vem embutido no nupkg do
   `.material`, não como pacote separado. O `Restaurar-Dependencias.ps1` extrai
   os dois do mesmo download.

8. **Estilo em `ui:Button` (WPF-UI) precisa de `BasedOn`.** Sobrescrever `Style`
   sem `BasedOn="{StaticResource {x:Type ui:Button}}"` apaga o template e o botão
   perde a propriedade `Icon` e os cantos. (No fim os botões de nav do Fluent
   ganharam template próprio mesmo — ver item 9.)

9. **DataGrid: primeira coluna com `Width="*"` colapsa** com os estilos do WPF-UI
   e do Material. Solução: primeira coluna com largura fixa, coluna `*` por último.

10. **WPF-UI 3.0.5 é `net472` no pacote** (não tem `net48`); sem dependências
    para .NET Framework. `ApplicationThemeManager.Apply(Light, Mica, true)` é
    chamado com try/catch (se falhar, o `ThemesDictionary` no XAML já dá tema válido).

## 7. Decisões de design (comuns às 3 versões)

- **Animação de entrada**: fade-in + subida de 14px, 280ms, `CubicEase EaseOut`.
  No Metro é nativo do `MetroWindow`; no Material/Fluent foi feito com
  `EventTrigger` no `FrameworkElement.Loaded` do conteúdo raiz.
- **Menu lateral — hover `#FFF1D2`** (amarelo da campanha, mesma cor nas 3
  versões). Pressionado `#F7E4B0`.
- **Item de menu ativo**: fundo `#FFF7E6` + barra de acento à esquerda + texto
  SemiBold. Controlado pelo launcher via `.Tag = 'sel'` no `Show-Painel`
  (Material e Fluent; no Metro ainda não).
- **Ícones**: Material Design Icons nas versões Metro e Material; Fluent System
  Icons na versão Fluent.
- **Paleta**: extraída da logo "Eleições 2026" — amarelo `#E6A817`, grafite
  `#3C3C3B`, verde `#4C9A2A`, azul `#3E9BD6`. Material usa Primary=Blue /
  Accent=Amber; Fluent usa o accent do sistema.

## 8. Pendências / a definir com a equipe

- [ ] **Qual framework** vai pra frente (Metro / Material / Fluent).
- [ ] **O que o teste realmente verifica**: ping/latência? porta TCP? VPN?
      acesso a sistema web? transmissão de urnas?
- [ ] **Entrada de dados**: lista fixa de Juntas? importa CSV? usuário digita host/IP?
- [ ] **Conteúdo real do "Guia de Bordo"** (hoje é texto de exemplo).
- [ ] **Relatórios**: formato (PDF?), onde salva, envio por e-mail.
- [ ] **Configurações**: quais parâmetros de verdade, e onde persistir.
- [ ] **Autenticação**: o mock não tem senha; decidir se a versão real terá
      (integração com AD? só seleção de técnico?).
- [ ] Estado "selecionado" do menu também na versão Metro (só falta portar).
- [ ] Se o repositório for público, trocar os nomes reais dos técnicos por
      fictícios (estão em `Iniciar*.ps1`).

## 9. Estado do repositório

- `git init` em 2026-08-31, branch `main`.
- `lib/` fora do versionamento (`.gitignore`).
- `.gitattributes` força CRLF em `.ps1` / `.xaml` / `.md` (projeto Windows).
