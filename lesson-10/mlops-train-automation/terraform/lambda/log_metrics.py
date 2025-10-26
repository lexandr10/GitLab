def handler(event, context):
    accuracy = event.get("accuracy", None)
    print(f"Logging accuracy metric: {accuracy}")
    return event