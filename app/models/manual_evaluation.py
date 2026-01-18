from . import db
from datetime import datetime

class ManualEvaluation(db.Model):
    __tablename__ = 'manual_evaluations'
    
    evaluation_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    video_id = db.Column(db.Integer, db.ForeignKey('training_videos.video_id', ondelete='CASCADE'), nullable=False)
    instructor_id = db.Column(db.Integer, db.ForeignKey('users.user_id', ondelete='RESTRICT'), nullable=False)
    overall_score = db.Column(db.Numeric(5, 2), nullable=False)
    comments = db.Column(db.Text)
    strengths = db.Column(db.Text)
    improvements_needed = db.Column(db.Text)
    is_passed = db.Column(db.Boolean)
    evaluation_method = db.Column(db.String(20), nullable=False, default='manual', server_default='manual')
    evaluated_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    
    # Constraints
    __table_args__ = (
        db.CheckConstraint(db.and_(overall_score >= 0, overall_score <= 100), name='chk_evaluations_overall'),
        db.Index('idx_evaluations_video', 'video_id'),
        db.Index('idx_evaluations_instructor', 'instructor_id'),
        db.Index('idx_evaluations_date', 'evaluated_at'),
    )
