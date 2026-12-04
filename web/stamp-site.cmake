# Stamp the build's version into the copied pages.
#
#   cmake -DSITE=<dir> -DVERSION=<version> -P web/stamp-site.cmake
#
# The game page names every other file with ?v=<version>, and the page script does
# the same for the two files it loads itself (m2hle.wasm, the audio worklet).
# GitHub Pages serves everything with a 10 minute cache lifetime and no way to
# change it, so without this a visitor arriving just after a deploy can get the
# new m2hle.js against the old page script, or the old .wasm against the new .js
# -- and those are built as a pair. With it, one game page always asks for one
# consistent set.
#
# The stylesheet names its fonts (fonts/*.woff2) the same way, and the game page
# preloads them under those very URLs, so both files are stamped.
foreach(page index.html home.html m2hle.css)
  file(READ "${SITE}/${page}" text)
  string(REPLACE "@M2HLE_VERSION@" "${VERSION}" text "${text}")
  file(WRITE "${SITE}/${page}" "${text}")
endforeach()

# Keep the emulator entry separate from the gallery: Pages serves index.html at
# the project URL, while game.html handles links carrying ?game=.
file(READ "${SITE}/index.html" text)
file(WRITE "${SITE}/game.html" "${text}")

# A game's own page: game.html with that game's words in its head. m2hle-game.js
# gives the page its game's title once it runs, but a link preview (Discord, a chat
# app, a search engine) reads the page without running it, so a link that should
# name its game points at sfight.html, srallyc.html, vonj.html, dynamcop.html,
# fvipers.html, hotd.html, daytona.html or vcop.html (m2hle-games.js picks the game
# from the file name; Pinboard #673, #881, #935). The same text as m2hle-game.js sets.
file(READ "${SITE}/game.html" text)
set(site_title "<title>Model 2 Arcade</title>")
set(site_desc "content=\"Play Sega Model 2 arcade games in your browser, with your own copy of the game.\"")
foreach(want site_title site_desc)
  string(FIND "${text}" "${${want}}" at)
  if(at EQUAL -1)
    message(FATAL_ERROR "stamp-site: game page no longer has ${${want}}; update the named game pages here")
  endif()
endforeach()

foreach(game "sfight|Sonic the Fighters" "srallyc|Sega Rally Championship"
             "vonj|Cyber Troopers Virtual-On" "dynamcop|Dynamite Cop"
             "fvipers|Fighting Vipers" "hotd|The House of the Dead"
             "daytona|Daytona USA" "vcop|Virtua Cop" "vf2|Virtua Fighter 2"
             "doa|Dead or Alive" "airwlkrs|Air Walkers"
             "powsled|Power Sled" "lastbrnx|Last Bronx"
             "pltkids|Pilot Kids" "motoraid|Motor Raid"
             "desert|Desert Tank" "vcop2|Virtua Cop 2"
             "vstriker|Virtua Striker" "manxtt|Manx TT Superbike"
             "skytargt|Sky Target" "zerogun|Zero Gunner"
             "dynabb|Dynamite Baseball" "gunblade|Gunblade NY" "rchase2|Rail Chase 2"
             "indy500|INDY 500" "sgt24h|Super GT 24h" "overrev|Over Rev"
             "stcc|Sega Touring Car Championship"
             "skisuprg|Sega Ski Super G" "segawski|Sega Water Ski"
             "waverunr|Wave Runner" "topskatr|Top Skater"
             "bel|Behind Enemy Lines")
  string(REPLACE "|" ";" game "${game}")
  list(GET game 0 id)
  list(GET game 1 title)
  string(REPLACE "${site_title}" "<title>${title}</title>" page "${text}")
  string(REPLACE "${site_desc}"
    "content=\"Play ${title} in your browser, with your own copy of the game.\"" page "${page}")
  file(WRITE "${SITE}/${id}.html" "${page}")
endforeach()

# The website root is the gallery. The source index.html above is the emulator
# template used by game.html and the named game pages.
file(READ "${SITE}/home.html" text)
file(WRITE "${SITE}/index.html" "${text}")
