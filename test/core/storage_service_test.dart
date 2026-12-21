import 'package:flutter_test/flutter_test.dart';
import 'package:sampatti_bazar/core/services/storage_service.dart';

void main() {
  test('contentTypeFor maps extensions the storage rules accept', () {
    expect(StorageService.contentTypeFor('a/b/photo.JPG'), 'image/jpeg');
    expect(StorageService.contentTypeFor('deed.pdf'), 'application/pdf');
    expect(StorageService.contentTypeFor('tour.mp4'), 'video/mp4');
    expect(StorageService.contentTypeFor('noext'), 'application/octet-stream');
  });

  test('paths are scoped the way storage.rules expects', () {
    expect(StorageService.propertyVaultPath('p1', 'deed.pdf'),
        'property_vault/p1/deed.pdf');
    expect(StorageService.serviceRequestPath('loans', 'u1', 'id.png'),
        'service_requests/loans/u1/id.png');
    expect(StorageService.chatMediaPath('c1', '1.jpg'), 'chat_media/c1/1.jpg');
  });
}
