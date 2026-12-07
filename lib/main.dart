import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'repositories/firebase_repositories.dart';
import 'repositories/sqlite_progress_repository.dart';
import 'repositories/cloudinary_image_repository.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_service.dart';
import 'services/database_service.dart';
import 'services/cloudinary_service.dart';
import 'services/image_picker_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final store = FirestoreService(FirebaseFirestore.instance);
    runApp(
      SideQuestApp(
        auth: FirebaseAuthRepository(
          FirebaseAuthService(FirebaseAuth.instance),
          store,
        ),
        quests: FirestoreQuestRepository(store),
        progress: SqliteProgressRepository(DatabaseService()),
        images: CloudinaryImageRepository(CloudinaryService()),
        picker: ImagePickerService(),
      ),
    );
  } catch (_) {
    runApp(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: GameColors.lime,
                    ),
                    const SizedBox(height: 16),
                    const Text('No pudimos iniciar SideQuest.'),
                    const SizedBox(height: 8),
                    const Text(
                      'Revisa la conexión y la configuración de Firebase. Luego vuelve a intentar.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: main,
                      child: const Text('REINTENTAR'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
