/// State of the approval of a new registration.
class ClientApproval {
  /// Whether the server still knows the registration.
  final bool isRegistered;

  /// Whether an admin approved the registration. Older servers know no
  /// approval, so every registration is approved.
  final bool isApproved;

  /// Code the admin compares or enters, or null if none is used.
  final String? code;

  /// Initializes the state.
  const ClientApproval({
    required this.isRegistered,
    required this.isApproved,
    this.code,
  });

  /// Reads the state from the [json] answer of the server.
  factory ClientApproval.fromJson(Map<String, dynamic> json) => ClientApproval(
    isRegistered: json['registered'] == true,
    isApproved: json['approved'] != false,
    code: json['confirmationCode'] as String?,
  );
}
