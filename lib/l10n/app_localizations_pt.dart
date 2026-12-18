// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Zanzibarr';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get appSectionTitle => 'Aplicativo';

  @override
  String get appSectionSubtitle =>
      'As preferências de idioma e aparência são armazenadas neste dispositivo.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get themeLabel => 'Aparência';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get advancedSettings => 'Configurações avançadas';

  @override
  String get openExternalPlayer => 'Open in external player';

  @override
  String get externalPlayerOpened =>
      'Opened in external player. Local playback is paused.';

  @override
  String externalPlayerOpenFailed(String error) {
    return 'Could not open external player: $error';
  }

  @override
  String get play => 'Reproduzir';

  @override
  String get pause => 'Pausar';

  @override
  String get selectNzbAndPlay => 'Selecionar NZB e reproduzir';

  @override
  String get selectNzbHint => 'Abrir um .nzb do sistema de arquivos';

  @override
  String get searchIndexerCard => 'Search the indexer';

  @override
  String get searchIndexerCardHint => 'Find releases on a Newznab indexer';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Release name…';

  @override
  String get searchTooltip => 'Search';

  @override
  String get searchClearTooltip => 'Clear';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get searchEmptyHint => 'Type a release name to search your indexer.';

  @override
  String searchResultsTotal(int count) {
    return '$count results';
  }

  @override
  String searchDownloadFailed(String error) {
    return 'Could not download the NZB: $error';
  }

  @override
  String get indexerMissingHint =>
      'Set up the indexer URL and API key in settings first.';

  @override
  String get goToIndexerSettings => 'Open settings';

  @override
  String get engineStarting => 'Preparando o mecanismo de reprodução local…';

  @override
  String get engineStartFailed =>
      'Não foi possível iniciar o mecanismo de reprodução local';

  @override
  String get engineStartFailedHint =>
      'Verifique os arquivos do mecanismo e a instalação do aplicativo e tente novamente.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String errorOpenNzb(String error) {
    return 'Não foi possível abrir o arquivo NZB: $error';
  }

  @override
  String get providerSettingsTooltip => 'Configurações do provedor';

  @override
  String get backTooltip => 'Voltar';

  @override
  String get providerTitle => 'Provedor';

  @override
  String get nntpSectionTitle => 'Conexão NNTP';

  @override
  String get nntpSectionSubtitle =>
      'Os dados são armazenados apenas no chaveiro seguro deste dispositivo.';

  @override
  String get serverAddressLabel => 'Endereço do servidor';

  @override
  String get portLabel => 'Porta';

  @override
  String get connectionLimitLabel => 'Limite de conexões';

  @override
  String get connectionLimitHint => 'Limite do plano';

  @override
  String get usernameLabel => 'Nome de usuário';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get passwordShowTooltip => 'Mostrar senha';

  @override
  String get passwordHideTooltip => 'Ocultar senha';

  @override
  String get saveSecurelyLabel => 'Salvar com segurança';

  @override
  String get savingLabel => 'Salvando…';

  @override
  String get settingsSaved => 'Configurações salvas no armazenamento seguro.';

  @override
  String settingsSaveFailed(String error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String get secureStorageUnavailable =>
      'Não foi possível acessar o armazenamento seguro';

  @override
  String get connectionLimitWarning =>
      'Definir o limite de conexões acima do plano do seu provedor pode causar um erro de “conexões em excesso”.';

  @override
  String get indexerSectionTitle => 'Indexer (Newznab)';

  @override
  String get indexerSectionSubtitle =>
      'Search a Newznab-compatible indexer; the API key is stored in this device\'s secure keychain. Leave the URL empty to disable the indexer.';

  @override
  String get indexerUrlLabel => 'Indexer URL';

  @override
  String get indexerUrlInvalid =>
      'Enter a valid URL starting with http:// or https://';

  @override
  String get indexerApiKeyLabel => 'API key';

  @override
  String get indexerSaveLabel => 'Save indexer';

  @override
  String get indexerTestButton => 'Test connection';

  @override
  String indexerTestSuccess(String name) {
    return 'Connected: $name';
  }

  @override
  String indexerTestFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String validationRequired(String field) {
    return '$field é obrigatório';
  }

  @override
  String validationIntegerRange(String field, int min, int max) {
    return '$field deve estar entre $min e $max';
  }

  @override
  String get validationHostNoProtocol =>
      'Digite apenas o nome do servidor, sem protocolo nem porta';

  @override
  String get validationHostInvalid => 'Digite um nome de servidor válido';

  @override
  String get closePlayer => 'Fechar player';

  @override
  String get fullscreen => 'Tela cheia';

  @override
  String get subtitleControlsTooltip => 'Controles de legenda na tela';

  @override
  String get miniPlayer => 'Miniplayer';

  @override
  String get exitMiniPlayer => 'Sair do miniplayer';

  @override
  String get previousFrame => 'Quadro anterior';

  @override
  String get nextFrame => 'Próximo quadro';

  @override
  String get playbackSpeedTooltip => 'Velocidade de reprodução';

  @override
  String get audioTrack => 'Faixa de áudio';

  @override
  String get subtitleTrack => 'Faixa de legenda';

  @override
  String get muteTooltip => 'Silenciar';

  @override
  String get unmuteTooltip => 'Ativar som';

  @override
  String get loadFromFile => 'Carregar de arquivo…';

  @override
  String get subtitleDownloadAll => 'Download all subtitles (.zip)';

  @override
  String get subtitleDownloading => 'Downloading subtitles…';

  @override
  String subtitleDownloadAllSaved(String path) {
    return 'Subtitles saved to $path';
  }

  @override
  String subtitleDownloadAllPartial(String path, String warning) {
    return 'Subtitles saved to $path with warnings: $warning';
  }

  @override
  String subtitleDownloadAllFailed(String error) {
    return 'Could not download subtitles: $error';
  }

  @override
  String get auto => 'Automático';

  @override
  String get off => 'Desativado';

  @override
  String get subtitleDecreaseTooltip => 'Diminuir tamanho da legenda';

  @override
  String get continueWatching => 'Continuar a ver';

  @override
  String get videoFitCover => 'Preencher ecrã';

  @override
  String get videoFitContain => 'Ajustar ao ecrã';

  @override
  String get updateAvailable => 'Atualização disponível';

  @override
  String get updateNow => 'Atualizar agora';

  @override
  String get updateLater => 'Mais tarde';

  @override
  String get updateSkip => 'Ignorar esta versão';

  @override
  String get updateDownloading => 'A transferir a atualização…';

  @override
  String get updateOpenPage => 'Abrir página de transferência';

  @override
  String updateFailed(String error) {
    return 'Falha na atualização: $error';
  }

  @override
  String get historyRemoveTooltip => 'Remover do histórico';

  @override
  String historyRemaining(String time) {
    return 'Faltam $time';
  }

  @override
  String get subtitleColor => 'Cor das legendas';

  @override
  String get subtitleIncreaseTooltip => 'Aumentar tamanho da legenda';

  @override
  String get subtitleMoveUpTooltip => 'Mover legenda para cima';

  @override
  String get subtitleMoveDownTooltip => 'Mover legenda para baixo';

  @override
  String get subtitleEarlierTooltip => 'Adiantar legenda em 0,1 segundos';

  @override
  String get subtitleLaterTooltip => 'Atrasar legenda em 0,1 segundos';

  @override
  String get closeSubtitleControlsTooltip => 'Fechar controles de legenda';

  @override
  String get smartCanvasAreaLabel => 'Área de corte do Smart Canvas';

  @override
  String get smartCanvasSemanticsHint =>
      'Toque duas vezes para aplicar. Pressione Esc para cancelar.';

  @override
  String get smartCanvasHintText => 'Toque duplo: aplicar · Esc: cancelar';

  @override
  String get cropHandleTopLeft => 'Alça de corte superior esquerda';

  @override
  String get cropHandleTopRight => 'Alça de corte superior direita';

  @override
  String get cropHandleBottomLeft => 'Alça de corte inferior esquerda';

  @override
  String get cropHandleBottomRight => 'Alça de corte inferior direita';

  @override
  String get statusPreparing => 'Preparando…';

  @override
  String get engineBadgePreparing => 'Preparando libmpv nativo…';

  @override
  String get errorProviderSettingsMissing =>
      'As configurações do provedor estão incompletas. Insira seus dados primeiro na tela de configurações.';

  @override
  String get statusConnecting =>
      'Conectando e buscando o primeiro segmento (aprendendo o layout)…';

  @override
  String statusReadingVideoStructure(String filename) {
    return 'Lendo a estrutura do vídeo: $filename';
  }

  @override
  String get statusPreparingCompressed =>
      'Compressed archive — decoding sequentially, the first open may take a while…';

  @override
  String get repairButton => 'Repair with PAR2';

  @override
  String get repairCancelButton => 'Cancel repair';

  @override
  String get repairPhaseLoading => 'Loading PAR2 index…';

  @override
  String get repairPhaseVerifying =>
      'Verifying slices (full pass over the set)…';

  @override
  String get repairPhaseSolving => 'Solving the recovery matrix…';

  @override
  String get repairPhaseRepairing => 'Rebuilding damaged slices…';

  @override
  String get repairPhaseWriting => 'Writing the repair overlay…';

  @override
  String get repairPhaseDone => 'Repair complete';

  @override
  String repairSuccess(int count) {
    return 'Repair complete: $count slices rebuilt. Reopening…';
  }

  @override
  String get repairClean =>
      'Verification finished — no damage found in this release.';

  @override
  String repairFailed(String error) {
    return 'Repair failed: $error';
  }

  @override
  String statusBuffering(String filename) {
    return 'Armazenando em buffer: $filename';
  }

  @override
  String statusPlaying(String filename) {
    return 'Reproduzindo: $filename';
  }

  @override
  String statusWaitingTracks(String filename) {
    return 'Aguardando as faixas de vídeo: $filename';
  }

  @override
  String bufferingPercent(String percent) {
    return ' $percent%';
  }

  @override
  String statusStartingVideo(String progress, String filename) {
    return 'Iniciando o vídeo$progress: $filename';
  }

  @override
  String errorStreamStartTimeout(int seconds) {
    return 'O stream do Usenet não pôde ser iniciado em $seconds segundos. A conexão com o provedor, o primeiro segmento ou o conteúdo do NZB pode não estar respondendo.';
  }

  @override
  String errorVideoDetectTimeout(int seconds) {
    return 'O vídeo não pôde ser reconhecido em $seconds segundos. O NZB pode conter um arquivo/PAR2 multipartes em vez de um vídeo direto, um segmento pode estar faltando ou o stream pode estar ilegível.';
  }

  @override
  String get engineBadgeDiskCacheOff => 'cache de disco desativado';

  @override
  String get engineBadgeSdrSafePath => 'caminho seguro SDR';

  @override
  String errorControlFailed(String error) {
    return 'Não foi possível aplicar o controle: $error';
  }

  @override
  String errorZoomFailed(String error) {
    return 'Não foi possível aplicar o zoom: $error';
  }

  @override
  String get errorPipUnavailable =>
      'Picture-in-Picture não está disponível nesta plataforma.';

  @override
  String get fileTypeSubtitles => 'Legendas';

  @override
  String get fileTypeAudioFiles => 'Arquivos de áudio';

  @override
  String seekBackSeconds(int seconds) {
    return 'Voltar $seconds segundos';
  }

  @override
  String seekForwardSeconds(int seconds) {
    return 'Avançar $seconds segundos';
  }

  @override
  String get cancelCanvasEditing => 'Cancelar edição do canvas';

  @override
  String get resetCanvas => 'Redefinir canvas';

  @override
  String get subtitleControls => 'Controles de legenda';

  @override
  String get loopSetA => 'Definir ponto A';

  @override
  String get loopSetB => 'Definir ponto B';

  @override
  String get loopClear => 'Limpar loop A–B';

  @override
  String get tuningMenuItem => 'Configurações de vídeo e áudio…';

  @override
  String get tuningDialogTitle => 'Vídeo e áudio';

  @override
  String get closeTooltip => 'Fechar';

  @override
  String get videoPresetLabel => 'Predefinição de vídeo';

  @override
  String get presetNatural => 'Natural';

  @override
  String get presetCinema => 'Cinema';

  @override
  String get presetVivid => 'Vívido';

  @override
  String get gpuScalingLabel => 'Escalonamento de GPU';

  @override
  String get gpuScalingBilinear => 'bilinear';

  @override
  String get gpuScalingSpline36 => 'spline36';

  @override
  String get gpuScalingLanczos => 'lanczos';

  @override
  String get gpuScalingAnime => 'anime';

  @override
  String get gpuScalingAnime4k => 'anime4k';

  @override
  String get presetLowPower => 'Baixo consumo';

  @override
  String get presetBalanced => 'Equilibrado';

  @override
  String get presetQuality => 'Qualidade';

  @override
  String get audioPresetLabel => 'Predefinição de áudio';

  @override
  String get presetDialogue => 'Diálogo';

  @override
  String get presetNight => 'Noite';

  @override
  String get seekStepLabel => 'Passo de busca';

  @override
  String get showChapters => 'Show chapters';

  @override
  String get gpuAdapterLabel => 'Custom graphics adapter';

  @override
  String get gpuAdapterDeviceLabel => 'Graphics adapter';

  @override
  String get gpuAdapterPreferenceFailed =>
      'Couldn\'t save the Windows graphics preference for this app.';

  @override
  String get periodicInfoLabel => 'Informações periódicas';

  @override
  String get secondsUnitShort => 's';

  @override
  String get audioSyncLabel => 'Sincronização de áudio';

  @override
  String get audioEarlierTooltip => 'Adiantar áudio em 0,1 s';

  @override
  String get audioLaterTooltip => 'Atrasar áudio em 0,1 s';

  @override
  String get decodingLabel => 'Decodificação';

  @override
  String get decodingHardware => 'Hardware';

  @override
  String get decodingSoftware => 'Software';

  @override
  String get compatibilityPlaybackLabel => 'Compatibility playback';

  @override
  String get compatibilityPlaybackHint =>
      'For black or incorrect video. Uses software decoding and SDR, and disables HDR/Dolby Vision output and video/DV filters. CPU use may increase; Dolby Vision colors may be inaccurate.';

  @override
  String get dynamicRangeLabel => 'Faixa dinâmica';

  @override
  String get hdrInfoText =>
      'Somente os formatos presentes no conteúdo podem ser selecionados; os demais ficam desativados. Quando SDR está selecionado, o conteúdo HDR é mapeado em tom para bt.709 (BT.2390 + peak detect). HDR10+ está desativado porque o libmpv não consegue detectar seus metadados dinâmicos; Dolby Vision é suportado em perfis que incluem uma camada base HDR10.';

  @override
  String get doneLabel => 'Concluído';

  @override
  String get videoPreparing => 'Preparando o vídeo…';

  @override
  String get dvReshapeApplying => 'Aplicando a correção de cor Dolby Vision…';

  @override
  String get dvReshapeActiveHw =>
      'Correção de cor Dolby Vision ativa (decodificação por hardware)';

  @override
  String get dvReshapeActiveSw =>
      'Correção de cor Dolby Vision ativa (decodificação por software)';

  @override
  String get dvReshapeFailed =>
      'Não foi possível iniciar a correção de cor Dolby Vision neste dispositivo. Toque para ver detalhes.';

  @override
  String get dvReshapeFailedShort =>
      'A correção de cor Dolby Vision não pôde ser iniciada — detalhes nas configurações avançadas.';

  @override
  String get dvReshapeDiagnosticsTitle => 'Diagnóstico da correção DV';

  @override
  String get dvReshapeDiagnosticsEmpty =>
      'Nenhuma linha de log do motor capturada para o filtro.';

  @override
  String get errFormatNotRecognized =>
      'Não foi possível reconhecer o formato da mídia. O NZB pode conter um arquivo ou dados de recuperação PAR2 em vez de um vídeo direto.';

  @override
  String get errLocalStreamUnreadable =>
      'Não foi possível ler a transmissão de vídeo local. Um segmento da Usenet pode estar faltando ou a conexão caiu.';

  @override
  String get errDecoderFailed =>
      'O decodificador de vídeo ou áudio não conseguiu abrir a transmissão.';

  @override
  String get errPlayerGeneric =>
      'O reprodutor não conseguiu abrir a transmissão.';

  @override
  String get errNoMpvDetail => 'O libmpv não forneceu detalhes.';

  @override
  String get errNoEngineDetail =>
      'O motor de transmissão não forneceu detalhes.';

  @override
  String technicalDetail(String detail) {
    return 'Detalhe técnico: $detail';
  }

  @override
  String get errProviderConnectionLimit =>
      'O limite de conexões simultâneas do provedor Usenet foi atingido. Feche outras sessões ativas ou aguarde um momento e tente novamente. Se persistir, reduza o número de conexões no aplicativo para o limite do seu plano.';

  @override
  String get errAuthFailed =>
      'Falha na autenticação da Usenet. Verifique o nome de usuário e a senha nas configurações do provedor.';

  @override
  String get errRarEncrypted =>
      'O arquivo RAR está criptografado. Lançamentos RAR protegidos por senha não são suportados; escolha um lançamento empacotado sem criptografia (STORE).';

  @override
  String get err7zPassword =>
      'A senha do arquivo 7z está faltando ou é inválida. Escolha o NZB que carrega a senha em seus metadados.';

  @override
  String get errArchiveCompressed =>
      'Este arquivo está comprimido. A reprodução instantânea requer um lançamento empacotado sem compressão (COPY/STORE, 7z/RAR).';

  @override
  String get errArchiveSolid =>
      'Este arquivo é sólido. A navegação aleatória requer um lançamento empacotado como STORE não sólido.';

  @override
  String get errRar4 =>
      'Este arquivo RAR usa o formato antigo RAR4 (ou anterior). Apenas lançamentos RAR5 STORE podem ser reproduzidos.';

  @override
  String get errSplitArchiveBroken =>
      'O arquivo multiparte (7z/RAR) está incompleto ou corrompido. Escolha um NZB completo que inclua todos os volumes e segmentos.';

  @override
  String get errMissingSegments =>
      'O NZB está incompleto ou corrompido: nem todos os segmentos Usenet necessários podem ser encontrados. Escolha outro NZB completo para este lançamento.';

  @override
  String get errConnectionFailed =>
      'Não foi possível conectar ao provedor Usenet. Verifique sua conexão com a internet, o endereço do servidor, a porta e a acessibilidade do provedor.';

  @override
  String get errNzbUnreadable =>
      'O arquivo NZB não pôde ser lido ou está corrompido. Escolha um arquivo NZB válido e completo.';

  @override
  String get errArchiveNotPlayable =>
      'O arquivo (7z/RAR) dentro do NZB não é reproduzível ou sua estrutura está corrompida. Escolha um lançamento STORE completo.';

  @override
  String get errNoPlayableMedia =>
      'Nenhuma transmissão de vídeo suportada foi encontrada no NZB. Escolha um lançamento com mídia direta ou um arquivo STORE suportado.';

  @override
  String get errStreamStartupGeneric =>
      'Não foi possível iniciar a transmissão. Verifique o conteúdo do NZB e a conexão do provedor.';

  @override
  String get castTooltip => 'Cast to TV';

  @override
  String get castDialogTitle => 'Cast to device';

  @override
  String get castSearching => 'Searching for devices…';

  @override
  String get castNoDevices => 'No cast devices found on your network.';

  @override
  String get castUnavailable => 'Casting is unavailable for this stream';

  @override
  String get castConnecting => 'Connecting…';

  @override
  String castPlayingOn(String device) {
    return 'Playing on $device';
  }

  @override
  String get castDisconnect => 'Disconnect';

  @override
  String castFailed(String error) {
    return 'Casting failed: $error';
  }

  @override
  String get episodeSwitch => 'Switch episode';

  @override
  String get subtitleFont => 'Subtitle font';

  @override
  String get entryPickerTitle => 'Choose what to play';

  @override
  String get entryPickerSubtitle =>
      'This NZB contains multiple videos — pick one to start streaming.';

  @override
  String get entryKindDirect => 'Video';

  @override
  String get entryKindArchive => 'Archive';

  @override
  String get entryDeliveryStream =>
      'Stored without compression — streams directly, seeking is instant.';

  @override
  String get entryDeliveryDecode =>
      'Compressed archive — unpacked while streaming; later episodes take longer to start and seeking back is slower.';

  @override
  String get entryDeliveryDownload =>
      'Compressed RAR — the whole archive is downloaded first, then the episode is unpacked. Starting takes a while.';

  @override
  String get entryDeliveryMixed =>
      'Some files stream directly, others have to be unpacked or downloaded first.';

  @override
  String entryParts(int count) {
    return '$count parts';
  }

  @override
  String get rssCard => 'RSS feeds';

  @override
  String get rssCardHint => 'Browse feeds and saved search tags';

  @override
  String get rssTitle => 'RSS';

  @override
  String get rssFeeds => 'Feeds';

  @override
  String get rssTags => 'Search tags';

  @override
  String get rssAddFeed => 'Add feed';

  @override
  String get rssEditFeed => 'Edit feed';

  @override
  String get rssAddTag => 'Add tag';

  @override
  String get rssEditTag => 'Edit tag';

  @override
  String get rssFeedName => 'Name';

  @override
  String get rssFeedUrl => 'Feed URL';

  @override
  String get rssTagName => 'Tag name';

  @override
  String get rssTagPattern => 'Search text';

  @override
  String get rssTagModeContains => 'Contains';

  @override
  String get rssTagModeRegex => 'Regex';

  @override
  String get rssTagAllFeeds => 'All feeds';

  @override
  String get rssInvalidRegex => 'Invalid regular expression';

  @override
  String get rssRefresh => 'Refresh';

  @override
  String get rssPlay => 'Play';

  @override
  String get rssEdit => 'Edit';

  @override
  String get rssDelete => 'Delete';

  @override
  String get rssSave => 'Save';

  @override
  String get rssCancel => 'Cancel';

  @override
  String get rssNoFeeds => 'Add an RSS feed to get started';

  @override
  String get rssSelectSource => 'Select a feed or a tag';

  @override
  String get rssNoItems => 'No items';

  @override
  String get rssFilter => 'Filter by title';

  @override
  String get rssFilterClose => 'Close filter';

  @override
  String get rssFilterHint => 'Filter by title…';

  @override
  String get rssDownloadNzb => 'Download NZB';

  @override
  String rssSaved(String path) {
    return 'Saved: $path';
  }

  @override
  String get rssTitleCopied => 'Title copied';

  @override
  String get rssFavorites => 'Favorites';

  @override
  String get rssAddFavorite => 'Add to favorites';

  @override
  String get rssRemoveFavorite => 'Remove from favorites';

  @override
  String get settingsRssTransferTitle => 'RSS import / export';

  @override
  String get settingsRssTransferHint =>
      'Back up feeds, search tags and favorites to JSON, or restore them from a file.';

  @override
  String get settingsRssExport => 'Export to JSON';

  @override
  String get settingsRssImport => 'Import from JSON';

  @override
  String settingsRssExportDone(String path) {
    return 'Exported to $path';
  }

  @override
  String get settingsRssImportDone => 'RSS data imported';

  @override
  String settingsRssExportFailed(String error) {
    return 'Could not export RSS data: $error';
  }

  @override
  String settingsRssImportFailed(String error) {
    return 'Could not import RSS data: $error';
  }

  @override
  String get settingsRssImportInvalid =>
      'The file is not a valid RSS backup JSON';

  @override
  String get settingsRssImportDialogTitle => 'Import RSS data';

  @override
  String get settingsRssImportDialogBody =>
      'Choose what to restore. Selected items replace your current data.';

  @override
  String settingsRssImportFeeds(int count) {
    return 'Feeds ($count)';
  }

  @override
  String settingsRssImportTags(int count) {
    return 'Tags ($count)';
  }

  @override
  String settingsRssImportFavorites(int count) {
    return 'Favorites ($count)';
  }

  @override
  String get settingsRssImportConfirm => 'Import';

  @override
  String get upNextTitle => 'Up next';

  @override
  String upNextStarting(Object seconds) {
    return 'Starting in ${seconds}s';
  }

  @override
  String get upNextPlayNow => 'Play now';

  @override
  String get upNextFinish => 'Finish episode';

  @override
  String get upNextClearQueue => 'Clear queue';

  @override
  String get entryWatchedTooltip => 'Watched';

  @override
  String get searchHealthGood => 'Good';

  @override
  String get searchHealthRepairable => 'Repairable';

  @override
  String get searchHealthRisky => 'Risky';

  @override
  String get searchHealthMissing => 'Incomplete';

  @override
  String searchHealthSampled(int missing, int sampled) {
    return '$missing of $sampled sampled articles missing';
  }

  @override
  String searchHealthPar2Blocks(int count) {
    return '$count PAR2 recovery blocks available';
  }

  @override
  String get searchHealthNoPar2 => 'No PAR2 repair data in this post';

  @override
  String get searchHealthMissingVolumes =>
      'Some archive volumes are missing from the NZB';

  @override
  String get searchHealthCheckTooltip => 'Check NZB health';

  @override
  String get subtitleSearchTooltip => 'Search subtitles online';

  @override
  String get subtitleSearchTitle => 'OpenSubtitles';

  @override
  String get subtitleSearching => 'Searching…';

  @override
  String get subtitleSearchNoResults => 'No subtitles found for this release.';

  @override
  String get subtitleSearchPickLanguage => 'Pick at least one language.';

  @override
  String get subtitleSearchFailed => 'Subtitle search failed.';

  @override
  String get subtitleSearchMatch => 'Exact file match';

  @override
  String subtitleSearchDownloads(int count) {
    return '$count downloads';
  }

  @override
  String get subtitleSearchMissingSettings =>
      'Add your OpenSubtitles API key in Settings to search subtitles.';

  @override
  String get subtitleSearchClose => 'Close';

  @override
  String get settingsOsSectionTitle => 'OpenSubtitles';

  @override
  String get settingsOsSectionSubtitle =>
      'Optional — brings automatic online subtitle search (OpenSubtitles) to the player. Create a free account and an API key under Profile → API consumers on opensubtitles.com. Signing in raises the daily download limit.';

  @override
  String get settingsOsUrlLabel => 'API base URL';

  @override
  String get settingsOsApiKeyLabel => 'OpenSubtitles API key';

  @override
  String get settingsOsUsernameLabel => 'Username (optional)';

  @override
  String get settingsOsPasswordLabel => 'Password (optional)';

  @override
  String get settingsOsSaveLabel => 'Save subtitle settings';

  @override
  String get saveSearchTooltip => 'Save search';

  @override
  String get removeSavedSearchTooltip => 'Remove saved search';

  @override
  String get searchClearRecentTooltip => 'Clear recent searches';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchSavedTitle => 'Saved searches';

  @override
  String get settingsAccountLabel => 'Account';

  @override
  String get settingsAccountNameLabel => 'Account name';

  @override
  String get settingsAccountNew => '＋ New account…';

  @override
  String get settingsAccountSaveHint =>
      'The account you save becomes the account used for streaming.';

  @override
  String get settingsAccountDeleteTooltip => 'Delete account';

  @override
  String get settingsAccountDeleteTitle => 'Delete account?';

  @override
  String get settingsAccountDeleteBody =>
      'This account will be removed from the list. Other accounts are not affected.';

  @override
  String get settingsAccountDeleteConfirm => 'Delete';

  @override
  String get settingsAccountDeleteCancel => 'Cancel';

  @override
  String get settingsIndexerAccountLabel => 'Indexer';

  @override
  String get settingsIndexerNameLabel => 'Indexer name';

  @override
  String get settingsIndexerNew => '＋ New indexer…';

  @override
  String get settingsIndexerJoinLabel => 'Join searches';

  @override
  String get settingsIndexerJoinHint =>
      'Searches query every enabled indexer in parallel and merge the results.';

  @override
  String get settingsIndexerProxyHint =>
      'Prowlarr / NZBHydra2: add their Newznab-compatible API URL (e.g. http://prowlarr:9696/prowlarr/1/api or http://hydra:5075/api) with the app API key.';

  @override
  String get settingsDohTitle => 'DNS over HTTPS';

  @override
  String get settingsDohHint =>
      'Resolve hostnames through an HTTPS DNS resolver instead of system DNS.';

  @override
  String get settingsDohEnable => 'Use DNS over HTTPS';

  @override
  String get settingsDohProvider => 'Resolver';

  @override
  String get settingsDohCustomUrl => 'Custom resolver URL';

  @override
  String get settingsDohSave => 'Save';

  @override
  String get settingsDohSaved => 'DNS over HTTPS settings saved';

  @override
  String get settingsDohFailed => 'Could not save DNS over HTTPS settings';

  @override
  String get settingsDohConnected => 'Connected';

  @override
  String get settingsDohUnreachable => 'Unreachable';

  @override
  String get settingsDohNotTested => 'Not checked';

  @override
  String get settingsDohCheck => 'Check';
}
