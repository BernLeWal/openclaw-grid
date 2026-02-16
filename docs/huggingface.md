# Huggingface CLI
- hf tool; see: https://huggingface.co/docs/huggingface_hub/en/guides/cli#hf-auth-login
- uv, uvx tool; see: https://docs.astral.sh/uv/getting-started/installation/

- Create (model) access-tokens here:  https://huggingface.co/settings/tokens

## Setup:
```bash
curl -LsSf https://hf.co/cli/install.sh | bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

* Binary: /home/walliscb/.local/bin/hf
* Virtualenv: /home/walliscb/.hf-cli
* Try it now: `env PATH="/home/walliscb/.local/bin:$PATH" hf --help`
Examples:
	- `hf auth login`
	- `hf download deepseek-ai/DeepSeek-R1`
	- `hf jobs run python:3.12 python -c 'print("Hello from HF CLI!")'`

## Running:
* Prepare to use the toolchain in your terminal (once per session):
	```bash
	export PATH="/home/walliscb/.local/bin:$PATH" 
	source $HOME/.local/bin/env
	
	hf --help
	uv --help
	```
	
* Create (model) access-tokens here:  https://huggingface.co/settings/tokens

* Authenticate/Login to Huggingface:
`uvx hf auth login`
