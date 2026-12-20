import os

HOST = os.environ.get("HOST", "http://127.0.0.1:8080").rstrip("/")
MONGODB_DATABASE = os.environ.get("MONGODB_DATABASE", "urlshortener")
MONGODB_COLLECTION_URL = "url_mappings"
MONGODB_COLLECTION_USER = "user_details"
