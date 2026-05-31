import pandas as pd

# Excel file path
excel_file = r"F:\assessment_sokhna\PortOps_Assessment\PortOps_SourceData.xlsx"

# Read all sheets
all_sheets = pd.read_excel(excel_file, sheet_name=None)

# Print sheet names
print("Sheets found:")
for sheet_name in all_sheets.keys():
    print(sheet_name)

# Loop through sheets~
for sheet_name, df in all_sheets.items():
    print(f"\n===== {sheet_name} =====")
    print(df.head())

    # Optional: save each sheet as CSV
    output_file = f"{sheet_name}.csv"
    df.to_csv(output_file, index=False)

print("\nAll sheets extracted successfully.")