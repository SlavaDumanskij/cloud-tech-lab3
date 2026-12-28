import app as app_module


def test_empty_note_rejected(monkeypatch):
    def fake_init():
        return None
    monkeypatch.setattr(app_module,'init_db',fake_init)
    client=app_module.app.test_client()
    resp=client.post('/api/notes',json={'text':'   '})
    assert resp.status_code==400
