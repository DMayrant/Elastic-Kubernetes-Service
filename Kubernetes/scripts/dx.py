import json
import boto3 
import sys
import logging

from botocore.exceptions import ClientError 
from datetime import datetime, timezone

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

region_names = [
    "us-east-1",
    "eu-west-2"
]

for region in region_names:
    logger.info("Checking Direct Connect for region: %s", region)

    directconnect = boto3.client('directconnect', region_name=region)

    response = directconnect.describe_connections(
        maxResults=100
    )

    print(json.dumps(response, indent=4, default=str))