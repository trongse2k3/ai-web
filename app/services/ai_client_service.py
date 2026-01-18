import requests
import os
from flask import current_app
from app.utils.storage_service import StorageService


class AIClientService:
    
    @staticmethod
    def _get_ai_server_url():
        url = os.getenv('AI_SERVER_URL', 'http://localhost:5001')
        return url.rstrip('/')
    
    @staticmethod
    def _get_endpoint_url(path: str) -> str:
        ai_server_url = AIClientService._get_ai_server_url()
        return f"{ai_server_url}/{path.lstrip('/')}"
    
    @staticmethod
    def detect_weapon(video_url: str) -> dict:
        endpoint = AIClientService._get_endpoint_url("weapon/detect")
        
        try:
            # Nếu là Supabase URL, gửi URL trực tiếp
            if video_url.startswith('https://') and 'supabase.co' in video_url:
                print(f"[AIClientService] Sending URL directly to AI server: {video_url}", flush=True)
                data = {'video_url': video_url}
                response = requests.post(
                    endpoint,
                    data=data,
                    timeout=1200
                )
                response.raise_for_status()
                result = response.json()
                print(f"[AIClientService] Response JSON: {result}", flush=True)
                return result
            
            # Nếu là local file, upload như cũ
            video_file_path = video_url
            video_filename = os.path.basename(video_file_path)
            if not video_filename or not video_filename.endswith(('.mp4', '.avi', '.mov')):
                video_filename = 'video.mp4'
            
            print(f"[AIClientService] Calling endpoint: {endpoint}", flush=True)
            print(f"[AIClientService] Video file: {video_filename}", flush=True)
            
            with open(video_file_path, 'rb') as f:
                files = {'video': (video_filename, f, 'video/mp4')}
                data = {}
                response = requests.post(
                    endpoint,
                    files=files,
                    data=data,
                    timeout=1200
                )
            
            print(f"[AIClientService] Response status: {response.status_code}", flush=True)
            if response.status_code != 200:
                print(f"[AIClientService] Response text: {response.text[:500]}", flush=True)
            
            response.raise_for_status()
            result = response.json()
            print(f"[AIClientService] Response JSON: {result}", flush=True)
            return result
            
        except requests.exceptions.RequestException as e:
            print(f"[AIClientService] Error: {e}", flush=True)
            if hasattr(e, 'response') and e.response is not None:
                print(f"[AIClientService] Response: {e.response.text[:500]}", flush=True)
            raise Exception(f"Failed to detect weapon: {str(e)}")
    
    @staticmethod
    def extract_template(video_url: str) -> dict:
        endpoint = AIClientService._get_endpoint_url("pose/extract-template")
        
        try:
            # Nếu là Supabase URL, gửi URL trực tiếp
            if video_url.startswith('https://') and 'supabase.co' in video_url:
                print(f"[AIClientService] Sending URL directly to AI server: {video_url}", flush=True)
                data = {'video_url': video_url}
                response = requests.post(
                    endpoint,
                    data=data,
                    timeout=1800
                )
                response.raise_for_status()
                return response.json()
            
            # Nếu là local file, upload như cũ
            video_file_path = video_url
            video_filename = os.path.basename(video_file_path)
            if not video_filename or not video_filename.endswith(('.mp4', '.avi', '.mov')):
                video_filename = 'video.mp4'
            
            with open(video_file_path, 'rb') as f:
                files = {'video': (video_filename, f, 'video/mp4')}
                data = {}
                response = requests.post(
                    endpoint,
                    files=files,
                    data=data,
                    timeout=1800
                )
            
            response.raise_for_status()
            return response.json()
            
        except requests.exceptions.RequestException as e:
            print(f"[AIClientService] Error: {e}", flush=True)
            raise Exception(f"Failed to extract template: {str(e)}")
    
    @staticmethod
    def score_pose(student_video_url: str, teacher_video_url: str) -> dict:
        endpoint = AIClientService._get_endpoint_url("pose/score")
        
        try:
            # Nếu là URL (Supabase), gửi URL trực tiếp
            if student_video_url.startswith('https://') and 'supabase.co' in student_video_url:
                if teacher_video_url.startswith('https://') and 'supabase.co' in teacher_video_url:
                    # Cả 2 đều là URL -> gửi URL
                    print(f"[AIClientService] Sending URLs directly to AI server", flush=True)
                    data = {
                        'student_video_url': student_video_url,
                        'teacher_video_url': teacher_video_url
                    }
                    response = requests.post(
                        endpoint,
                        data=data,
                        timeout=1800
                    )
                    response.raise_for_status()
                    return response.json()
            
            # Nếu là local file hoặc một trong 2 là local -> upload file như cũ
            temp_student_path = None
            temp_teacher_path = None
            try:
                if student_video_url.startswith('https://') and 'supabase.co' in student_video_url:
                    temp_student_path = StorageService.download_file_to_temp(student_video_url)
                    student_file_path = temp_student_path
                else:
                    student_file_path = student_video_url
                
                if teacher_video_url.startswith('https://') and 'supabase.co' in teacher_video_url:
                    temp_teacher_path = StorageService.download_file_to_temp(teacher_video_url)
                    teacher_file_path = temp_teacher_path
                else:
                    teacher_file_path = teacher_video_url
                
                with open(student_file_path, 'rb') as sv, open(teacher_file_path, 'rb') as tv:
                    files = {
                        'student_video': ('student.mp4', sv, 'video/mp4'),
                        'teacher_video': ('teacher.mp4', tv, 'video/mp4')
                    }
                    data = {}
                    response = requests.post(
                        endpoint,
                        files=files,
                        data=data,
                        timeout=1800
                    )
                
                response.raise_for_status()
                return response.json()
            finally:
                if temp_student_path and os.path.exists(temp_student_path):
                    os.remove(temp_student_path)
                if temp_teacher_path and os.path.exists(temp_teacher_path):
                    os.remove(temp_teacher_path)
            
        except requests.exceptions.RequestException as e:
            print(f"[AIClientService] Error: {e}", flush=True)
            raise Exception(f"Failed to score pose: {str(e)}")

