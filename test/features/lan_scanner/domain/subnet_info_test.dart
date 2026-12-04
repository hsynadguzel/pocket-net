import 'package:flutter_test/flutter_test.dart';
import 'package:lanlens/features/lan_scanner/domain/entities/subnet_info.dart';

void main() {
  group('SubnetInfo', () {
    test('derives /24 CIDR, broadcast IP, and 254 host addresses', () {
      const subnet = SubnetInfo(
        ipAddress: '192.168.50.42',
        gatewayIp: '192.168.50.1',
        wifiName: 'OfficeNet',
      );

      expect(subnet.cidrPrefix, '192.168.50');
      expect(subnet.cidrDisplay, '192.168.50.0/24');
      expect(subnet.broadcastAddress, '192.168.50.255');
      expect(subnet.hostAddresses.length, 254);
      expect(subnet.hostAddresses.first, '192.168.50.1');
      expect(subnet.hostAddresses.last, '192.168.50.254');
    });
  });
}
