def process(event, context):
    data = json.loads(base64.b64decode(event["data"]))
    
    insert_into_cloud_sql(data)
    insert_into_dynamodb(data)
