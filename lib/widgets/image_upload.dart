import 'dart:convert';
import 'dart:io';

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:http/http.dart' as http;

class ImageUpload {
  static final String cloudName = 'dkdm7ilqo';
  static final String unsigendPreset = 'images';

  final cloudinary = CloudinaryPublic(
    cloudName,
    unsigendPreset,
  );

  Future<String?> uploadImage(File image) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final req = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = unsigendPreset
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          image.path,
        ),
      );

    try {
      final streamResponse = await req.send();
      final res = await http.Response.fromStream(
        streamResponse,
      );
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final Map<String, dynamic> body = json.decode(
          res.body,
        );
        return body['secure_url'] as String;
      } else {
        print(
          'Cloudinary upload failed: ${res.statusCode} ${res.body}',
        );
        return null;
      }
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  Future<String?> uploaadImageCloud(File image) async {
    try {
      CloudinaryResponse res = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          image.path,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      return res.secureUrl;
    } on CloudinaryException catch (e) {
      print('CloudinaryException: ${e.message}');
      return null;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  Future<String?> uploadImagenew(File image) async {
    var stream = http.ByteStream(image.openRead());
    var length = await image.length();
    var uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final res = http.MultipartRequest('POST', uri);

    res.fields['upload_preset'] = unsigendPreset;
    final filename = image.path
        .split(Platform.pathSeparator)
        .last;
    var multiPort = http.MultipartFile(
      'file',
      stream,
      length,
      filename: filename,
    );

    res.files.add(multiPort);
    var response = await res.send();
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final respStr = await response.stream.bytesToString();
      final Map<String, dynamic> body = json.decode(
        respStr,
      );
      return body['secure_url'] as String;
    } else {
      print(
        'Cloudinary upload failed: ${response.statusCode}',
      );
      return null;
    }
  }
}
