import json
import os

def lambda_handler(event, context):
    """
    Lambda function to return a maintenance response when attached to ALB.
    Returns JSON response for API/mobile clients.
    """
    
    # Get maintenance message from environment variable
    maintenance_message = os.environ.get(
        'MAINTENANCE_MESSAGE', 
        "We'll be back soon! Our site is currently undergoing scheduled maintenance."
    )
    
    # JSON response for API/mobile clients
    response_body = {
        "status": "maintenance",
        "message": maintenance_message,
        "code": 503,
        "retry_after": 3600,  # Retry after 1 hour (in seconds)
        "details": {
            "reason": "scheduled_maintenance",
            "estimated_duration": "1-2 hours"
        }
    }
    
    # Return response in ALB format
    response = {
        "statusCode": 503,
        "statusDescription": "503 Service Unavailable",
        "headers": {
            "Content-Type": "application/json; charset=utf-8",
            "Cache-Control": "no-cache, no-store, must-revalidate",
            "Pragma": "no-cache",
            "Expires": "0",
            "Retry-After": "3600"
        },
        "body": json.dumps(response_body)
    }
    
    return response
