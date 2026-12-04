import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import '../models/models.dart';
import 'health_repository.dart';

class ChatRepository {
  ChatRepository(this._c);
  final SupabaseClient _c;

  static const _kLocalMessagesKey = 'pediacare_local_chat_messages_v1';
  static final _uuidRe = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final _bus = StreamController<String>.broadcast();

  bool _canUseRemote(ChatKey key) =>
      _c.auth.currentUser != null &&
      _uuidRe.hasMatch(key.clinicId) &&
      _uuidRe.hasMatch(key.childId);

  Future<List<Map<String, dynamic>>> _loadAllLocalMaps() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kLocalMessagesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAllLocalMaps(List<Map<String, dynamic>> all) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocalMessagesKey, jsonEncode(all));
  }

  Future<List<Message>> _localForKey(ChatKey key) async {
    final all = await _loadAllLocalMaps();
    final filtered = all
        .where((r) => r['child_id'] == key.childId && r['clinic_id'] == key.clinicId)
        .map(Message.fromJson)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return filtered;
  }

  Stream<List<Message>> messages(ChatKey key) {
    if (_canUseRemote(key)) {
      return _c
          .from('messages')
          .stream(primaryKey: ['id'])
          .eq('child_id', key.childId)
          .order('created_at', ascending: true)
          .asyncMap((rows) async {
            final remote = rows
                .where((r) => r['clinic_id'] == key.clinicId)
                .map(Message.fromJson)
                .toList();
            if (remote.isNotEmpty) return remote;
            return _localForKey(key);
          });
    }

    late final StreamController<List<Message>> ctrl;
    StreamSubscription<String>? sub;

    Future<void> emit() async {
      if (ctrl.isClosed) return;
      ctrl.add(await _localForKey(key));
    }

    ctrl = StreamController<List<Message>>(
      onListen: () {
        emit();
        sub = _bus.stream.listen((_) => emit());
      },
      onCancel: () {
        sub?.cancel();
      },
    );
    return ctrl.stream;
  }

  Future<void> send({
    required ChatKey key,
    required String senderRole,
    String? body,
    String? attachmentPath,
  }) async {
    if (_canUseRemote(key)) {
      try {
        await _c.from('messages').insert({
          'clinic_id': key.clinicId,
          'child_id': key.childId,
          'sender_role': senderRole,
          'body': body,
          'attachment_path': attachmentPath,
        });
        return;
      } catch (_) {
        // Fall back to local persistence if RLS/network blocks insert.
      }
    }

    final all = await _loadAllLocalMaps();
    all.add({
      'id': 'local_msg_${DateTime.now().microsecondsSinceEpoch}',
      'clinic_id': key.clinicId,
      'child_id': key.childId,
      'sender_id': _c.auth.currentUser?.id ?? 'local_$senderRole',
      'sender_role': senderRole,
      'body': body,
      'attachment_path': attachmentPath,
      'read_at': null,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    await _saveAllLocalMaps(all);
    _bus.add('${key.clinicId}:${key.childId}');
  }

  Future<String> uploadAttachment({
    required String childId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final path = '$childId/chat/${DateTime.now().millisecondsSinceEpoch}_${safeName(fileName)}';
    await _c.storage
        .from(AppConfig.storageBucket)
        .uploadBinary(path, bytes, fileOptions: FileOptions(contentType: mimeOf(fileName)));
    return path;
  }

  /// Marks messages sent by the *other* party as read.
  Future<void> markRead(ChatKey key, String myRole) async {
    if (_canUseRemote(key)) {
      try {
        await _c
            .from('messages')
            .update({'read_at': DateTime.now().toUtc().toIso8601String()})
            .eq('child_id', key.childId)
            .eq('clinic_id', key.clinicId)
            .neq('sender_role', myRole)
            .isFilter('read_at', null);
      } catch (_) {}
    }

    final all = await _loadAllLocalMaps();
    var changed = false;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    for (final m in all) {
      if (m['child_id'] == key.childId &&
          m['clinic_id'] == key.clinicId &&
          m['sender_role'] != myRole &&
          m['read_at'] == null) {
        m['read_at'] = nowIso;
        changed = true;
      }
    }
    if (changed) {
      await _saveAllLocalMaps(all);
      _bus.add('${key.clinicId}:${key.childId}');
    }
  }

  Future<int> unreadFromDoctor(String childId) async {
    var remoteCount = 0;
    if (_c.auth.currentUser != null && _uuidRe.hasMatch(childId)) {
      try {
        final rows = await _c
            .from('messages')
            .select('id')
            .eq('child_id', childId)
            .eq('sender_role', 'doctor')
            .isFilter('read_at', null);
        remoteCount = rows.length;
      } catch (_) {}
    }
    final all = await _loadAllLocalMaps();
    final localCount = all
        .where((m) =>
            m['child_id'] == childId &&
            m['sender_role'] == 'doctor' &&
            m['read_at'] == null)
        .length;
    return remoteCount + localCount;
  }

  Future<List<ChatThread>> localThreads({
    required String clinicId,
    required List<Child> knownChildren,
    required List<DoctorPatient> docPatients,
  }) async {
    final all = await _loadAllLocalMaps();
    final byChild = <String, List<Message>>{};
    for (final row in all) {
      if (row['clinic_id'] == clinicId) {
        final childId = row['child_id'] as String?;
        if (childId != null) {
          (byChild[childId] ??= []).add(Message.fromJson(row));
        }
      }
    }

    final nameById = <String, String>{
      for (final c in knownChildren) c.id: c.name,
      for (final p in docPatients) p.id: p.name,
    };

    final threads = <ChatThread>[];
    for (final entry in byChild.entries) {
      final msgs = entry.value..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final last = msgs.last;
      final unread =
          msgs.where((m) => m.senderRole == 'parent' && m.readAt == null).length;
      threads.add(ChatThread(
        childId: entry.key,
        childName: nameById[entry.key] ?? 'Patient',
        lastBody: last.body ?? (last.attachmentPath != null ? 'Attachment' : ''),
        lastAt: last.createdAt,
        unread: unread,
      ));
    }
    threads.sort((a, b) => b.lastAt.compareTo(a.lastAt));
    return threads;
  }
}
