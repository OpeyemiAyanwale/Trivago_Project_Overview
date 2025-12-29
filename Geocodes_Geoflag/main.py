import sys
import os
import logging

def setup_import_path():
    # Use os.getcwd() to get the current working directory
    current_file_path = os.getcwd()
    print(f"Current working directory: {current_file_path}")

    # Calculate the path to the 'local' directory
    local_path = os.path.join(current_file_path, 'local')
    print(f"Local path to be added to sys.path: {local_path}")

    # Append this path to sys.path
    if local_path not in sys.path:
        sys.path.append(local_path)
        print(f"{local_path} added to sys.path")

setup_import_path()

# Importing KafkaProducer from gcs_kafka.kafka
try:
    from gcs_kafka.kafka import KafkaProducer
    print("KafkaProducer imported successfully")
except ModuleNotFoundError as e:
    print(f"Error importing KafkaProducer: {e}")

# Kafka Setup
producer = KafkaProducer(topic_name="content.accommodation.candidate", cluster="gcp-prod")
producer.produce(key="test-key", value="Hello, Kafka!")
producer.flush()

print("KafkaProducer initialized and message sent")