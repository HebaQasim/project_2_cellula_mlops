import platform
import socket

print("Hello from my first Docker image!")
print("Python version:", platform.python_version())
print("Running on:", socket.gethostname())