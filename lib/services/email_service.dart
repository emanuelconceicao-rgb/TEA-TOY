import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  static Future<void> enviarEmail({
    required String templateId,
    required String toEmail,
    required String name,
    required String message,
    required String protocolo,
  }) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'service_id': 'service_teatoy',
        'template_id': templateId,
        'user_id': '7zDse3WfRT1UtsCfR',
        'template_params': {
          'to_email':
              toEmail, // No site do EmailJS, use {{to_email}} no campo "To Email"
          'name': name,
          'message': message,
          'protocolo': protocolo,
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Erro ao enviar email: ${response.body}');
    }
  }
}
