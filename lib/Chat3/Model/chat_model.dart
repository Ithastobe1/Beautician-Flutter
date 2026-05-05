// chat_model.dart
class ChatModel {
  String? status;
  Chat? chat;

  ChatModel({this.status, this.chat});

  ChatModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    chat = json['chat'] != null ? new Chat.fromJson(json['chat']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.chat != null) {
      data['chat'] = this.chat!.toJson();
    }
    return data;
  }
}

class Chat {
  int? recpId;
  String? recpName;
  int? senderId;
  String? senderName;
  String? bookingId;
  String? date;
  String? message;
  String? updatedAt;
  String? createdAt;
  int? id;

  Chat(
      {this.recpId,
      this.recpName,
      this.senderId,
      this.senderName,
      this.bookingId,
      this.date,
      this.message,
      this.updatedAt,
      this.createdAt,
      this.id});

  Chat.fromJson(Map<String, dynamic> json) {
    recpId = json['recp_id'];
    recpName = json['recp_name'];
    senderId = json['sender_id'];
    senderName = json['sender_name'];
    bookingId = json['booking_id'];
    date = json['date'];
    message = json['message'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['recp_id'] = this.recpId;
    data['recp_name'] = this.recpName;
    data['sender_id'] = this.senderId;
    data['sender_name'] = this.senderName;
    data['booking_id'] = this.bookingId;
    data['date'] = this.date;
    data['message'] = this.message;
    data['updated_at'] = this.updatedAt;
    data['created_at'] = this.createdAt;
    data['id'] = this.id;
    return data;
  }
}

class Class {
  String? status;
  List<Chat>? chat;
  List<AdminBeautician>? adminBeautician;
  Receiver? receiver;

  Class({this.status, this.chat, this.adminBeautician, this.receiver});

  Class.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['chat'] != null) {
      chat = <Chat>[];
      json['chat'].forEach((v) {
        chat!.add(new Chat.fromJson(v));
      });
    }
    if (json['admin_beautician'] != null) {
      adminBeautician = <AdminBeautician>[];
      json['admin_beautician'].forEach((v) {
        adminBeautician!.add(new AdminBeautician.fromJson(v));
      });
    }
    receiver = json['receiver'] != null
        ? new Receiver.fromJson(json['receiver'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.chat != null) {
      data['chat'] = this.chat!.map((v) => v.toJson()).toList();
    }
    if (this.adminBeautician != null) {
      data['admin_beautician'] =
          this.adminBeautician!.map((v) => v.toJson()).toList();
    }
    if (this.receiver != null) {
      data['receiver'] = this.receiver!.toJson();
    }
    return data;
  }
}

// class Chat {
//   int? id;
//   int? recpId;
//   String? recpName;
//   int? senderId;
//   String? senderName;
//   Null? bookingId;
//   String? date;
//   String? message;
//   int? isView;
//   String? createdAt;
//   String? updatedAt;
//
//   Chat(
//       {this.id,
//       this.recpId,
//       this.recpName,
//       this.senderId,
//       this.senderName,
//       this.bookingId,
//       this.date,
//       this.message,
//       this.isView,
//       this.createdAt,
//       this.updatedAt});
//
//   Chat.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     recpId = json['recp_id'];
//     recpName = json['recp_name'];
//     senderId = json['sender_id'];
//     senderName = json['sender_name'];
//     bookingId = json['booking_id'];
//     date = json['date'];
//     message = json['message'];
//     isView = json['is_view'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['recp_id'] = this.recpId;
//     data['recp_name'] = this.recpName;
//     data['sender_id'] = this.senderId;
//     data['sender_name'] = this.senderName;
//     data['booking_id'] = this.bookingId;
//     data['date'] = this.date;
//     data['message'] = this.message;
//     data['is_view'] = this.isView;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     return data;
//   }
// }

class AdminBeautician {
  int? id;
  int? recpId;
  String? recpName;
  int? senderId;
  String? senderName;
  String? bookingId;
  String? date;
  String? message;
  int? isView;
  String? createdAt;
  String? updatedAt;

  AdminBeautician(
      {this.id,
      this.recpId,
      this.recpName,
      this.senderId,
      this.senderName,
      this.bookingId,
      this.date,
      this.message,
      this.isView,
      this.createdAt,
      this.updatedAt});

  AdminBeautician.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    recpId = json['recp_id'];
    recpName = json['recp_name'];
    senderId = json['sender_id'];
    senderName = json['sender_name'];
    bookingId = json['booking_id'];
    date = json['date'];
    message = json['message'];
    isView = json['is_view'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['recp_id'] = this.recpId;
    data['recp_name'] = this.recpName;
    data['sender_id'] = this.senderId;
    data['sender_name'] = this.senderName;
    data['booking_id'] = this.bookingId;
    data['date'] = this.date;
    data['message'] = this.message;
    data['is_view'] = this.isView;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Receiver {
  int? id;
  Null? groupId;
  Null? refcode;
  Null? wallet;
  Null? parentId;
  String? name;
  String? email;
  String? address;
  String? detailedAddress;
  int? latitude;
  int? longitude;
  String? mobile;
  Null? venderLoctionId;
  String? callingCode;
  int? mobileVerified;
  Null? image;
  String? apiToken;
  String? deviceToken;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;
  String? userImageUrl;
  String? mobileWithCode;
  String? formattedMobile;

  Receiver(
      {this.id,
      this.groupId,
      this.refcode,
      this.wallet,
      this.parentId,
      this.name,
      this.email,
      this.address,
      this.detailedAddress,
      this.latitude,
      this.longitude,
      this.mobile,
      this.venderLoctionId,
      this.callingCode,
      this.mobileVerified,
      this.image,
      this.apiToken,
      this.deviceToken,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.userImageUrl,
      this.mobileWithCode,
      this.formattedMobile});

  Receiver.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    groupId = json['group_id'];
    refcode = json['refcode'];
    wallet = json['wallet'];
    parentId = json['parent_id'];
    name = json['name'];
    email = json['email'];
    address = json['address'];
    detailedAddress = json['detailed_address'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    mobile = json['mobile'];
    venderLoctionId = json['vender_loction_id'];
    callingCode = json['calling_code'];
    mobileVerified = json['mobile_verified'];
    image = json['image'];
    apiToken = json['api_token'];
    deviceToken = json['device_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    userImageUrl = json['user_image_url'];
    mobileWithCode = json['mobile_with_code'];
    formattedMobile = json['formatted_mobile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['group_id'] = this.groupId;
    data['refcode'] = this.refcode;
    data['wallet'] = this.wallet;
    data['parent_id'] = this.parentId;
    data['name'] = this.name;
    data['email'] = this.email;
    data['address'] = this.address;
    data['detailed_address'] = this.detailedAddress;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['mobile'] = this.mobile;
    data['vender_loction_id'] = this.venderLoctionId;
    data['calling_code'] = this.callingCode;
    data['mobile_verified'] = this.mobileVerified;
    data['image'] = this.image;
    data['api_token'] = this.apiToken;
    data['device_token'] = this.deviceToken;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['user_image_url'] = this.userImageUrl;
    data['mobile_with_code'] = this.mobileWithCode;
    data['formatted_mobile'] = this.formattedMobile;
    return data;
  }
}
