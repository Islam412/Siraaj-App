import 'package:go_router/go_router.dart';

import '../../features/assistant/screens/assistant_screen.dart';
import '../../features/asma_allah/screens/asma_allah_screen.dart';
import '../../features/azkar/screens/azkar_screen.dart';
import '../../features/best_deeds/screens/best_deeds_screen.dart';
import '../../features/books/screens/book_screen.dart';
import '../../features/calendar/screens/calendar_screen.dart';
import '../../features/contact/contact_screen.dart';
import '../../features/dua/screens/dua_screen.dart';
import '../../features/fadael/screens/fadael_screen.dart';
import '../../features/hadith/screens/hadith_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/lectures/screens/lecture_screen.dart';
import '../../features/muhasaba/screens/muhasaba_screen.dart';
import '../../features/podcast/screens/podcast_screen.dart';
import '../../features/prayer/screens/prayer_screen.dart';
import '../../features/qibla/screens/qibla_screen.dart';
import '../../features/quran/quran_screen.dart';
import '../../features/quran_memorization/screens/smart_memorization_screen.dart';
import '../../features/quran_reader/screens/quran_reader_screen.dart';
import '../../features/quran_tracker/screens/quran_tracker_screen.dart';
import '../../features/reminders/screens/reminders_screen.dart';
import '../../features/radio/screens/radio_screen.dart';
import '../../features/settings/screens/appearance_screen.dart';
import '../../features/stories/screens/stories_screen.dart';
import '../../features/sync/screens/sync_screen.dart';
import '../../features/sunnah/screens/sunnah_screen.dart';
import '../../features/tafsir/screens/tafsir_screen.dart';
import '../../features/tajweed/screens/tajweed_screen.dart';
import '../../features/tasbih/screens/tasbih_screen.dart';
import '../../features/videos/screens/videos_screen.dart';
import '../../features/zakat/screens/zakat_screen.dart';
import '../auth/dashboard_gate.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      // Regular app: opens directly without any login.
      GoRoute(path: '/', name: 'home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/duas', name: 'dua', builder: (context, state) => const DuaScreen()),
      GoRoute(path: '/stories', name: 'stories', builder: (context, state) => const StoriesScreen()),
      GoRoute(path: '/calendar', name: 'calendar', builder: (context, state) => const CalendarScreen()),
      GoRoute(path: '/zakat', name: 'zakat', builder: (context, state) => const ZakatScreen()),
      GoRoute(path: '/asma-allah', name: 'asmaAllah', builder: (context, state) => const AsmaAllahScreen()),
      GoRoute(path: '/quran', name: 'quran', builder: (context, state) => const QuranScreen()),
      GoRoute(path: '/quran-reader', name: 'quranReader', builder: (context, state) => const QuranReaderScreen()),
      GoRoute(path: '/memorization', name: 'memorization', builder: (context, state) => const SmartMemorizationScreen()),
      GoRoute(path: '/quran-tracker', name: 'quranTracker', builder: (context, state) => const QuranTrackerScreen()),
      GoRoute(path: '/tafsir', name: 'tafsir', builder: (context, state) => const TafsirScreen()),
      GoRoute(path: '/fadael', name: 'fadael', builder: (context, state) => const FadaelScreen()),
      GoRoute(path: '/tajweed', name: 'tajweed', builder: (context, state) => const TajweedScreen()),
      GoRoute(path: '/qibla', name: 'qibla', builder: (context, state) => const QiblaScreen()),
      GoRoute(path: '/hadith', name: 'hadith', builder: (context, state) => const HadithScreen()),
      GoRoute(path: '/azkar', name: 'azkar', builder: (context, state) => const AzkarScreen()),
      GoRoute(path: '/tasbih', name: 'tasbih', builder: (context, state) => const TasbihScreen()),
      GoRoute(path: '/prayer', name: 'prayer', builder: (context, state) => const PrayerScreen()),
      GoRoute(path: '/muhasaba', name: 'muhasaba', builder: (context, state) => const MuhasabaScreen()),
      GoRoute(path: '/podcast', name: 'podcast', builder: (context, state) => const PodcastScreen()),
      GoRoute(path: '/lectures', name: 'lectures', builder: (context, state) => const LectureScreen()),
      GoRoute(path: '/books', name: 'books', builder: (context, state) => const BookScreen()),
      GoRoute(path: '/videos', name: 'videos', builder: (context, state) => const VideosScreen()),
      GoRoute(path: '/radio', name: 'radio', builder: (context, state) => const RadioScreen()),
      GoRoute(path: '/assistant', name: 'assistant', builder: (context, state) => const AssistantScreen()),
      GoRoute(path: '/contact', name: 'contact', builder: (context, state) => const ContactScreen()),
      GoRoute(path: '/reminders', name: 'reminders', builder: (context, state) => const RemindersScreen()),
      GoRoute(path: '/best-deeds', name: 'bestDeeds', builder: (context, state) => const BestDeedsScreen()),
      GoRoute(path: '/sunnah', name: 'sunnah', builder: (context, state) => const SunnahScreen()),
      GoRoute(path: '/appearance', name: 'appearance', builder: (context, state) => const AppearanceScreen()),
      GoRoute(path: '/sync', name: 'sync', builder: (context, state) => const SyncScreen()),
      // Only the admin dashboard requires login.
      GoRoute(path: '/dashboard', name: 'dashboard', builder: (context, state) => const DashboardGate()),
    ],
  );
}
