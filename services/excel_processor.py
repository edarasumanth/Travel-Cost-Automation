import pandas as pd
from utils.distance_calculator import calculate_distance


def process_excel(input_file_path, output_file_path):
    """
    Reads input Excel file, calculates distance between
    Source Address and Destination Address, and writes
    results back into the Distance column.
    """

    # Read Excel
    df = pd.read_excel(input_file_path)

    # Validate required columns
    required_columns = [
        "Employee Name",
        "Source Address",
        "Destination Address",
        "Distance",
    ]

    for col in required_columns:
        if col not in df.columns:
            raise Exception(f"Missing column: {col}")

    # 🔹 IMPORTANT FIX:
    # Force Distance column to accept both numbers and text
    df["Distance"] = df["Distance"].astype("object")

    # Process each row
    for index, row in df.iterrows():
        distance = calculate_distance(row["Source Address"], row["Destination Address"])

        df.at[index, "Distance"] = distance

    # Write output Excel
    df.to_excel(output_file_path, index=False)
