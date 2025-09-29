import 'package:flutter_dotenv/flutter_dotenv.dart';

DotEnv dotEnv = DotEnv();
class EnvironmentConfiguration {
  EnvironmentConfiguration._();
  static var baseUrlApi = dotEnv.env['BASE_URL_API'];
  static var faceUrlApi =dotEnv.env['FACE_URL_API'];
  static var deploymentMode = dotEnv.env['DEPLOYMENT_MODE'];
}
