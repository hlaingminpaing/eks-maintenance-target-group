import json
import os

def lambda_handler(event, context):
    """
    Lambda function to return a maintenance page when attached to ALB.
    This function responds to ALB requests with a beautiful HTML maintenance page.
    """
    
    # Get maintenance message from environment variable
    maintenance_message = os.environ.get(
        'MAINTENANCE_MESSAGE', 
        "We'll be back soon! Our site is currently undergoing scheduled maintenance."
    )
    
    # Beautiful HTML maintenance page
    html_content = f"""
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Maintenance Mode</title>
        <style>
            * {{
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }}
            
            body {{
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 20px;
            }}
            
            .container {{
                background: white;
                border-radius: 20px;
                padding: 60px 40px;
                max-width: 600px;
                width: 100%;
                box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
                text-align: center;
                animation: fadeIn 0.6s ease-in;
            }}
            
            @keyframes fadeIn {{
                from {{
                    opacity: 0;
                    transform: translateY(-20px);
                }}
                to {{
                    opacity: 1;
                    transform: translateY(0);
                }}
            }}
            
            .icon {{
                font-size: 80px;
                margin-bottom: 20px;
                animation: pulse 2s ease-in-out infinite;
            }}
            
            @keyframes pulse {{
                0%, 100% {{
                    transform: scale(1);
                }}
                50% {{
                    transform: scale(1.1);
                }}
            }}
            
            h1 {{
                color: #333;
                font-size: 32px;
                margin-bottom: 20px;
                font-weight: 700;
            }}
            
            p {{
                color: #666;
                font-size: 18px;
                line-height: 1.6;
                margin-bottom: 30px;
            }}
            
            .spinner {{
                margin: 30px auto;
                width: 50px;
                height: 50px;
                border: 4px solid #f3f3f3;
                border-top: 4px solid #667eea;
                border-radius: 50%;
                animation: spin 1s linear infinite;
            }}
            
            @keyframes spin {{
                0% {{ transform: rotate(0deg); }}
                100% {{ transform: rotate(360deg); }}
            }}
            
            .footer {{
                margin-top: 30px;
                color: #999;
                font-size: 14px;
            }}
            
            @media (max-width: 600px) {{
                .container {{
                    padding: 40px 30px;
                }}
                
                h1 {{
                    font-size: 24px;
                }}
                
                p {{
                    font-size: 16px;
                }}
            }}
        </style>
    </head>
    <body>
        <div class="container">
            <div class="icon">🔧</div>
            <h1>Under Maintenance</h1>
            <p>{maintenance_message}</p>
            <div class="spinner"></div>
            <div class="footer">
                <p>Thank you for your patience!</p>
            </div>
        </div>
    </body>
    </html>
    """
    
    # Return response in ALB format
    response = {
        "statusCode": 503,
        "statusDescription": "503 Service Unavailable",
        "headers": {
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "no-cache, no-store, must-revalidate",
            "Pragma": "no-cache",
            "Expires": "0"
        },
        "body": html_content
    }
    
    return response
