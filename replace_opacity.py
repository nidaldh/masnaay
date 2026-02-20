import os
import re

def replace_opacity_with_alpha(directory):
    """
    Replaces withOpacity(x) with withAlpha((x) * 10) in all .dart files
    within the specified directory.
    """
    for root, _, files in os.walk(directory):
        for filename in files:
            if filename.endswith(".dart"):
                filepath = os.path.join(root, filename)
                try:
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                    
                    # Regex to find withOpacity(x) and capture x.
                    # The (.*?) part is a non-greedy match for any characters inside the parentheses.
                    # The r'...' syntax creates a raw string, which is good practice for regex patterns.
                    # \1 in the replacement string refers to the first captured group (the content of x).
                    # We wrap \1 in parentheses, i.e., (\1), to ensure that if x is an expression,
                    # the multiplication by 10 applies to the result of that expression.
                    new_content = re.sub(r'withOpacity\((.*?)\)', r'withAlpha((\1) * 10)', content)
                    
                    if new_content != content:
                        with open(filepath, 'w', encoding='utf-8') as f:
                            f.write(new_content)
                        print(f"Updated: {filepath}")
                except Exception as e:
                    print(f"Error processing file {filepath}: {e}")

if __name__ == "__main__":
    # Assumes the script is run from the root of your Flutter project
    lib_directory = "lib" 
    
    if os.path.isdir(lib_directory):
        print(f"Starting replacement in directory: {os.path.abspath(lib_directory)}")
        replace_opacity_with_alpha(lib_directory)
        print("Replacement process finished.")
    else:
        print(f"Error: Directory '{lib_directory}' not found.")
        print("Please ensure you are running this script from the root of your project directory,")
        print("or modify the 'lib_directory' variable in the script to the correct path.")
