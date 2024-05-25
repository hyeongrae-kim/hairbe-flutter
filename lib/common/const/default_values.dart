import 'package:intl/intl.dart';

/// convert image size for generating ai image
const IMG_RESIZE_SIZE = 512;

/// Camera Page Path Parameters
const CAMERA_TYPE_REPORT = 'report';
const CAMERA_TYPE_EDITOR = 'editor';

/// Server State is safe
const REMOTE_CONFIG_SAFE_MSG = 'none';

/// have force update version state
const FORCE_UPDATE = 'force_update';
const OPTION_UPDATE = 'option_update';

/// Face Shape Report State
const REPORT_TYPE_INIT = 'init_report';

/// Editor Type
const BANG_EDITOR = 'BANG';
const MEN_EDITOR = 'FULL_HAIR';
const WOMAN_EDITOR = 'WOMAN';
const BALD_EDITOR = 'BALD';

/// AI Image process loading texts
final String IMAGE_PROCESS_FIRST_TEXT = Intl.message('imageGenerateLoading');
final String IMAGE_PROCESS_SECOND_TEXT = Intl.message('imageSaveLoading');

/// AI Bald Image process states
const BALD_STATE_INIT = 'init';
const BALD_STATE_LOADING = 'loading';
const BALD_STATE_COMPLETE = 'complete'; // complete state는 이미지 경로로
const BALD_STATE_ERROR = 'error';
const BALD_STATE_ERROR_FACE_RECOG = 'face_error';

/// SharedPreference Keys
const FCM_TOKEN_KEY = 'fcmToken';
const USER_NAME_KEY = 'name';
const LANGUAGE_CODE_KEY = 'languageCode';
const CAMERA_DIALOG_DATE_KEY = 'camera_dialog_date';
const MEN_EDITOR_DIALOG_DATE_KEY = 'editor_dialog_date';
const EDITOR_IMAGE_NAME_KEY = 'image_name';
const EDITOR_PART_KEY = 'part';
const EDITOR_UPDATE_KEY = 'image_updated';
const EDITOR_ESTIMATED_COMPLETION_TIME = 'completion_time';

/// Init User State
const INIT_USER_STATE = 'First Login';

/// Language State
const KOREAN = 'ko';
const ENGLISH = 'en';

/// Default Sizes
const GUIDE_DIALOG_MAX_HEIGHT = 550.0;
const GUIDE_DIALOG_MAX_WIDTH  = 550*0.7;
const DEFAULT_DIALOG_MAX_WIDTH = 400.0;

/// Directory, file names
const EDITOR_IMAGE_DIR_NAME = 'EditorImages';
const EDITOR_CROP_IAMGE_NAME = 'cropImage';

/// Hair Generate time
const EDITOR_TIME = 10;
const WOMAN_EDITOR_TIME = 80;