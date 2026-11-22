import 'dart:async';

import 'package:fixit_core/fixit_core.dart';

/// In-memory auth: `verifyEmailOtp` with code 123456 signs the user in.
class FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  final sentCodes = <({String email, UserRole? role})>[];

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _user;

  void _set(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Future<void> sendEmailOtp(String email, {UserRole? role}) async =>
      sentCodes.add((email: email, role: role));

  @override
  Future<void> verifyEmailOtp({required String email, required String code}) async {
    if (code != '123456') throw const AuthFailure('Invalid code');
    _set(AppUser(id: 'user-1', email: email));
  }

  @override
  Future<void> signInWithGoogle() async => throw const AuthFailure('Not in tests');

  @override
  Future<void> signInWithPassword({required String email, required String password}) async {
    if (password != 'FixitDemo2026!') throw const AuthFailure('Invalid login');
    _set(AppUser(id: 'user-1', email: email));
  }

  @override
  Future<void> signOut() async => _set(null);
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.role = UserRole.customer, this.onboarded = false});

  UserRole role;
  bool onboarded;
  OnboardingData? saved;

  @override
  Future<Profile?> fetchProfile(String userId) async => Profile(
    id: userId,
    role: role,
    fullName: saved?.fullName ?? '',
    phone: saved?.phone,
    onboardedAt: onboarded ? DateTime(2026, 11, 22) : null,
  );

  @override
  Future<Professional?> fetchProfessional(String userId) async =>
      role == UserRole.professional ? Professional(id: userId) : null;

  @override
  Future<List<Address>> fetchAddresses(String userId) async => [
    if (saved != null) saved!.address.copyWith(id: 'a1', isDefault: true),
  ];

  @override
  Future<void> completeOnboarding(OnboardingData data) async {
    saved = data;
    role = data.role;
    onboarded = true;
  }

  @override
  Future<void> updateLanguage(String userId, String languageCode) async {}
}

class FakeCatalogueRepository implements CatalogueRepository {
  @override
  Future<List<Category>> fetchCategories() async => const [
    Category(id: 1, slug: 'plumbing', name: 'Plumbing', nameNe: 'प्लम्बिङ', icon: 'plumbing'),
    Category(id: 2, slug: 'electrical', name: 'Electrical', icon: 'electrical_services'),
    Category(id: 3, slug: 'cleaning', name: 'Cleaning', icon: 'cleaning_services'),
  ];

  @override
  Future<List<Service>> fetchServices(int categoryId) async => const [];

  @override
  Future<List<ServiceArea>> fetchServiceAreas() async => const [
    ServiceArea(id: 1, district: District.kathmandu, name: 'Baneshwor', nameNe: 'बानेश्वर'),
    ServiceArea(id: 2, district: District.kathmandu, name: 'Thamel'),
    ServiceArea(id: 9, district: District.lalitpur, name: 'Patan'),
  ];
}
