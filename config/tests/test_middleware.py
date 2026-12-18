from http import HTTPStatus


def test_healthz_answers_for_unknown_host(client):
    # probes send the pod IP as Host and ALLOWED_HOSTS would reject it
    response = client.get("/healthz/", HTTP_HOST="10.1.2.3")
    assert response.status_code == HTTPStatus.OK
    assert response.content == b"ok"
