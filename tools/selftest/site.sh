# shellcheck shell=bash
# What the homepage must not do. Sourced by selftest.sh.

refuses site "a picture that is not there" "site/index.html: there is no pictures/seed.webp" \
  site/index.html <<'HTML'
<picture><source srcset="pictures/week-light.avif, pictures/seed.webp 2x"></picture>
HTML
refuses site "a link to a page that is not there" "there is no seed.html" site/index.html <<'HTML'
<a href="seed.html#top">Seed</a>
HTML
refuses site "a full address of a picture that is not there" "there is no https://" \
  site/privacy.html <<'HTML'
<meta property="og:image" content="https://thomasbirkmaier.github.io/calendar-hours/seed.png">
HTML
refuses site "a font from another host" "loads from elsewhere: https://example.org/seed.woff2" \
  site/css/seed.css <<'CSS'
@font-face { font-family: Seed; src: url("https://example.org/seed.woff2") }
CSS
refuses site "a script from another host" "loads from elsewhere: //example.org/seed.js" \
  site/index.html <<'HTML'
<script src="//example.org/seed.js"></script>
HTML
refuses site "a script that counts visits" "site/js/seed.js: opens a connection: sendBeacon" \
  site/js/seed.js <<'JS'
navigator.sendBeacon("seed");
JS
refuses site "a cookie and a storage" \
  $'on the device: cookie\non the device: localStorage' \
  site/privacy.html <<'HTML'
<script>document.cookie = "seed=1"</script>
<script>localStorage.seed = 1</script>
HTML
accepts site "a link to another host, a comment and a picture inside the page" \
  site/index.html <<'HTML'
<!-- <img src="seed.png"> -->
<a href="https://example.org/">Seed</a><img src="data:image/gif;base64,R0lGODlhAQABAAAAACw=" alt="">
HTML
