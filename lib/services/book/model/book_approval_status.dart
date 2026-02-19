enum BookApprovalStatus {
  pending('pending', 'Pending Review'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected');

  final String value;
  final String displayName;

  const BookApprovalStatus(this.value, this.displayName);

  static BookApprovalStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return BookApprovalStatus.pending;
      case 'approved':
        return BookApprovalStatus.approved;
      case 'rejected':
        return BookApprovalStatus.rejected;
      default:
        return BookApprovalStatus.pending;
    }
  }

  bool get isPending => this == BookApprovalStatus.pending;
  bool get isApproved => this == BookApprovalStatus.approved;
  bool get isRejected => this == BookApprovalStatus.rejected;
}
