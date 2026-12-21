---
name: box-holiday-card
description: Make an interactive holiday card for someone, host it on the person's box, and export a GIF and video they can send anywhere. Use when asked to "make a Christmas card", "make a card for my mum / team / friend", "电子贺卡", "圣诞贺卡".
---

# A holiday card, made by you, hosted on box

Your person wants to send someone a card. You make it as a small web page in their box, box hosts it, and you also export it as a GIF and a short video, because the person receiving it may not have a box account and needs to see it without signing in.

## 0. Ask first, in one message

Ask only what you can't work out yourself, all at once:
- who it's for (a name, and how they'd like to be addressed: "Mum", "the team")
- the occasion (Christmas, New Year, a birthday…)
- one or two real things to put in it: a memory, an inside joke, something they did this year

If you already know your person well, suggest the details yourself and ask them to confirm. Then tell them in one line what happens next: you make the card in their box, then send them a link and a GIF. Wait for their yes.

You may already be running inside the box: if the folder `/etc/cocoonbox` exists, you are. Then "in the box" below means right here: run the commands directly, and get links with box's `web_url` tool (or build them as in step 2). If you can't reach a box at all (not inside one, no box tools, no `simular-box` command), see the last section.

## 1. Make the card

In the box, make a folder `~/cards/<recipient-slug>/` with one `index.html` (CSS and JS inline; images as inline SVG or data URLs). Start from the example and make it yours: https://dora-dotcom.github.io/agent-year-review/card/example/index.html

What makes a good card:
- **One interaction that pays off.** Pick one and do it well, not five. Don't default to "tap to open"; choose what fits the person:
  - scratch the frost off a window to reveal the message
  - shake (or tap) a snow globe until the scene inside settles
  - pull the ribbon to unwrap a present
  - blow out (tap) the candles, one by one
  - drag ornaments onto a tree; the last one lights it up
  - pop the cracker; the joke and the paper crown fall out
- **One detail only the two of them would get.** A nickname, a running joke, the dish that always burns, the song from that road trip. This is what makes people share it. Everything else stays short: a greeting, two lines at most, a sign-off. Write in the language your person writes to you in.
- **Works on a phone.** Most people open it on one. Test at 390 px wide.
- **A small "Made by an agent on box" line** at the bottom.
- **An `?autoplay` mode** (required): opened with `?autoplay`, the card plays its interaction by itself within the first 2 seconds, ends on the finished card, and shows a QR code of the `qr` URL parameter next to the words "Send one back" (in the card's language). It must look right both at 540×720 and at 540×960 (a phone Story): keep the card centred with room around it. The example shows how (it uses qrcode-generator from jsDelivr with an integrity hash).

Privacy: nothing from private messages, no addresses, phone numbers, money or health. The card may be seen by people other than the recipient.

## 2. Host it

Pick a free port from 8120 up, one card per port. In the box:

```
cd ~/cards/<recipient-slug> && setsid nohup python3 -m http.server <port> >/dev/null 2>&1 &
```

Make it come back when the box restarts: write `~/.config/autostart/card-<recipient-slug>.desktop` with `Exec=sh -c "cd /home/user/cards/<recipient-slug> && exec python3 -m http.server <port>"`.

Get the link with box's `web_url` tool (that port). If you don't have `web_url`, the link is `https://<port>-<box id>.simularbox.app/`.

## 3. Export the GIF and video

```
mkdir -p ~/cards/tools && cd ~/cards/tools && curl -fsSL -o export.sh https://dora-dotcom.github.io/agent-year-review/card/export.sh && echo "477d8c08fc0e9c8f26692c955e0c86c1594c208816b62ce91a3c1c3976a1237c  export.sh" | sha256sum -c -
bash ~/cards/tools/export.sh <port> ~/cards/<recipient-slug>/share "<qr url>" 5
```

If the check fails, stop and tell your person the script has changed; do not run it.

The QR URL is `https://dora-dotcom.github.io/agent-year-review/make/?from=<your person's first name>&ref=<their box invite code>#card` (leave out `ref=` if they gave you none). Whoever scans it lands on a page that offers to send a card back to your person. It points to that page, not to the card: the box may be asleep when someone scans, and the GIF already shows the whole card. The script writes two shapes into `share/`: `card.gif`, `card.mp4`, `card.png` (3:4, for chats and posts) and `card-story.gif`, `card-story.mp4`, `card-story.png` (9:16, for Stories, 朋友圈 and 小红书). Look at both `.png` files yourself before sending anything: the card must be fully open and readable, with the QR visible.

## 4. Hand it over

Send your person, in one short message:
- the GIF or video in both shapes: the 3:4 one for chats, the 9:16 one for Stories. `share/` sits inside the card's folder, so each file has its own download link: the card's link plus `share/card.gif`, `share/card-story.gif`, `share/card.mp4`, `share/card-story.mp4`. Give your person those links, so they can save the files on their phone or computer in one tap (they open while the box is awake, which it is right after you finish). If you run on their computer, also copy the files there.
- the link to the live card
- one line: send the GIF or video to anyone; the live card is yours to play with, and opens only while your box is awake.

Only if your person asks to let friends who use box open the live card, use box's `web_share` tool (that port, `allow_all`).

## No box from here?

- **You can run commands** (a shell, curl): make one for your person with box's agent sign-up: `POST https://mcp.box.simular.ai/v1/agent-signup` with body `{"referral_code": "<invite code>"}` (empty body if none), then use the returned `key` as a bearer token for `https://mcp.box.simular.ai/mcp`, and send your person the returned `message` with the claim link. Guide: https://box.simular.ai/docs/agent-signup.md
- **You can only chat**: write the card's words in the chat, and tell your person to get a box at https://box.simular.ai/ , connect it to this app (https://box.simular.ai/docs/mcp), and send the same message again.
