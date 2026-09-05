#!/bin/bash

PROJECT_ID="bikechain-495815"
REGION="europe-west1"

echo "Waking up all services..."

gcloud run services update account-service --region=$REGION --project=$PROJECT_ID --min-instances=1 &
gcloud run services update bike-service --region=$REGION --project=$PROJECT_ID --min-instances=1 &
gcloud run services update ride-service --region=$REGION --project=$PROJECT_ID --min-instances=1 &
gcloud run services update profile-service --region=$REGION --project=$PROJECT_ID --min-instances=1 &

wait
echo "All backend services are warm and ready for testing."
