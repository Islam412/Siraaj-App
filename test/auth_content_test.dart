import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siraaj/core/auth/auth_models.dart';
import 'package:siraaj/core/auth/auth_providers.dart';
import 'package:siraaj/core/auth/auth_service.dart';
import 'package:siraaj/core/content/content_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('seeds admin account, hashed password and view-only regular role', () async {
    final service = AuthService();
    final snap = await service.load();

    expect(snap.users.length, 2);
    final admin = snap.users.firstWhere((u) => u.username == 'admin');
    expect(admin.roleId, 'admin');
    expect(admin.passwordHash, isNot('admin123'));
    expect(service.verifyPassword(admin, 'admin123'), isTrue);
    expect(service.verifyPassword(admin, 'wrong'), isFalse);

    // Owner's super admin account: username `super`, email `islam@gmail.com`,
    // password `super` (only a salted hash is stored).
    final superAdmin = snap.users.firstWhere((u) => u.username == 'super');
    expect(superAdmin.email, 'islam@gmail.com');
    expect(superAdmin.roleId, 'admin');
    expect(superAdmin.passwordHash, isNot('super'));
    expect(service.verifyPassword(superAdmin, 'super'), isTrue);
    expect(service.verifyPassword(superAdmin, 'Super'), isFalse);
    final superAdminRole = snap.roles.firstWhere((r) => r.id == 'admin');
    expect(superAdminRole.permissions.contains(Permissions.manageUi), isTrue);

    final userRole = snap.roles.firstWhere((r) => r.id == 'user');
    expect(userRole.permissions.contains(Permissions.viewQuran), isTrue);
    expect(userRole.permissions.contains(Permissions.viewHadith), isTrue);
    expect(userRole.permissions.contains(Permissions.manageUsers), isFalse);
    expect(userRole.permissions.contains(Permissions.manageRoles), isFalse);
    expect(userRole.permissions.contains(Permissions.manageContent), isFalse);
    expect(userRole.permissions.contains(Permissions.dashboardView), isFalse);

    final adminRole = snap.roles.firstWhere((r) => r.id == 'admin');
    expect(adminRole.permissions.toSet(), Permissions.allKeys.toSet());
  });

  test('admin logs in, creates regular user with view-only permissions', () async {
    final service = AuthService();
    final auth = AuthNotifier(service);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(auth.state.initialized, isTrue);

    await auth.login('admin', 'admin123');
    expect(auth.can(Permissions.manageUsers), isTrue);
    expect(auth.can(Permissions.manageRoles), isTrue);
    expect(auth.can(Permissions.manageContent), isTrue);

    final created = await auth.createUser(
      username: 'reader',
      password: 'secret1',
      displayName: 'Reader',
      email: 'reader@example.com',
      roleId: 'user',
    );
    expect(created.roleId, 'user');
    expect(auth.state.users.any((u) => u.id == created.id), isTrue);

    await auth.logout();
    expect(auth.state.currentUser, isNull);

    await auth.login('reader', 'secret1');
    expect(auth.can(Permissions.viewQuran), isTrue);
    expect(auth.can(Permissions.viewHadith), isTrue);
    expect(auth.can(Permissions.viewAssistant), isTrue);
    expect(auth.can(Permissions.dashboardView), isFalse);
    expect(auth.can(Permissions.manageUsers), isFalse);

    await expectLater(
      () => auth.createUser(
        username: 'x1',
        password: 'secret1',
        displayName: 'X',
        email: '',
        roleId: 'user',
      ),
      throwsA(isA<AuthException>()),
    );
    auth.dispose();
  });

  test('super admin logs in with email or username and has full control', () async {
    final service = AuthService();
    final auth = AuthNotifier(service);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(auth.state.initialized, isTrue);

    final byEmail = await auth.login('islam@gmail.com', 'super');
    expect(byEmail, isNotNull);
    expect(byEmail!.username, 'super');
    expect(auth.can(Permissions.manageUsers), isTrue);
    expect(auth.can(Permissions.manageUi), isTrue);
    expect(auth.can(Permissions.manageSettings), isTrue);
    await auth.logout();

    final byUsername = await auth.login('super', 'super');
    expect(byUsername, isNotNull);
    expect(byUsername!.email, 'islam@gmail.com');
    await auth.logout();
    auth.dispose();
  });

  test('content edits are rejected without manage_content permission', () async {
    var allowed = false;
    final content = ContentNotifier(canManage: () => allowed);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await expectLater(
      () => content.addAnnouncement(title: 'x', body: 'y'),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      () => content.saveItem('videos', {
        'id': 'v1',
        'title': 't',
        'url': 'https://example.com/v',
      }),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      () => content.deleteItem('announcements', 'missing'),
      throwsA(isA<AuthException>()),
    );
    expect(content.state.announcements, isEmpty);
    expect(content.state.videos, isEmpty);

    // A role with `manage_content` (or the admin) can edit.
    allowed = true;
    await content.addAnnouncement(title: 'x', body: 'y');
    expect(content.state.announcements.length, 1);
    await content.deleteItem('announcements', content.state.announcements.first['id']!);
    expect(content.state.announcements, isEmpty);
    content.dispose();
  });

  test('custom role and content CRUD work', () async {
    final service = AuthService();
    final auth = AuthNotifier(service);
    final content = ContentNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await auth.login('admin', 'admin123');
    final role = const AppRole(
      id: 'role_editor',
      name: 'محرر',
      description: 'مشاهدة وإدارة المحتوى',
      permissions: [Permissions.viewHadith, Permissions.manageContent],
    );
    await auth.saveRole(role);
    expect(auth.state.roles.any((r) => r.id == 'role_editor'), isTrue);

    await auth.deleteRole('role_editor');
    expect(auth.state.roles.any((r) => r.id == 'role_editor'), isFalse);

    await content.addAnnouncement(title: 'تنبيه', body: 'صلاة الجمعة');
    expect(content.state.announcements.length, 1);
    final annId = content.state.announcements.first['id']!;
    await content.updateAnnouncement(annId, title: 'تنبيه 2', body: 'نص محدث');
    expect(content.state.announcements.first['title'], 'تنبيه 2');

    await content.addHadith(title: 'حديث', text: 'نص', narrator: 'راوٍ', source: 'متفق عليه');
    expect(content.state.hadiths.length, 1);
    final hadithId = content.state.hadiths.first['id']!;
    await content.updateHadith(hadithId, title: 'حديث 2', text: 'نص 2', narrator: 'راوٍ', source: 'البخاري');
    expect(content.state.hadiths.first['text'], 'نص 2');
    await content.deleteHadith(hadithId);
    expect(content.state.hadiths, isEmpty);

    await content.addZikr(title: 'تسبيح', arabic: 'سبحان الله', count: '33', virtue: 'خير');
    expect(content.state.azkar.length, 1);
    final zikrId = content.state.azkar.first['id']!;
    await content.updateZikr(zikrId, title: 'تسبيح', arabic: 'سبحان الله وبحمده', count: '33', virtue: '');
    expect(content.state.azkar.first['arabic'], 'سبحان الله وبحمده');
    await content.deleteZikr(zikrId);
    expect(content.state.azkar, isEmpty);

    await content.deleteAnnouncement(annId);
    expect(content.state.announcements, isEmpty);
    auth.dispose();
    content.dispose();
  });

  test('all library collections are seeded and support add/edit/delete', () async {
    final content = ContentNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(content.state.books, isNotEmpty);
    expect(content.state.lectures, isNotEmpty);
    expect(content.state.podcasts, isNotEmpty);
    expect(content.state.radio, isNotEmpty);
    expect(content.state.stories, isNotEmpty);
    expect(content.state.contactLinks, isNotEmpty);
    expect(content.state.videos, isEmpty);

    // Add a video with an external link from the dashboard.
    await content.saveItem('videos', {
      'title': 'فيديو تجريبي',
      'description': 'وصف',
      'url': 'https://example.com/video',
      'category': 'عام',
      'thumbnailUrl': 'https://example.com/thumb.jpg',
      'duration': '03:00',
      'speaker': 'متحدث',
    });
    expect(content.state.videos.length, 1);
    final videoId = content.state.videos.first['id']!;
    expect(content.state.videos.first['url'], 'https://example.com/video');

    // Edit the video link.
    await content.saveItem('videos', {
      ...content.state.videos.first,
      'url': 'https://example.com/video2',
    });
    expect(content.state.videos.single['id'], videoId);
    expect(content.state.videos.single['url'], 'https://example.com/video2');

    // Delete one contact link and edit another.
    final linkId = content.state.contactLinks.first['id']!;
    await content.deleteItem('contactLinks', linkId);
    expect(content.state.contactLinks.any((e) => e['id'] == linkId), isFalse);
    final nextLink = content.state.contactLinks.first;
    await content.saveItem('contactLinks', {
      ...nextLink,
      'url': 'https://example.com/new-link',
    });
    expect(
      content.state.contactLinks
          .firstWhere((e) => e['id'] == nextLink['id'])['url'],
      'https://example.com/new-link',
    );

    // Add a lecture video.
    await content.saveItem('lectures', {
      'title': 'محاضرة مرئية',
      'speaker': 'الشيخ',
      'description': 'وصف',
      'category': 'دروس',
      'duration': '10:00',
      'type': 'video',
      'mediaUrl': 'https://example.com/lecture',
      'imageUrl': '',
    });
    expect(content.state.lectures.last['type'], 'video');
    expect(content.state.lectures.last['mediaUrl'], 'https://example.com/lecture');

    await content.deleteItem('videos', videoId);
    expect(content.state.videos, isEmpty);

    // New library collections are seeded from the bundled data.
    expect(content.state.hadithCategories, isNotEmpty);
    expect(content.state.hadithLibrary, isNotEmpty);
    expect(content.state.azkarCategories, isNotEmpty);
    expect(content.state.azkarLibrary, isNotEmpty);
    expect(content.state.duas, isNotEmpty);
    expect(content.state.asmaAllah.length, 99);
    expect(content.state.muhasaba, isNotEmpty);
    expect(content.state.zakat, isNotEmpty);
    expect(content.state.cities, isNotEmpty);
    expect(content.state.reciters, isNotEmpty);
    expect(content.state.qiraat, isNotEmpty);
    expect(content.state.tafsirBooks, isNotEmpty);
    expect(content.state.khatamPlans, isNotEmpty);

    // Add, edit and delete a custom city.
    await content.saveItem('cities', {
      'name': 'مدينة تجريبية',
      'country': 'دولة',
      'latitude': '12.5',
      'longitude': '34.5',
    });
    final cityId = content.state.cities.last['id']!;
    await content.saveItem('cities', {
      ...content.state.cities.last,
      'name': 'مدينة معدلة',
    });
    expect(
      content.state.cities.firstWhere((c) => c['id'] == cityId)['name'],
      'مدينة معدلة',
    );
    await content.deleteItem('cities', cityId);
    expect(content.state.cities.any((c) => c['id'] == cityId), isFalse);

    // Add and remove a dua.
    await content.saveItem('duas', {
      'title': 'دعاء تجريبي',
      'text': 'اللهم اغفر لنا',
      'category': 'أدعية يومية',
      'virtue': 'خير',
      'icon': '🤲',
    });
    final duaId = content.state.duas.last['id']!;
    await content.deleteItem('duas', duaId);
    expect(content.state.duas.any((d) => d['id'] == duaId), isFalse);
    content.dispose();
  });

  test('remote content keeps local library when server collections are absent',
      () async {
    final content = ContentNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final booksBefore = content.state.books.length;

    await content.applyRemoteContent(
      announcements: const [],
      hadiths: const [],
      azkar: const [],
      books: null,
      videos: [
        {'id': 'v1', 'title': 'فيديو', 'url': 'https://example.com/v'}
      ],
    );
    expect(content.state.books.length, booksBefore);
    expect(content.state.videos.single['title'], 'فيديو');

    final updatedBooks = [
      {'id': 'b1', 'title': 'كتاب جديد', 'category': 'general', 'pages': '10'}
    ];
    await content.applyRemoteContent(
      announcements: const [],
      hadiths: const [],
      azkar: const [],
      books: updatedBooks,
    );
    expect(content.state.books.single['title'], 'كتاب جديد');
    expect(content.state.videos.single['title'], 'فيديو');
    content.dispose();
  });
}
