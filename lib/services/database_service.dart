import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fully_chat_app/Models/chat.dart';
import 'package:fully_chat_app/Models/message.dart';
import 'package:fully_chat_app/Models/user_profile.dart';
import 'package:fully_chat_app/services/auth_services.dart';
import 'package:fully_chat_app/utils.dart';
import 'package:get_it/get_it.dart';

class DatabaseService {
  final GetIt _getIt = GetIt.instance;
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  late AuthServices _authServices;

  CollectionReference? _userCollection;
  CollectionReference? _chatsCollection;

  DatabaseService() {
    _authServices = _getIt.get<AuthServices>();
    _setupCollectionReference();
  }

  void _setupCollectionReference() {
    _userCollection = _firebaseFirestore
        .collection('user')
        .withConverter<UserProfile>(
          fromFirestore: (snapshot, _) =>
              UserProfile.fromJson(snapshot.data()!),
          toFirestore: (userProfile, _) => userProfile.toJson(),
        );

    _chatsCollection = _firebaseFirestore
        .collection('chats')
        .withConverter<Chat>(
          fromFirestore: (snapshot, _) => Chat.fromJson(snapshot.data()!),
          toFirestore: (chat, _) => chat.toJson(),
        );
  }

  Future<void> createUserProfile({required UserProfile userProfile}) async {
    await _userCollection?.doc(userProfile.uid).set(userProfile);
  }

  Stream<QuerySnapshot<UserProfile>> getUserProfiles() {
    return _userCollection
            ?.where("uid", isNotEqualTo: _authServices.user!.uid)
            .snapshots()
        as Stream<QuerySnapshot<UserProfile>>;
  }

  Future<bool> checkChatExists(String uid1, String uid2) async {
    String chatID = generateChatID(uid1: uid1, uid2: uid2);
    final result = await _chatsCollection?.doc(chatID).get();
    if (result != null) {
      return result.exists;
    }
    return false;
  }

  Future<void> createNewChat(String uid1, String uid2) async {
    String chatID = generateChatID(uid1: uid1, uid2: uid2);
    final docRef = _chatsCollection!.doc(chatID);
    final chat = Chat(id: chatID, participants: [uid1, uid2], messages: []);
    await docRef.set(chat);
  }

  Future<void> sendChatMessage(
    String uid1,
    String uid2,
    Message message,
  ) async {
    String chatID = generateChatID(uid1: uid1, uid2: uid2);
    final docRef = _chatsCollection!.doc(chatID);
    await docRef.update({
      "messages": FieldValue.arrayUnion([message.toJson()]),
    });
  }

 Stream<DocumentSnapshot<Map<String, dynamic>>> getChatData(
    String uid1, String uid2) {
  String chatID = generateChatID(uid1: uid1, uid2: uid2);
  return _firebaseFirestore.collection('chats').doc(chatID).snapshots();
}


  Future<void> deleteChat(String uid1, String uid2) async {
    String chatID = generateChatID(uid1: uid1, uid2: uid2);
    await _chatsCollection?.doc(chatID).delete();
  }
}
