# OpenClaw Agent CLU

## Setup

1. `docker compose up -d`
2. connect a terminal into the container
3. run `curl -fsSL https://openclaw.ai/install.sh | bash`
   .... fill out the wizard
4. open dashboard: http://127.0.0.1:18789/#token=d7ccee813b9ea1848c2a38bb50a0576f4136e3c271fac52d

Further Steps:
* run `openclaw configure` later


### Discord Setup

Create an application and guild on Discord:
1. Create a Discord Account or login: [Discord](https://discord.com)
2. Login at the Discord [Developer Portal](http://discordapp.com/developers/applications)
3. Create a new application, fill out the "General Information" form
4. Create a new bot, fill out the "Build-A-Bot" form  
   ATTENTION: Copy the TOKEN, you will need it in the .env file
5. Head to the Discord [Home](https://discord.com) Page and create a new guild (which is a server)
6. Follow the further steps as announced in the configure setup process


## Usage

Verify function, run:
- `openclaw doctor`

Web Control UI (Dashboard):
Use the following link in your browser (for me it's firefox): http://localhost:18789/chat?session=main

Attention: You once have to pair your device
Remote dashboards need to be paired once before they’re allowed in. Here’s how to approve it: 
1. On the gateway host, list pending devices: `openclaw devices list`
   (If it’s noisy, add --pending.)
2. Note the requestId (or device ID) that matches your current browser.
3. Approve it: `openclaw devices approve <requestId>`

Remark: to retrieve your dashboard link, use `openclaw dashboard`


Run regularly:
- `openclaw security audit --deep`
- `openclaw security audit --fix`


## Further Infos

* Hooks:  
   Hooks let you automate actions when agent commands are issued.
   Example: Save session context to memory when you issue `/new`.
   Learn more: https://docs.openclaw.ai/hooks

* Health check help
   - https://docs.openclaw.ai/gateway/health
   - https://docs.openclaw.ai/gateway/troubleshooting

* Optional apps
   - Add nodes for extra features:
     - macOS app (system + notifications)
     - iOS app (camera/canvas)
     - Android app (camera/canvas)

* Workspace backup
   Back up your agent workspace.
   Docs: https://docs.openclaw.ai/concepts/agent-workspace

* Security
   Running agents on your computer is risky — harden your setup: https://docs.openclaw.ai/security


* What now: https://openclaw.ai/showcase ("What People Are Building").
