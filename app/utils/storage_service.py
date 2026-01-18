import os
import boto3
from botocore.exceptions import ClientError
from flask import current_app
import tempfile
from werkzeug.utils import secure_filename
import uuid


class StorageService:
    
    @staticmethod
    def _get_s3_client():
        try:
            from flask import current_app
            endpoint_url = current_app.config.get('S3_STORAGE_ENDPOINT', 'https://pbmuphmqlhdnrrnzupvv.storage.supabase.co/storage/v1/s3')
            access_key = current_app.config.get('S3_STORAGE_ACCESS_KEY')
            secret_key = current_app.config.get('S3_STORAGE_SECRET_KEY')
            bucket_name = current_app.config.get('S3_STORAGE_BUCKET', 'STORAGE123')
            region = current_app.config.get('S3_STORAGE_REGION', 'ap-northeast-1')
            public_url_base = current_app.config.get('S3_STORAGE_PUBLIC_URL', 'https://pbmuphmqlhdnrrnzupvv.supabase.co/storage/v1/object/public')
        except RuntimeError:
            endpoint_url = os.getenv('S3_STORAGE_ENDPOINT', 'https://pbmuphmqlhdnrrnzupvv.storage.supabase.co/storage/v1/s3')
            access_key = os.getenv('S3_STORAGE_ACCESS_KEY', 'f0d15a685f8b8fc65e3af5e44607848c')
            secret_key = os.getenv('S3_STORAGE_SECRET_KEY', '534f3856970cb9b266eef19c8fa38f952a3c905bce2c6e0ca0177947b22af991')
            bucket_name = os.getenv('S3_STORAGE_BUCKET', 'STORAGE123')
            region = os.getenv('S3_STORAGE_REGION', 'ap-northeast-1')
            public_url_base = os.getenv('S3_STORAGE_PUBLIC_URL', 'https://pbmuphmqlhdnrrnzupvv.supabase.co/storage/v1/object/public')
        
        if not access_key or not secret_key:
            raise ValueError("S3 storage credentials not configured: missing access_key or secret_key")
        
        if not bucket_name:
            bucket_name = 'STORAGE123'
            print(f"[StorageService] Warning: S3_STORAGE_BUCKET not set, using default: {bucket_name}", flush=True)
        
        s3_client = boto3.client(
            's3',
            endpoint_url=endpoint_url,
            aws_access_key_id=access_key,
            aws_secret_access_key=secret_key,
            region_name=region
        )
        
        return s3_client, bucket_name, public_url_base
    
    @staticmethod
    def upload_file(file, folder='uploads', filename=None):
        import time
        upload_start = time.time()
        try:
            step_start = time.time()
            s3_client, bucket_name, public_url_base = StorageService._get_s3_client()
            step_elapsed = time.time() - step_start
            print(f"[StorageService.upload_file] Step 1: Get S3 client - {step_elapsed:.3f}s", flush=True)
            
            step_start = time.time()
            if not filename:
                original_filename = secure_filename(file.filename) if file.filename else 'file'
                ext = original_filename.rsplit('.', 1)[1].lower() if '.' in original_filename else 'mp4'
                filename = f"{uuid.uuid4().hex}.{ext}"
            
            s3_key = f"{folder}/{filename}"
            step_elapsed = time.time() - step_start
            print(f"[StorageService.upload_file] Step 2: Prepare filename and key - {step_elapsed:.3f}s (Key: {s3_key})", flush=True)
            
            step_start = time.time()
            with tempfile.NamedTemporaryFile(delete=False) as temp_file:
                file.save(temp_file.name)
                temp_file_path = temp_file.name
            step_elapsed = time.time() - step_start
            file_size = os.path.getsize(temp_file_path) / (1024 * 1024)
            print(f"[StorageService.upload_file] Step 3: Save to temp file - {step_elapsed:.3f}s (Size: {file_size:.2f} MB)", flush=True)
            
            try:
                step_start = time.time()
                extra_args = {
                    'ContentType': file.content_type or 'application/octet-stream'
                }
                
                print(f"[StorageService.upload_file] Step 4: Starting S3 upload...", flush=True)
                s3_client.upload_file(
                    temp_file_path,
                    bucket_name,
                    s3_key,
                    ExtraArgs=extra_args
                )
                step_elapsed = time.time() - step_start
                print(f"[StorageService.upload_file] Step 4: S3 upload completed - {step_elapsed:.3f}s ({file_size:.2f} MB @ {file_size/step_elapsed:.2f} MB/s)", flush=True)
                
                public_url = f"{public_url_base}/{bucket_name}/{s3_key}"
                
                total_elapsed = time.time() - upload_start
                print(f"[StorageService.upload_file] Total upload time: {total_elapsed:.3f}s - URL: {public_url}", flush=True)
                
                return public_url
            finally:
                if os.path.exists(temp_file_path):
                    os.remove(temp_file_path)
                    
        except Exception as e:
            raise Exception(f"Error uploading file to storage: {str(e)}")
    
    @staticmethod
    def upload_file_from_path(file_path, folder='uploads', filename=None):
        try:
            s3_client, bucket_name, public_url_base = StorageService._get_s3_client()
            
            if not os.path.exists(file_path):
                raise FileNotFoundError(f"File not found: {file_path}")
            
            if not filename:
                original_filename = os.path.basename(file_path)
                ext = original_filename.rsplit('.', 1)[1].lower() if '.' in original_filename else ''
                filename = f"{uuid.uuid4().hex}.{ext}" if ext else uuid.uuid4().hex
            
            s3_key = f"{folder}/{filename}"
            
            content_type = 'application/octet-stream'
            if filename.endswith('.mp4') or filename.endswith('.avi') or filename.endswith('.mov'):
                content_type = 'video/mp4'
            elif filename.endswith('.jpg') or filename.endswith('.jpeg'):
                content_type = 'image/jpeg'
            elif filename.endswith('.png'):
                content_type = 'image/png'
            
            extra_args = {
                'ContentType': content_type
            }
            
            s3_client.upload_file(
                file_path,
                bucket_name,
                s3_key,
                ExtraArgs=extra_args
            )
            
            public_url = f"{public_url_base}/{bucket_name}/{s3_key}"
            
            print(f"[StorageService] Uploaded file from path to: {public_url}", flush=True)
            return public_url
                    
        except Exception as e:
            raise Exception(f"Error uploading file to storage: {str(e)}")
    
    @staticmethod
    def delete_file(file_url):
        try:
            s3_client, bucket_name, _ = StorageService._get_s3_client()
            
            if '/storage/v1/object/public/' in file_url:
                parts = file_url.split('/storage/v1/object/public/')[1]
                if '/' in parts:
                    s3_key = parts.split('/', 1)[1]
                else:
                    s3_key = parts
            elif bucket_name and f"/{bucket_name}/" in file_url:
                s3_key = file_url.split(f"/{bucket_name}/", 1)[1]
            elif bucket_name and bucket_name in file_url:
                s3_key = file_url.split(f"{bucket_name}/", 1)[1]
            else:
                s3_key = file_url
            
            s3_client.delete_object(Bucket=bucket_name, Key=s3_key)
            
            return True
                    
        except ClientError as e:
            if e.response['Error']['Code'] == 'NoSuchKey':
                return True
            raise Exception(f"Error deleting file from storage: {str(e)}")
        except Exception as e:
            raise Exception(f"Error deleting file from storage: {str(e)}")
    
    @staticmethod
    def download_file_to_temp(file_url):
        try:
            s3_client, bucket_name, public_url_base = StorageService._get_s3_client()
            
            print(f"[StorageService] Downloading file from: {file_url}", flush=True)
            
            if '/storage/v1/object/public/' in file_url:
                parts = file_url.split('/storage/v1/object/public/')[1]
                if '/' in parts:
                    s3_key = parts.split('/', 1)[1]
                else:
                    s3_key = parts
                print(f"[StorageService] Parsed S3 key from Supabase URL: {s3_key}", flush=True)
            elif bucket_name and f"/{bucket_name}/" in file_url:
                s3_key = file_url.split(f"/{bucket_name}/", 1)[1]
                print(f"[StorageService] Parsed S3 key: {s3_key}", flush=True)
            elif bucket_name and bucket_name in file_url:
                s3_key = file_url.split(f"{bucket_name}/", 1)[1]
                print(f"[StorageService] Parsed S3 key: {s3_key}", flush=True)
            else:
                s3_key = file_url
                print(f"[StorageService] Using full URL as S3 key: {s3_key}", flush=True)
            
            print(f"[StorageService] Downloading from bucket: {bucket_name}, key: {s3_key}", flush=True)
            
            temp_file = tempfile.NamedTemporaryFile(delete=False, suffix=os.path.splitext(s3_key)[1])
            temp_file_path = temp_file.name
            temp_file.close()
            
            s3_client.download_file(bucket_name, s3_key, temp_file_path)
            
            print(f"[StorageService] Downloaded to: {temp_file_path}", flush=True)
            
            return temp_file_path
                    
        except Exception as e:
            print(f"[StorageService] Error downloading file: {e}", flush=True)
            import traceback
            traceback.print_exc()
            raise Exception(f"Error downloading file from storage: {str(e)}")
    
    @staticmethod
    def get_presigned_url(file_url, expiration=3600):
        try:
            s3_client, bucket_name, public_url_base = StorageService._get_s3_client()
            
            if '/storage/v1/object/public/' in file_url:
                parts = file_url.split('/storage/v1/object/public/')[1]
                if '/' in parts:
                    s3_key = parts.split('/', 1)[1]
                else:
                    s3_key = parts
            elif bucket_name and f"/{bucket_name}/" in file_url:
                s3_key = file_url.split(f"/{bucket_name}/", 1)[1]
            elif bucket_name and bucket_name in file_url:
                s3_key = file_url.split(f"{bucket_name}/", 1)[1]
            else:
                s3_key = file_url
            
            presigned_url = s3_client.generate_presigned_url(
                'get_object',
                Params={'Bucket': bucket_name, 'Key': s3_key},
                ExpiresIn=expiration
            )
            
            return presigned_url
                    
        except Exception as e:
            raise Exception(f"Error generating presigned URL: {str(e)}")
