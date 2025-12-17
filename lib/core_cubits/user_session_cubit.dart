import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';

class UserSessionCubit extends Cubit<UserSessionModel?> {
  UserSessionCubit() : super(null);

  updateUserSession(UserSessionModel model) {
    emit(model);
  }
}
