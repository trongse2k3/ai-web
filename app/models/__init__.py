from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()

# Import all models
from app.models.role import Role
from app.models.user import User
from app.models.weapon import Weapon
from app.models.class_model import Class
from app.models.class_enrollment import ClassEnrollment
from app.models.class_schedule import ClassSchedule
from app.models.martial_routine import MartialRoutine
from app.models.assignment import Assignment
from app.models.training_video import TrainingVideo
from app.models.manual_evaluation import ManualEvaluation
from app.models.training_history import TrainingHistory
from app.models.notification import Notification
from app.models.exam import Exam
from app.models.exam_result import ExamResult
from app.models.feedback import Feedback
from app.models.auth_token import AuthToken

__all__ = [
    'db', 'Role', 'User', 'Weapon', 'Class', 'ClassEnrollment',
    'ClassSchedule', 'MartialRoutine', 'Assignment', 'TrainingVideo',
    'ManualEvaluation', 'TrainingHistory', 'Notification', 'Exam',
    'ExamResult', 'Feedback', 'AuthToken'
]

