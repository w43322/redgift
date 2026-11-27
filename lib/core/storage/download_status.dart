enum DownloadRecordStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  canceled;

  static DownloadRecordStatus fromValue(String value) {
    return DownloadRecordStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => DownloadRecordStatus.queued,
    );
  }

  bool get isBlockingDuplicate =>
      this == DownloadRecordStatus.queued ||
      this == DownloadRecordStatus.downloading ||
      this == DownloadRecordStatus.paused ||
      this == DownloadRecordStatus.completed;

  bool get isActive =>
      this == DownloadRecordStatus.queued ||
      this == DownloadRecordStatus.downloading;
}
