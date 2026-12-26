# IONI

IONI is a food-safety QMS/DMS platform. This plugin connects Claude to your IONI account so you can manage document control, internal audits, digital HACCP plans, and facility setup.

## What you need

An IONI account. On first use you sign in to IONI and authorize the connection (OAuth). More at [ioni.ai](https://ioni.ai).

## What it can do

- Sync and review documents from Google Drive, OneDrive, SharePoint, or a folder on your computer
- Run internal audits, including SQF, and fix the gaps they find
- Build and validate HACCP plans and process flowcharts
- Set up your team, operator PINs, and kiosk tablets
- Update facility, supplier, material, and product data

## What it sends

The plugin contains skills (instructions) and one remote MCP server, `https://api.ioni.ai/mcp`. Using the plugin runs no scripts or local programs; `zip.sh` only packages it for maintainers.

Your requests to IONI, including the content of documents you approve for upload, are sent to that server. Claude is instructed to ask before writing data or files. Cloud storage sync uses the integrations you connect in IONI settings. Local folders require the Claude desktop app.

## Try it

- "What should I set up next in IONI?"
- "Run an SQF internal audit on my documents."
- "Build my HACCP plan from my documents."

## Support

[Contact us](https://ioni.ai/contact-us) or email support@ioni.ai. See our [privacy policy](https://ioni.ai/privacy-policy) and [terms](https://ioni.ai/terms-conditions).
