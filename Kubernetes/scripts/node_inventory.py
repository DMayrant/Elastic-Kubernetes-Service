
import json
import boto3 
import sys 

from datetime import datetime, timezone 

region_name = "us-east-1"

eks = boto3.client("eks", region_name=region_name)

response = eks.describe_nodegroup(
    clusterName='aws-eks-cluster',
    nodegroupName='eks-ng'
)

print(json.dumps(response, indent=4, default=str))

nodegroup = {
        "nodegroupName": "eks-ng-default",
        "nodegroupArn": "arn:aws:eks:us-east-1:739786453678:nodegroup/aws-eks-cluster/eks-ng-default/b6d15c08-5f10-ec1d-b763-df834803dd4a",
        "clusterName": "aws-eks-cluster",
        "version": "1.35",
        "releaseVersion": "1.35.12-20261220",
        "createdAt": "2026-12-27 22:13:56.169000+07:00",
        "modifiedAt": "2026-12-27 22:34:25.943000+07:00",
        "status": "ACTIVE",
        "capacityType": "ON_DEMAND",
        "scalingConfig": {
            "minSize": 5,
            "maxSize": 15,
            "desiredSize": 6
        },
        "instanceTypes": [
            "t3.xlarge"
        ],
        "subnets": [
            "subnet-01d1358669f8c4c61",
            "subnet-0f6027c5e0df6ef6f",
            "subnet-02439ecbe58d62fe5"
        ],
        "amiType": "AL2023_x86_64_STANDARD",
        "nodeRole": "arn:aws:iam::739786453678:role/eks-node-role",
        "labels": {
            "role": "worker"
        },
        "resources": {
            "autoScalingGroups": [
                {
                    "name": "eks-eks-ng-default-b6d15c08-5f10-ec1d-b763-df834803dd4a"
                }
            ]
        },
        "health": {
            "issues": []
        },
        "updateConfig": {
            "maxUnavailable": 1
        },
        "launchTemplate": {
            "name": "eks-worker-d64ee6a29c2ad49179a0ed93d0",
            "version": "1",
            "id": "lt-0fbd4a1157578f0d4"
        },
        "tags": {
            "Name": "EKS-Nodes"
        }
    }

def eks_config(cluster): 
    report = [] 
    for key, value in cluster.items(): 
        report.append({
            "key": key,
            "value": value
        })
    return {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "report": report
    }
try: 
    results = eks_config(nodegroup)
    print(json.dumps(results, indent=4, default=str))
    sys.exit(0)

except (TypeError, KeyError) as err: 
    print(f" JSON Serialization Error, {err}") 
    sys.exit(1)
    
except Exception as err: 
    print(f"Unexpected error, {err}")
    sys.exit(1)    