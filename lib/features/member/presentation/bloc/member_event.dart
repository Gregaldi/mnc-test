part of 'member_bloc.dart';

abstract class MemberEvent extends Equatable {
  const MemberEvent();

  @override
  List<Object> get props => [];
}

class LoadMembers extends MemberEvent {}

class CreateMember extends MemberEvent {
  final Map<String, String> data;
  final XFile? ktpFile;
  final XFile? secondaryFile;

  const CreateMember({required this.data, this.ktpFile, this.secondaryFile});

  @override
  List<Object> get props => [
        data,
        if (ktpFile != null) ktpFile!.path,
        if (secondaryFile != null) secondaryFile!.path
      ];
}

class SaveMemberDraft extends MemberEvent {
  final Map<String, String> data;
  final XFile? ktpFile;
  final XFile? secondaryFile;

  const SaveMemberDraft({required this.data, this.ktpFile, this.secondaryFile});

  @override
  List<Object> get props => [
        data,
        if (ktpFile != null) ktpFile!.path,
        if (secondaryFile != null) secondaryFile!.path
      ];
}

class SyncMembers extends MemberEvent {}
