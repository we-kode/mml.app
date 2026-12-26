/// Marks the label of a required field.
extension RequiredLabel on String {
  /// The label with the mark of a required field.
  String get required => '$this *';
}
