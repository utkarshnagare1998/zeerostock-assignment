class AssignmentSubmission {
  String? assignmentSubmissionId;
  String? status;
  String? submittedAt;
  dynamic score;
  dynamic feedback;

  AssignmentSubmission({
    this.assignmentSubmissionId,
    this.status,
    this.submittedAt,
    this.score,
    this.feedback,
  });

  AssignmentSubmission.fromJson(Map<String, dynamic> json) {
    assignmentSubmissionId = json['assignment_submission_id'];
    status = json['status'];
    submittedAt = json['submitted_at'];
    score = json['score'];
    feedback = json['feedback'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['assignment_submission_id'] = assignmentSubmissionId;
    data['status'] = status;
    data['submitted_at'] = submittedAt;
    data['score'] = score;
    data['feedback'] = feedback;
    return data;
  }
}
