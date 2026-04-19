import os
import json
import time
from flask import Flask, request, redirect, url_for, render_template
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

def allowed_file(filename):
    return '.' in filename and \
           filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

@app.route('/')
def home():
    return render_template('home.html')

@app.route('/upload', methods=['GET', 'POST'])
def upload():
    if request.method == 'POST':
        if 'file' not in request.files:
            return render_template('upload.html', error='No file selected.')

        file = request.files['file']

        if file.filename == '':
            return render_template('upload.html', error='No file selected.')

        if not allowed_file(file.filename):
            return render_template('upload.html', error='Only .zip files are allowed.')

        filename = secure_filename(file.filename)
        codespace_name = filename.rsplit('.', 1)[0]
        file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))

        return redirect(url_for('codespace_status', name=codespace_name))

    return render_template('upload.html')

@app.route('/status/<name>')
def codespace_status(name):
    return render_template('status.html', name=name)

@app.route('/api/status/<name>')
def api_status(name):
    try:
        with open(ROUTES_FILE, 'r') as f:
            routes = json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        routes = {}

    if name in routes:
        time.sleep(5)
        return {'status': 'running', 'url': f'/dev/{name}/'}
    return {'status': 'pending'}

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
