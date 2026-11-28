from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.http import JsonResponse
from django.urls import path


def health(request):
    return JsonResponse({'status': 'ok'})


urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/health/', health, name='health'),
]

# Uploads are served by nginx in production; static() is a no-op when DEBUG is off
urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
