
import sys

def replace_text_in_file(file_path, old_string, new_string):
    try:
        with open(file_path, 'r') as file:
            file_content = file.read()
        
        new_content = file_content.replace(old_string, new_string)
        
        with open(file_path, 'w') as file:
            file.write(new_content)
            
        print(f"Successfully replaced text in '{file_path}'.")
    except FileNotFoundError:
        print(f"Error: File not found at '{file_path}'")
    except Exception as e:
        print(f"An error occurred: {e}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python replace_text_in_file.py <file_path>")
        sys.exit(1)

    file_to_modify = sys.argv[1]
    
    old_text = input("Enter the text to replace: ")
    new_text = input("Enter the new text: ")
    
    replace_text_in_file(file_to_modify, old_text, new_text)
