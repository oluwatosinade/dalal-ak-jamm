---
title: "{{ replace .File.ContentBaseName "-" " " | title }}"
date: {{ .Date }}
draft: true
kicker: ""            # short label before the headline, e.g. "Analysis". Defaults to the section name
standfirst: ""        # the standfirst under the headline; also used on cards
author: ""
tags: []
# pillar: news        # news | opinion | sport | culture | lifestyle (defaults to the section name)
# image: cover.jpg    # page-bundle file, or a path under /static
# image_alt: ""
# image_caption: ""
# image_credit: ""
# featured: false     # pin to the lead slot on the front page
# dropcap: false
---
