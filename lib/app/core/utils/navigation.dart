import 'package:get/get.dart';

import 'package:resepkita_app/app/routes/app_pages.dart';

/// Kembali ke Home yang sudah ada di tumpukan.
/// Sengaja tidak memakai offAllNamed(HOME): rute Home baru akan mengambil HomeController
/// lama yang sesaat kemudian dihapus, sehingga kolom pencariannya memakai controller yang
/// sudah di-dispose.
void backToHome() => Get.until((route) => route.settings.name == Routes.HOME || route.isFirst);
