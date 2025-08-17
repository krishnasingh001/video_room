#!/bin/bash

echo "🚀 Starting BBB Simple Meeting Platform..."

# Check if Ruby is installed
if ! command -v ruby &> /dev/null; then
    echo "❌ Ruby is not installed. Please install Ruby 3.2.1 or higher."
    exit 1
fi

# Check if bundle is installed
if ! command -v bundle &> /dev/null; then
    echo "📦 Installing bundler..."
    gem install bundler
fi

# Install dependencies if needed
if [ ! -f "Gemfile.lock" ]; then
    echo "📦 Installing dependencies..."
    bundle install
fi

echo "🌐 Starting the application..."
echo "📍 Access the application at: http://localhost:3000"
echo "🛑 Press Ctrl+C to stop the server"
echo ""

# Start the application
ruby app.rb
