import 'package:fpjs_pro_plugin/fpjs_pro_plugin.dart';
import 'package:fpjs_pro_plugin/region.dart';

class FpjsService {
  static const String apiKey = 'j07AT4i7lI4eI203pyM4';

  // Initialize FPJS
  static Future<Map<String, dynamic>> initialize() async {
    final result = <String, dynamic>{
      'success': false,
      'visitorId': null,
      'error': null,
    };

    try {
      print('Initializing FPJS...');
      await FpjsProPlugin.initFpjs(apiKey, region: Region.ap);
      result['success'] = true;
      
      // Get visitor ID
      final visitorId = await FpjsProPlugin.getVisitorId();
      result['visitorId'] = visitorId;
      print('FPJS Visitor ID: $visitorId');
      
      return result;
    } catch (e) {
      result['error'] = e.toString();
      print('FPJS initialization error: $e');
      return result;
    }
  }
}