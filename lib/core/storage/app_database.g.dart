// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DownloadRecordsTable extends DownloadRecords
    with TableInfo<$DownloadRecordsTable, DownloadRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mp4UrlMeta = const VerificationMeta('mp4Url');
  @override
  late final GeneratedColumn<String> mp4Url = GeneratedColumn<String>(
    'mp4_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posterUrlMeta = const VerificationMeta(
    'posterUrl',
  );
  @override
  late final GeneratedColumn<String> posterUrl = GeneratedColumn<String>(
    'poster_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refererMeta = const VerificationMeta(
    'referer',
  );
  @override
  late final GeneratedColumn<String> referer = GeneratedColumn<String>(
    'referer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAgentMeta = const VerificationMeta(
    'userAgent',
  );
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
    'user_agent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cookieMeta = const VerificationMeta('cookie');
  @override
  late final GeneratedColumn<String> cookie = GeneratedColumn<String>(
    'cookie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directoryMeta = const VerificationMeta(
    'directory',
  );
  @override
  late final GeneratedColumn<String> directory = GeneratedColumn<String>(
    'directory',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(DownloadRecordStatus.queued.name),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('video'),
  );
  static const VerificationMeta _watchUrlMeta = const VerificationMeta(
    'watchUrl',
  );
  @override
  late final GeneratedColumn<String> watchUrl = GeneratedColumn<String>(
    'watch_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<double> duration = GeneratedColumn<double>(
    'duration',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasAudioMeta = const VerificationMeta(
    'hasAudio',
  );
  @override
  late final GeneratedColumn<bool> hasAudio = GeneratedColumn<bool>(
    'has_audio',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_audio" IN (0, 1))',
    ),
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creatorUsernameMeta = const VerificationMeta(
    'creatorUsername',
  );
  @override
  late final GeneratedColumn<String> creatorUsername = GeneratedColumn<String>(
    'creator_username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creatorDisplayNameMeta =
      const VerificationMeta('creatorDisplayName');
  @override
  late final GeneratedColumn<String> creatorDisplayName =
      GeneratedColumn<String>(
        'creator_display_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _creatorProfileUrlMeta = const VerificationMeta(
    'creatorProfileUrl',
  );
  @override
  late final GeneratedColumn<String> creatorProfileUrl =
      GeneratedColumn<String>(
        'creator_profile_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _creatorAvatarUrlMeta = const VerificationMeta(
    'creatorAvatarUrl',
  );
  @override
  late final GeneratedColumn<String> creatorAvatarUrl = GeneratedColumn<String>(
    'creator_avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creatorVerifiedMeta = const VerificationMeta(
    'creatorVerified',
  );
  @override
  late final GeneratedColumn<bool> creatorVerified = GeneratedColumn<bool>(
    'creator_verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("creator_verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nichesJsonMeta = const VerificationMeta(
    'nichesJson',
  );
  @override
  late final GeneratedColumn<String> nichesJson = GeneratedColumn<String>(
    'niches_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _viewsMeta = const VerificationMeta('views');
  @override
  late final GeneratedColumn<int> views = GeneratedColumn<int>(
    'views',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _likesMeta = const VerificationMeta('likes');
  @override
  late final GeneratedColumn<int> likes = GeneratedColumn<int>(
    'likes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRemoteDeletedMeta = const VerificationMeta(
    'isRemoteDeleted',
  );
  @override
  late final GeneratedColumn<bool> isRemoteDeleted = GeneratedColumn<bool>(
    'is_remote_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_remote_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metadataUpdatedAtMeta = const VerificationMeta(
    'metadataUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> metadataUpdatedAt =
      GeneratedColumn<DateTime>(
        'metadata_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _rawMetadataJsonMeta = const VerificationMeta(
    'rawMetadataJson',
  );
  @override
  late final GeneratedColumn<String> rawMetadataJson = GeneratedColumn<String>(
    'raw_metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    videoId,
    taskId,
    mp4Url,
    posterUrl,
    title,
    referer,
    userAgent,
    cookie,
    fileName,
    directory,
    localFilePath,
    status,
    progress,
    errorMessage,
    createdAt,
    updatedAt,
    mediaType,
    watchUrl,
    width,
    height,
    duration,
    hasAudio,
    publishedAt,
    creatorUsername,
    creatorDisplayName,
    creatorProfileUrl,
    creatorAvatarUrl,
    creatorVerified,
    description,
    tagsJson,
    nichesJson,
    views,
    likes,
    fileSizeBytes,
    isRemoteDeleted,
    metadataUpdatedAt,
    rawMetadataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('mp4_url')) {
      context.handle(
        _mp4UrlMeta,
        mp4Url.isAcceptableOrUnknown(data['mp4_url']!, _mp4UrlMeta),
      );
    } else if (isInserting) {
      context.missing(_mp4UrlMeta);
    }
    if (data.containsKey('poster_url')) {
      context.handle(
        _posterUrlMeta,
        posterUrl.isAcceptableOrUnknown(data['poster_url']!, _posterUrlMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('referer')) {
      context.handle(
        _refererMeta,
        referer.isAcceptableOrUnknown(data['referer']!, _refererMeta),
      );
    }
    if (data.containsKey('user_agent')) {
      context.handle(
        _userAgentMeta,
        userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta),
      );
    }
    if (data.containsKey('cookie')) {
      context.handle(
        _cookieMeta,
        cookie.isAcceptableOrUnknown(data['cookie']!, _cookieMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('directory')) {
      context.handle(
        _directoryMeta,
        directory.isAcceptableOrUnknown(data['directory']!, _directoryMeta),
      );
    } else if (isInserting) {
      context.missing(_directoryMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    }
    if (data.containsKey('watch_url')) {
      context.handle(
        _watchUrlMeta,
        watchUrl.isAcceptableOrUnknown(data['watch_url']!, _watchUrlMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    }
    if (data.containsKey('has_audio')) {
      context.handle(
        _hasAudioMeta,
        hasAudio.isAcceptableOrUnknown(data['has_audio']!, _hasAudioMeta),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    if (data.containsKey('creator_username')) {
      context.handle(
        _creatorUsernameMeta,
        creatorUsername.isAcceptableOrUnknown(
          data['creator_username']!,
          _creatorUsernameMeta,
        ),
      );
    }
    if (data.containsKey('creator_display_name')) {
      context.handle(
        _creatorDisplayNameMeta,
        creatorDisplayName.isAcceptableOrUnknown(
          data['creator_display_name']!,
          _creatorDisplayNameMeta,
        ),
      );
    }
    if (data.containsKey('creator_profile_url')) {
      context.handle(
        _creatorProfileUrlMeta,
        creatorProfileUrl.isAcceptableOrUnknown(
          data['creator_profile_url']!,
          _creatorProfileUrlMeta,
        ),
      );
    }
    if (data.containsKey('creator_avatar_url')) {
      context.handle(
        _creatorAvatarUrlMeta,
        creatorAvatarUrl.isAcceptableOrUnknown(
          data['creator_avatar_url']!,
          _creatorAvatarUrlMeta,
        ),
      );
    }
    if (data.containsKey('creator_verified')) {
      context.handle(
        _creatorVerifiedMeta,
        creatorVerified.isAcceptableOrUnknown(
          data['creator_verified']!,
          _creatorVerifiedMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('niches_json')) {
      context.handle(
        _nichesJsonMeta,
        nichesJson.isAcceptableOrUnknown(data['niches_json']!, _nichesJsonMeta),
      );
    }
    if (data.containsKey('views')) {
      context.handle(
        _viewsMeta,
        views.isAcceptableOrUnknown(data['views']!, _viewsMeta),
      );
    }
    if (data.containsKey('likes')) {
      context.handle(
        _likesMeta,
        likes.isAcceptableOrUnknown(data['likes']!, _likesMeta),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('is_remote_deleted')) {
      context.handle(
        _isRemoteDeletedMeta,
        isRemoteDeleted.isAcceptableOrUnknown(
          data['is_remote_deleted']!,
          _isRemoteDeletedMeta,
        ),
      );
    }
    if (data.containsKey('metadata_updated_at')) {
      context.handle(
        _metadataUpdatedAtMeta,
        metadataUpdatedAt.isAcceptableOrUnknown(
          data['metadata_updated_at']!,
          _metadataUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('raw_metadata_json')) {
      context.handle(
        _rawMetadataJsonMeta,
        rawMetadataJson.isAcceptableOrUnknown(
          data['raw_metadata_json']!,
          _rawMetadataJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {videoId};
  @override
  DownloadRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadRecord(
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      mp4Url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mp4_url'],
      )!,
      posterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_url'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      referer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referer'],
      ),
      userAgent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_agent'],
      ),
      cookie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cookie'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      directory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}directory'],
      )!,
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      watchUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_url'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration'],
      ),
      hasAudio: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_audio'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      ),
      creatorUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator_username'],
      ),
      creatorDisplayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator_display_name'],
      ),
      creatorProfileUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator_profile_url'],
      ),
      creatorAvatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator_avatar_url'],
      ),
      creatorVerified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}creator_verified'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      ),
      nichesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}niches_json'],
      ),
      views: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}views'],
      ),
      likes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}likes'],
      ),
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      ),
      isRemoteDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_remote_deleted'],
      )!,
      metadataUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}metadata_updated_at'],
      ),
      rawMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_metadata_json'],
      ),
    );
  }

  @override
  $DownloadRecordsTable createAlias(String alias) {
    return $DownloadRecordsTable(attachedDatabase, alias);
  }
}

class DownloadRecord extends DataClass implements Insertable<DownloadRecord> {
  final String videoId;
  final String taskId;
  final String mp4Url;
  final String? posterUrl;
  final String? title;
  final String? referer;
  final String? userAgent;
  final String? cookie;
  final String fileName;
  final String directory;
  final String? localFilePath;
  final String status;
  final double progress;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String mediaType;
  final String? watchUrl;
  final int? width;
  final int? height;
  final double? duration;
  final bool? hasAudio;
  final DateTime? publishedAt;
  final String? creatorUsername;
  final String? creatorDisplayName;
  final String? creatorProfileUrl;
  final String? creatorAvatarUrl;
  final bool creatorVerified;
  final String? description;
  final String? tagsJson;
  final String? nichesJson;
  final int? views;
  final int? likes;
  final int? fileSizeBytes;
  final bool isRemoteDeleted;
  final DateTime? metadataUpdatedAt;
  final String? rawMetadataJson;
  const DownloadRecord({
    required this.videoId,
    required this.taskId,
    required this.mp4Url,
    this.posterUrl,
    this.title,
    this.referer,
    this.userAgent,
    this.cookie,
    required this.fileName,
    required this.directory,
    this.localFilePath,
    required this.status,
    required this.progress,
    this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
    required this.mediaType,
    this.watchUrl,
    this.width,
    this.height,
    this.duration,
    this.hasAudio,
    this.publishedAt,
    this.creatorUsername,
    this.creatorDisplayName,
    this.creatorProfileUrl,
    this.creatorAvatarUrl,
    required this.creatorVerified,
    this.description,
    this.tagsJson,
    this.nichesJson,
    this.views,
    this.likes,
    this.fileSizeBytes,
    required this.isRemoteDeleted,
    this.metadataUpdatedAt,
    this.rawMetadataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['video_id'] = Variable<String>(videoId);
    map['task_id'] = Variable<String>(taskId);
    map['mp4_url'] = Variable<String>(mp4Url);
    if (!nullToAbsent || posterUrl != null) {
      map['poster_url'] = Variable<String>(posterUrl);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || referer != null) {
      map['referer'] = Variable<String>(referer);
    }
    if (!nullToAbsent || userAgent != null) {
      map['user_agent'] = Variable<String>(userAgent);
    }
    if (!nullToAbsent || cookie != null) {
      map['cookie'] = Variable<String>(cookie);
    }
    map['file_name'] = Variable<String>(fileName);
    map['directory'] = Variable<String>(directory);
    if (!nullToAbsent || localFilePath != null) {
      map['local_file_path'] = Variable<String>(localFilePath);
    }
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['media_type'] = Variable<String>(mediaType);
    if (!nullToAbsent || watchUrl != null) {
      map['watch_url'] = Variable<String>(watchUrl);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<double>(duration);
    }
    if (!nullToAbsent || hasAudio != null) {
      map['has_audio'] = Variable<bool>(hasAudio);
    }
    if (!nullToAbsent || publishedAt != null) {
      map['published_at'] = Variable<DateTime>(publishedAt);
    }
    if (!nullToAbsent || creatorUsername != null) {
      map['creator_username'] = Variable<String>(creatorUsername);
    }
    if (!nullToAbsent || creatorDisplayName != null) {
      map['creator_display_name'] = Variable<String>(creatorDisplayName);
    }
    if (!nullToAbsent || creatorProfileUrl != null) {
      map['creator_profile_url'] = Variable<String>(creatorProfileUrl);
    }
    if (!nullToAbsent || creatorAvatarUrl != null) {
      map['creator_avatar_url'] = Variable<String>(creatorAvatarUrl);
    }
    map['creator_verified'] = Variable<bool>(creatorVerified);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || tagsJson != null) {
      map['tags_json'] = Variable<String>(tagsJson);
    }
    if (!nullToAbsent || nichesJson != null) {
      map['niches_json'] = Variable<String>(nichesJson);
    }
    if (!nullToAbsent || views != null) {
      map['views'] = Variable<int>(views);
    }
    if (!nullToAbsent || likes != null) {
      map['likes'] = Variable<int>(likes);
    }
    if (!nullToAbsent || fileSizeBytes != null) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    }
    map['is_remote_deleted'] = Variable<bool>(isRemoteDeleted);
    if (!nullToAbsent || metadataUpdatedAt != null) {
      map['metadata_updated_at'] = Variable<DateTime>(metadataUpdatedAt);
    }
    if (!nullToAbsent || rawMetadataJson != null) {
      map['raw_metadata_json'] = Variable<String>(rawMetadataJson);
    }
    return map;
  }

  DownloadRecordsCompanion toCompanion(bool nullToAbsent) {
    return DownloadRecordsCompanion(
      videoId: Value(videoId),
      taskId: Value(taskId),
      mp4Url: Value(mp4Url),
      posterUrl: posterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(posterUrl),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      referer: referer == null && nullToAbsent
          ? const Value.absent()
          : Value(referer),
      userAgent: userAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(userAgent),
      cookie: cookie == null && nullToAbsent
          ? const Value.absent()
          : Value(cookie),
      fileName: Value(fileName),
      directory: Value(directory),
      localFilePath: localFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localFilePath),
      status: Value(status),
      progress: Value(progress),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      mediaType: Value(mediaType),
      watchUrl: watchUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(watchUrl),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      hasAudio: hasAudio == null && nullToAbsent
          ? const Value.absent()
          : Value(hasAudio),
      publishedAt: publishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(publishedAt),
      creatorUsername: creatorUsername == null && nullToAbsent
          ? const Value.absent()
          : Value(creatorUsername),
      creatorDisplayName: creatorDisplayName == null && nullToAbsent
          ? const Value.absent()
          : Value(creatorDisplayName),
      creatorProfileUrl: creatorProfileUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(creatorProfileUrl),
      creatorAvatarUrl: creatorAvatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(creatorAvatarUrl),
      creatorVerified: Value(creatorVerified),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      tagsJson: tagsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tagsJson),
      nichesJson: nichesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(nichesJson),
      views: views == null && nullToAbsent
          ? const Value.absent()
          : Value(views),
      likes: likes == null && nullToAbsent
          ? const Value.absent()
          : Value(likes),
      fileSizeBytes: fileSizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSizeBytes),
      isRemoteDeleted: Value(isRemoteDeleted),
      metadataUpdatedAt: metadataUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataUpdatedAt),
      rawMetadataJson: rawMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(rawMetadataJson),
    );
  }

  factory DownloadRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadRecord(
      videoId: serializer.fromJson<String>(json['videoId']),
      taskId: serializer.fromJson<String>(json['taskId']),
      mp4Url: serializer.fromJson<String>(json['mp4Url']),
      posterUrl: serializer.fromJson<String?>(json['posterUrl']),
      title: serializer.fromJson<String?>(json['title']),
      referer: serializer.fromJson<String?>(json['referer']),
      userAgent: serializer.fromJson<String?>(json['userAgent']),
      cookie: serializer.fromJson<String?>(json['cookie']),
      fileName: serializer.fromJson<String>(json['fileName']),
      directory: serializer.fromJson<String>(json['directory']),
      localFilePath: serializer.fromJson<String?>(json['localFilePath']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      watchUrl: serializer.fromJson<String?>(json['watchUrl']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      duration: serializer.fromJson<double?>(json['duration']),
      hasAudio: serializer.fromJson<bool?>(json['hasAudio']),
      publishedAt: serializer.fromJson<DateTime?>(json['publishedAt']),
      creatorUsername: serializer.fromJson<String?>(json['creatorUsername']),
      creatorDisplayName: serializer.fromJson<String?>(
        json['creatorDisplayName'],
      ),
      creatorProfileUrl: serializer.fromJson<String?>(
        json['creatorProfileUrl'],
      ),
      creatorAvatarUrl: serializer.fromJson<String?>(json['creatorAvatarUrl']),
      creatorVerified: serializer.fromJson<bool>(json['creatorVerified']),
      description: serializer.fromJson<String?>(json['description']),
      tagsJson: serializer.fromJson<String?>(json['tagsJson']),
      nichesJson: serializer.fromJson<String?>(json['nichesJson']),
      views: serializer.fromJson<int?>(json['views']),
      likes: serializer.fromJson<int?>(json['likes']),
      fileSizeBytes: serializer.fromJson<int?>(json['fileSizeBytes']),
      isRemoteDeleted: serializer.fromJson<bool>(json['isRemoteDeleted']),
      metadataUpdatedAt: serializer.fromJson<DateTime?>(
        json['metadataUpdatedAt'],
      ),
      rawMetadataJson: serializer.fromJson<String?>(json['rawMetadataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'videoId': serializer.toJson<String>(videoId),
      'taskId': serializer.toJson<String>(taskId),
      'mp4Url': serializer.toJson<String>(mp4Url),
      'posterUrl': serializer.toJson<String?>(posterUrl),
      'title': serializer.toJson<String?>(title),
      'referer': serializer.toJson<String?>(referer),
      'userAgent': serializer.toJson<String?>(userAgent),
      'cookie': serializer.toJson<String?>(cookie),
      'fileName': serializer.toJson<String>(fileName),
      'directory': serializer.toJson<String>(directory),
      'localFilePath': serializer.toJson<String?>(localFilePath),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'mediaType': serializer.toJson<String>(mediaType),
      'watchUrl': serializer.toJson<String?>(watchUrl),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'duration': serializer.toJson<double?>(duration),
      'hasAudio': serializer.toJson<bool?>(hasAudio),
      'publishedAt': serializer.toJson<DateTime?>(publishedAt),
      'creatorUsername': serializer.toJson<String?>(creatorUsername),
      'creatorDisplayName': serializer.toJson<String?>(creatorDisplayName),
      'creatorProfileUrl': serializer.toJson<String?>(creatorProfileUrl),
      'creatorAvatarUrl': serializer.toJson<String?>(creatorAvatarUrl),
      'creatorVerified': serializer.toJson<bool>(creatorVerified),
      'description': serializer.toJson<String?>(description),
      'tagsJson': serializer.toJson<String?>(tagsJson),
      'nichesJson': serializer.toJson<String?>(nichesJson),
      'views': serializer.toJson<int?>(views),
      'likes': serializer.toJson<int?>(likes),
      'fileSizeBytes': serializer.toJson<int?>(fileSizeBytes),
      'isRemoteDeleted': serializer.toJson<bool>(isRemoteDeleted),
      'metadataUpdatedAt': serializer.toJson<DateTime?>(metadataUpdatedAt),
      'rawMetadataJson': serializer.toJson<String?>(rawMetadataJson),
    };
  }

  DownloadRecord copyWith({
    String? videoId,
    String? taskId,
    String? mp4Url,
    Value<String?> posterUrl = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> referer = const Value.absent(),
    Value<String?> userAgent = const Value.absent(),
    Value<String?> cookie = const Value.absent(),
    String? fileName,
    String? directory,
    Value<String?> localFilePath = const Value.absent(),
    String? status,
    double? progress,
    Value<String?> errorMessage = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    String? mediaType,
    Value<String?> watchUrl = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<double?> duration = const Value.absent(),
    Value<bool?> hasAudio = const Value.absent(),
    Value<DateTime?> publishedAt = const Value.absent(),
    Value<String?> creatorUsername = const Value.absent(),
    Value<String?> creatorDisplayName = const Value.absent(),
    Value<String?> creatorProfileUrl = const Value.absent(),
    Value<String?> creatorAvatarUrl = const Value.absent(),
    bool? creatorVerified,
    Value<String?> description = const Value.absent(),
    Value<String?> tagsJson = const Value.absent(),
    Value<String?> nichesJson = const Value.absent(),
    Value<int?> views = const Value.absent(),
    Value<int?> likes = const Value.absent(),
    Value<int?> fileSizeBytes = const Value.absent(),
    bool? isRemoteDeleted,
    Value<DateTime?> metadataUpdatedAt = const Value.absent(),
    Value<String?> rawMetadataJson = const Value.absent(),
  }) => DownloadRecord(
    videoId: videoId ?? this.videoId,
    taskId: taskId ?? this.taskId,
    mp4Url: mp4Url ?? this.mp4Url,
    posterUrl: posterUrl.present ? posterUrl.value : this.posterUrl,
    title: title.present ? title.value : this.title,
    referer: referer.present ? referer.value : this.referer,
    userAgent: userAgent.present ? userAgent.value : this.userAgent,
    cookie: cookie.present ? cookie.value : this.cookie,
    fileName: fileName ?? this.fileName,
    directory: directory ?? this.directory,
    localFilePath: localFilePath.present
        ? localFilePath.value
        : this.localFilePath,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    mediaType: mediaType ?? this.mediaType,
    watchUrl: watchUrl.present ? watchUrl.value : this.watchUrl,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    duration: duration.present ? duration.value : this.duration,
    hasAudio: hasAudio.present ? hasAudio.value : this.hasAudio,
    publishedAt: publishedAt.present ? publishedAt.value : this.publishedAt,
    creatorUsername: creatorUsername.present
        ? creatorUsername.value
        : this.creatorUsername,
    creatorDisplayName: creatorDisplayName.present
        ? creatorDisplayName.value
        : this.creatorDisplayName,
    creatorProfileUrl: creatorProfileUrl.present
        ? creatorProfileUrl.value
        : this.creatorProfileUrl,
    creatorAvatarUrl: creatorAvatarUrl.present
        ? creatorAvatarUrl.value
        : this.creatorAvatarUrl,
    creatorVerified: creatorVerified ?? this.creatorVerified,
    description: description.present ? description.value : this.description,
    tagsJson: tagsJson.present ? tagsJson.value : this.tagsJson,
    nichesJson: nichesJson.present ? nichesJson.value : this.nichesJson,
    views: views.present ? views.value : this.views,
    likes: likes.present ? likes.value : this.likes,
    fileSizeBytes: fileSizeBytes.present
        ? fileSizeBytes.value
        : this.fileSizeBytes,
    isRemoteDeleted: isRemoteDeleted ?? this.isRemoteDeleted,
    metadataUpdatedAt: metadataUpdatedAt.present
        ? metadataUpdatedAt.value
        : this.metadataUpdatedAt,
    rawMetadataJson: rawMetadataJson.present
        ? rawMetadataJson.value
        : this.rawMetadataJson,
  );
  DownloadRecord copyWithCompanion(DownloadRecordsCompanion data) {
    return DownloadRecord(
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      mp4Url: data.mp4Url.present ? data.mp4Url.value : this.mp4Url,
      posterUrl: data.posterUrl.present ? data.posterUrl.value : this.posterUrl,
      title: data.title.present ? data.title.value : this.title,
      referer: data.referer.present ? data.referer.value : this.referer,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      cookie: data.cookie.present ? data.cookie.value : this.cookie,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      directory: data.directory.present ? data.directory.value : this.directory,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      watchUrl: data.watchUrl.present ? data.watchUrl.value : this.watchUrl,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      duration: data.duration.present ? data.duration.value : this.duration,
      hasAudio: data.hasAudio.present ? data.hasAudio.value : this.hasAudio,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      creatorUsername: data.creatorUsername.present
          ? data.creatorUsername.value
          : this.creatorUsername,
      creatorDisplayName: data.creatorDisplayName.present
          ? data.creatorDisplayName.value
          : this.creatorDisplayName,
      creatorProfileUrl: data.creatorProfileUrl.present
          ? data.creatorProfileUrl.value
          : this.creatorProfileUrl,
      creatorAvatarUrl: data.creatorAvatarUrl.present
          ? data.creatorAvatarUrl.value
          : this.creatorAvatarUrl,
      creatorVerified: data.creatorVerified.present
          ? data.creatorVerified.value
          : this.creatorVerified,
      description: data.description.present
          ? data.description.value
          : this.description,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      nichesJson: data.nichesJson.present
          ? data.nichesJson.value
          : this.nichesJson,
      views: data.views.present ? data.views.value : this.views,
      likes: data.likes.present ? data.likes.value : this.likes,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      isRemoteDeleted: data.isRemoteDeleted.present
          ? data.isRemoteDeleted.value
          : this.isRemoteDeleted,
      metadataUpdatedAt: data.metadataUpdatedAt.present
          ? data.metadataUpdatedAt.value
          : this.metadataUpdatedAt,
      rawMetadataJson: data.rawMetadataJson.present
          ? data.rawMetadataJson.value
          : this.rawMetadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadRecord(')
          ..write('videoId: $videoId, ')
          ..write('taskId: $taskId, ')
          ..write('mp4Url: $mp4Url, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('title: $title, ')
          ..write('referer: $referer, ')
          ..write('userAgent: $userAgent, ')
          ..write('cookie: $cookie, ')
          ..write('fileName: $fileName, ')
          ..write('directory: $directory, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('mediaType: $mediaType, ')
          ..write('watchUrl: $watchUrl, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('duration: $duration, ')
          ..write('hasAudio: $hasAudio, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('creatorUsername: $creatorUsername, ')
          ..write('creatorDisplayName: $creatorDisplayName, ')
          ..write('creatorProfileUrl: $creatorProfileUrl, ')
          ..write('creatorAvatarUrl: $creatorAvatarUrl, ')
          ..write('creatorVerified: $creatorVerified, ')
          ..write('description: $description, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('nichesJson: $nichesJson, ')
          ..write('views: $views, ')
          ..write('likes: $likes, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('isRemoteDeleted: $isRemoteDeleted, ')
          ..write('metadataUpdatedAt: $metadataUpdatedAt, ')
          ..write('rawMetadataJson: $rawMetadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    videoId,
    taskId,
    mp4Url,
    posterUrl,
    title,
    referer,
    userAgent,
    cookie,
    fileName,
    directory,
    localFilePath,
    status,
    progress,
    errorMessage,
    createdAt,
    updatedAt,
    mediaType,
    watchUrl,
    width,
    height,
    duration,
    hasAudio,
    publishedAt,
    creatorUsername,
    creatorDisplayName,
    creatorProfileUrl,
    creatorAvatarUrl,
    creatorVerified,
    description,
    tagsJson,
    nichesJson,
    views,
    likes,
    fileSizeBytes,
    isRemoteDeleted,
    metadataUpdatedAt,
    rawMetadataJson,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadRecord &&
          other.videoId == this.videoId &&
          other.taskId == this.taskId &&
          other.mp4Url == this.mp4Url &&
          other.posterUrl == this.posterUrl &&
          other.title == this.title &&
          other.referer == this.referer &&
          other.userAgent == this.userAgent &&
          other.cookie == this.cookie &&
          other.fileName == this.fileName &&
          other.directory == this.directory &&
          other.localFilePath == this.localFilePath &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.errorMessage == this.errorMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.mediaType == this.mediaType &&
          other.watchUrl == this.watchUrl &&
          other.width == this.width &&
          other.height == this.height &&
          other.duration == this.duration &&
          other.hasAudio == this.hasAudio &&
          other.publishedAt == this.publishedAt &&
          other.creatorUsername == this.creatorUsername &&
          other.creatorDisplayName == this.creatorDisplayName &&
          other.creatorProfileUrl == this.creatorProfileUrl &&
          other.creatorAvatarUrl == this.creatorAvatarUrl &&
          other.creatorVerified == this.creatorVerified &&
          other.description == this.description &&
          other.tagsJson == this.tagsJson &&
          other.nichesJson == this.nichesJson &&
          other.views == this.views &&
          other.likes == this.likes &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.isRemoteDeleted == this.isRemoteDeleted &&
          other.metadataUpdatedAt == this.metadataUpdatedAt &&
          other.rawMetadataJson == this.rawMetadataJson);
}

class DownloadRecordsCompanion extends UpdateCompanion<DownloadRecord> {
  final Value<String> videoId;
  final Value<String> taskId;
  final Value<String> mp4Url;
  final Value<String?> posterUrl;
  final Value<String?> title;
  final Value<String?> referer;
  final Value<String?> userAgent;
  final Value<String?> cookie;
  final Value<String> fileName;
  final Value<String> directory;
  final Value<String?> localFilePath;
  final Value<String> status;
  final Value<double> progress;
  final Value<String?> errorMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> mediaType;
  final Value<String?> watchUrl;
  final Value<int?> width;
  final Value<int?> height;
  final Value<double?> duration;
  final Value<bool?> hasAudio;
  final Value<DateTime?> publishedAt;
  final Value<String?> creatorUsername;
  final Value<String?> creatorDisplayName;
  final Value<String?> creatorProfileUrl;
  final Value<String?> creatorAvatarUrl;
  final Value<bool> creatorVerified;
  final Value<String?> description;
  final Value<String?> tagsJson;
  final Value<String?> nichesJson;
  final Value<int?> views;
  final Value<int?> likes;
  final Value<int?> fileSizeBytes;
  final Value<bool> isRemoteDeleted;
  final Value<DateTime?> metadataUpdatedAt;
  final Value<String?> rawMetadataJson;
  final Value<int> rowid;
  const DownloadRecordsCompanion({
    this.videoId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.mp4Url = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.referer = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.cookie = const Value.absent(),
    this.fileName = const Value.absent(),
    this.directory = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.watchUrl = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.duration = const Value.absent(),
    this.hasAudio = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.creatorUsername = const Value.absent(),
    this.creatorDisplayName = const Value.absent(),
    this.creatorProfileUrl = const Value.absent(),
    this.creatorAvatarUrl = const Value.absent(),
    this.creatorVerified = const Value.absent(),
    this.description = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.nichesJson = const Value.absent(),
    this.views = const Value.absent(),
    this.likes = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.isRemoteDeleted = const Value.absent(),
    this.metadataUpdatedAt = const Value.absent(),
    this.rawMetadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadRecordsCompanion.insert({
    required String videoId,
    required String taskId,
    required String mp4Url,
    this.posterUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.referer = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.cookie = const Value.absent(),
    required String fileName,
    required String directory,
    this.localFilePath = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.watchUrl = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.duration = const Value.absent(),
    this.hasAudio = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.creatorUsername = const Value.absent(),
    this.creatorDisplayName = const Value.absent(),
    this.creatorProfileUrl = const Value.absent(),
    this.creatorAvatarUrl = const Value.absent(),
    this.creatorVerified = const Value.absent(),
    this.description = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.nichesJson = const Value.absent(),
    this.views = const Value.absent(),
    this.likes = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.isRemoteDeleted = const Value.absent(),
    this.metadataUpdatedAt = const Value.absent(),
    this.rawMetadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : videoId = Value(videoId),
       taskId = Value(taskId),
       mp4Url = Value(mp4Url),
       fileName = Value(fileName),
       directory = Value(directory);
  static Insertable<DownloadRecord> custom({
    Expression<String>? videoId,
    Expression<String>? taskId,
    Expression<String>? mp4Url,
    Expression<String>? posterUrl,
    Expression<String>? title,
    Expression<String>? referer,
    Expression<String>? userAgent,
    Expression<String>? cookie,
    Expression<String>? fileName,
    Expression<String>? directory,
    Expression<String>? localFilePath,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<String>? errorMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? mediaType,
    Expression<String>? watchUrl,
    Expression<int>? width,
    Expression<int>? height,
    Expression<double>? duration,
    Expression<bool>? hasAudio,
    Expression<DateTime>? publishedAt,
    Expression<String>? creatorUsername,
    Expression<String>? creatorDisplayName,
    Expression<String>? creatorProfileUrl,
    Expression<String>? creatorAvatarUrl,
    Expression<bool>? creatorVerified,
    Expression<String>? description,
    Expression<String>? tagsJson,
    Expression<String>? nichesJson,
    Expression<int>? views,
    Expression<int>? likes,
    Expression<int>? fileSizeBytes,
    Expression<bool>? isRemoteDeleted,
    Expression<DateTime>? metadataUpdatedAt,
    Expression<String>? rawMetadataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (videoId != null) 'video_id': videoId,
      if (taskId != null) 'task_id': taskId,
      if (mp4Url != null) 'mp4_url': mp4Url,
      if (posterUrl != null) 'poster_url': posterUrl,
      if (title != null) 'title': title,
      if (referer != null) 'referer': referer,
      if (userAgent != null) 'user_agent': userAgent,
      if (cookie != null) 'cookie': cookie,
      if (fileName != null) 'file_name': fileName,
      if (directory != null) 'directory': directory,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (errorMessage != null) 'error_message': errorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (mediaType != null) 'media_type': mediaType,
      if (watchUrl != null) 'watch_url': watchUrl,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (duration != null) 'duration': duration,
      if (hasAudio != null) 'has_audio': hasAudio,
      if (publishedAt != null) 'published_at': publishedAt,
      if (creatorUsername != null) 'creator_username': creatorUsername,
      if (creatorDisplayName != null)
        'creator_display_name': creatorDisplayName,
      if (creatorProfileUrl != null) 'creator_profile_url': creatorProfileUrl,
      if (creatorAvatarUrl != null) 'creator_avatar_url': creatorAvatarUrl,
      if (creatorVerified != null) 'creator_verified': creatorVerified,
      if (description != null) 'description': description,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (nichesJson != null) 'niches_json': nichesJson,
      if (views != null) 'views': views,
      if (likes != null) 'likes': likes,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (isRemoteDeleted != null) 'is_remote_deleted': isRemoteDeleted,
      if (metadataUpdatedAt != null) 'metadata_updated_at': metadataUpdatedAt,
      if (rawMetadataJson != null) 'raw_metadata_json': rawMetadataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadRecordsCompanion copyWith({
    Value<String>? videoId,
    Value<String>? taskId,
    Value<String>? mp4Url,
    Value<String?>? posterUrl,
    Value<String?>? title,
    Value<String?>? referer,
    Value<String?>? userAgent,
    Value<String?>? cookie,
    Value<String>? fileName,
    Value<String>? directory,
    Value<String?>? localFilePath,
    Value<String>? status,
    Value<double>? progress,
    Value<String?>? errorMessage,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? mediaType,
    Value<String?>? watchUrl,
    Value<int?>? width,
    Value<int?>? height,
    Value<double?>? duration,
    Value<bool?>? hasAudio,
    Value<DateTime?>? publishedAt,
    Value<String?>? creatorUsername,
    Value<String?>? creatorDisplayName,
    Value<String?>? creatorProfileUrl,
    Value<String?>? creatorAvatarUrl,
    Value<bool>? creatorVerified,
    Value<String?>? description,
    Value<String?>? tagsJson,
    Value<String?>? nichesJson,
    Value<int?>? views,
    Value<int?>? likes,
    Value<int?>? fileSizeBytes,
    Value<bool>? isRemoteDeleted,
    Value<DateTime?>? metadataUpdatedAt,
    Value<String?>? rawMetadataJson,
    Value<int>? rowid,
  }) {
    return DownloadRecordsCompanion(
      videoId: videoId ?? this.videoId,
      taskId: taskId ?? this.taskId,
      mp4Url: mp4Url ?? this.mp4Url,
      posterUrl: posterUrl ?? this.posterUrl,
      title: title ?? this.title,
      referer: referer ?? this.referer,
      userAgent: userAgent ?? this.userAgent,
      cookie: cookie ?? this.cookie,
      fileName: fileName ?? this.fileName,
      directory: directory ?? this.directory,
      localFilePath: localFilePath ?? this.localFilePath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      mediaType: mediaType ?? this.mediaType,
      watchUrl: watchUrl ?? this.watchUrl,
      width: width ?? this.width,
      height: height ?? this.height,
      duration: duration ?? this.duration,
      hasAudio: hasAudio ?? this.hasAudio,
      publishedAt: publishedAt ?? this.publishedAt,
      creatorUsername: creatorUsername ?? this.creatorUsername,
      creatorDisplayName: creatorDisplayName ?? this.creatorDisplayName,
      creatorProfileUrl: creatorProfileUrl ?? this.creatorProfileUrl,
      creatorAvatarUrl: creatorAvatarUrl ?? this.creatorAvatarUrl,
      creatorVerified: creatorVerified ?? this.creatorVerified,
      description: description ?? this.description,
      tagsJson: tagsJson ?? this.tagsJson,
      nichesJson: nichesJson ?? this.nichesJson,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      isRemoteDeleted: isRemoteDeleted ?? this.isRemoteDeleted,
      metadataUpdatedAt: metadataUpdatedAt ?? this.metadataUpdatedAt,
      rawMetadataJson: rawMetadataJson ?? this.rawMetadataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (mp4Url.present) {
      map['mp4_url'] = Variable<String>(mp4Url.value);
    }
    if (posterUrl.present) {
      map['poster_url'] = Variable<String>(posterUrl.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (referer.present) {
      map['referer'] = Variable<String>(referer.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (cookie.present) {
      map['cookie'] = Variable<String>(cookie.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (directory.present) {
      map['directory'] = Variable<String>(directory.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (watchUrl.present) {
      map['watch_url'] = Variable<String>(watchUrl.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (duration.present) {
      map['duration'] = Variable<double>(duration.value);
    }
    if (hasAudio.present) {
      map['has_audio'] = Variable<bool>(hasAudio.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (creatorUsername.present) {
      map['creator_username'] = Variable<String>(creatorUsername.value);
    }
    if (creatorDisplayName.present) {
      map['creator_display_name'] = Variable<String>(creatorDisplayName.value);
    }
    if (creatorProfileUrl.present) {
      map['creator_profile_url'] = Variable<String>(creatorProfileUrl.value);
    }
    if (creatorAvatarUrl.present) {
      map['creator_avatar_url'] = Variable<String>(creatorAvatarUrl.value);
    }
    if (creatorVerified.present) {
      map['creator_verified'] = Variable<bool>(creatorVerified.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (nichesJson.present) {
      map['niches_json'] = Variable<String>(nichesJson.value);
    }
    if (views.present) {
      map['views'] = Variable<int>(views.value);
    }
    if (likes.present) {
      map['likes'] = Variable<int>(likes.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (isRemoteDeleted.present) {
      map['is_remote_deleted'] = Variable<bool>(isRemoteDeleted.value);
    }
    if (metadataUpdatedAt.present) {
      map['metadata_updated_at'] = Variable<DateTime>(metadataUpdatedAt.value);
    }
    if (rawMetadataJson.present) {
      map['raw_metadata_json'] = Variable<String>(rawMetadataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadRecordsCompanion(')
          ..write('videoId: $videoId, ')
          ..write('taskId: $taskId, ')
          ..write('mp4Url: $mp4Url, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('title: $title, ')
          ..write('referer: $referer, ')
          ..write('userAgent: $userAgent, ')
          ..write('cookie: $cookie, ')
          ..write('fileName: $fileName, ')
          ..write('directory: $directory, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('mediaType: $mediaType, ')
          ..write('watchUrl: $watchUrl, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('duration: $duration, ')
          ..write('hasAudio: $hasAudio, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('creatorUsername: $creatorUsername, ')
          ..write('creatorDisplayName: $creatorDisplayName, ')
          ..write('creatorProfileUrl: $creatorProfileUrl, ')
          ..write('creatorAvatarUrl: $creatorAvatarUrl, ')
          ..write('creatorVerified: $creatorVerified, ')
          ..write('description: $description, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('nichesJson: $nichesJson, ')
          ..write('views: $views, ')
          ..write('likes: $likes, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('isRemoteDeleted: $isRemoteDeleted, ')
          ..write('metadataUpdatedAt: $metadataUpdatedAt, ')
          ..write('rawMetadataJson: $rawMetadataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DownloadRecordsTable downloadRecords = $DownloadRecordsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [downloadRecords];
}

typedef $$DownloadRecordsTableCreateCompanionBuilder =
    DownloadRecordsCompanion Function({
      required String videoId,
      required String taskId,
      required String mp4Url,
      Value<String?> posterUrl,
      Value<String?> title,
      Value<String?> referer,
      Value<String?> userAgent,
      Value<String?> cookie,
      required String fileName,
      required String directory,
      Value<String?> localFilePath,
      Value<String> status,
      Value<double> progress,
      Value<String?> errorMessage,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> mediaType,
      Value<String?> watchUrl,
      Value<int?> width,
      Value<int?> height,
      Value<double?> duration,
      Value<bool?> hasAudio,
      Value<DateTime?> publishedAt,
      Value<String?> creatorUsername,
      Value<String?> creatorDisplayName,
      Value<String?> creatorProfileUrl,
      Value<String?> creatorAvatarUrl,
      Value<bool> creatorVerified,
      Value<String?> description,
      Value<String?> tagsJson,
      Value<String?> nichesJson,
      Value<int?> views,
      Value<int?> likes,
      Value<int?> fileSizeBytes,
      Value<bool> isRemoteDeleted,
      Value<DateTime?> metadataUpdatedAt,
      Value<String?> rawMetadataJson,
      Value<int> rowid,
    });
typedef $$DownloadRecordsTableUpdateCompanionBuilder =
    DownloadRecordsCompanion Function({
      Value<String> videoId,
      Value<String> taskId,
      Value<String> mp4Url,
      Value<String?> posterUrl,
      Value<String?> title,
      Value<String?> referer,
      Value<String?> userAgent,
      Value<String?> cookie,
      Value<String> fileName,
      Value<String> directory,
      Value<String?> localFilePath,
      Value<String> status,
      Value<double> progress,
      Value<String?> errorMessage,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> mediaType,
      Value<String?> watchUrl,
      Value<int?> width,
      Value<int?> height,
      Value<double?> duration,
      Value<bool?> hasAudio,
      Value<DateTime?> publishedAt,
      Value<String?> creatorUsername,
      Value<String?> creatorDisplayName,
      Value<String?> creatorProfileUrl,
      Value<String?> creatorAvatarUrl,
      Value<bool> creatorVerified,
      Value<String?> description,
      Value<String?> tagsJson,
      Value<String?> nichesJson,
      Value<int?> views,
      Value<int?> likes,
      Value<int?> fileSizeBytes,
      Value<bool> isRemoteDeleted,
      Value<DateTime?> metadataUpdatedAt,
      Value<String?> rawMetadataJson,
      Value<int> rowid,
    });

class $$DownloadRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadRecordsTable> {
  $$DownloadRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mp4Url => $composableBuilder(
    column: $table.mp4Url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cookie => $composableBuilder(
    column: $table.cookie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get directory => $composableBuilder(
    column: $table.directory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get watchUrl => $composableBuilder(
    column: $table.watchUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasAudio => $composableBuilder(
    column: $table.hasAudio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatorUsername => $composableBuilder(
    column: $table.creatorUsername,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatorDisplayName => $composableBuilder(
    column: $table.creatorDisplayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatorProfileUrl => $composableBuilder(
    column: $table.creatorProfileUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatorAvatarUrl => $composableBuilder(
    column: $table.creatorAvatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get creatorVerified => $composableBuilder(
    column: $table.creatorVerified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nichesJson => $composableBuilder(
    column: $table.nichesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get views => $composableBuilder(
    column: $table.views,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get likes => $composableBuilder(
    column: $table.likes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemoteDeleted => $composableBuilder(
    column: $table.isRemoteDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get metadataUpdatedAt => $composableBuilder(
    column: $table.metadataUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawMetadataJson => $composableBuilder(
    column: $table.rawMetadataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadRecordsTable> {
  $$DownloadRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mp4Url => $composableBuilder(
    column: $table.mp4Url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cookie => $composableBuilder(
    column: $table.cookie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get directory => $composableBuilder(
    column: $table.directory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get watchUrl => $composableBuilder(
    column: $table.watchUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasAudio => $composableBuilder(
    column: $table.hasAudio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatorUsername => $composableBuilder(
    column: $table.creatorUsername,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatorDisplayName => $composableBuilder(
    column: $table.creatorDisplayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatorProfileUrl => $composableBuilder(
    column: $table.creatorProfileUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatorAvatarUrl => $composableBuilder(
    column: $table.creatorAvatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get creatorVerified => $composableBuilder(
    column: $table.creatorVerified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nichesJson => $composableBuilder(
    column: $table.nichesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get views => $composableBuilder(
    column: $table.views,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get likes => $composableBuilder(
    column: $table.likes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemoteDeleted => $composableBuilder(
    column: $table.isRemoteDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get metadataUpdatedAt => $composableBuilder(
    column: $table.metadataUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawMetadataJson => $composableBuilder(
    column: $table.rawMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadRecordsTable> {
  $$DownloadRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get mp4Url =>
      $composableBuilder(column: $table.mp4Url, builder: (column) => column);

  GeneratedColumn<String> get posterUrl =>
      $composableBuilder(column: $table.posterUrl, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get referer =>
      $composableBuilder(column: $table.referer, builder: (column) => column);

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<String> get cookie =>
      $composableBuilder(column: $table.cookie, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get directory =>
      $composableBuilder(column: $table.directory, builder: (column) => column);

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get watchUrl =>
      $composableBuilder(column: $table.watchUrl, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<bool> get hasAudio =>
      $composableBuilder(column: $table.hasAudio, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatorUsername => $composableBuilder(
    column: $table.creatorUsername,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatorDisplayName => $composableBuilder(
    column: $table.creatorDisplayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatorProfileUrl => $composableBuilder(
    column: $table.creatorProfileUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatorAvatarUrl => $composableBuilder(
    column: $table.creatorAvatarUrl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get creatorVerified => $composableBuilder(
    column: $table.creatorVerified,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get nichesJson => $composableBuilder(
    column: $table.nichesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get views =>
      $composableBuilder(column: $table.views, builder: (column) => column);

  GeneratedColumn<int> get likes =>
      $composableBuilder(column: $table.likes, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRemoteDeleted => $composableBuilder(
    column: $table.isRemoteDeleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get metadataUpdatedAt => $composableBuilder(
    column: $table.metadataUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawMetadataJson => $composableBuilder(
    column: $table.rawMetadataJson,
    builder: (column) => column,
  );
}

class $$DownloadRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadRecordsTable,
          DownloadRecord,
          $$DownloadRecordsTableFilterComposer,
          $$DownloadRecordsTableOrderingComposer,
          $$DownloadRecordsTableAnnotationComposer,
          $$DownloadRecordsTableCreateCompanionBuilder,
          $$DownloadRecordsTableUpdateCompanionBuilder,
          (
            DownloadRecord,
            BaseReferences<
              _$AppDatabase,
              $DownloadRecordsTable,
              DownloadRecord
            >,
          ),
          DownloadRecord,
          PrefetchHooks Function()
        > {
  $$DownloadRecordsTableTableManager(
    _$AppDatabase db,
    $DownloadRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> videoId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> mp4Url = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> cookie = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> directory = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String?> watchUrl = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<double?> duration = const Value.absent(),
                Value<bool?> hasAudio = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<String?> creatorUsername = const Value.absent(),
                Value<String?> creatorDisplayName = const Value.absent(),
                Value<String?> creatorProfileUrl = const Value.absent(),
                Value<String?> creatorAvatarUrl = const Value.absent(),
                Value<bool> creatorVerified = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> tagsJson = const Value.absent(),
                Value<String?> nichesJson = const Value.absent(),
                Value<int?> views = const Value.absent(),
                Value<int?> likes = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                Value<bool> isRemoteDeleted = const Value.absent(),
                Value<DateTime?> metadataUpdatedAt = const Value.absent(),
                Value<String?> rawMetadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadRecordsCompanion(
                videoId: videoId,
                taskId: taskId,
                mp4Url: mp4Url,
                posterUrl: posterUrl,
                title: title,
                referer: referer,
                userAgent: userAgent,
                cookie: cookie,
                fileName: fileName,
                directory: directory,
                localFilePath: localFilePath,
                status: status,
                progress: progress,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                mediaType: mediaType,
                watchUrl: watchUrl,
                width: width,
                height: height,
                duration: duration,
                hasAudio: hasAudio,
                publishedAt: publishedAt,
                creatorUsername: creatorUsername,
                creatorDisplayName: creatorDisplayName,
                creatorProfileUrl: creatorProfileUrl,
                creatorAvatarUrl: creatorAvatarUrl,
                creatorVerified: creatorVerified,
                description: description,
                tagsJson: tagsJson,
                nichesJson: nichesJson,
                views: views,
                likes: likes,
                fileSizeBytes: fileSizeBytes,
                isRemoteDeleted: isRemoteDeleted,
                metadataUpdatedAt: metadataUpdatedAt,
                rawMetadataJson: rawMetadataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String videoId,
                required String taskId,
                required String mp4Url,
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> cookie = const Value.absent(),
                required String fileName,
                required String directory,
                Value<String?> localFilePath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String?> watchUrl = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<double?> duration = const Value.absent(),
                Value<bool?> hasAudio = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<String?> creatorUsername = const Value.absent(),
                Value<String?> creatorDisplayName = const Value.absent(),
                Value<String?> creatorProfileUrl = const Value.absent(),
                Value<String?> creatorAvatarUrl = const Value.absent(),
                Value<bool> creatorVerified = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> tagsJson = const Value.absent(),
                Value<String?> nichesJson = const Value.absent(),
                Value<int?> views = const Value.absent(),
                Value<int?> likes = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                Value<bool> isRemoteDeleted = const Value.absent(),
                Value<DateTime?> metadataUpdatedAt = const Value.absent(),
                Value<String?> rawMetadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadRecordsCompanion.insert(
                videoId: videoId,
                taskId: taskId,
                mp4Url: mp4Url,
                posterUrl: posterUrl,
                title: title,
                referer: referer,
                userAgent: userAgent,
                cookie: cookie,
                fileName: fileName,
                directory: directory,
                localFilePath: localFilePath,
                status: status,
                progress: progress,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                mediaType: mediaType,
                watchUrl: watchUrl,
                width: width,
                height: height,
                duration: duration,
                hasAudio: hasAudio,
                publishedAt: publishedAt,
                creatorUsername: creatorUsername,
                creatorDisplayName: creatorDisplayName,
                creatorProfileUrl: creatorProfileUrl,
                creatorAvatarUrl: creatorAvatarUrl,
                creatorVerified: creatorVerified,
                description: description,
                tagsJson: tagsJson,
                nichesJson: nichesJson,
                views: views,
                likes: likes,
                fileSizeBytes: fileSizeBytes,
                isRemoteDeleted: isRemoteDeleted,
                metadataUpdatedAt: metadataUpdatedAt,
                rawMetadataJson: rawMetadataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadRecordsTable, DownloadRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadRecordsTable,
                    DownloadRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadRecordsTable,
      DownloadRecord,
      $$DownloadRecordsTableFilterComposer,
      $$DownloadRecordsTableOrderingComposer,
      $$DownloadRecordsTableAnnotationComposer,
      $$DownloadRecordsTableCreateCompanionBuilder,
      $$DownloadRecordsTableUpdateCompanionBuilder,
      (
        DownloadRecord,
        BaseReferences<_$AppDatabase, $DownloadRecordsTable, DownloadRecord>,
      ),
      DownloadRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DownloadRecordsTableTableManager get downloadRecords =>
      $$DownloadRecordsTableTableManager(_db, _db.downloadRecords);
}
