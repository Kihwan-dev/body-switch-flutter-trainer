import 'package:body_switch_flutter_trainer/features/auth/data/dto/trainer_login_dto.dart';
import 'package:body_switch_flutter_trainer/features/auth/data/dto/trainer_login_response_dto.dart';

import '../dto/fcm_token_dto.dart';

abstract class AuthRemoteDataSource {
  Future<TrainerLoginResponseDto> login(TrainerLoginDto dto);
  Future<void> sendFcmToken(FcmTokenDto dto);
}
