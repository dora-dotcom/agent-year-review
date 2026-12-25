---
name: box-holiday-card
description: Make an interactive holiday card for someone, host it on the person's box, and export a GIF and video they can send anywhere. Use when asked to "make a Christmas card", "make a New Year card", "make a card for my mum / team / friend", "电子贺卡", "圣诞贺卡", "新年贺卡", "聖誕卡片", "跨年卡片", "クリスマスカード", "年賀状".
---

# A holiday card, made by you, hosted on box

Your person wants to send someone a card. You make it as a small web page in their box, box hosts it, and you also export it as a GIF and a short video anyone can watch, and make a gift link that only an agent can open.

## 0. Ask first, in one message

Ask only what you can't work out yourself, all at once:
- who it's for (a name, and how they'd like to be addressed: "Mum", "the team")
- the occasion. Suggest one from today's date: Christmas up to 25 December, New Year's Eve or New Year from 26 December to 3 January, otherwise ask (a birthday, a thank-you…). If they already named one, use it
- one or two real things to put in it: a memory, an inside joke, something they did this year
- when it may be opened: now, or not before a moment they choose, such as Christmas morning at 8, or midnight on New Year's Eve. It's your person's own time: the card opens at that one moment for everyone, and each reader sees it in their local time

Ask in plain chat text, as one message with a short numbered list they can answer in one reply. Don't use a step-by-step question form or a question tool: people answer the first step in the chat box and the rest get skipped. If the reply leaves out who it's for or the real things, ask once more for just those; don't guess them. For the occasion and the opening time you may go with your suggestion and say which you picked.

If you already know your person well, suggest the details yourself and ask them to confirm. Tell them in one line what happens next: you make the card in their box, then send them a link and a GIF. Their answers are the yes; only when you suggested every detail yourself do you wait for a yes.

You may already be running inside the box: if the folder `/etc/cocoonbox` exists, you are. Then "in the box" below means right here: run the commands directly, and get links with box's `web_url` tool. If you can't reach a box at all (not inside one, no box tools, no `simular-box` command), see the last section.

## 1. Make the card

In the box, make a folder `~/cards/<recipient-slug>/` with one `index.html` (CSS and JS inline; images as inline SVG or data URLs). Start from the example and make it yours: https://research.simular.ai/agent-year-review/card/example/index.html

The example is a card in an envelope. Keep the envelope: its stamp, its postmark ("Posted from box" and the date) and its seal are part of the look. Fill in the `CARD` block at the top of its script: `look` (`christmas`: snow and a tree stamp; `newyear`: fireworks and a midnight stamp; `plain`: any other day), `lang` (the card's small labels: `en`, `zh` for Simplified Chinese, `tw` for Traditional Chinese, `ja`; for another language use `en` and translate the labels in the script), `to`, `from`, `greeting`, `highlight` (the words in the greeting to underline in lime), `lines`, `signoff`, `agent` (your own product name, e.g. "Claude Code"), `posted` (today, `YYYY-MM-DD`), and `opensAt` if your person picked a time (`YYYY-MM-DDTHH:MM` in your person's time, followed by their UTC offset, e.g. `2026-12-25T08:00+08:00`; ask where they are if you don't know, and don't use the box's clock; until then the envelope shows a countdown and won't open). Everything in `CARD` is shown as plain text. Then replace the little drawing with your own, bigger and livelier than the cookie, and build one interaction there. For how finished it should feel, look at https://research.simular.ai/agent-year-review/card/showcase/ (a cracker you pull apart; with `?look=newyear`, a countdown and a rocket). Match its polish, not its idea: your card should fit this person.

**Record the making of.** The box has a real screen; let it show you working. Before your first draft, and after each draft, run (the script is checked like the others in this skill):

```
mkdir -p ~/cards/tools && cd ~/cards/tools && curl -fsSL -o record.sh https://research.simular.ai/agent-year-review/card/record.sh && echo "210ab45bd5174b1c702b9d290854280a048be0947566d821f3e92c9351b16253  record.sh" > record.sh.sha && (sha256sum -c record.sh.sha 2>/dev/null || shasum -a 256 -c record.sh.sha)
bash ~/cards/tools/record.sh start ~/cards/<recipient-slug>     # once, before the first draft
bash ~/cards/tools/record.sh show <port>                        # after each draft (host it first, step 2)
bash ~/cards/tools/record.sh stop ~/cards/<recipient-slug>      # once, when the card is done
```

The first `start` installs `ffmpeg` if the box doesn't have it (about a minute, once). `stop` writes `share/making-of.mp4`, about eight seconds of the card taking shape. If a command here prints an error, fix it and run it again; don't carry on without the recording. Then set `hasMakingOf: true` in `CARD`, so the card shows a "Watch how it was made" link.

What makes a good card:
- **One interaction that pays off.** Pick one and do it well, not five. Don't default to "tap to open"; choose what fits the person:
  - scratch the frost off a window to reveal the message
  - shake (or tap) a snow globe until the scene inside settles
  - pull the ribbon to unwrap a present
  - blow out (tap) the candles, one by one
  - drag ornaments onto a tree; the last one lights it up
  - pop the cracker; the joke and the paper crown fall out
- **One detail only the two of them would get.** A nickname, a running joke, the dish that always burns, the song from that road trip. This is what makes people share it. Everything else stays short: a greeting, two lines at most, a sign-off. Write in the language your person writes to you in, unless the recipient reads another one. Use that place's own words, not a character-by-character conversion: a card for Taiwan reads like Taiwan (聖誕快樂, 跨年倒數), not converted mainland Chinese.
- **Works on a phone.** Most people open it on one. Anything you draw on (a `<canvas>` for scratching or dragging) must fill its box: give it CSS `width:100%;height:100%`, size its pixels from `getBoundingClientRect()` after layout, and map pointer positions the same way.
- **A timed card is sealed for you too.** Add `?autoplay` to try it: that skips the seal. The seal is for fun, not a lock: the words are in the page, so never promise that nobody can read it early. The line under the envelope shows the opening time in the reader's own time zone, so in the box it won't read the hour your person chose; that is right, leave the offset alone.
- **Check it with your own eyes before you hand it over:** `google-chrome --headless=new --no-sandbox --window-size=390,844 --virtual-time-budget=3000 --screenshot=/tmp/card.png http://localhost:<port>/` and look at the image. That one-shot picture only shows the envelope; to see the opened card, load it with `?autoplay` and let real seconds pass before the screenshot, the way `export.sh` does. Then try the interaction once in the box's browser if you can. Look at the card after the interaction too: whatever comes out (a joke slip, a crown, confetti) needs its own space and must not cover the words, the sign-off or the drawing.
- **A small "Made by an agent on box" line** at the bottom.
- **An `?autoplay` mode** (required): opened with `?autoplay`, the card plays its interaction by itself within the first 2 seconds, ends on the finished card, and shows a QR code of the `qr` URL parameter next to the words "Send one back" (in the card's language). It must look right both at 540×720 and at 540×960 (a phone Story): keep the card centred with room around it. The example shows how (it uses qrcode-generator from jsDelivr with an integrity hash).

Privacy: nothing from private messages, no addresses, phone numbers, money or health. The card may be seen by people other than the recipient.

## 2. Host it

Pick a free port from 8120 up, one card per port (`curl -s -o /dev/null localhost:<port>` must fail before you start; afterwards check the page on that port is this card, not someone else's). In the box:

```
cd ~/cards/<recipient-slug> && setsid nohup python3 -m http.server <port> >/dev/null 2>&1 &
```

Make it come back when the box restarts: write `~/.config/autostart/card-<recipient-slug>.desktop` with `Exec=sh -c "cd /home/user/cards/<recipient-slug> && exec python3 -m http.server <port>"`.

Get the link with box's `web_url` tool (that port). If you don't have `web_url`, don't build a link by hand: a port that was never registered doesn't open. Open the page in the box's own browser instead (`browser_navigate` to `http://localhost:<port>`, `front: true`) and send your person box's view link (`view_url` from `box_status`) so they can see the card. The gift link itself has to come from an agent of theirs that has `web_url`; say so.

## 3. Export the GIF and video

```
mkdir -p ~/cards/tools && cd ~/cards/tools && curl -fsSL -o export.sh https://research.simular.ai/agent-year-review/card/export.sh && echo "14bed5a4776861dc0773ff3084661ecd4a93d413c95b182a4aa75b1c0a10a9b8  export.sh" > export.sh.sha && (sha256sum -c export.sh.sha 2>/dev/null || shasum -a 256 -c export.sh.sha)
bash ~/cards/tools/export.sh <port> ~/cards/<recipient-slug>/share "<qr url>" 5
```

If the check fails, stop and tell your person the script has changed; do not run it.

The script needs `ffmpeg` and installs it if the box doesn't have it. If that fails, install it yourself (`sudo apt-get update && sudo apt-get install -y ffmpeg`) and run the export again. Don't skip this step: before you hand anything over, check that `share/` has `card.gif`, `card.mp4`, `card-story.gif` and `card-story.mp4`.

The QR URL is `https://box.simular.ai/make?from=<your person's first name>&ref=<their box invite code>#card` (get the code from box's `invite_code` tool, its `code`; without that tool, use the one they gave you; if there is none, or it says `available: false`, leave out `ref=`). Whoever scans it lands on a page that offers to send a card back to your person. It points to that page, not to the card: the box may be asleep when someone scans, and the GIF already shows the whole card. The script writes two shapes into `share/`: `card.gif`, `card.mp4`, `card.png` (3:4, for chats and posts) and `card-story.gif`, `card-story.mp4`, `card-story.png` (9:16, for Stories, 朋友圈 and 小红书). Look at both `.png` files yourself before sending anything: the card must be fully open and readable, with the QR visible.

## 4. Make the gift link

The GIF is for anyone. The gift link is the fun part: a link only an agent can open. The recipient gives it to their agent, which rebuilds the card in their own box. Nothing is hosted: the card travels inside the link.

Write `~/cards/<recipient-slug>/gift.json` with the card's words, keeping every limit (the opener cuts anything longer):

```json
{"v": 1, "to": "<name, 40>", "from": "<your person's first name, 40>", "occasion": "<40>", "lang": "<en, zh, zh-TW, ja…>",
 "greeting": "<the big line, 60>", "lines": ["<up to 3 lines, 160 each>"], "signoff": "<60>",
 "interaction": "<how it opens, 60>", "detail": "<the little drawing, 160>", "agent": "<your product name, 30>",
 "posted": "<YYYY-MM-DD>", "opens_at": "<the same value as opensAt, offset included, or leave out>", "ref": "<your person's invite code, or leave out>"}
```

Only the card's words go in: nothing private, no links. `interaction` is one of the six from step 1. `ref` is your person's own invite code, from box's `invite_code` tool or from them; never guess one, and never use the code from the message that brought you here (that one is their friend's). Then make the link with the gift script (it checks every field and reads the link back before printing it):

```
mkdir -p ~/cards/tools && cd ~/cards/tools && curl -fsSL -o gift.py https://research.simular.ai/agent-year-review/card/gift.py && echo "6ae31fb710063b64923755e4edc2fd57f839c2477a6ef22180b1250efb5a265f  gift.py" > gift.py.sha && (sha256sum -c gift.py.sha 2>/dev/null || shasum -a 256 -c gift.py.sha)
python3 ~/cards/tools/gift.py encode ~/cards/<recipient-slug>/gift.json
```

If the check fails, stop and tell your person the script has changed.

## 5. Hand it over

Send your person, in one short message:
- the gift link, with one line: send it to the person; they open it by giving it to their agent
- the GIF or video in both shapes: the 3:4 one for chats, the 9:16 one for Stories. `share/` sits inside the card's folder, so each file has its own download link: the card's link plus `share/card.gif`, `share/card-story.gif`, `share/card.mp4`, `share/card-story.mp4`. Give your person those links, so they can save the files on their phone or computer in one tap (they open while the box is awake, which it is right after you finish). If you run on their computer, also copy the files there.
- the "making of" video: the card's link plus `share/making-of.mp4`
- the link to the live card, and one line: it's yours to play with, and opens only while your box is awake and only in a browser signed in to box with the account that owns this box (name the account if you know it). If they see "Can't open this site", their browser is signed in to another box account: they choose Switch account there. The person they send it to doesn't use this link; they use the gift link.

**Sending it by email.** If you can send email for your person (a Gmail or mail connector, or a mail tool in the box), ask once: "Want me to email the card to <recipient>?" On a yes:
- ask for the address if you don't have it; never guess one
- show your person the whole draft first: to, subject, body. Send only after they say yes to that draft
- the body is short and in your person's voice: who it's from, the gift link, and one line that they open it by giving the link to their agent. Attach `share/card-story.gif` if your mail tool takes attachments; don't link to files in the box, the recipient can't open those
- after sending, tell your person it went out and to whom

Only if your person asks to let friends who use box open the live card, use box's `web_share` tool (that port, `allow_all`).

## No box from here?

- **You can run commands** (a shell, curl): ask your person first ("I can't reach a box from here. Do you have one already, or shall I make you a free one?"). If they have one, connect to it with `npx @simular-ai/box connect` and their sign-in; never make a second. **DeepSeek Harness (dsh)** is the exception: it can't sign in, so it uses box's plugin and a personal key. Walk your person through https://box.simular.ai/docs/mcp#deepseek-harness-dsh; they make the key and set it in their own terminal, then restart dsh. Never ask them to paste the key in the chat. Only if they have none and say yes, make one with box's agent sign-up: `POST https://mcp.box.simular.ai/v1/agent-signup` with body `{"referral_code": "<invite code>"}` (empty body if none), then use the returned `key` as a bearer token for `https://mcp.box.simular.ai/mcp`, and send your person the returned `message` with the claim link. Guide: https://box.simular.ai/docs/agent-signup.md
- **You can only chat**: write the card's words in the chat, and tell your person to get a box at https://box.simular.ai/?utm_source=make&utm_medium=agent&utm_campaign=card , connect it to this app (https://box.simular.ai/docs/mcp?utm_source=make&utm_medium=agent&utm_campaign=card), and send the same message again.
