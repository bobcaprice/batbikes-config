echo "Starting deployment..."

PROJECT_ID="<project-id>"
SA="<cloud-user>"
REGISTRY="europe-west1-docker.pkg.dev/$PROJECT_ID/batbikes"
REGION="europe-west1"
REPOS="/Users/gnash/development/repos"
MONGODB_URI=<db-url>
BATBIKES_GCP_BUCKET_NAME="<bucket>"
ACCOUNT_URL="https://account-service-811508269045.europe-west1.run.app"
MAPBOX_ACCESS_TOKEN=<token>
RSA_PRIVATE_KEY="<key>"
RSA_PUBLIC_KEY="<key>"

docker build --platform linux/amd64 \
  -t $REGISTRY/account-service:latest \
  $REPOS/batbikes-account
docker push $REGISTRY/account-service:latest

# bike-service
docker build --platform linux/amd64 \
  -t $REGISTRY/bike-service:latest \
  $REPOS/batbikes-bike
docker push $REGISTRY/bike-service:latest

# ride-service
docker build --platform linux/amd64 \
  -t $REGISTRY/ride-service:latest \
  $REPOS/batbikes-ride
docker push $REGISTRY/ride-service:latest

# profile-service
docker build --platform linux/amd64 \
  -t $REGISTRY/profile-service:latest \
  $REPOS/batbikes-profile
docker push $REGISTRY/profile-service:latest

gcloud run deploy account-service \
  --image $REGISTRY/account-service:latest \
  --service-account $SA --region=$REGION --port=9000 \
  --min-instances=1 \
  --set-env-vars="MONGODB_URI=${MONGODB_URI},SPRING_SECURITY_OAUTH2_AUTHORIZATIONSERVER_ISSUER=${ACCOUNT_URL},RSA_PRIVATE_KEY=${RSA_PRIVATE_KEY},RSA_PUBLIC_KEY=${RSA_PUBLIC_KEY}" \
  --project=$PROJECT_ID

gcloud run deploy bike-service \
  --image $REGISTRY/bike-service:latest \
  --service-account $SA --region=$REGION --port=9011 \
  --min-instances=1 \
  --set-env-vars="MONGODB_URI=${MONGODB_URI},SPRING_SECURITY_OAUTH2_RESOURCESERVER_JWT_ISSUER_URI=${ACCOUNT_URL},BATBIKES_GCP_BUCKET_NAME=${BATBIKES_GCP_BUCKET_NAME}" \
  --project=$PROJECT_ID

gcloud run deploy ride-service \
  --image $REGISTRY/ride-service:latest \
  --service-account $SA --region=$REGION --port=9012 \
  --min-instances=1 \
  --set-env-vars="MONGODB_URI=${MONGODB_URI},SPRING_SECURITY_OAUTH2_RESOURCESERVER_JWT_ISSUER_URI=${ACCOUNT_URL},BATBIKES_GCP_BUCKET_NAME=${BATBIKES_GCP_BUCKET_NAME},MAPBOX_ACCESS_TOKEN=${MAPBOX_ACCESS_TOKEN}" \
  --project=$PROJECT_ID

gcloud run deploy profile-service \
  --image $REGISTRY/profile-service:latest \
  --service-account $SA --region=$REGION --port=9010 \
  --min-instances=1 \
  --set-env-vars="MONGODB_URI=${MONGODB_URI},SPRING_SECURITY_OAUTH2_RESOURCESERVER_JWT_ISSUER_URI=${ACCOUNT_URL},BATBIKES_GCP_BUCKET_NAME=${BATBIKES_GCP_BUCKET_NAME}" \
  --project=$PROJECT_ID

echo "Deployment complete."
