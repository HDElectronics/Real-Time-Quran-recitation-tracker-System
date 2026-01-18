"""
Main entry point for Quran recitation tracker Application
"""
import eventlet
from eventlet import wsgi
from backend.app import app

if __name__ == '__main__':
    print("Starting Quran AI Server on http://0.0.0.0:7860")
    wsgi.server(eventlet.listen(('0.0.0.0', 7860)), app)
