from app import db
from app.models.training_video import TrainingVideo
from app.models.assignment import Assignment
from app.services.ai_client_service import AIClientService
from flask import current_app
import threading


class WeaponDetectionService:

    @staticmethod
    def _detect_core(video_id: int, app=None):
        if app is None:
            try:
                app = current_app._get_current_object()
            except RuntimeError:
                from app import create_app
                app = create_app()
        
        with app.app_context():
            video = None
            try:
                video = TrainingVideo.query.get(video_id)
                if not video or not video.video_url:
                    return

                video_url = video.video_url
                detection_result = AIClientService.detect_weapon(video_url)
                detected_weapon = detection_result.get('detected_weapon')
                expected_weapon = None
                weapon_match = False
                
                if video.assignment_id:
                    assignment = Assignment.query.get(video.assignment_id)
                    if assignment and assignment.routine and assignment.routine.weapon:
                        expected_weapon = assignment.routine.weapon.weapon_name_vi or assignment.routine.weapon.weapon_name_en
                        if detected_weapon and expected_weapon:
                            weapon_match = (detected_weapon.lower().strip() == expected_weapon.lower().strip())
                
                if detected_weapon == 'Thương' and expected_weapon == 'Giáo':
                    detected_weapon = 'Giáo'
                    weapon_match = True
                elif detected_weapon == 'Giáo' and expected_weapon == 'Thương':
                    detected_weapon = 'Thương'
                    weapon_match = True
                
                video.detected_weapon = detected_weapon
                video.weapon_match_status = 'matched' if weapon_match else 'mismatched' if expected_weapon else 'pending'
                db.session.commit()

            except Exception as e:
                db.session.rollback()
                print(f"[WeaponDetectionService] ERROR: {e}", flush=True)
                import traceback
                traceback.print_exc()

    @staticmethod
    def detect_async(video_id: int):
        try:
            try:
                app = current_app._get_current_object()
            except RuntimeError:
                from app import create_app
                app = create_app()
            
            t = threading.Thread(
                target=WeaponDetectionService._detect_core,
                args=(video_id, app),
                daemon=True
            )
            t.start()
        except Exception as e:
            try:
                app = current_app._get_current_object()
            except RuntimeError:
                from app import create_app
                app = create_app()
            WeaponDetectionService._detect_core(video_id, app)
