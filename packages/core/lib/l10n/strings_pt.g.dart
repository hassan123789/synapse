///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class StringsPt extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsPt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.pt,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <pt>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsPt _root = this; // ignore: unused_field

	@override 
	StringsPt $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsPt(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppPt app = _StringsAppPt._(_root);
	@override late final _StringsCommonPt common = _StringsCommonPt._(_root);
	@override late final _StringsEmptyStatePt emptyState = _StringsEmptyStatePt._(_root);
	@override late final _StringsMemoCardPt memoCard = _StringsMemoCardPt._(_root);
	@override late final _StringsFlashbackPt flashback = _StringsFlashbackPt._(_root);
	@override late final _StringsSettingsPt settings = _StringsSettingsPt._(_root);
	@override late final _StringsMemoDetailPt memoDetail = _StringsMemoDetailPt._(_root);
	@override late final _StringsNotificationsPt notifications = _StringsNotificationsPt._(_root);
	@override late final _StringsA11yPt a11y = _StringsA11yPt._(_root);
	@override late final _StringsNavigationPt navigation = _StringsNavigationPt._(_root);
	@override late final _StringsActionsPt actions = _StringsActionsPt._(_root);
	@override late final _StringsCompressionPt compression = _StringsCompressionPt._(_root);
	@override late final _StringsTodayPt today = _StringsTodayPt._(_root);
	@override late final _StringsTimePt time = _StringsTimePt._(_root);
	@override late final _StringsSortPt sort = _StringsSortPt._(_root);
	@override late final _StringsFilterPt filter = _StringsFilterPt._(_root);
	@override late final _StringsBannerPt banner = _StringsBannerPt._(_root);
	@override late final _StringsImportPt import = _StringsImportPt._(_root);
	@override late final _StringsWebSettingsPt webSettings = _StringsWebSettingsPt._(_root);
}

// Path: app
class _StringsAppPt extends StringsAppEn {
	_StringsAppPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'Conversas de IA, organizadas';
	@override String get description => 'Gerencie suas conversas de IA de forma inteligente com recursos de coleta, organização e revisão automáticas.';
}

// Path: common
class _StringsCommonPt extends StringsCommonEn {
	_StringsCommonPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get ok => 'OK';
	@override String get cancel => 'Cancelar';
	@override String get save => 'Salvar';
	@override String get delete => 'Excluir';
	@override String get edit => 'Editar';
	@override String get close => 'Fechar';
	@override String get copy => 'Copiar';
	@override String get share => 'Compartilhar';
	@override String get search => 'Pesquisar';
	@override String get settings => 'Configurações';
	@override String get loading => 'Carregando...';
	@override String get error => 'Erro';
	@override String get retry => 'Tentar novamente';
	@override String get today => 'Hoje';
	@override String get yesterday => 'Ontem';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} mensagem',
		other: '${count} mensagens',
	);
}

// Path: emptyState
class _StringsEmptyStatePt extends StringsEmptyStateEn {
	_StringsEmptyStatePt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'Nenhum resultado encontrado';
	@override String get error => 'Ocorreu um erro';
	@override String get noMemos => 'Ainda não há notas';
	@override String get noMemosDescription => 'Inicie uma conversa com IA e suas notas aparecerão aqui.';
	@override String get startConversation => 'Iniciar conversa';
}

// Path: memoCard
class _StringsMemoCardPt extends StringsMemoCardEn {
	_StringsMemoCardPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'Fixado';
	@override String get aiSummary => 'Resumo da IA';
	@override String get summarized => 'Resumido pela IA';
	@override String get doubleTapHint => 'Toque duas vezes para abrir';
}

// Path: flashback
class _StringsFlashbackPt extends StringsFlashbackEn {
	_StringsFlashbackPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'Esqueci';
	@override String get hard => 'Difícil';
	@override String get remember => 'Lembro';
	@override String get easy => 'Fácil';
	@override String get skip => 'Pular';
	@override String get seen => 'Visto';
	@override String get completed => '🎉 Revisão de hoje concluída!';
	@override String get seeYouTomorrow => 'Até amanhã';
	@override String get review => 'Revisar';
	@override String get rediscovery => 'Redescoberta';
	@override String get timeCapsule => 'Cápsula do tempo';
	@override String get related => 'Relacionado';
}

// Path: settings
class _StringsSettingsPt extends StringsSettingsEn {
	_StringsSettingsPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Configurações';
	@override String get appearance => 'Aparência';
	@override String get theme => 'Tema';
	@override String get themeSystem => 'Sistema';
	@override String get themeLight => 'Claro';
	@override String get themeDark => 'Escuro';
	@override String get language => 'Idioma';
	@override String get languageSystem => 'Sistema';
	@override late final _StringsSettingsImportPt import = _StringsSettingsImportPt._(_root);
	@override late final _StringsSettingsSyncPt sync = _StringsSettingsSyncPt._(_root);
	@override late final _StringsSettingsAdvancedPt advanced = _StringsSettingsAdvancedPt._(_root);
	@override late final _StringsSettingsAboutPt about = _StringsSettingsAboutPt._(_root);
}

// Path: memoDetail
class _StringsMemoDetailPt extends StringsMemoDetailEn {
	_StringsMemoDetailPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'Conversa copiada para a área de transferência';
	@override String get copyConversation => 'Copiar conversa';
	@override String get originalContent => 'Conteúdo original';
	@override String get preview => 'Visualização';
	@override String characters({required Object count}) => '${count} caracteres';
}

// Path: notifications
class _StringsNotificationsPt extends StringsNotificationsEn {
	_StringsNotificationsPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'Nova nota adicionada';
	@override String get syncComplete => 'Sincronização concluída';
	@override String get syncFailed => 'Falha na sincronização';
}

// Path: a11y
class _StringsA11yPt extends StringsA11yEn {
	_StringsA11yPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'Fixar';
	@override String get unpinButton => 'Desfixar';
	@override String get moreOptions => 'Mais opções';
	@override String get closeDialog => 'Fechar diálogo';
	@override String get searchMemos => 'Pesquisar notas';
	@override String get searchHint => 'Digite palavras-chave para pesquisar notas';
	@override String get clearSearch => 'Limpar pesquisa';
}

// Path: navigation
class _StringsNavigationPt extends StringsNavigationEn {
	_StringsNavigationPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get today => 'Hoje';
	@override String get all => 'Tudo';
	@override String get flashback => 'Revisão';
	@override String get discover => 'Descobrir';
	@override String get settings => 'Configurações';
}

// Path: actions
class _StringsActionsPt extends StringsActionsEn {
	_StringsActionsPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get import => 'Importar';
	@override String get close => 'Fechar';
	@override String get copyToClipboard => 'Copiar para a área de transferência';
	@override String get copied => 'Copiado!';
}

// Path: compression
class _StringsCompressionPt extends StringsCompressionEn {
	_StringsCompressionPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'Gerar prompt comprimido';
	@override String get dialogDescription => 'Gere um prompt comprimido para transferir o contexto da conversa para outra IA';
	@override String get level => 'Nível de compressão';
	@override String get levelMinimal => 'Mínimo';
	@override String get levelBalanced => 'Equilibrado';
	@override String get levelAggressive => 'Agressivo';
	@override String get format => 'Formato';
	@override String get preview => 'Visualização';
	@override String get originalTokens => 'Tokens originais';
	@override String get compressedTokens => 'Comprimido';
	@override String get compressionRatio => 'Taxa de compressão';
	@override String get reductionRate => 'Redução';
	@override String characterCount({required Object count}) => '${count} caracteres';
}

// Path: today
class _StringsTodayPt extends StringsTodayEn {
	_StringsTodayPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'Bom dia';
	@override String get greetingAfternoon => 'Boa tarde';
	@override String get greetingEvening => 'Boa noite';
	@override String get totalMemos => 'Total de notas';
	@override String get todaysMemos => 'Notas de hoje';
	@override String get pinned => 'Fixado';
	@override String get flashbackTitle => 'Revisão de hoje';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} cartão de revisão aguardando',
		other: '${count} cartões de revisão aguardando',
	);
	@override String get recentActivity => 'Atividade recente';
}

// Path: time
class _StringsTimePt extends StringsTimeEn {
	_StringsTimePt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'Agora mesmo';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Há ${count} minuto',
		other: 'Há ${count} minutos',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Há ${count} hora',
		other: 'Há ${count} horas',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Há ${count} dia',
		other: 'Há ${count} dias',
	);
}

// Path: sort
class _StringsSortPt extends StringsSortEn {
	_StringsSortPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'Atualizado (Mais recente)';
	@override String get updatedAsc => 'Atualizado (Mais antigo)';
	@override String get createdDesc => 'Criado (Mais recente)';
	@override String get createdAsc => 'Criado (Mais antigo)';
	@override String get messageCountDesc => 'Mensagens (Mais)';
	@override String get messageCountAsc => 'Mensagens (Menos)';
	@override String get titleAsc => 'Título (A-Z)';
	@override String get titleDesc => 'Título (Z-A)';
}

// Path: filter
class _StringsFilterPt extends StringsFilterEn {
	_StringsFilterPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get active => 'Ativo';
	@override String get archived => 'Arquivado';
	@override String get all => 'Tudo';
	@override String get allSources => 'Todas as fontes';
	@override String get allTime => 'Todo o tempo';
	@override String get today => 'Hoje';
	@override String get thisWeek => 'Esta semana';
	@override String get thisMonth => 'Este mês';
	@override String get last3Months => 'Últimos 3 meses';
}

// Path: banner
class _StringsBannerPt extends StringsBannerEn {
	_StringsBannerPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 Revisão de hoje';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} item',
		other: '${count} itens',
	);
}

// Path: import
class _StringsImportPt extends StringsImportEn {
	_StringsImportPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar arquivos';
	@override String get supportedFormats => 'Formatos suportados';
	@override String get synapseFormat => 'Formato Synapse';
	@override String get synapseFormatDesc => 'Arquivo de backup exportado do Synapse';
	@override String get markdownText => 'Markdown / Texto';
	@override String get markdownTextDesc => 'Arquivo Markdown ou texto em estilo de conversa';
	@override String get importFromClaude => 'Importar do Claude';
	@override String get claudeBrowserInstructions => '[Navegador] claude.ai → Configurações → Privacidade → Exportar dados';
	@override String get claudeDesktopInstructions => '[Desktop] Canto superior esquerdo ☰ → Arquivo → Configurações → Privacidade → Exportar dados';
	@override String get selectConversationsJson => 'Selecionar conversations.json';
	@override String get claudeExportFile => 'Arquivo exportado do Claude';
	@override String get importFromChatGPT => 'Importar do ChatGPT';
	@override String get chatgptInstructions1 => '1. chatgpt.com → Canto superior esquerdo seu nome → Configurações';
	@override String get chatgptInstructions2 => '2. Controles de dados → Exportar dados';
	@override String get chatgptInstructions3 => '3. Extrair ZIP do e-mail e selecionar conversations.json';
	@override String get chatgptExportFile => 'Arquivo exportado do ChatGPT';
	@override String get otherFiles => 'Outros arquivos';
	@override String get jsonMarkdownText => 'Arquivos JSON, Markdown, Texto';
	@override String get importing => 'Importando...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Processando ${count} arquivo...',
		other: 'Processando ${count} arquivos...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Salvando ${count} nota...',
		other: 'Salvando ${count} notas...',
	);
	@override String get importResults => 'Resultados da importação';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} nota',
		other: '${count} notas',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} arquivo teve erros',
		other: '${count} arquivos tiveram erros',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} nota importada',
		other: '${count} notas importadas',
	);
	@override String get couldNotReadFile => 'Não foi possível ler o arquivo';
	@override String get parseFailed => 'Falha na análise';
	@override String get error => 'Erro';
	@override String get importFailed => 'Falha na importação';
	@override String get parsingClaude => 'Analisando dados do Claude...';
	@override String get parsingChatGPT => 'Analisando dados do ChatGPT...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'Texto';
	@override String get formatUnknown => 'Desconhecido';
}

// Path: webSettings
class _StringsWebSettingsPt extends StringsWebSettingsEn {
	_StringsWebSettingsPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Sincronização com Google Drive';
	@override String loggedInAs({required Object email}) => 'Conectado como ${email}';
	@override String get notConnected => 'Não conectado';
	@override String get checking => 'Verificando...';
	@override String get logout => 'Sair';
	@override String get autoSync => 'Sincronização automática';
	@override String get autoSyncDesc => 'Sincronizar automaticamente quando houver alterações';
	@override String get syncNow => 'Sincronizar agora';
	@override String get manualSync => 'Executar sincronização manual';
	@override String get lastSync => 'Última sincronização';
	@override String lastSyncTime({required Object time}) => 'Última sincronização: ${time}';
	@override String get syncComplete => 'Sincronização concluída';
	@override String get syncError => 'Erro de sincronização';
	@override String get syncing => 'Sincronizando...';
	@override String get justNow => 'Agora mesmo';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Há ${count} minuto',
		other: 'Há ${count} minutos',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: 'Há ${count} hora',
		other: 'Há ${count} horas',
	);
	@override String get dataManagement => 'Dados';
	@override String get exportData => 'Exportar dados';
	@override String get exportDataDesc => 'Exportar todas as notas como JSON';
	@override String get deleteAllData => 'Excluir todos os dados';
	@override String get deleteAllDataTitle => 'Excluir todos os dados';
	@override String get deleteAllDataDesc => 'Esta ação não pode ser desfeita';
	@override String get deleteAllDataConfirm => 'Esta ação não pode ser desfeita. Tem certeza de que deseja excluir todos os dados?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} nota exportada',
		other: '${count} notas exportadas',
	);
	@override String exportFailed({required Object error}) => 'Falha na exportação: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} nota excluída',
		other: '${count} notas excluídas',
	);
	@override String deleteFailed({required Object error}) => 'Falha ao excluir: ${error}';
	@override String get appInfo => 'Sobre';
	@override String get version => 'Versão';
	@override String get privacyPolicy => 'Política de privacidade';
	@override String get privacyPolicyDesc => 'Sobre o tratamento de dados pessoais';
	@override String get termsOfService => 'Termos de serviço';
	@override String get openSourceLicenses => 'Licenças de código aberto';
	@override String get viewLogs => 'Ver registros';
	@override String get viewLogsDesc => 'Verificar registros de operação do app';
	@override String get github => 'GitHub';
	@override String get logViewer => 'Visualizador de registros';
	@override String get refresh => 'Atualizar';
	@override String get clearLogs => 'Limpar registros';
	@override String get logsCleared => 'Registros limpos';
	@override String get level => 'Nível';
	@override String get levelAll => 'Todos';
	@override String get category => 'Categoria';
	@override String get categoryAll => 'Todos';
	@override String get searchPlaceholder => 'Pesquisar...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} entrada',
		other: '${count} entradas',
	);
	@override String get noLogs => 'Sem registros';
	@override String get message => 'Mensagem';
	@override String get data => 'Dados';
	@override String get errorLabel => 'Erro';
	@override String get systemMode => 'Segue configurações do sistema';
	@override String get lightMode => 'Modo claro';
	@override String get darkMode => 'Modo escuro';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportPt extends StringsSettingsImportEn {
	_StringsSettingsImportPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar';
	@override String get claudeImport => 'Importar do Claude';
	@override String get chatgptImport => 'Importar do ChatGPT';
	@override String get importedMemos => 'Notas importadas';
	@override String get selectFileToImport => 'Selecionar arquivo para importar';
	@override String get importing => 'Importando...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count,
		one: '${count} nota importada',
		other: '${count} notas importadas',
	);
	@override String get noChanges => 'Sem alterações';
	@override String get importFailed => 'Falha na importação';
	@override String get importFromClaude => 'Importar histórico de chat do Claude';
	@override String get claudeInstructions => '[Navegador] claude.ai → Configurações → Privacidade → Exportar dados\n[Desktop] Canto superior esquerdo ☰ → Arquivo → Configurações, ou canto inferior esquerdo conta → Configurações';
	@override String get openSettingsInBrowser => 'Abrir configurações no navegador';
	@override String get selectClaudeExportFile => 'Selecionar arquivo exportado do Claude';
}

// Path: settings.sync
class _StringsSettingsSyncPt extends StringsSettingsSyncEn {
	_StringsSettingsSyncPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sincronização';
	@override String get googleDriveSync => 'Sincronização com Google Drive';
	@override String get autoSync => 'Sincronização automática';
	@override String get lastSync => 'Última sincronização';
	@override String get syncNow => 'Sincronizar agora';
}

// Path: settings.advanced
class _StringsSettingsAdvancedPt extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Avançado';
	@override String get autoStart => 'Iniciar ao fazer login';
	@override String get minimizeToTray => 'Minimizar para a bandeja';
	@override String get notifications => 'Notificações';
}

// Path: settings.about
class _StringsSettingsAboutPt extends StringsSettingsAboutEn {
	_StringsSettingsAboutPt._(StringsPt root) : this._root = root, super.internal(root);

	final StringsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sobre';
	@override String get version => 'Versão';
	@override String get privacy => 'Política de privacidade';
	@override String get terms => 'Termos de serviço';
	@override String get licenses => 'Licenças de código aberto';
}

/// The flat map containing all translations for locale <pt>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsPt {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'Conversas de IA, organizadas',
			'app.description' => 'Gerencie suas conversas de IA de forma inteligente com recursos de coleta, organização e revisão automáticas.',
			'common.ok' => 'OK',
			'common.cancel' => 'Cancelar',
			'common.save' => 'Salvar',
			'common.delete' => 'Excluir',
			'common.edit' => 'Editar',
			'common.close' => 'Fechar',
			'common.copy' => 'Copiar',
			'common.share' => 'Compartilhar',
			'common.search' => 'Pesquisar',
			'common.settings' => 'Configurações',
			'common.loading' => 'Carregando...',
			'common.error' => 'Erro',
			'common.retry' => 'Tentar novamente',
			'common.today' => 'Hoje',
			'common.yesterday' => 'Ontem',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} mensagem', other: '${count} mensagens', ), 
			'emptyState.noResults' => 'Nenhum resultado encontrado',
			'emptyState.error' => 'Ocorreu um erro',
			'emptyState.noMemos' => 'Ainda não há notas',
			'emptyState.noMemosDescription' => 'Inicie uma conversa com IA e suas notas aparecerão aqui.',
			'emptyState.startConversation' => 'Iniciar conversa',
			'memoCard.pinned' => 'Fixado',
			'memoCard.aiSummary' => 'Resumo da IA',
			'memoCard.summarized' => 'Resumido pela IA',
			'memoCard.doubleTapHint' => 'Toque duas vezes para abrir',
			'flashback.forgot' => 'Esqueci',
			'flashback.hard' => 'Difícil',
			'flashback.remember' => 'Lembro',
			'flashback.easy' => 'Fácil',
			'flashback.skip' => 'Pular',
			'flashback.seen' => 'Visto',
			'flashback.completed' => '🎉 Revisão de hoje concluída!',
			'flashback.seeYouTomorrow' => 'Até amanhã',
			'flashback.review' => 'Revisar',
			'flashback.rediscovery' => 'Redescoberta',
			'flashback.timeCapsule' => 'Cápsula do tempo',
			'flashback.related' => 'Relacionado',
			'settings.title' => 'Configurações',
			'settings.appearance' => 'Aparência',
			'settings.theme' => 'Tema',
			'settings.themeSystem' => 'Sistema',
			'settings.themeLight' => 'Claro',
			'settings.themeDark' => 'Escuro',
			'settings.language' => 'Idioma',
			'settings.languageSystem' => 'Sistema',
			'settings.import.title' => 'Importar',
			'settings.import.claudeImport' => 'Importar do Claude',
			'settings.import.chatgptImport' => 'Importar do ChatGPT',
			'settings.import.importedMemos' => 'Notas importadas',
			'settings.import.selectFileToImport' => 'Selecionar arquivo para importar',
			'settings.import.importing' => 'Importando...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} nota importada', other: '${count} notas importadas', ), 
			'settings.import.noChanges' => 'Sem alterações',
			'settings.import.importFailed' => 'Falha na importação',
			'settings.import.importFromClaude' => 'Importar histórico de chat do Claude',
			'settings.import.claudeInstructions' => '[Navegador] claude.ai → Configurações → Privacidade → Exportar dados\n[Desktop] Canto superior esquerdo ☰ → Arquivo → Configurações, ou canto inferior esquerdo conta → Configurações',
			'settings.import.openSettingsInBrowser' => 'Abrir configurações no navegador',
			'settings.import.selectClaudeExportFile' => 'Selecionar arquivo exportado do Claude',
			'settings.sync.title' => 'Sincronização',
			'settings.sync.googleDriveSync' => 'Sincronização com Google Drive',
			'settings.sync.autoSync' => 'Sincronização automática',
			'settings.sync.lastSync' => 'Última sincronização',
			'settings.sync.syncNow' => 'Sincronizar agora',
			'settings.advanced.title' => 'Avançado',
			'settings.advanced.autoStart' => 'Iniciar ao fazer login',
			'settings.advanced.minimizeToTray' => 'Minimizar para a bandeja',
			'settings.advanced.notifications' => 'Notificações',
			'settings.about.title' => 'Sobre',
			'settings.about.version' => 'Versão',
			'settings.about.privacy' => 'Política de privacidade',
			'settings.about.terms' => 'Termos de serviço',
			'settings.about.licenses' => 'Licenças de código aberto',
			'memoDetail.copiedToClipboard' => 'Conversa copiada para a área de transferência',
			'memoDetail.copyConversation' => 'Copiar conversa',
			'memoDetail.originalContent' => 'Conteúdo original',
			'memoDetail.preview' => 'Visualização',
			'memoDetail.characters' => ({required Object count}) => '${count} caracteres',
			'notifications.newMemoAdded' => 'Nova nota adicionada',
			'notifications.syncComplete' => 'Sincronização concluída',
			'notifications.syncFailed' => 'Falha na sincronização',
			'a11y.pinButton' => 'Fixar',
			'a11y.unpinButton' => 'Desfixar',
			'a11y.moreOptions' => 'Mais opções',
			'a11y.closeDialog' => 'Fechar diálogo',
			'a11y.searchMemos' => 'Pesquisar notas',
			'a11y.searchHint' => 'Digite palavras-chave para pesquisar notas',
			'a11y.clearSearch' => 'Limpar pesquisa',
			'navigation.today' => 'Hoje',
			'navigation.all' => 'Tudo',
			'navigation.flashback' => 'Revisão',
			'navigation.discover' => 'Descobrir',
			'navigation.settings' => 'Configurações',
			'actions.import' => 'Importar',
			'actions.close' => 'Fechar',
			'actions.copyToClipboard' => 'Copiar para a área de transferência',
			'actions.copied' => 'Copiado!',
			'compression.dialogTitle' => 'Gerar prompt comprimido',
			'compression.dialogDescription' => 'Gere um prompt comprimido para transferir o contexto da conversa para outra IA',
			'compression.level' => 'Nível de compressão',
			'compression.levelMinimal' => 'Mínimo',
			'compression.levelBalanced' => 'Equilibrado',
			'compression.levelAggressive' => 'Agressivo',
			'compression.format' => 'Formato',
			'compression.preview' => 'Visualização',
			'compression.originalTokens' => 'Tokens originais',
			'compression.compressedTokens' => 'Comprimido',
			'compression.compressionRatio' => 'Taxa de compressão',
			'compression.reductionRate' => 'Redução',
			'compression.characterCount' => ({required Object count}) => '${count} caracteres',
			'today.greetingMorning' => 'Bom dia',
			'today.greetingAfternoon' => 'Boa tarde',
			'today.greetingEvening' => 'Boa noite',
			'today.totalMemos' => 'Total de notas',
			'today.todaysMemos' => 'Notas de hoje',
			'today.pinned' => 'Fixado',
			'today.flashbackTitle' => 'Revisão de hoje',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} cartão de revisão aguardando', other: '${count} cartões de revisão aguardando', ), 
			'today.recentActivity' => 'Atividade recente',
			'time.justNow' => 'Agora mesmo',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Há ${count} minuto', other: 'Há ${count} minutos', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Há ${count} hora', other: 'Há ${count} horas', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Há ${count} dia', other: 'Há ${count} dias', ), 
			'sort.updatedDesc' => 'Atualizado (Mais recente)',
			'sort.updatedAsc' => 'Atualizado (Mais antigo)',
			'sort.createdDesc' => 'Criado (Mais recente)',
			'sort.createdAsc' => 'Criado (Mais antigo)',
			'sort.messageCountDesc' => 'Mensagens (Mais)',
			'sort.messageCountAsc' => 'Mensagens (Menos)',
			'sort.titleAsc' => 'Título (A-Z)',
			'sort.titleDesc' => 'Título (Z-A)',
			'filter.active' => 'Ativo',
			'filter.archived' => 'Arquivado',
			'filter.all' => 'Tudo',
			'filter.allSources' => 'Todas as fontes',
			'filter.allTime' => 'Todo o tempo',
			'filter.today' => 'Hoje',
			'filter.thisWeek' => 'Esta semana',
			'filter.thisMonth' => 'Este mês',
			'filter.last3Months' => 'Últimos 3 meses',
			'banner.todayFlashback' => '🎯 Revisão de hoje',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} item', other: '${count} itens', ), 
			'import.title' => 'Importar arquivos',
			'import.supportedFormats' => 'Formatos suportados',
			'import.synapseFormat' => 'Formato Synapse',
			'import.synapseFormatDesc' => 'Arquivo de backup exportado do Synapse',
			'import.markdownText' => 'Markdown / Texto',
			'import.markdownTextDesc' => 'Arquivo Markdown ou texto em estilo de conversa',
			'import.importFromClaude' => 'Importar do Claude',
			'import.claudeBrowserInstructions' => '[Navegador] claude.ai → Configurações → Privacidade → Exportar dados',
			'import.claudeDesktopInstructions' => '[Desktop] Canto superior esquerdo ☰ → Arquivo → Configurações → Privacidade → Exportar dados',
			'import.selectConversationsJson' => 'Selecionar conversations.json',
			'import.claudeExportFile' => 'Arquivo exportado do Claude',
			'import.importFromChatGPT' => 'Importar do ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → Canto superior esquerdo seu nome → Configurações',
			'import.chatgptInstructions2' => '2. Controles de dados → Exportar dados',
			'import.chatgptInstructions3' => '3. Extrair ZIP do e-mail e selecionar conversations.json',
			'import.chatgptExportFile' => 'Arquivo exportado do ChatGPT',
			'import.otherFiles' => 'Outros arquivos',
			'import.jsonMarkdownText' => 'Arquivos JSON, Markdown, Texto',
			'import.importing' => 'Importando...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Processando ${count} arquivo...', other: 'Processando ${count} arquivos...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Salvando ${count} nota...', other: 'Salvando ${count} notas...', ), 
			'import.importResults' => 'Resultados da importação',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} nota', other: '${count} notas', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} arquivo teve erros', other: '${count} arquivos tiveram erros', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} nota importada', other: '${count} notas importadas', ), 
			'import.couldNotReadFile' => 'Não foi possível ler o arquivo',
			'import.parseFailed' => 'Falha na análise',
			'import.error' => 'Erro',
			'import.importFailed' => 'Falha na importação',
			'import.parsingClaude' => 'Analisando dados do Claude...',
			'import.parsingChatGPT' => 'Analisando dados do ChatGPT...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Texto',
			'import.formatUnknown' => 'Desconhecido',
			'webSettings.googleDriveSync' => 'Sincronização com Google Drive',
			'webSettings.loggedInAs' => ({required Object email}) => 'Conectado como ${email}',
			'webSettings.notConnected' => 'Não conectado',
			'webSettings.checking' => 'Verificando...',
			'webSettings.logout' => 'Sair',
			'webSettings.autoSync' => 'Sincronização automática',
			'webSettings.autoSyncDesc' => 'Sincronizar automaticamente quando houver alterações',
			'webSettings.syncNow' => 'Sincronizar agora',
			'webSettings.manualSync' => 'Executar sincronização manual',
			'webSettings.lastSync' => 'Última sincronização',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Última sincronização: ${time}',
			'webSettings.syncComplete' => 'Sincronização concluída',
			'webSettings.syncError' => 'Erro de sincronização',
			'webSettings.syncing' => 'Sincronizando...',
			'webSettings.justNow' => 'Agora mesmo',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Há ${count} minuto', other: 'Há ${count} minutos', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: 'Há ${count} hora', other: 'Há ${count} horas', ), 
			'webSettings.dataManagement' => 'Dados',
			'webSettings.exportData' => 'Exportar dados',
			'webSettings.exportDataDesc' => 'Exportar todas as notas como JSON',
			'webSettings.deleteAllData' => 'Excluir todos os dados',
			'webSettings.deleteAllDataTitle' => 'Excluir todos os dados',
			'webSettings.deleteAllDataDesc' => 'Esta ação não pode ser desfeita',
			'webSettings.deleteAllDataConfirm' => 'Esta ação não pode ser desfeita. Tem certeza de que deseja excluir todos os dados?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} nota exportada', other: '${count} notas exportadas', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Falha na exportação: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} nota excluída', other: '${count} notas excluídas', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Falha ao excluir: ${error}',
			'webSettings.appInfo' => 'Sobre',
			'webSettings.version' => 'Versão',
			'webSettings.privacyPolicy' => 'Política de privacidade',
			'webSettings.privacyPolicyDesc' => 'Sobre o tratamento de dados pessoais',
			'webSettings.termsOfService' => 'Termos de serviço',
			'webSettings.openSourceLicenses' => 'Licenças de código aberto',
			'webSettings.viewLogs' => 'Ver registros',
			'webSettings.viewLogsDesc' => 'Verificar registros de operação do app',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Visualizador de registros',
			'webSettings.refresh' => 'Atualizar',
			'webSettings.clearLogs' => 'Limpar registros',
			'webSettings.logsCleared' => 'Registros limpos',
			'webSettings.level' => 'Nível',
			'webSettings.levelAll' => 'Todos',
			'webSettings.category' => 'Categoria',
			'webSettings.categoryAll' => 'Todos',
			'webSettings.searchPlaceholder' => 'Pesquisar...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(count, one: '${count} entrada', other: '${count} entradas', ), 
			'webSettings.noLogs' => 'Sem registros',
			'webSettings.message' => 'Mensagem',
			'webSettings.data' => 'Dados',
			'webSettings.errorLabel' => 'Erro',
			'webSettings.systemMode' => 'Segue configurações do sistema',
			'webSettings.lightMode' => 'Modo claro',
			'webSettings.darkMode' => 'Modo escuro',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
