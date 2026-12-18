from celery import shared_task

from .models import User


@shared_task
def get_users_count():
    """Return the user count, used to smoke-test the Celery worker."""
    return User.objects.count()
