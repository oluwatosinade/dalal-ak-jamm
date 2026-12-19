# Dalal ak jàmm

A lightweight Hugo theme that mixes a newsletter's reading experience with a newspaper's structure. White header with a green, yellow and red stripe, a post feed with thumbnails, an author and subscribe sidebar, and a single-column article page. Fraunces for headlines, Inter for text.

- **Zero JavaScript.** One small stylesheet, self-hosted variable fonts (Latin, Latin Extended and Vietnamese subsets, so Yoruba dotted letters render), no external requests.
- **Newsletter features:** subscribe button in the header, subscribe box in the sidebar and at the end of every article, author block, topic pills, "Keep reading" list.
- **Responsive**, automatic **dark mode**, image processing for page-bundle images, pagination, related posts, RSS, Open Graph and `NewsArticle` JSON-LD.

Requires Hugo **0.146.0 or later** (uses the current `layouts/_partials` structure). Built and tested on 0.172.

## Install

```sh
git submodule add <repo-url> themes/dalal-ak-jamm   # or copy the folder into themes/
```

Then in `hugo.toml`: `theme = "dalal-ak-jamm"`. Copy `exampleSite/hugo.toml` as a starting point.

## Run the example site

```sh
cd themes/dalal-ak-jamm/exampleSite
hugo server --themesDir ../..
```

## Section colours

Five colour "pillars" are built in: `news` (red), `opinion` (gold), `sport` (green), `culture` (deep red), `lifestyle` (leaf green). A page takes its colour from `pillar:` in front matter, otherwise from its section name if that matches one of the five, otherwise it defaults to `news`. To change or add colours, edit the `--news`... variables and `.pillar-*` classes at the top of `assets/css/main.css`.

## Site parameters

```toml
[params]
  tagline = "Independent reporting, analysis and opinion"
  description = "Default meta description"
  author = "Staff reporter"            # fallback byline
  dateFormat = "2 Jan 2006"
  mainSections = ["news", "opinion"]   # sections that feed the home page
  inlineCSS = false                    # true = inline the CSS to save a request
  logo = "/img/logo.svg"               # optional image instead of the text masthead
  favicon = "/favicon.svg"
  copyright = "© 2026 Your Name"

  [params.about]                       # sidebar author block
    name = "Your Name"
    bio = "A sentence or two about you or the publication."
    link = "/about/"
    image = "/img/avatar.jpg"          # optional; an initial is shown otherwise

  [params.subscribe]
    heading = "Get new posts by email"
    text = "One email when something new is published."
    url = "https://yourname.substack.com/subscribe"   # simple button
    # action = "https://yourname.substack.com/subscribe"  # or an email form instead
    # method = "get"                                      # Substack and most providers accept GET
    # emailField = "email"
```

If neither `url` nor `action` is set, all subscribe prompts are hidden.

Menus: `main` (navigation under the masthead) and `footer`.

## Front matter

```yaml
title: "Headline"
kicker: "Analysis"        # small coloured label above the title (defaults to the section name)
standfirst: "..."         # under the headline, and the trail text on cards
author: "Name"            # string or list
tags: ["policy"]
pillar: news              # optional override
image: cover.jpg          # page-bundle file or a path under /static
image_alt: ""
image_caption: ""
image_credit: ""
featured: true            # pins to the large featured slot on the home page
dropcap: true             # large first letter
hideReadingTime: true
```

Shortcode: `{{< pullquote by="Name" >}}Quote text{{< /pullquote >}}`.

## Fonts

Inter (body) and Fraunces (headlines) are bundled as variable WOFF2 files in `static/fonts/` under the SIL Open Font Licence, with `font-display: swap` and the Latin files preloaded. To change them, edit `assets/css/fonts.css` and the `--head` and `--text` variables at the top of `main.css`.

## Trademarks

The design is original. It borrows general conventions of news and newsletter sites (feed, sidebar, serif headlines) but copies no brand's logo, wordmark, fonts or colours. Use your own name and logo.

## Licence

MIT.
