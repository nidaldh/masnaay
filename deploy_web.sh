#!/bin/bash

# Build the Flutter web application
echo "Building Flutter web app..."
flutter build web --release --no-tree-shake-icons

# Check if build was successful
if [ $? -eq 0 ]; then
    echo "Build successful. Deploying to backend..."
    
    # Define source and destination
    SOURCE="build/web/"
    DEST="/Users/nidaldh98/code/larvel/mahali-backend/public/"
    
    # Ensure destination exists
    mkdir -p "$DEST"
    
    # Copy files
    # Using cp -R to copy recursively. 
    # We are NOT using --delete to avoid removing existing Laravel files in public/
    cp -R "$SOURCE"* "$DEST"
    
    echo "Deployment complete!"
    echo "Files copied to: $DEST"
else
    echo "Flutter build failed. Deployment aborted."
    exit 1
fi
