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
    allow_origins=["*"],  
    allow_credentials=True,
    allow_methods=["GET", "POST", "DELETE", "OPTIONS"],  
    allow_headers=["*"],
)

# DynamoDB setup
dynamodb = boto3.resource(
    "dynamodb",
    region_name=os.getenv("AWS_REGION", "eu-north-1"),
)

table_name = os.getenv("DYNAMODB_TABLE", "roofradar_users")
table = dynamodb.Table(table_name)


class UserRegistration(BaseModel):
    email: EmailStr
    preferences: list[str]


class UserUnsubscribe(BaseModel):
    email: EmailStr


@app.get("/")
def root():
    return {"status": "ok"}


@app.post("/register")
def register_user(data: UserRegistration):
    try:

        table.put_item(
            Item={
                "email": data.email,
                "preferences": data.preferences
            }
        )
        return {"message": "Utilisateur enregistré avec succès"}
    except ClientError as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.delete("/unsubscribe")
def unsubscribe_user(data: UserUnsubscribe):
    try:

        response = table.get_item(Key={"email": data.email})
        
        if "Item" not in response:
            raise HTTPException(
                status_code=404, 
                detail="Utilisateur non trouvé"
            )
        

        table.delete_item(Key={"email": data.email})
        
        return {"message": "Utilisateur désinscrit avec succès"}
    
    except ClientError as e:
        raise HTTPException(status_code=500, detail=str(e))
