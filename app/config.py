import os
from datetime import timedelta
from dotenv import load_dotenv

load_dotenv()

class Config:
    APP_MODE = os.getenv('APP_MODE', 'development')
    # Local development database only, no unsafe defaults
    _local_db_url = os.getenv('LOCAL_DATABASE_URL', 'mysql+pymysql://root:password@localhost/ai_wrts')
    if APP_MODE == 'development':
        SQLALCHEMY_DATABASE_URI = _local_db_url
    else:
        SQLALCHEMY_DATABASE_URI = os.getenv('MYSQL_PUBLIC_URL') or os.getenv('DATABASE_URL')
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    SQLALCHEMY_ENGINE_OPTIONS = {
        'pool_pre_ping': True,
        'pool_recycle': 300,
    }
    
    SECRET_KEY = os.getenv('SECRET_KEY')
    
    # Upload
    UPLOAD_FOLDER = 'static/uploads'
    MAX_CONTENT_LENGTH = 500 * 1024 * 1024
    MAX_VIDEO_SIZE = 500 * 1024 * 1024
    ALLOWED_VIDEO_EXTENSIONS = {'mp4', 'avi', 'mov', 'mkv'}
    ALLOWED_IMAGE_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif'}
    
    S3_STORAGE_ENDPOINT = os.getenv('S3_STORAGE_ENDPOINT', 'https://pbmuphmqlhdnrrnzupvv.storage.supabase.co/storage/v1/s3')
    S3_STORAGE_ACCESS_KEY = os.getenv('S3_STORAGE_ACCESS_KEY', 'f0d15a685f8b8fc65e3af5e44607848c')
    S3_STORAGE_SECRET_KEY = os.getenv('S3_STORAGE_SECRET_KEY', '534f3856970cb9b266eef19c8fa38f952a3c905bce2c6e0ca0177947b22af991')
    S3_STORAGE_BUCKET = os.getenv('S3_STORAGE_BUCKET', 'STORAGE123')
    S3_STORAGE_REGION = os.getenv('S3_STORAGE_REGION', 'ap-northeast-1')
    S3_STORAGE_PUBLIC_URL = os.getenv('S3_STORAGE_PUBLIC_URL', 'https://pbmuphmqlhdnrrnzupvv.supabase.co/storage/v1/object/public')
    
    # Session
    PERMANENT_SESSION_LIFETIME = timedelta(hours=24)
    
    # Flask-Login
    REMEMBER_COOKIE_DURATION = timedelta(days=30)