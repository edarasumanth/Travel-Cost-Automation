import logging

logging.basicConfig(
    filename="app.log",
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)


import os
import sys
from datetime import datetime
from flask import Flask, render_template, request, send_file, flash, redirect, url_for

# ================================
# Runtime-safe base paths
# ================================

def get_base_path():
    """
    Returns correct base path for:
    - Normal Python run
    - PyInstaller EXE
    """
    if getattr(sys, 'frozen', False):
        return os.path.dirname(sys.executable)
    return os.path.dirname(os.path.abspath(__file__))


def get_downloads_folder():
    """
    Returns user's Downloads folder (Windows / Linux / macOS)
    """
    if sys.platform == "win32":
        return os.path.join(os.environ["USERPROFILE"], "Downloads")
    return os.path.join(os.path.expanduser("~"), "Downloads")


BASE_PATH = get_base_path()
DOWNLOADS_FOLDER = get_downloads_folder()

# ================================
# Flask app initialization
# ================================

app = Flask(
    __name__,
    template_folder="templates",
    static_folder="static"
)

app.secret_key = "travel-cost-automation-secret"

# ================================
# Import your business logic
# ================================

from services.excel_processor import process_excel   # noqa: E402

# ================================
# Routes
# ================================

@app.route("/", methods=["GET"])
def index():
    return render_template("upload.html")


@app.route("/upload", methods=["POST"])
def upload_excel():
    try:
        if "file" not in request.files:
            flash("No file uploaded")
            return redirect(url_for("index"))

        file = request.files["file"]

        if file.filename == "":
            flash("No file selected")
            return redirect(url_for("index"))

        # Create output filename in Downloads
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        output_filename = f"travel_cost_output_{timestamp}.xlsx"
        output_path = os.path.join(DOWNLOADS_FOLDER, output_filename)

        # Process Excel (your existing logic)
        process_excel(file, output_path)

        flash(f"File created successfully in Downloads: {output_filename}")

        return send_file(
            output_path,
            as_attachment=True,
            download_name=output_filename
        )

    except Exception as e:
        app.logger.exception("Error processing file")
        flash(f"Error: {str(e)}")
        return redirect(url_for("index"))


# ================================
# App entry point
# ================================

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)
