import 'package:get_it/get_it.dart';

import 'data/datasources/post_data_source_factory.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/biometric_repository_impl.dart';
import 'data/repositories/demo_auth_repository.dart';
import 'data/repositories/demo_user_repository.dart';
import 'data/repositories/device_repository_impl.dart';
import 'data/repositories/firestore_user_repository.dart';
import 'data/repositories/post_repository_impl.dart';
import 'data/repositories/simulated_donation_gateway.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/biometric_repository.dart';
import 'domain/repositories/device_repository.dart';
import 'domain/repositories/donation_gateway.dart';
import 'domain/repositories/post_repository.dart';
import 'domain/repositories/user_repository.dart';
import 'domain/usecases/authorize_profile_access.dart';
import 'domain/usecases/create_post.dart';
import 'domain/usecases/get_posts.dart';
import 'domain/usecases/load_device_profile.dart';
import 'domain/usecases/load_profile.dart';
import 'domain/usecases/make_donation.dart';
import 'domain/usecases/sign_in.dart';
import 'domain/usecases/sign_out.dart';
import 'domain/usecases/sign_up.dart';
import 'domain/usecases/update_profile_photo.dart';
import 'domain/usecases/watch_auth_state.dart';
import 'presentation/blocs/profile_cubit.dart';
import 'services/auth_service.dart';
import 'services/biometric_service.dart';
import 'services/device_service.dart';
import 'services/firestore_service.dart';
import 'services/image_service.dart';

/// The GetIt container the brief asks for: every repository and use case is
/// registered here and nowhere else, so nothing in the app reaches for a concrete
/// class on its own.
final GetIt sl = GetIt.instance;

/// Wires the app up.
///
/// [firebaseReady] comes from FirebaseBootstrap. When it is false the app runs in
/// demo mode: the same interfaces, backed by local implementations, so every
/// screen can be reviewed before a Firebase project is attached.
Future<void> configureDependencies({required bool firebaseReady}) async {
  // ---------------------------------------------------------------- services
  // FirestoreService is a singleton by design; GetIt registers that same instance.
  sl.registerLazySingleton<FirestoreService>(() => FirestoreService.instance);
  sl.registerLazySingleton<AuthService>(() => AuthService());
  sl.registerLazySingleton<BiometricService>(() => BiometricService());
  sl.registerLazySingleton<DeviceService>(() => DeviceService());
  sl.registerLazySingleton<ImageService>(() => ImageService());

  // ------------------------------------------------------------ repositories
  if (firebaseReady) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        authService: sl<AuthService>(),
        firestoreService: sl<FirestoreService>(),
      ),
    );
    sl.registerLazySingleton<UserRepository>(
      () => FirestoreUserRepository(sl<FirestoreService>()),
    );
  } else {
    final DemoAuthRepository demoAuth = DemoAuthRepository();
    await demoAuth.restore();
    sl.registerSingleton<AuthRepository>(demoAuth);
    sl.registerSingleton<UserRepository>(DemoUserRepository());
  }

  sl.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(
      factory: PostDataSourceFactory(
        firestoreService: firebaseReady ? sl<FirestoreService>() : null,
      ),
    ),
  );
  sl.registerLazySingleton<BiometricRepository>(
    () => BiometricRepositoryImpl(sl<BiometricService>()),
  );
  sl.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(
      deviceService: sl<DeviceService>(),
      biometricService: sl<BiometricService>(),
    ),
  );
  sl.registerLazySingleton<DonationGateway>(
    () => const SimulatedDonationGateway(),
  );

  // --------------------------------------------------------------- use cases
  sl.registerLazySingleton<GetPosts>(() => GetPosts(sl<PostRepository>()));
  sl.registerLazySingleton<CreatePost>(() => CreatePost(sl<PostRepository>()));
  sl.registerLazySingleton<WatchAuthState>(
    () => WatchAuthState(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SignIn>(() => SignIn(sl<AuthRepository>()));
  sl.registerLazySingleton<SignUp>(() => SignUp(sl<AuthRepository>()));
  sl.registerLazySingleton<SignOut>(() => SignOut(sl<AuthRepository>()));
  sl.registerLazySingleton<UpdateProfilePhoto>(
    () => UpdateProfilePhoto(sl<UserRepository>()),
  );
  sl.registerLazySingleton<LoadProfile>(
    () => LoadProfile(sl<UserRepository>()),
  );
  sl.registerLazySingleton<LoadDeviceProfile>(
    () => LoadDeviceProfile(sl<DeviceRepository>()),
  );
  sl.registerLazySingleton<AuthorizeProfileAccess>(
    () => AuthorizeProfileAccess(sl<BiometricRepository>()),
  );
  sl.registerLazySingleton<MakeDonation>(
    () => MakeDonation(sl<DonationGateway>()),
  );

  // ------------------------------------------------------------------ cubits
  // The profile cubit is created per screen so each visit starts from a fresh
  // device read.
  sl.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      loadDeviceProfile: sl<LoadDeviceProfile>(),
      loadProfile: sl<LoadProfile>(),
      updateProfilePhoto: sl<UpdateProfilePhoto>(),
      imageService: sl<ImageService>(),
    ),
  );
}

/// The label the feed shows for where its posts came from.
String postSourceLabel() {
  final PostRepositoryImpl repository =
      sl<PostRepository>() as PostRepositoryImpl;
  return repository.sourceLabel;
}
