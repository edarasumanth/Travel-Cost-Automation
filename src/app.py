from flask import Flask, render_template, request, send_file
import os
from services.excel_processor import process_excel

app = Flask(__name__)

UPLOAD_FOLDER = "uploads"
os.makedirs(UPLOAD_FOLDER, exist_ok=True)


@app.route("/", methods=["GET", "POST"])
def upload_excel():
    if request.method == "POST":
        uploaded_file = request.files["file"]

        if uploaded_file.filename == "":
            return "No file selected"

        input_path = os.path.join(UPLOAD_FOLDER, uploaded_file.filename)
        output_path = os.path.join(UPLOAD_FOLDER, "output.xlsx")

        uploaded_file.save(input_path)

        process_excel(input_path, output_path)

        return send_file(output_path, as_attachment=True)

    return render_template("upload.html")


if __name__ == "__main__":
    app.run(debug=True)
