#!/bin/bash

PROJECT_ID="bikechain-495815"
REGION="europe-west1"

echo "Setting all services to sleep..."

gcloud run services update account-service --region=$REGION --project=$PROJECT_ID --min-instances=0 &
gcloud run services update bike-service --region=$REGION --project=$PROJECT_ID --min-instances=0 &
gcloud run services update ride-service --region=$REGION --project=$PROJECT_ID --min-instances=0 &
gcloud run services update profile-service --region=$REGION --project=$PROJECT_ID --min-instances=0 &

wait
echo "All backend services set to sleep (will power down after ~15m of silence)."
