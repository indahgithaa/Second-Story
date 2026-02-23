import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/report_model.dart';
import 'report_data_source.dart';

class ReportRepository {
  final ReportDataSource _dataSource;

  ReportRepository(this._dataSource);

  Future<Either<ErrorResponse, ReportModel>> createReport({
    required ReportType type,
    required String description,
    List<String> attachmentUrls = const [],
    ReportBookInfo? bookInfo,
    String? category,
    String? topic,
    String? title,
    required String reporterName,
  }) {
    return _dataSource.createReport(
      type: type,
      description: description,
      attachmentUrls: attachmentUrls,
      bookInfo: bookInfo,
      category: category,
      topic: topic,
      title: title,
      reporterName: reporterName,
    );
  }

  Future<Either<ErrorResponse, List<ReportModel>>> getMyReports({
    ReportStatus? status,
  }) {
    return _dataSource.getMyReports(status: status);
  }

  Future<Either<ErrorResponse, List<ReportModel>>> getAllReports({
    ReportStatus? status,
  }) {
    return _dataSource.getAllReports(status: status);
  }

  Future<Either<ErrorResponse, ReportModel>> getReportById(String reportId) {
    return _dataSource.getReportById(reportId);
  }

  Future<Either<ErrorResponse, ReportReply>> addReply({
    required String reportId,
    required String message,
    required String senderName,
    required String senderRole,
    List<String> attachmentUrls = const [],
  }) {
    return _dataSource.addReply(
      reportId: reportId,
      message: message,
      senderName: senderName,
      senderRole: senderRole,
      attachmentUrls: attachmentUrls,
    );
  }

  Future<Either<ErrorResponse, bool>> updateReportStatus({
    required String reportId,
    required ReportStatus newStatus,
  }) {
    return _dataSource.updateReportStatus(
      reportId: reportId,
      newStatus: newStatus,
    );
  }

  Future<Either<ErrorResponse, bool>> deleteReport(String reportId) {
    return _dataSource.deleteReport(reportId);
  }

  Future<Either<ErrorResponse, bool>> markAsRead(String reportId) {
    return _dataSource.markAsRead(reportId);
  }
}
