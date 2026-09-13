class AdminStatsModel {
  final int totalUsers;
  final int totalDonors;
  final int totalBeneficiaries;
  final int totalCharities;
  final int totalDonations;
  final int availableDonations;
  final int completedDonations;
  final int totalRequests;
  final int completedRequests;

  AdminStatsModel({
    this.totalUsers = 0,
    this.totalDonors = 0,
    this.totalBeneficiaries = 0,
    this.totalCharities = 0,
    this.totalDonations = 0,
    this.availableDonations = 0,
    this.completedDonations = 0,
    this.totalRequests = 0,
    this.completedRequests = 0,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    return AdminStatsModel(
      totalUsers: json['totalUsers'] ?? 0,
      totalDonors: json['totalDonors'] ?? 0,
      totalBeneficiaries: json['totalBeneficiaries'] ?? 0,
      totalCharities: json['totalCharities'] ?? 0,
      totalDonations: json['totalDonations'] ?? 0,
      availableDonations: json['availableDonations'] ?? 0,
      completedDonations: json['completedDonations'] ?? 0,
      totalRequests: json['totalRequests'] ?? 0,
      completedRequests: json['completedRequests'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUsers': totalUsers,
      'totalDonors': totalDonors,
      'totalBeneficiaries': totalBeneficiaries,
      'totalCharities': totalCharities,
      'totalDonations': totalDonations,
      'availableDonations': availableDonations,
      'completedDonations': completedDonations,
      'totalRequests': totalRequests,
      'completedRequests': completedRequests,
    };
  }
}
