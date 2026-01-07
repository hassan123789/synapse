/// Settings Providers - Re-export from synapse_ui
/// Desktop uses sync_providers.dart for autoSyncEnabledProvider instead
library;

export 'package:synapse_ui/providers.dart'
    hide AutoSyncEnabledNotifier, autoSyncEnabledProvider;
