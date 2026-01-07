/// Synapse UI Library
///
/// 世界最高水準の UI コンポーネントライブラリ
///
/// 設計原則:
/// - Dieter Rams 10原則: "Good design is as little design as possible"
/// - Apple HIG: Clarity, Consistency, Deference, Depth
/// - Material Design 3: Expressive, Personal, Dynamic
/// - WCAG 2.2: AA 4.5:1 / AAA 7:1 コントラスト
library;

// Models - Shared UI data models
export 'src/models/models.dart';

// Providers - Shared state management
export 'src/providers/ai_providers.dart';
export 'src/providers/command_actions_builder.dart';
export 'src/providers/compression_providers.dart';
export 'src/providers/home_providers.dart';
export 'src/providers/import_providers.dart';
export 'src/providers/memo_providers.dart';
export 'src/providers/settings_providers.dart';
// Theme
export 'src/theme/synapse_theme.dart';
// Design Tokens
export 'src/theme/tokens/tokens.dart';
// Views - Shared
export 'src/views/discover_view.dart';
export 'src/views/flashback_view.dart';
export 'src/views/memory_settings_screen.dart';
export 'src/views/memory_view.dart';
export 'src/views/shared_all_memos_view.dart';
export 'src/views/shared_home_screen.dart';
export 'src/views/shared_memo_detail_screen.dart';
export 'src/views/shared_today_screen.dart';
// Widgets - Core
export 'src/widgets/animated_pressable.dart';
// Widgets - Animations
export 'src/widgets/animations/animations_exports.dart';
// Widgets - AppShell (Linear/Notion style layout)
export 'src/widgets/app_shell/app_shell_exports.dart';
// Widgets - Components
export 'src/widgets/card_grid.dart';
// Widgets - DetailPanel (3-column layout)
export 'src/widgets/detail_panel/detail_panel_exports.dart';
export 'src/widgets/empty_state.dart';
export 'src/widgets/flashback_card.dart';
export 'src/widgets/flashback_card_swiper.dart';
export 'src/widgets/glass_container.dart';
export 'src/widgets/home_navigation_shell.dart';
export 'src/widgets/memo_card.dart';
// Widgets - Memo Detail (shared detail UI)
export 'src/widgets/memo_detail/memo_detail_widgets.dart';
// Widgets - Memo Filters (shared filter UI)
export 'src/widgets/memo_filters/memo_filters.dart';
// Widgets - Memory (AI Memory Agent UI)
export 'src/widgets/memory/memory_widgets.dart';
export 'src/widgets/prompt_compression_dialog.dart';
export 'src/widgets/search_bar.dart';
// Widgets - Settings (shared settings UI)
export 'src/widgets/settings/auto_memory_creation_tile.dart';
export 'src/widgets/skeleton_loader.dart';
export 'src/widgets/synapse_button.dart';
export 'src/widgets/synapse_toast.dart';
export 'src/widgets/today_flashback_banner.dart';
