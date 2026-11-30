# The Quarry Ultrawide (QuarryWide)

Ajuste para tirar as faixas pretas do **The Quarry** (Steam) em ultrawide.
Testado em **2560x1080** com **UE4SS 4.0.0**. Use somente no modo solo.

## Como funciona

Enquanto ligado com F8, o mod aplica nas câmeras:

- `bConstrainAspectRatio = false`;
- peso 0 no pós-processamento `PP_SceneOutput16To9Remap` (e nas cópias dele).

Desde a v7, ele não percorre todas as câmeras em cada quadro:

- faz uma busca completa somente ao ser ligado com F8;
- verifica até 100 câmeras por quadro, em rodízio;
- verifica em todo quadro as câmeras novas (por 300 quadros, detectadas por
  `NotifyOnNewObject`) e as que precisaram do ajuste mais de uma vez.

## Instalação

1. Este mod precisa do **UE4SS** para funcionar, e ele não vem incluído no projeto.
   Baixe `UE4SS_v4.0.0.zip` nos [releases oficiais](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0).
   SHA-256: `251ad0d1381a241750e036f5918cbf2b5d7ec58ebc608cb2dd09d459d0c81e45`
   (confirma que é o arquivo listado; não garante que é seguro).
2. Extraia em `The Quarry\SMG026\Binaries\Win64`, sem substituir arquivos do jogo.
3. Copie o conteúdo da pasta `ue4ss` deste projeto para a pasta `ue4ss` do jogo.
4. Em `ue4ss\Mods\mods.txt`, mude os mods do pacote para `0`.
5. Em `ue4ss\UE4SS-settings.ini`, seção `[Hooks]`, deixe `HookEngineTick = 1`
   e mude para `0`:
   - HookProcessInternal
   - HookProcessLocalScriptFunction
   - HookInitGameState
   - HookLoadMap
   - HookCallFunctionByNameWithArguments
   - HookBeginPlay
   - HookEndPlay
   - HookLocalPlayerExec
   - HookAActorTick
   - HookGameViewportClientTick
   - HookUObjectProcessEvent
   - HookProcessConsoleExec
   - HookUStructLink

## Uso

Abra o jogo, carregue o save e aperte **F8**. F8 de novo desliga o ajuste;
reinicie o jogo para voltar totalmente ao normal.

## Desinstalação

Com o jogo fechado, remova `dwmapi.dll` e a pasta `ue4ss` adicionados em `Win64`
(se você não usa outros mods do UE4SS). Para só desativar, renomeie `dwmapi.dll`
para `dwmapi.dll.desativado`.

## Problemas já encontrados

| Sintoma | O que observamos |
|---|---|
| UE4SS não iniciava (`PS scan timed out`) | Duas candidatas para `StaticConstructObject_Internal`; resolvido com a assinatura em `UE4SS_Signatures` |
| Carregamento infinito | Ocorreu com o mod desativado e o UE4SS ligado; passou após desativar os 13 hooks. Não se sabe qual deles influencia |
| Barras voltavam | O jogo restaurava o ajuste; por isso o mod continua verificando as câmeras enquanto está ligado |
| Travadinhas com FPS acima de 45 | Relatadas com a v6, que percorria todas as câmeras (cerca de 1.400 no log) a cada quadro. No teste com a v7, o jogo rodou liso |

Tentativas sem efeito: trocar os valores 16:9 e 12:5 no executável, comandos no `Engine.ini`.

## Limitações

- Como as câmeras são verificadas em rodízio, as barras podem aparecer por um
  instante em uma troca de cena.
- Ao ligar com F8, a busca completa pode causar uma breve engasgada.
- A assinatura foi criada para o executável com SHA-256
  `047b8bd4cbe184791cb869cbbc698f0c3821c5043ae80a38fad9199bcd99037e`.
  Uma atualização do jogo pode quebrar o ajuste.
- `ConsoleManagerSingleton` não tem assinatura própria.

Projeto não oficial, sem vínculo com Supermassive Games, 2K ou UE4SS.
Não inclui arquivos do jogo nem binários do UE4SS.

## Licença

[MIT](LICENSE). Vale para os arquivos deste projeto; o UE4SS tem a própria licença.
