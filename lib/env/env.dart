import 'package:envied/envied.dart';
part 'env.g.dart';

@Envied()
abstract class Env {
  @EnviedField(varName: 'apiBasePath')
  static const String apiBasePath = _Env.apiBasePath;
}
