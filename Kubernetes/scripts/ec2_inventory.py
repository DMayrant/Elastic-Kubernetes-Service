import json
import boto3 
import logging
import sys

 
from botocore.exceptions import ClientError 
from datetime import datetime, timezone 

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

region_name = "us-east-1"

ec2 = boto3.client("ec2", region_name=region_name)

response = ec2.describe_instances(
    InstanceIds=[
        'i-0b4b06f1e0ae58885',
        'i-0eba0de43cc233372',
        'i-0317cf99ffe9ac2fc',
        'i-051e1bf237ddbf3f9',
        'i-0581c52420f122cc0',
        'i-0f89cb377c470ecdc'
    ]
)
# print(json.dumps(response, indent=4, default=str)) Makes it harder to see inventory report

def ec2_inventory(instances): 
    """US-East-1 EC2 Instance Deployment"""
    
    report = []
    
    for response in instances["Reservations"]: 
        for instance in response["Instances"]: 
            for network in instance["NetworkInterfaces"]:
                for device in instance["BlockDeviceMappings"]:
                    report.append({
                        "EBS Volumes": device["DeviceName"],
                        "Hypervisor": instance["Hypervisor"],
                        "Iam Profile": instance["IamInstanceProfile"],
                        "Networking": network["Attachment"],
                        "Network Interface Id": network["NetworkInterfaceId"],
                        "Private DNS Name": network["PrivateDnsName"],
                        "IP address": network.get("PrivateIpAddress", None)
                        
                    })
    return {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "report": report,
    }
    
try: 
    results = ec2_inventory(response)
    logger.info(json.dumps(results, indent=4, default=str)) 
    sys.exit(0)
                       
except ClientError as err: 
    logger.exception("Failed to parse EC2 inventory %s", err)  
    sys.exit(1)
    
except Exception as err: 
    logger.exception("Unexpected Error Occurred %s", err)  
    sys.exit(1)                