class ParentalConsentSummary {
  const ParentalConsentSummary({
    required this.id,
    required this.parentName,
    required this.parentEmail,
    required this.status,
    this.grantedAt,
    this.expiresAt,
  });

  factory ParentalConsentSummary.fromJson(Map<String, dynamic> json) {
    return ParentalConsentSummary(
      id: json['id']?.toString() ?? '',
      parentName: json['parent_name']?.toString() ?? '',
      parentEmail: json['parent_email']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      grantedAt: json['granted_at']?.toString(),
      expiresAt: json['expires_at']?.toString(),
    );
  }

  final String id;
  final String parentName;
  final String parentEmail;
  final String status;
  final String? grantedAt;
  final String? expiresAt;
}

class ContactRequestModel {
  const ContactRequestModel({
    required this.id,
    required this.schoolId,
    required this.schoolName,
    this.programId,
    this.programTitle,
    this.motivationMessage = '',
    required this.status,
    this.parentalConsent,
    this.studentConfirmedEnrollmentAt,
    this.schoolConfirmedEnrollmentAt,
    this.isDoubleConfirmedEnrolled = false,
    this.createdAt = '',
  });

  factory ContactRequestModel.fromJson(Map<String, dynamic> json) {
    final consentRaw = json['parental_consent'];
    return ContactRequestModel(
      id: json['id']?.toString() ?? '',
      schoolId: json['school']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? 'Établissement',
      programId: json['program']?.toString(),
      programTitle: json['program_title']?.toString(),
      motivationMessage: json['motivation_message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      parentalConsent: consentRaw is Map<String, dynamic>
          ? ParentalConsentSummary.fromJson(consentRaw)
          : null,
      studentConfirmedEnrollmentAt:
          json['student_confirmed_enrollment_at']?.toString(),
      schoolConfirmedEnrollmentAt:
          json['school_confirmed_enrollment_at']?.toString(),
      isDoubleConfirmedEnrolled: json['is_double_confirmed_enrolled'] == true,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  final String id;
  final String schoolId;
  final String schoolName;
  final String? programId;
  final String? programTitle;
  final String motivationMessage;
  final String status;
  final ParentalConsentSummary? parentalConsent;
  final String? studentConfirmedEnrollmentAt;
  final String? schoolConfirmedEnrollmentAt;
  final bool isDoubleConfirmedEnrolled;
  final String createdAt;
}

class GuideResourceModel {
  const GuideResourceModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.category,
    required this.summary,
    required this.contentMarkdown,
    this.updatedAt = '',
  });

  factory GuideResourceModel.fromJson(Map<String, dynamic> json) {
    return GuideResourceModel(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      contentMarkdown: json['content_markdown']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  final String id;
  final String slug;
  final String title;
  final String category;
  final String summary;
  final String contentMarkdown;
  final String updatedAt;
}
