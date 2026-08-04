import 'package:equatable/equatable.dart';
import '../../../../core/database/models/user_profile.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final UserProfile profile;

  const SettingsLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SettingsBackupSuccess extends SettingsState {
  final String filePath;

  const SettingsBackupSuccess(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class SettingsRestoreSuccess extends SettingsState {}
