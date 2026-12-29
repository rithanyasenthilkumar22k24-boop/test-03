import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/models/adoption_request_model.dart';
import 'package:furry_adopt/providers/adoption_provider.dart';
import 'package:furry_adopt/services/adoption_service.dart';

AdoptionRequestModel _request({
  String id = '',
  String dogId = 'buddy',
  String userId = 'user-1',
  AdoptionStatus status = AdoptionStatus.pending,
}) {
  return AdoptionRequestModel(
    id: id,
    dogId: dogId,
    dogName: 'Buddy',
    applicantName: 'Taylor Brooks',
    applicantEmail: 'taylor@example.com',
    applicantPhone: '+1 555 444 3333',
    userId: userId,
    createdAt: DateTime(2026, 12, 29),
    status: status,
  );
}

void main() {
  test('generateRequestId creates unique request IDs', () {
    final service = AdoptionService();

    final first = service.generateRequestId();
    final second = service.generateRequestId();

    expect(first, startsWith('REQ-'));
    expect(second, startsWith('REQ-'));
    expect(first, isNot(second));
  });

  test('duplicate active requests are blocked per user and dog', () async {
    final service = AdoptionService();
    await service.submitRequest(_request());

    expect(
      service.hasActiveRequestForDog('buddy', userId: 'user-1'),
      isTrue,
    );
    expect(
      service.hasActiveRequestForDog('buddy', userId: 'user-2'),
      isFalse,
    );

    await expectLater(
      service.submitRequest(_request(id: 'REQ-second')),
      throwsA(isA<DuplicateRequestException>()),
    );
  });

  test('rejected requests allow a new request and provider tracks status', () async {
    final provider = AdoptionProvider();
    provider.setActiveUser('user-1');

    await provider.submitRequest(_request(id: 'REQ-1'));
    await provider.updateStatus('REQ-1', AdoptionStatus.rejected);

    expect(provider.requests.single.status, AdoptionStatus.rejected);

    await provider.submitRequest(
      _request(id: 'REQ-2', status: AdoptionStatus.pending),
    );
    expect(provider.filteredRequests(status: AdoptionStatus.rejected).length, 1);
    expect(provider.filteredRequests(status: AdoptionStatus.pending).length, 1);
  });

  test('request history serializes status and decodes by ID', () {
    final request = _request(id: 'REQ-1', status: AdoptionStatus.approved);
    final decoded = AdoptionRequestModel.fromMap(request.toMap(), 'REQ-1');

    expect(decoded.id, 'REQ-1');
    expect(decoded.status, AdoptionStatus.approved);
    expect(decoded.dogId, 'buddy');
  });
}
