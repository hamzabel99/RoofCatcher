from fastapi import FastAPI, HTTPException, Request
from pydantic import BaseModel, EmailStr
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse, RedirectResponse
import boto3
import os
import secrets
from datetime import datetime
from botocore.exceptions import ClientError
from boto3.dynamodb.conditions import Attr



app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # En prod, restreindre à ["https://roofradar.xyz"]
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# DynamoDB setup
region = os.getenv("AWS_REGION", "eu-west-3")
dynamodb = boto3.resource("dynamodb", region_name=region)

user_table = dynamodb.Table(os.getenv("DYNAMODB_TABLE", "roofradar_users"))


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
        token = secrets.token_urlsafe(32)

        user_table.put_item(Item={
            "email": data.email,
            "preferences": data.preferences,
            "token": token,
            "created_at": datetime.utcnow().isoformat(),
            "confirmed": False  

        })

        send_confirmation_email(data.email, token)
        return {"message": "Un email de confirmation a été envoyé."}

    except ClientError as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/confirm")
def confirm_email(token: str):
    try:
        # Chercher l'utilisateur avec le token
        response = user_table.scan(
            FilterExpression=Attr("token").eq(token)
        )
        items = response.get("Items", [])
        if not items:
            raise HTTPException(status_code=404, detail="Lien invalide ou expiré.")

        item = items[0]

        # Mettre confirmed à True
        user_table.update_item(
            Key={"email": item["email"]},
            UpdateExpression="SET confirmed = :val",
            ExpressionAttributeValues={":val": True}
        )

        return RedirectResponse(url="https://roofradar.xyz/confirmed.html")

    except ClientError as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.delete("/unsubscribe")
def unsubscribe_user(data: UserUnsubscribe):
    try:
        response = user_table.get_item(Key={"email": data.email})
        if "Item" not in response:
            raise HTTPException(status_code=404, detail="Utilisateur non trouvé")

        user_table.delete_item(Key={"email": data.email})
        return {"message": "Utilisateur désinscrit avec succès"}

    except ClientError as e:
        raise HTTPException(status_code=500, detail=str(e))


def send_confirmation_email(email: str, token: str):
    ses = boto3.client("ses", region_name=region)
    confirm_link = f"https://api.roofradar.xyz/confirm?token={token}"
    try:
        ses.send_email(
            Source="no-reply@roofradar.xyz",
            Destination={"ToAddresses": [email]},
            Message={
                "Subject": {"Data": "Confirmez votre inscription à RoofRadar"},
                "Body": {
                    "Text": {
                        "Data": f"Merci de confirmer votre inscription : {confirm_link}"
                    }
                }
            }
        )
    except ClientError as e:
        print("Erreur d'envoi email :", e)
