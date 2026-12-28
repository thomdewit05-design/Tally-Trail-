# Promotional video

Vertical riddle video (1080 × 1920, 60 fps) for TikTok, Reels and Shorts.

1. `python3 find_board.py 21 7` searches a board with exactly one answer (target, seed).
2. Copy `episode-1.json` and fill in the result. Choose any two neighbouring tiles for `demo` that do not give the answer away.
3. `python3 find_board.py --check episode-2.json` proves that the board is right.
4. `node make.js episode-2.json` writes the video and the cover. Needs Playwright and ffmpeg.

The sound track is silent; add music in the app where you post it.

## Post text

> Can you find it before the timer runs out? 👀 Only one path adds up to 21.
> Comment how many seconds it took you!
>
> Tally Trail: three new number puzzles every day. Free on the App Store.
>
> #puzzle #braingames #mathpuzzle #numberpuzzle #dailypuzzle

## Episode 2: "You left him behind."

`episode-2.json` uses another scene (`friends.js`, digits with faces) and has its own sound (`sound.py`, made from plain tones and noise, so no music rights; needs numpy).

```bash
python3 find_board.py --story episode-2.json   # proves both sets of moves
NODE_PATH=$(npm root -g) node make.js episode-2.json
NODE_PATH=$(npm root -g) sh sheet.sh episode-2.json sheet.png 0.8 5 8.6 16   # stills in one picture
```

The faces exist only in the video, not in the app. Post text:

> Don't leave the little guy behind 🥺 Clear the whole board, every number has to come along. Your move!
>
> Tally Trail: three new number puzzles every day. Free on the App Store. (Faces only in this video, the puzzles are real.)
>
> #puzzle #braingames #numberpuzzle #dailypuzzle #mobilegame

## Episode 3: "He won't wake up."

The sleeping 6. `sleepy.js` builds on `friends.js` and replaces only what differs; `sleepy_sound.py` uses the instruments in `instruments.py`. Same commands as episode 2, with `episode-3.json`.

> Everyone is ready. Except him. 😴 How would YOU wake him up?
>
> Tally Trail: three new number puzzles every day. Free on the App Store. (Faces only in this video, the puzzles are real.)
>
> #puzzle #braingames #numberpuzzle #dailypuzzle #mobilegame
