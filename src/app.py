import os
from flask import Flask, flash, request, redirect, url_for
from werkzeug.utils import secure_filename
import logging


# where project folders will be stored
UPLOAD_FOLDER = './uploads/'
PROJECTS_FOLDER = './projects/'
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
        file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
        
        # reload page with success message
        return redirect(url_for("upload", status="success"))
    
    # capture message if exists
    status = request.args.get("status", "")

    # decode message
    message = ""
    if status == "success":
        message = "Upload successful"
    elif status == "empty":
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

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)