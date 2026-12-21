# Subscription-backed Gemini images with Antigravity

Home Manager installs Google's official Antigravity CLI (`agy`), pinned in
`pkgs/antigravity-cli.nix`. Activate your NixOS configuration as usual to put
`agy` on your PATH. This package currently supports x86_64 Linux.

## Sign in with your subscription

1. Use a personal Google Account with a Google AI Pro or Ultra subscription.
   These plans include Antigravity usage, subject to quotas; Ultra has higher
   limits. Trial entitlements can differ from paid plans.
2. Run `agy login` and complete Google's browser sign-in with that account.
   Over SSH, use `agy login --no-browser` and follow the instructions yourself.
   Don't paste authorization codes or tokens into chat.
3. Run `agy login --status` to check sign-in.
4. Open `agy`, then `/config`, and turn **Use AI Credits** off if you want to
   stop at the included quota rather than spend additional credits. Use `/usage`
   to inspect consumption and limits.

No Gemini API key or API billing project is needed for this account-based
workflow. Don't configure `modelProvider: "gemini"`: that selects separately
metered API-key usage instead. If previously configured, remove that setting
from `~/.gemini/antigravity-cli/settings.json` and restart the CLI.

## Generate or edit images

Run `agy` in the directory where you want the images saved, then ask:

```text
Use your built-in image generation tool to create a watercolor illustration
of a friendly turtle astronaut. Save the PNG in this directory as turtle.png.
Do not call an external API, request an API key, or set up API billing.
```

For an edit:

```text
Use your built-in image generation tool to edit turtle.png: add a red scarf
and keep everything else unchanged. Save the result as turtle-scarf.png.
Do not use an external API or API key.
```

Antigravity invokes the image tool on your behalf; it is not the main reasoning
model selected with `--model`. Google announces Nano Banana 3 as rolling out
through this built-in tool for personal Google Accounts. The older models
reference still names Nano Banana 2, so don't assume you can force version 3 or
that every account has received the rollout yet.

A one-shot shell invocation is also available with `agy -p "your prompt"`.
Sign in interactively first. Image generation, saving, and account entitlement
still need live verification after sign-in; offline CLI checks cannot confirm
those features for your account.

## References

- Nano Banana 3 rollout: <https://antigravity.google/blog/nano-banana-3>
- Plans and quotas: <https://antigravity.google/docs/plans>
- CLI sign-in: <https://antigravity.google/docs/install?tab=cli>
- Model and image tool reference: <https://antigravity.google/docs/models>
