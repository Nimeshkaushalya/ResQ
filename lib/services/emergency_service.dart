import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static DateTime? _lastSosAt;
  static String? _lastSosOrderId;


  // Generate a random order ID (e.g., RESQ-938472)
  String _generateOrderId() {
    final random = Random();
    final number = random.nextInt(900000) + 100000; // 6 digit number
    return 'RESQ-$number';
  }

  // Submit Emergency Report
  Future<Map<String, dynamic>> submitEmergencyReport({
    required String emergencyType,
    required String description,
    required double latitude,
    required double longitude,
    required String address,
    required List<String> mediaUrls,
    String? preferredResponderId,
    String? aiAnalysis,
    int requiredProfessionals = 1,
    int requiredBystanders = 0,
    List<String> requestedCategories = const [],
    bool alertBystanders = false,
  }) async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        return {'success': false, 'message': 'User not authenticated.'};
      }

      // Prevent duplicate SOS submissions within a 30-second window.
      if (emergencyType == 'SOS' &&
          _lastSosAt != null &&
          DateTime.now().difference(_lastSosAt!) < const Duration(seconds: 30)) {
        return {
          'success': true,
          'message': 'SOS already transmitted ($_lastSosOrderId). Searching for responders...',
          'orderId': _lastSosOrderId,
        };
      }


      // Fetch user details from Firestore (with cache fallback so offline SOS never hangs)
      Map<String, dynamic>? data;
      try {
        final userDoc = await _firestore
            .collection('users')
            .doc(currentUser.uid)
            .get(const GetOptions(source: Source.serverAndCache))
            .timeout(const Duration(seconds: 4));
        data = userDoc.data();
      } catch (_) {
        try {
          final cachedDoc = await _firestore
              .collection('users')
              .doc(currentUser.uid)
              .get(const GetOptions(source: Source.cache));
          data = cachedDoc.data();
        } catch (_) {}
      }

      String userName = data?['username']?.toString() ?? currentUser.displayName ?? 'Unknown User';
      String userPhone = data?['phoneNumber']?.toString() ?? 'Not provided';

      final String orderId = _generateOrderId();


      // Helper: Function to trigger SMS to the first emergency contact
      Future<void> triggerFallbackSMS() async {
        try {
          List<dynamic> contacts = data?['emergencyContacts'] ?? [];
          if (contacts.isNotEmpty) {
            final firstContact = contacts.first;
            final phone = firstContact['phone']?.toString();
            if (phone != null && phone.isNotEmpty) {
              await _sendEmergencySMS(phone, userName, address, latitude, longitude);
            }
          }
        } catch (e) {
          print("Error in SMS fallback: $e");
        }
      }


      // Create Document in Firestore; timeout ensures offline SOS triggers SMS fallback
      // instead of hanging indefinitely on Firestore offline persistence.
      final idempotencyBucket = DateTime.now().millisecondsSinceEpoch ~/ 30000;
      final idempotencyKey = '${currentUser.uid}_${emergencyType}_$idempotencyBucket';

      try {
        await _firestore.collection('emergencies').doc(idempotencyKey).set({
          'orderId': orderId,
          'idempotencyKey': idempotencyKey,
          'userId': currentUser.uid,
          'userName': userName,
          'userPhone': userPhone,
          'emergencyType': emergencyType,
          'description': description,
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
          'mediaUrls': mediaUrls,
          'preferredResponderId': preferredResponderId,
          'aiAnalysis': aiAnalysis,
          'requiredProfessionals': requiredProfessionals,
          'acceptedProfessionalIds': <String>[],
          'acceptedProfessionalCount': 0,
          'requiredBystanders': alertBystanders ? (requiredBystanders > 0 ? requiredBystanders : 5) : 0,
          'acceptedBystanderIds': <String>[],
          'acceptedBystanderCount': 0,
          'requestedCategories': requestedCategories,
          'alertBystanders': alertBystanders,
          'dispatchStatus': 'recruiting',
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 6));

        if (emergencyType == 'SOS') {
          _lastSosAt = DateTime.now();
          _lastSosOrderId = orderId;
          Future.delayed(const Duration(milliseconds: 500), () => triggerFallbackSMS());
        }

        return {
          'success': true,
          'message': '🚨 SIGNAL RECEIVED BY RESQ! Searching for nearby responders...',
          'orderId': orderId
        };
      } on TimeoutException {
        if (emergencyType == 'SOS') {
          await triggerFallbackSMS();
        }
        return {
          'success': false,
          'message': 'Weak/No internet! SOS queued for sync and SMS fallback triggered.',
          'orderId': orderId,
        };
      } catch (e) {
        // FAIL CASE (e.g. No Internet)
        if (emergencyType == 'SOS') {
          await triggerFallbackSMS(); // Try SMS even if firestore fails
        }
        
        print('Error submitting emergency report: $e');
        String errorMsg = e.toString();
        if (errorMsg.contains('unavailable') || errorMsg.contains('host')) {
          errorMsg = "No Internet! Signal could not reach responders, but SOS SMS was attempted to your emergency contact.";
        }
        return {'success': false, 'message': errorMsg};
      }
    } catch (e) {
       return {'success': false, 'message': e.toString()};
    }
  }

  // Get My Reports
  Stream<QuerySnapshot> getMyReports() {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('emergencies')
        .where('userId', isEqualTo: currentUser.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Cancel an emergency report
  Future<void> cancelEmergency(String emergencyId) async {
    try {
      await _firestore.collection('emergencies').doc(emergencyId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error cancelling emergency: $e');
      rethrow;
    }
  }

  // Rate the responder (atomic transaction prevents duplicate ratings)
  Future<void> rateResponder({
    required String emergencyId,
    required double rating,
    required String comment,
  }) async {
    try {
      final docRef = _firestore.collection('emergencies').doc(emergencyId);

      await _firestore.runTransaction((transaction) async {
        final emergencyDoc = await transaction.get(docRef);
        if (!emergencyDoc.exists) {
          throw Exception('Emergency not found.');
        }
        final emergencyData = emergencyDoc.data()!;
        if (emergencyData['rating'] != null) {
          throw Exception('This emergency has already been rated.');
        }

        final responderId = emergencyData['responderId'];
        if (responderId != null) {
          final responderRef = _firestore.collection('users').doc(responderId);
          final responderDoc = await transaction.get(responderRef);
          if (responderDoc.exists) {
            final data = responderDoc.data()!;
            final double currentRating = (data['rating'] ?? 0.0).toDouble();
            final int totalRatings = data['totalRatings'] ?? 0;

            final int newTotalRatings = totalRatings + 1;
            final double newAverageRating =
                ((currentRating * totalRatings) + rating) / newTotalRatings;

            transaction.update(responderRef, {
              'rating': newAverageRating,
              'totalRatings': newTotalRatings,
            });
          }
        }

        transaction.update(docRef, {
          'rating': rating,
          'ratingComment': comment,
          'ratedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error rating responder: $e');
      rethrow;
    }
  }

  Future<void> _sendEmergencySMS(String phoneNumber, String userName, String address, double lat, double lng) async {
    final String locationInfo = address == "Unknown Location" 
        ? "Lat: $lat, Lng: $lng" 
        : "$address (Lat: $lat, Lng: $lng)";
        
    final String message = "EMERGENCY! $userName has triggered an SOS from ResQ App. Location: $locationInfo. Please check on them immediately!";
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      queryParameters: <String, String>{
        'body': message,
      },
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      }
    } catch (e) {
      print("Could not launch SMS: $e");
    }
  }
}
