import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/member_model.dart';
import '../../data/repositories/member_repository.dart';
import '../bloc/member_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import 'create_member_page.dart';

class MemberListPage extends StatelessWidget {
  const MemberListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MemberBloc(
        context.read<MemberRepository>(),
      )..add(LoadMembers()),
      child: const MemberListView(),
    );
  }
}

class MemberListView extends StatelessWidget {
  const MemberListView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Row(
            children: [
              const Icon(Icons.assignment_ind_outlined,
                  color: Color(0xFF00529C)),
              const SizedBox(width: 8),
              const Text(
                'Register Offline',
                style: TextStyle(
                    color: Color(0xFF00529C), fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Row(
                children: [
                  const Text('Yudi Wiranto',
                      style: TextStyle(
                          color: Colors.black87, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.grey.shade200,
                    child: const Icon(Icons.person, color: Colors.grey),
                  ),
                ],
              ),
            )
          ],
          bottom: const TabBar(
            labelColor: Color(0xFF00529C),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF00529C),
            tabs: [
              Tab(text: 'Draft'),
              Tab(text: 'Sudah Di-Upload'),
            ],
          ),
        ),
        body: BlocListener<MemberBloc, MemberState>(
          listener: (context, state) {
            if (state is MemberOperationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            } else if (state is MemberError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<MemberBloc, MemberState>(
            builder: (context, state) {
              if (state is MemberLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is MemberLoaded) {
                return TabBarView(
                  children: [
                    _buildDraftTab(context, state.drafts),
                    _buildUploadedTab(context, state.members),
                  ],
                );
              } else if (state is MemberError) {
                return Center(child: Text('Error: ${state.message}'));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDraftTab(BuildContext context, List<MemberModel> drafts) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'List Draft KTA',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Upload untuk mengirimkan data ini ke admin untuk di-verifikasi.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info, color: Color(0xFF00529C), size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Nomor Handphone, NIK, dan Foto KTP wajib diisi sebelum di-upload',
                          style:
                              TextStyle(color: Color(0xFF00529C), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (drafts.isEmpty)
                  const Center(
                      child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text('Belum ada draft'),
                  ))
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: drafts.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildDraftCard(context, drafts[index], index + 1);
                    },
                  ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const CreateMemberPage()),
                    );
                    if (result == true && context.mounted) {
                      context.read<MemberBloc>().add(LoadMembers());
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Data'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00529C),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              if (drafts.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _showUploadConfirmation(context, drafts.length),
                    icon: const Icon(Icons.upload_file),
                    label: Text('Upload Semua (${drafts.length})'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF00529C),
                      side: const BorderSide(color: Color(0xFF00529C)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadedTab(BuildContext context, List<MemberModel> members) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data yang sudah di-upload',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Data-data ini sudah dikirimkan ke admin verifikator.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 16),
          if (members.isEmpty)
            const Center(
                child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text('Belum ada data di-upload'),
            ))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: members.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildUploadedCard(members[index], index + 1);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDraftCard(BuildContext context, MemberModel member, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('$index',
                      style: const TextStyle(
                          color: Color(0xFF00529C),
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: member.ktpUrl != null
                      ? Image.file(
                          File(member.ktpUrl!),
                          width: 60,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              width: 60,
                              height: 40,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image_not_supported,
                                  size: 20)),
                        )
                      : Container(
                          width: 60,
                          height: 40,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image, color: Colors.grey)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.nik,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        member.phone ?? '-',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Draft',
                    style: TextStyle(
                        color: Colors.orange,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              CreateMemberPage(initialData: member)),
                    );
                    if (result == true && context.mounted) {
                      context.read<MemberBloc>().add(LoadMembers());
                    }
                  },
                  icon: const Icon(Icons.edit,
                      size: 16, color: Color(0xFF00529C)),
                  label: const Text('Edit',
                      style: TextStyle(color: Color(0xFF00529C))),
                ),
              ),
              Container(width: 1, height: 24, color: Colors.grey.shade200),
              Expanded(
                child: TextButton.icon(
                  onPressed: () {
                    // Sync specific item logic if needed, currently syncs all
                    context.read<MemberBloc>().add(SyncMembers());
                  },
                  icon: const Icon(Icons.upload,
                      size: 16, color: Color(0xFF00529C)),
                  label: const Text('Upload',
                      style: TextStyle(color: Color(0xFF00529C))),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildUploadedCard(MemberModel member, int index) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text('$index',
                style: const TextStyle(
                    color: Color(0xFF00529C), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: member.ktpUrl != null
                ? Image.network(
                    member.ktpUrl!,
                    width: 60,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        width: 60,
                        height: 40,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported, size: 20)),
                  )
                : Container(
                    width: 60,
                    height: 40,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image, color: Colors.grey)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.nik,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  member.phone ?? '-',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Di-upload',
              style: TextStyle(
                  color: Colors.green,
                  fontSize: 10,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadConfirmation(BuildContext context, int count) {
    // Capture the bloc from the parent context to use inside the bottom sheet
    final memberBloc = context.read<MemberBloc>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Upload Semua Data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Illustration placeholder
              const Icon(Icons.cloud_upload_outlined,
                  size: 64, color: Color(0xFF00529C)),
              const SizedBox(height: 16),
              const Text(
                'Apakah kamu yakin ingin upload semua data?\nPastikan kamu sudah mengisi semua data yang diperlukan dengan benar, ya!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    memberBloc.add(SyncMembers());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00529C),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Ya, Upload Semua ($count)'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF00529C),
                    side: const BorderSide(color: Color(0xFF00529C)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
