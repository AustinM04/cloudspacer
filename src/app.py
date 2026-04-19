import os
import json
from flask import Flask, request, redirect, url_for
from werkzeug.utils import secure_filename
import logging


# where project folders will be stored
UPLOAD_FOLDER = './uploads/'
PROJECTS_FOLDER = './projects/'
ROUTES_FILE = '/app/data/routes.json'
ALLOWED_EXTENSIONS = {'zip'}

app = Flask(__name__)
app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
app.config['PROJECTS_FOLDER'] = PROJECTS_FOLDER

logger = logging.getLogger(__name__)
# make sure folder exists
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

# methods
def allowed_file(filename):
    return '.' in filename and \
           filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# endpoints
@app.route('/')
def home():
    return '''
    <h1>Home</h1>
    <a href="/upload">
        <button>Go to upload</button>
    </a>
    '''

@app.route('/upload', methods=['GET', 'POST'])
def upload():
    if request.method == 'POST':
        # check if the post request has the file part
        if 'file' not in request.files:
            return redirect(url_for("upload", status="empty"))

        file = request.files['file']

        # if no file selected
        if file.filename == "":
            return redirect(url_for("upload", status="empty"))

        # if not .zip
        if not allowed_file(file.filename):
            return redirect(url_for("upload", status="wrong_file"))

        # make sure file is safe and save
        filename = secure_filename(file.filename)
        codespace_name = filename.rsplit('.', 1)[0]
        file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))

        # redirect to polling status page
        return redirect(url_for("codespace_status", name=codespace_name))

    # capture message if exists
    status = request.args.get("status", "")

    # decode message
    message = ""
    if status == "empty":
        message = "No file selected"
    elif status == "wrong_file":
        message = "Only .zip allowed"

    return f'''
    <!doctype html>
    <title>Upload new File</title>
    <h1>Upload new File</h1>
    <h4>{message}</h4>
    <form method=post enctype=multipart/form-data>
      <input type=file name=file>
      <input type=submit value=Upload>
    </form>
    '''

@app.route('/status/<name>')
def codespace_status(name):
    return f'''
    <!doctype html>
    <title>Setting up your codespace</title>
    <h1>Setting up your codespace...</h1>
    <p>This usually takes about 30 seconds.</p>
    <p id="msg">Waiting for container to start...</p>
    <script>
        const poll = setInterval(async () => {{
            const res = await fetch('/api/status/{name}');
            const data = await res.json();
            if (data.status === 'running') {{
                clearInterval(poll);
                document.getElementById('msg').textContent = 'Ready! Redirecting...';
                window.location.href = data.url;
            }}
        }}, 2000);
    </script>
    '''

@app.route('/api/status/<name>')
def api_status(name):
    try:
        with open(ROUTES_FILE, 'r') as f:
            routes = json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        routes = {}

    if name in routes:
        return {'status': 'running', 'url': f'/dev/{name}/'}
    return {'status': 'pending'}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
