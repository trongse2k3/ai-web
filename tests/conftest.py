"""
Shared fixtures for pytest tests
"""
import pytest
import random
import numpy as np
import logging
import os
from datetime import datetime
from app import create_app, db
from app.models.user import User
from app.models.role import Role
from app.models.class_model import Class
from app.models.martial_routine import MartialRoutine
from app.models.weapon import Weapon
from app.models.class_enrollment import ClassEnrollment
from datetime import timedelta

# Set random seed for reproducible tests
RANDOM_SEED = 42
random.seed(RANDOM_SEED)
np.random.seed(RANDOM_SEED)

# Setup logging to file
log_file = os.path.join(os.path.dirname(__file__), '..', 'logs_test.txt')
log_file = os.path.abspath(log_file)

os.makedirs(os.path.dirname(log_file), exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s [%(levelname)8s] %(filename)s:%(lineno)d - %(message)s',
    datefmt='%Y-%m-%d %H:%M:%S',
    handlers=[
        logging.FileHandler(log_file, mode='a', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger(__name__)


@pytest.hookimpl(tryfirst=True, hookwrapper=True)
def pytest_runtest_makereport(item, call):
    outcome = yield
    rep = outcome.get_result()
    
    test_file = os.path.basename(str(item.fspath))
    if item.cls:
        test_name = f"{item.cls.__name__}::{item.name}"
    else:
        test_name = item.name
    
    full_test_name = f"{test_file}::{test_name}"
    
    if rep.when == "call":
        if rep.outcome == "passed":
            logger.info(f"PASSED: {full_test_name}")
        elif rep.outcome == "failed":
            error_msg = str(rep.longrepr) if rep.longrepr else "Unknown error"
            logger.error(f"FAILED: {full_test_name}")
            logger.error(f"   Reason: {error_msg}")
            if hasattr(rep, 'call') and hasattr(rep.call, 'longrepr'):
                logger.error(f"   Traceback: {rep.call.longrepr}")
        elif rep.outcome == "skipped":
            skip_reason = getattr(rep, 'longrepr', 'No reason provided')
            logger.warning(f"SKIPPED: {full_test_name}")
            logger.warning(f"   Reason: {skip_reason}")
    
    return rep


@pytest.fixture(scope="session", autouse=True)
def setup_test_logging():
    from datetime import datetime
    logger.info("=" * 80)
    logger.info(f"TEST SESSION STARTED: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    logger.info("=" * 80)
    yield
    logger.info("=" * 80)
    logger.info(f"TEST SESSION ENDED: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    logger.info("=" * 80)


def pytest_sessionfinish(session, exitstatus):
    passed = session.testsfailed == 0 and session.testscollected > 0
    logger.info("")
    logger.info("=" * 80)
    logger.info("TEST SUMMARY")
    logger.info("=" * 80)
    logger.info(f"Total tests collected: {session.testscollected}")
    logger.info(f"Tests passed: {session.testscollected - session.testsfailed}")
    logger.info(f"Tests failed: {session.testsfailed}")
    logger.info(f"Exit status: {exitstatus}")
    logger.info(f"Session result: {'ALL TESTS PASSED' if passed else 'SOME TESTS FAILED'}")
    logger.info("=" * 80)
    logger.info(f"Log file location: {log_file}")
    logger.info("=" * 80)


@pytest.fixture(scope='session')
def app():
    """Create application for testing"""
    import os
    import time
    from dotenv import load_dotenv
    
    load_dotenv()
    
    use_sqlite = os.getenv('TEST_USE_SQLITE', 'true').lower() == 'true'
    
    if not use_sqlite:
        import pymysql
        
        db_name = os.getenv('TEST_DATABASE_NAME', 'AI_WRTS_TEST')
        db_host = os.getenv('TEST_DATABASE_HOST', 'localhost')
        db_user = os.getenv('TEST_DATABASE_USER', 'root')
        db_password = os.getenv('TEST_DATABASE_PASSWORD', 'password')
        db_port = int(os.getenv('TEST_DATABASE_PORT', '3306'))
        
        test_db_url = os.getenv('TEST_DATABASE_URL')
        
        if test_db_url:
            os.environ['DATABASE_URL'] = test_db_url
            db_uri_parts = test_db_url.replace('mysql+pymysql://', '').split('@')
            if len(db_uri_parts) == 2:
                user_pass = db_uri_parts[0].split(':')
                host_db = db_uri_parts[1].split('/')
                if len(user_pass) == 2:
                    db_user = user_pass[0]
                    db_password = user_pass[1]
                if len(host_db) == 2:
                    host_port = host_db[0].split(':')
                    db_host = host_port[0]
                    if len(host_port) == 2:
                        db_port = int(host_port[1])
                    db_name = host_db[1]
        else:
            db_uri_without_db = f'mysql+pymysql://{db_user}:{db_password}@{db_host}:{db_port}/'
            os.environ['DATABASE_URL'] = f'mysql+pymysql://{db_user}:{db_password}@{db_host}:{db_port}/{db_name}'
        
        try:
            conn = pymysql.connect(
                host=db_host,
                user=db_user,
                password=db_password,
                port=db_port,
                charset='utf8mb4'
            )
            cursor = conn.cursor()
            cursor.execute(f"CREATE DATABASE IF NOT EXISTS `{db_name}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
            conn.commit()
            cursor.close()
            conn.close()
        except Exception as e:
            print(f"Warning: Could not create database {db_name}: {e}")
            print("Make sure MySQL is running and credentials are correct")
        
        if not test_db_url:
            os.environ['DATABASE_URL'] = f'mysql+pymysql://{db_user}:{db_password}@{db_host}:{db_port}/{db_name}'
    
    os.environ['TESTING'] = 'True'
    
    from app.test_config import TestConfig
    
    app = create_app(config_class=TestConfig)
    
    with app.app_context():
        if not use_sqlite:
            time.sleep(2)
        else:
            from sqlalchemy import event
            from sqlalchemy.engine import Engine
            
            @event.listens_for(Engine, "connect")
            def set_sqlite_pragma(dbapi_conn, connection_record):
                cursor = dbapi_conn.cursor()
                cursor.execute("PRAGMA foreign_keys=ON")
                cursor.close()
        
        try:
            db.drop_all()
        except Exception:
            pass
        
        try:
            db.create_all()
        except Exception as e:
            if 'concurrent DDL' in str(e) or '1684' in str(e):
                if not use_sqlite:
                    time.sleep(5)
                db.create_all()
            else:
                raise
        
        yield app
        
        try:
            db.drop_all()
        except Exception:
            pass


@pytest.fixture(scope='function')
def client(app):
    """Create test client"""
    return app.test_client()


@pytest.fixture(scope='function')
def db_session(app):
    """Create database session for testing"""
    with app.app_context():
        # Clear all tables
        db.session.rollback()
        for table in reversed(db.metadata.sorted_tables):
            db.session.execute(table.delete())
        db.session.commit()
        
        yield db.session
        
        db.session.rollback()


@pytest.fixture
def seed_roles(db_session):
    """Seed basic roles"""
    roles = [
        Role(role_code='STUDENT', role_name='Student', description='Student role'),
        Role(role_code='INSTRUCTOR', role_name='Instructor', description='Instructor role'),
        Role(role_code='MANAGER', role_name='Manager', description='Manager role'),
        Role(role_code='ADMIN', role_name='Admin', description='Admin role')
    ]
    for role in roles:
        db.session.add(role)
    db.session.commit()
    return roles


@pytest.fixture
def sample_user(db_session, seed_roles):
    """Create sample user"""
    student_role = Role.query.filter_by(role_code='STUDENT').first()
    user = User(
        username='test_student',
        email='test@example.com',
        full_name='Test Student',
        role_id=student_role.role_id,
        is_active=True
    )
    user.set_password('password123')
    db.session.add(user)
    db.session.commit()
    return user


@pytest.fixture
def instructor_user(db_session, seed_roles):
    """Create instructor user"""
    instructor_role = Role.query.filter_by(role_code='INSTRUCTOR').first()
    user = User(
        username='instructor_test',
        email='instructor@test.com',
        full_name='Test Instructor',
        role_id=instructor_role.role_id,
        is_active=True
    )
    user.set_password('password123')
    db.session.add(user)
    db.session.commit()
    return user


@pytest.fixture
def manager_user(db_session, seed_roles):
    """Create manager user"""
    manager_role = Role.query.filter_by(role_code='MANAGER').first()
    user = User(
        username='manager_test',
        email='manager@test.com',
        full_name='Test Manager',
        role_id=manager_role.role_id,
        is_active=True
    )
    user.set_password('password123')
    db.session.add(user)
    db.session.commit()
    return user


@pytest.fixture
def admin_user(db_session, seed_roles):
    """Create admin user"""
    admin_role = Role.query.filter_by(role_code='ADMIN').first()
    user = User(
        username='admin_test',
        email='admin@test.com',
        full_name='Test Admin',
        role_id=admin_role.role_id,
        is_active=True
    )
    user.set_password('password123')
    db.session.add(user)
    db.session.commit()
    return user


@pytest.fixture
def sample_weapon(db_session):
    """Create sample weapon"""
    weapon = Weapon(
        weapon_code='SWORD',
        weapon_name_vi='Kiếm',
        weapon_name_en='Sword',
        is_active=True,
        display_order=1
    )
    db.session.add(weapon)
    db.session.commit()
    return weapon


@pytest.fixture
def sample_routine(db_session, instructor_user, sample_weapon):
    """Create sample routine"""
    routine = MartialRoutine(
        routine_code='ROUTINE001',
        routine_name='Test Routine',
        instructor_id=instructor_user.user_id,
        weapon_id=sample_weapon.weapon_id,
        level='beginner',
        difficulty_score=5.0,
        reference_video_url='/static/uploads/test_video.mp4',
        duration_seconds=60,
        total_moves=10,
        is_published=True,
        is_active=True,
        pass_threshold=70.0
    )
    db.session.add(routine)
    db.session.commit()
    return routine


@pytest.fixture
def approved_class(db_session, instructor_user, seed_roles, manager_user):
    """Create approved class"""
    class_obj = Class(
        class_code='CLASS001',
        class_name='Test Class',
        description='Test class description',
        instructor_id=instructor_user.user_id,
        level='beginner',
        max_students=20,
        start_date=datetime.now().date(),
        end_date=(datetime.now() + timedelta(days=30)).date(),
        approval_status='approved',
        approved_by=manager_user.user_id,
        approved_at=datetime.now(),
        is_active=True
    )
    db.session.add(class_obj)
    db.session.commit()
    return class_obj


@pytest.fixture
def pending_class(db_session, instructor_user):
    """Create pending class proposal"""
    class_obj = Class(
        class_code='CLASS002',
        class_name='Pending Class',
        description='Pending class description',
        instructor_id=instructor_user.user_id,
        level='intermediate',
        max_students=15,
        start_date=datetime.now().date(),
        approval_status='pending',
        is_active=False
    )
    db.session.add(class_obj)
    db.session.commit()
    return class_obj

