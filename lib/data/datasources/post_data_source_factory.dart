import '../../core/config/firebase_config.dart';
import '../../services/firestore_service.dart';
import 'firestore_post_datasource.dart';
import 'local_post_datasource.dart';
import 'post_data_source.dart';

/// The Factory Pattern the brief asks for: the repository asks for a source and
/// gets the right one, without knowing which was chosen or why.
///
/// * Firebase attached -> [FirestorePostDataSource].
/// * No Firebase project -> [LocalPostDataSource], so the app is still runnable.
///
/// Adding a third source later means adding a case here, not touching the
/// repository, the use cases or the UI.
class PostDataSourceFactory {
  const PostDataSourceFactory({this.firestoreService});

  final FirestoreService? firestoreService;

  PostDataSource create() {
    if (kFirebaseConfigured) {
      final FirestoreService service =
          firestoreService ?? FirestoreService.instance;
      return FirestorePostDataSource(service);
    }
    return LocalPostDataSource();
  }
}
