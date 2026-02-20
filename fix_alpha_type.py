import os
import re

def calculate_and_replace_alpha(match_obj):
    expression_str = match_obj.group(1).strip()
    try:
        # Try to evaluate the expression_str as a float
        value = float(expression_str)
        # Calculate (value * 10) and convert to int (truncation)
        calculated_int_alpha = int(value * 10)
        return f'withAlpha({calculated_int_alpha})'
    except ValueError:
        # If expression_str is not a simple number (e.g., a variable, or complex expression)
        # fall back to the .toInt() Dart method to ensure it becomes an int.
        return f'withAlpha((({expression_str}) * 10).toInt())'

def fix_alpha_type_in_files(directory):
    """
    Replaces withAlpha((expression) * 10) with a calculated integer alpha value
    (e.g., withAlpha(5) if expression was "0.5") or with
    withAlpha(((expression) * 10).toInt()) if the expression is not a simple number.
    This applies to all .dart files within the specified directory.
    """
    # Regex to find withAlpha((expression_from_opacity) * 10)
    # It captures the 'expression_from_opacity' part.
    pattern = re.compile(r'withAlpha\\(\\(.*?\\) \\* 10\\)')

    for root, _, files in os.walk(directory):
        for filename in files:
            if filename.endswith(".dart"):
                filepath = os.path.join(root, filename)
                try:
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                    
                    # Use the replacement function
                    new_content = pattern.sub(calculate_and_replace_alpha, content)
                    
                    if new_content != content:
                        with open(filepath, 'w', encoding='utf-8') as f:
                            f.write(new_content)
                        print(f"Updated alpha calculation in: {filepath}")
                except Exception as e:
                    print(f"Error processing file {filepath}: {e}")

if __name__ == "__main__":
    lib_directory = "lib"  # Target directory
    
    if os.path.isdir(lib_directory):
        print(f"Starting type fix for withAlpha in directory: {os.path.abspath(lib_directory)}")
        fix_alpha_type_in_files(lib_directory)
        print("Alpha type fixing process finished.")
    else:
        print(f"Error: Directory \'{lib_directory}\' not found.")
        print("Please ensure you are running this script from the root of your project directory,")
        print("or modify the \'lib_directory\' variable in the script to the correct path.")
