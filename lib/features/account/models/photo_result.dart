/// Every way a "take a profile photo" attempt can end. Sealed, so the
/// settings screen must handle each one (R31).
sealed class PhotoResult {
  const PhotoResult();
}

/// A photo was taken and copied into the documents directory.
final class PhotoTaken extends PhotoResult {
  const PhotoTaken(this.fileName);

  final String fileName;
}

/// The camera opened and the user pressed Cancel (image_picker → null).
final class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

/// The user said No this time; asking again later is allowed.
final class PhotoDenied extends PhotoResult {
  const PhotoDenied();
}

/// "Don't ask again" / denied twice: only the system settings can help.
final class PhotoPermanentlyDenied extends PhotoResult {
  const PhotoPermanentlyDenied();
}

/// Parental controls or MDM: the user cannot grant it at all.
final class PhotoRestricted extends PhotoResult {
  const PhotoRestricted();
}
