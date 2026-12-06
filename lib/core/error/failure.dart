/// Domain-safe failure hierarchy representing mapped data/infrastructure errors.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تعذر الاتصال بالشبكة']);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'خطأ في الخادم']);
}

final class StorageFailure extends Failure {
  const StorageFailure([super.message = 'تعذر الوصول إلى ملف APK']);
}

final class ConfigurationFailure extends Failure {
  const ConfigurationFailure([super.message = 'إعدادات Supabase غير مكتملة']);
}

final class DownloadFailure extends Failure {
  const DownloadFailure([super.message = 'تعذر بدء تحميل الملف']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'حدث خطأ غير متوقع']);
}
