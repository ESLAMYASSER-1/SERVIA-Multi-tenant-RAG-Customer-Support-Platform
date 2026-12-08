#!/usr/bin/env bash
set -e

echo "Starting Docker services..."
cd docker
docker compose up -d

echo "Installing Python dependencies..."
cd ../ 
source .venv3.10/bin/activate 

pip install -r requirements.txt

echo "Fixing cryptography / GLIBC issue..."
pip uninstall cryptography -y
pip install "cryptography<42"

#echo "Setting HuggingFace cache..."
#export HF_HOME=~/cache

echo "Initializing MongoDB..."
docker exec -i <Mongo_DB_Name> mongosh -u admin -p admin123 <<EOF
use <DB_Name>
db.ADMIN.insertOne({Role: "admin", Name: "<Name>", Password: "<Password>"})
EOF

echo "Starting FastAPI app..."
cd src
uvicorn main:app --host 0.0.0.0 --port 5000
