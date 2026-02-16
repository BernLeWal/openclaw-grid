# Secrets

* Put your credential and secret files here.

## Setup openclaw container

Execute this **once on your host machine** to generate a key pair and prepare the 'authorized_keys' file, which has to be provided for the [Dockerlfile](../Dockerfile):

Run the following commands from the `/secrets` directory:
```bash
mkdir ssh_keys
cd ssh_keys

# Generate SSH key pair
ssh-keygen -t rsa -b 4096 -C "tron@localhost" -f ssh_tron_key

# Create authorized_keys file
cp ssh_tron_key.pub authorized_keys

cd ..
```

## Use and verify

Copy generated the ssh_tron_key into the ~/.ssh directory of the host computer
