from app import db
from app.models.training_video import TrainingVideo
from app.models.manual_evaluation import ManualEvaluation
from app.models.assignment import Assignment
from app.services.ai_client_service import AIClientService
from flask import current_app
import threading
import sys


class AIGradingService:
    
    @staticmethod
    def _grade_core(video_id: int, app=None):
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
                if not video or not video.assignment_id:
                    return
                
                assignment = Assignment.query.get(video.assignment_id)
                if not assignment or not assignment.instructor_video_url:
                    return
                
                teacher_video_url = assignment.instructor_video_url
                student_video_url = video.video_url
                
                if not student_video_url or not teacher_video_url:
                    return
                
                result = AIClientService.score_pose(student_video_url, teacher_video_url)

                total_score = result.get('total_score', 0)
                feedback_text = result.get('feedback', '')
                dtw_distance = result.get('dtw_distance', 0)
                motion_ratio = result.get('motion_ratio', 0)
                
                comments_parts = [feedback_text]
                if dtw_distance > 0:
                    comments_parts.append(f"\nDTW Distance: {dtw_distance:.3f}")
                if motion_ratio > 0:
                    comments_parts.append(f"Motion Ratio: {motion_ratio:.2f}")
                comments = "\n".join(comments_parts)
                
                from app.utils.helpers import get_vietnam_time
                existing = ManualEvaluation.query.filter_by(
                    video_id=video_id,
                    evaluation_method='ai'
                ).first()
                
                if existing:
                    existing.overall_score = total_score
                    existing.comments = comments
                    existing.evaluated_at = get_vietnam_time()
                else:
                    evaluation = ManualEvaluation(
                        video_id=video_id,
                        instructor_id=assignment.assigned_by,
                        overall_score=total_score,
                        comments=comments,
                        evaluation_method='ai',
                        evaluated_at=get_vietnam_time()
                    )
                    db.session.add(evaluation)
                
                video.processing_status = 'completed'
                video.processed_at = get_vietnam_time()
                db.session.commit()
                
            except Exception as e:
                db.session.rollback()
                print(f"[AIGradingService] ERROR grading video {video_id}: {e}", flush=True)
                import traceback
                traceback.print_exc()
    
    @staticmethod
    def grade_async(video_id: int):
        try:
            try:
                app = current_app._get_current_object()
            except RuntimeError:
                from app import create_app
                app = create_app()
            
            t = threading.Thread(
                target=AIGradingService._grade_core,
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
            AIGradingService._grade_core(video_id, app)
