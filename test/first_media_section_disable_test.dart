import 'package:flutter_test/flutter_test.dart';
import 'package:mediasfu_mediasoup_client/src/handlers/sdp/media_section.dart';
import 'package:mediasfu_mediasoup_client/src/rtp_parameters.dart';
import 'package:mediasfu_mediasoup_client/src/transport.dart';

class _Section extends MediaSection {
  _Section() : super(planB: false);

  @override
  void setDtlsRole(DtlsRole role) {}
}

void main() {
  test('disabling the first m-section keeps its header extensions', () {
    // The camera was the first producer (simulcast, RID extension negotiated), then turned off.
    final section = _Section();
    final media = section.getObject;
    media.mid = '0';
    media.direction = RtpHeaderDirection.RecvOnly;
    media.ext = [
      Ext(uri: 'urn:ietf:params:rtp-hdrext:sdes:mid', value: 9),
      Ext(uri: 'urn:ietf:params:rtp-hdrext:sdes:rtp-stream-id', value: 10),
      Ext(
          uri: 'urn:ietf:params:rtp-hdrext:sdes:repaired-rtp-stream-id',
          value: 11),
    ];
    media.rids = [Rid(id: 'r0', direction: 'recv')];

    section.disable();

    expect(media.direction, RtpHeaderDirection.Inactive);
    expect(section.closed, isFalse,
        reason: 'the first m-section stays open for the bundle');
    expect(media.rids, isNull);
    // Later offers still carry the RIDs, so the RID extension must stay negotiated.
    expect(media.ext!.map((e) => e.uri),
        contains('urn:ietf:params:rtp-hdrext:sdes:rtp-stream-id'));
  });

  test('closing a later m-section still drops everything', () {
    final section = _Section();
    final media = section.getObject;
    media.mid = '1';
    media.port = 7;
    media.ext = [Ext(uri: 'urn:ietf:params:rtp-hdrext:sdes:mid', value: 9)];

    section.close();

    expect(section.closed, isTrue);
    expect(media.ext, isNull);
  });
}
