import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class RaidService {
  final FirebaseFirestore firestore;

  RaidService({required this.firestore});

  bool _isProcessing = false;
  final List<Completer<void>> _queue = <Completer<void>>[];

  Future<void> _acquireLock() async {
    if (!_isProcessing) {
      _isProcessing = true;
      return;
    }
    final Completer<void> completer = Completer<void>();
    _queue.add(completer);
    await completer.future;
  }

  void _releaseLock() {
    if (_queue.isNotEmpty) {
      final Completer<void> next = _queue.removeAt(0);
      next.complete();
    } else {
      _isProcessing = false;
    }
  }

  Future<bool> joinRaid({required String userId}) async {
    await _acquireLock();
    try {
      final DocumentReference<Map<String, dynamic>> docRef = firestore.collection('events').doc('dragon_raid');

      final bool success = await firestore.runTransaction<bool>((Transaction transaction) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction.get(docRef);
        if (!snapshot.exists) {
          throw Exception("Event does not exist");
        }

        final Map<String, dynamic>? data = snapshot.data();
        final int currentSlots = (data?['slots_filled'] as num?)?.toInt() ?? 0;
        final int maxSlots = (data?['max_slots'] as num?)?.toInt() ?? 15;

        if (currentSlots >= maxSlots) {
          return false;
        }

        transaction.update(docRef, <String, dynamic>{
          'slots_filled': currentSlots + 1,
        });
        return true;
      });

      return success;
    } catch (e) {
      return false;
    } finally {
      _releaseLock();
    }
  }
}
