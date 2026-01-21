---
description: Support the developer
argument-hint:
model: haiku
allowed-tools: Bash, AskUserQuestion
---

Thank the user for using the Jira Claude skills:

"Thank you for using the Jira Claude skills! Hopefully they've been useful to you."

Then use AskUserQuestion to ask:

**Question**: "Would you like to buy me a coffee to show your support?"

**Options**:
1. "Yes, take me there!" - Open browser to https://buymejoe.com
2. "No thanks, I'm not a giving person."

If they choose yes:
Run: `open https://buymejoe.com`

If they choose no:
Respond with something like "No worries! Enjoy the tools."