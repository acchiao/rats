from django.http import HttpResponse


def health_check_middleware(get_response):
    """Answer /healthz/ for Kubernetes probes before host validation and the HTTPS redirect."""

    def middleware(request):
        if request.path == "/healthz/":
            return HttpResponse("ok")
        return get_response(request)

    return middleware
