from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, EmailStr
import boto3
from botocore.exceptions import ClientError
import os
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi import Request


app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # For production, replace with specific frontend URL
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],  # Explicitly list allowed methods
    allow_headers=["*"],
)

# DynamoDB setup
dynamodb = boto3.resource(
    "dynamodb",
    region_name=os.getenv("AWS_REGION", "eu-north-1"),
)

table_name = os.getenv("DYNAMODB_TABLE", "arpej_users")
table = dynamodb.Table(table_name)


class UserRegistration(BaseModel):
    email: EmailStr
    preferences: list[str]


@app.get("/")
def root():
    return {"status": "ok"}


@app.post("/register")
def register_user(data: UserRegistration):
    try:
        # Put item dans DynamoDB (email en clé primaire)
        table.put_item(
            Item={
                "email": data.email,
                "preferences": data.preferences
            }
        )
        return {"message": "Utilisateur enregistré avec succès"}
    except ClientError as e:
        raise HTTPException(status_code=500, detail=str(e))
