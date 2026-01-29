import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/repositories/member_repository.dart';
import '../../data/models/member_model.dart';

part 'member_event.dart';
part 'member_state.dart';

class MemberBloc extends Bloc<MemberEvent, MemberState> {
  final MemberRepository _repository;

  MemberBloc(this._repository) : super(MemberInitial()) {
    on<LoadMembers>(_onLoadMembers);
    on<CreateMember>(_onCreateMember);
    on<SaveMemberDraft>(_onSaveMemberDraft);
    on<SyncMembers>(_onSyncMembers);
  }

  Future<void> _onLoadMembers(
      LoadMembers event, Emitter<MemberState> emit) async {
    emit(MemberLoading());
    try {
      final members = await _repository.getMembers();
      final drafts = _repository.getDraftMembers();
      emit(MemberLoaded(members, drafts: drafts));
    } catch (e) {
      emit(MemberError(e.toString()));
    }
  }

  Future<void> _onCreateMember(
      CreateMember event, Emitter<MemberState> emit) async {
    emit(MemberLoading());
    try {
      await _repository.createMember(
          event.data, event.ktpFile, event.secondaryFile);
      emit(const MemberOperationSuccess('Member saved (if offline, queued)'));
      // Reload members after creation
      add(LoadMembers());
    } catch (e) {
      emit(MemberError(e.toString()));
    }
  }

  Future<void> _onSaveMemberDraft(
      SaveMemberDraft event, Emitter<MemberState> emit) async {
    emit(MemberLoading());
    try {
      await _repository.saveToDraft(
          event.data, event.ktpFile, event.secondaryFile);
      emit(const MemberOperationSuccess('Member saved to draft'));
      add(LoadMembers());
    } catch (e) {
      emit(MemberError(e.toString()));
    }
  }

  Future<void> _onSyncMembers(
      SyncMembers event, Emitter<MemberState> emit) async {
    // 1. Cek Koneksi Internet (opsional, tapi disarankan jika ingin pesan spesifik)
    // Namun repo.syncOfflineMembers biasanya sudah handling, tapi kita ingin explicit error di UI.
    // Kita biarkan repo melempar error jika koneksi mati atau API gagal.

    emit(MemberLoading()); // Tampilkan loading indikator
    try {
      final count = await _repository.syncOfflineMembers();
      if (count > 0) {
        emit(MemberOperationSuccess('Berhasil upload $count data member'));
      } else {
        emit(const MemberOperationSuccess(
            'Tidak ada data yang perlu di-upload'));
      }
    } catch (e) {
      emit(MemberError('Gagal upload: $e'));
    } finally {
      // 2. Selalu refresh data (baik sukses maupun gagal)
      // Ini akan memuat ulang list dari server (jika online) dan draft dari lokal.
      add(LoadMembers());
    }
  }
}
