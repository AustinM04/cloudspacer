from app import allowed_file


def test_allowed_file_zip():
    assert allowed_file("project.zip") is True


def test_allowed_file_uppercase_zip():
    assert allowed_file("project.ZIP") is True


def test_allowed_file_reject_txt():
    assert allowed_file("notes.txt") is False


def test_allowed_file_reject_py():
    assert allowed_file("script.py") is False


def test_allowed_file_no_extension():
    assert allowed_file("noextension") is False
