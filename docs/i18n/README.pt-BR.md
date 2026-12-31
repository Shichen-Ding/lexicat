[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md) · **Português (Brasil)**

# <img src="../../pkgbuild/lexicon.svg" width="48" height="48" align="absmiddle" alt=""> Lexicat

> 🐈 **Participando do Elite Coders Winter of Code 2027 (ECWoC'27)?**
> Comece pelo [Lexicat Guild Hall (Discussions)](https://github.com/Shichen-Ding/lexicat/discussions/14) para ver as missões disponíveis, orientações para contribuidores e a prévia de testes de QA. Todos são bem-vindos!

O Lexicat é um **dicionário de inglês e construtor de vocabulário de código aberto para desktop** para Windows, macOS e Arch Linux (incluindo Omarchy). Salve frases das suas leituras sob o significado exato de uma palavra e depois pratique com os seus próprios exemplos.

Um avião **takes off** (decola) de uma pista. Uma carreira **takes off** (decola) após uma grande oportunidade. O Lexicat mantém essas frases em significados separados de *take off*, para que cada dica no Meaning Match corresponda à definição que você está aprendendo.

[Experimente 3 exemplos no navegador](https://shichen-ding.github.io/lexicat/#demo) · [Baixar](#get-lexicat) · [Primeiros passos](#save-your-first-sentence) · [Prática](#practice) · [Sincronização e backups](#sync-and-backups) · [Compilar](#build) · [Reportar um problema](https://github.com/Shichen-Ding/lexicat/issues/new/choose)

![Lexicon 0.1.12 — Wordbook mostrando “take off” com três exemplos no primeiro significado e dois no segundo](../../screenshot.png)

<a name="get-lexicat"></a>

## <img src="../assets/get-lexicat.svg" width="40" height="40" align="absmiddle" alt=""> Baixar o Lexicat

Os downloads atuais ainda usam o nome **Lexicon**. Seu Wordbook, configurações e repositório privado de sincronização permanecem os mesmos.

> **Atualizando da v0.1.x?** A versão 0.2.0 introduziu um novo formato de armazenamento local. Feche as janelas mais antigas, mantenha uma cópia privada do seu perfil e fixe o histórico na nuvem antes de atualizar. Versões anteriores à 0.2.0 não conseguem abrir um perfil atualizado. Leia primeiro as [notas de lançamento e guia de reversão](../storage-v2.md).

| Plataforma | Download | Instalação |
| --- | --- | --- |
| Windows x64 | [ZIP para Desktop](https://github.com/Shichen-Ding/lexicat/releases/latest/download/Lexicon-Windows-x64.zip) | Extraia todo o arquivo e execute `lexicon.exe`. |
| macOS 14+ · Apple silicon e Intel | [DMG universal v0.2.3](https://github.com/Shichen-Ding/lexicat/releases/download/v0.2.3/Lexicon-macOS-universal.dmg) | Arraste o Lexicon para Aplicativos. Esta compilação experimental tem assinatura ad hoc e não possui notarização da Apple. O Gatekeeper pode bloquear a primeira execução. |
| Arch Linux / Omarchy x86-64 | [Pacote v0.2.5](https://github.com/Shichen-Ding/lexicat/releases/download/v0.2.5/lexicon-0.2.5-1-x86_64.pkg.tar.zst) | Execute `sudo pacman -U ./lexicon-0.2.5-1-x86_64.pkg.tar.zst` no diretório do download. |
| Android | [APK experimental da v0.1.10](https://github.com/Shichen-Ding/lexicat/releases/download/v0.1.10/Lexicon-Android-universal.apk) | Baixe o APK no seu dispositivo e abra-o para instalar. |

> **Arch Linux** — Se o pacote não relacionado [AUR `lexicon`](https://aur.archlinux.org/packages/lexicon) estiver instalado, não instale este pacote por cima dele. Ambos usam `/usr/bin/lexicon`.

Windows e Arch Linux recebem atualizações de correção (patch). O macOS acompanha lançamentos menores e maiores. Use o link para Mac acima se uma versão mais antiga oferecer uma atualização sem DMG.

[Notas de lançamento Desktop v0.2.5](https://github.com/Shichen-Ding/lexicat/releases/tag/v0.2.5) · Verifique a sua versão instalada em **Settings → Updates**.

<a name="save-your-first-sentence"></a>

## <img src="../assets/save-your-first-sentence.svg" width="40" height="40" align="absmiddle" alt=""> Salve sua primeira frase

1. Abra o **Dictionary**, pesquise por *take off* e escolha o significado que descreve um avião saindo do chão.
2. Selecione **+** ao lado dessa definição, digite “The plane took off at dawn.” e escolha **Save sentence**.
3. Abra o **Wordbook** e selecione *take off*. Expanda **My sentences** para revisitar o exemplo. Use **+** para adicionar outro.

As consultas e sugestões de dicionário usam serviços online. Seu Wordbook permanece no seu dispositivo, a menos que você decida sincronizá-lo ou exportá-lo. Você pode salvar frases e jogar Meaning Match sem uma conta de IA.

<a name="practice"></a>

## <img src="../assets/practice.svg" width="40" height="40" align="absmiddle" alt=""> Prática

Abra **Practice** para ver sua próxima meta. Cada palavra ou expressão distinta conta uma vez, mesmo quando você salva várias frases para ela.

| Exercício | Disponível após | Como funciona |
| --- | --- | --- |
| Essay Writing | Imediatamente | Salve rascunhos, responda a perguntas guiadas e compare revisões. |
| Sentence Writing | 5 palavras distintas | Escolha uma palavra ou sorteie uma aleatoriamente. Escreva de memória e depois confira **Hint**, **Meaning** ou **Examples**. |
| Meaning Match | 20 palavras distintas | Associe uma definição a uma de três palavras do seu Wordbook. |

Depois que o Sentence Writing for desbloqueado, o contador começa em **0/15** para as próximas 15 palavras. Um selo **NEW** marca um exercício até que você o abra.

### Jogar Meaning Match

Selecione uma palavra e clique nela novamente ou pressione **Enter** para enviar. Você pode mudar sua seleção antes. Cada lâmpada revela uma frase para aquela opção. Depois de responder, revise os significados e escolha **Next** quando estiver pronto.

Se você atingiu a meta, mas ainda não há nenhuma pergunta, salve frases para pelo menos três palavras da mesma classe gramatical e com significados distintos. Por exemplo, tente três substantivos como *apple*, *chair* e *river*.

### Feedback de escrita

Configure o DeepSeek ou um provedor personalizado em **Settings → AI Model** para verificação de frases, orientação de redação e outras ferramentas de IA. O provedor recebe o texto que você enviar para análise. No Sentence Writing, revise as sugestões, aplique ou desfaça edições e revisite tentativas em **History** ou **My usage**. O histórico de prática permanece neste dispositivo e não conta para o status Gold. A orientação de redação é experimental. Trate as estimativas de nota do IELTS como feedback de prática.

<a name="dictionary-and-wordbook"></a>

## <img src="../assets/dictionary-and-wordbook.svg" width="40" height="40" align="absmiddle" alt=""> Dictionary e Wordbook

- **Compare fontes.** Alterne entre Wiktionary, Free Dictionary, WordNet e Cambridge. Use o lápis para reordenar, ocultar ou restaurar abas. Significados com frases salvas aparecem primeiro em cada classe gramatical.
- **Explore uma frase.** O ícone de brilho ao lado do campo de busca pede ao seu modelo de IA configurado para identificar expressões no contexto. A varinha ao lado de uma definição pode reformulá-la. Escolha Precise, Accessible ou Simple em **Settings → Dictionaries**.
- **Encontre palavras salvas.** Pesquise por palavra, definição, frase ou etiqueta. Ordene por data, ordem alfabética, raridade ou número de frases. Um selo **NEW** marca palavras recém-registradas até que você as abra.
- **Revise palavras Gold.** Salve cinco frases para uma palavra para torná-la Gold. Selecione **Gold** para filtrar a lista. Na visualização compacta, clique no contador para alternar o filtro e use **←** ou **→** para navegar.

### Personalizar a barra lateral

Arraste um ícone para reordená-lo ou solte-o na lixeira vermelha para ocultar o atalho mantendo seus dados. Pressione **Esc** para cancelar ou **Undo** para restaurar um atalho oculto. Abra **Settings → Appearance → Sidebar** para restaurar os atalhos padrão.

Abra **Settings → Lab** para ativar **Wordmap** e **Notepad**, ambos ocultos por padrão. O Lab também ativa a **Sentence timeline** para revisar exemplos salvos por data e o **Essay guidance** em Practice.

Appearance também controla o tamanho da fonte, a cor de destaque e as animações. Com as animações desativadas, um ponto em Practice sinaliza um novo exercício. No Omarchy, o Lexicat pode seguir a cor de destaque do sistema e o arredondamento de janelas do Hyprland.

Para rever o tour interativo de lançamento, abra **Settings → Developer → Notices** e selecione **What’s New** para a sua versão. Prévias de desenvolvedor podem revelar surpresas. Pule esta seção se preferir descobri-las enquanto usa o app.

### Pronúncia no desktop

Escolha **Settings → Dictionaries → Pronunciation** para IPA (padrão), Simplified ou Both. Letras maiúsculas marcam a sílaba tônica nas grafias simplificadas, que aproximam os sons do inglês. Os cartões existentes usam primeiro o IPA em cache do dicionário. Se um som não puder ser convertido com confiabilidade, o IPA original permanece visível.

As pronúncias americanas offline usam o [CMUdict](https://github.com/cmusphinx/cmudict/tree/74790861f652b15e4ac49015a90074ad62a27690) ([licença](../../src/cmudict/LICENSE)). “US · by word” combina leituras individuais de dicionário, portanto a fala encadeada ou um significado diferente pode soar distinto. Leituras ausentes podem usar os serviços de dicionário habilitados. Se estes falharem, **Estimate pronunciation with AI** envia o verbete para o seu provedor configurado somente quando clicado. As estimativas são rotuladas e armazenadas em cache separadamente.

<a name="sync-and-backups"></a>

## <img src="../assets/sync-and-backups.svg" width="40" height="40" align="absmiddle" alt=""> Sincronização e backups

Abra **Settings → Data & Sync**. **Cloud sync** conecta seus dispositivos via GitHub. **Local data** permite importar, exportar ou restaurar um Wordbook offline.

### Conectar ao GitHub

1. O ZIP do Windows inclui o GitHub CLI. No Arch Linux, instale `github-cli`. No macOS, instale o GitHub CLI (`gh`).
2. Selecione **Connect GitHub** e depois **Sign in with GitHub**. O Lexicat usa a conta ativa do GitHub CLI ou abre o login no navegador.
3. Conecte seus outros dispositivos usando a mesma conta. O Lexicat cria um repositório privado `lexicon-notebook` se necessário.

O Lexicat sincroniza seu Wordbook e buscas recentes na inicialização, após edições no caderno e uma vez por minuto enquanto estiver aberto. Escolha **Sync now** para verificar imediatamente. Alterações offline aguardam até que o GitHub esteja acessível. **Disconnect** interrompe a sincronização neste dispositivo e mantém seu Wordbook e sua sessão do GitHub CLI.

Se os dispositivos discordarem sobre uma palavra, escolha qual versão manter. Quando uma sincronização remover muitas palavras ou frases, **Review removals** mostra o que mudaria em cada lado. Cancele para deixar as alterações pendentes.

Com o Git no seu PATH, o Lexicat mantém um cache local raso e transfere as alterações de forma incremental. Se o Git não estiver disponível ou uma busca falhar, o Lexicat usa a API de arquivo completo do GitHub. As buscas recentes são sincronizadas separadamente. O repositório privado mantém versões anteriores no histórico de commits. O formato de sincronização é JSON compacto e suporta cadernos de até 100 MiB. Atualize todos os dispositivos antes de sincronizar cadernos acima de 1 MiB.

### Mover um Wordbook manualmente

Escolha **Export wordbook** no dispositivo de origem e **Import wordbook** no destino para mesclar as entradas. O aplicativo Android experimental v0.1.10 suporta Dictionary, Wordbook e Calendar. Use **Import Wordbook** na tela do Wordbook móvel para importar uma exportação.

### Backups locais do Wordbook

O Lexicat mantém até 30 instantâneos diários e 10 cópias de segurança neste dispositivo.
Ele verifica o Wordbook na inicialização e atualiza o instantâneo diário após 15 segundos
sem edições, após cinco minutos de edição contínua ou ao sair normalmente com alterações pendentes. Ele ignora dados inalterados.
Ele também salva uma cópia de segurança antes de substituir um Wordbook existente, importar alterações,
excluir palavras, revisar ou excluir frases e aplicar alterações do GitHub.

Abra **Settings → Data & Sync → Restore backup** para escolher um instantâneo ou uma exportação
JSON mais antiga. No celular, use o ícone de histórico no Wordbook. A recuperação funciona offline.
A restauração substitui todo o Wordbook, preserva o arquivo anterior e pausa a sincronização
com o GitHub. Reconecte para mesclar com a nuvem e revisar palavras em conflito.
Use **Import wordbook** em vez disso para combinar entradas com o seu Wordbook atual.

Os instantâneos contêm todos os campos do caderno local, incluindo registros apenas de dicionário.
Eles não incluem Notepad, Practice, credenciais ou configurações. No Linux, a pasta é
`~/.local/state/lexicon/backups/`. Os arquivos `.json.br` contêm JSON comprimido com Brotli,
uma versão de formato e um checksum SHA-256. Eles não são criptografados. Mantenha uma cópia
em outro dispositivo para se proteger contra falhas no disco.

## Atalhos

Abra **Settings → Shortcuts** para alterar um atalho ou restaurar os padrões abaixo.
No Wordbook, `↑` e `↓` avançam para a palavra anterior ou seguinte da lista, e o cartão de
definição acompanha.

| Tecla | Ação |
| --- | --- |
| `Enter` | Pesquisar ou abrir a sugestão destacada |
| `Ctrl+L` ou `/` | Focar na barra de busca |
| `Ctrl+1`, `Ctrl+2`, `Ctrl+3`, `Ctrl+4` | Alternar fonte de dicionário |
| `↑` `↓` | Mover entre sugestões ou entre palavras do Wordbook |
| `Esc` | Fechar sugestões, limpar a busca ou sair do campo |
| `R` | Tentar novamente uma busca que falhou |
| `?` | Mostrar todos os atalhos |
| `Q` ou `Ctrl+Q` | Sair |

## Compilar

No Arch Linux ou Omarchy, use `qmake6`, `make`, um compilador C++17, Brotli (`brotli`), MessagePack C (`msgpack-c`), Zstandard (`zstd`) e Qt 6 com Qt Quick Controls. O empacotamento também requer CMake e as ferramentas de empacotamento do Arch. Na raiz do repositório, execute os comandos abaixo.

```sh
bin/build     # build/lexicon
bin/test      # compila e executa os testes offscreen
bin/install   # makepkg -fsi, depois aparece no lançador
```

## Guia do código-fonte

Leia o [guia de arquitetura](../architecture.md) para ver o fluxo de dados, limites de armazenamento e verificações de desempenho.

| Área | Arquivos |
| --- | --- |
| Interfaces Desktop e Android | [Main.qml](../../src/Main.qml), [Mobile.qml](../../src/Mobile.qml) |
| Consultas e fontes de dicionário | [backend.cpp](../../src/backend.cpp), [dictionary.cpp](../../src/dictionary.cpp) |
| Wordbook e exemplos salvos | [NotebookView.qml](../../src/NotebookView.qml), [SentenceNotes.qml](../../src/SentenceNotes.qml) |
| Prática e geração de perguntas | [Practice.qml](../../src/Practice.qml), [MeaningMatch.js](../../src/MeaningMatch.js) |
| Armazenamento local, backups e sincronização | [notebookstore.cpp](../../src/notebookstore.cpp), [notebookbackup.cpp](../../src/notebookbackup.cpp), [githubsync.cpp](../../src/githubsync.cpp) |

O Wordbook local usa MessagePack comprimido com Zstandard. Veja o [guia de armazenamento e recuperação](../storage-v2.md) para a estrutura de arquivos, migração e comandos de recuperação offline.

Os observadores de tema e tradução do desktop em [theme.cpp](../../src/theme.cpp) e [translator.cpp](../../src/translator.cpp) seguem o Omacut (MIT, David Heinemeier Hansson).

## Fontes de dicionário

Os dados das palavras vêm do [Wiktionary](https://en.wiktionary.org/) por meio do
[freedictionaryapi.com](https://freedictionaryapi.com/), do
[dictionaryapi.dev](https://dictionaryapi.dev/) e do
[WordNet](https://wordnet.princeton.edu/) por meio da
[Datamuse API](https://www.datamuse.com/api/). As definições do Cambridge são obtidas
por meio da [API não oficial do Cambridge Dictionary](https://github.com/chenelias/cambridge-dictionary-api),
cuja cobertura de expressões pode diferir do site do Cambridge. Cada fonte mantém sua
própria licença. O link no rodapé da janela abre a página da fonte.

## Licença

[MIT](../../LICENSE).
