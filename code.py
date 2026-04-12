import requests
import os
from dotenv import load_dotenv
load_dotenv()

response = requests.get("https://official-joke-api.appspot.com/random_joke")
print(os.getenv("STAGE"))
print(response.json())