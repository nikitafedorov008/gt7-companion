# In-app news reader

Clicking a home news card will navigate to a native article screen within the existing application shell. Keep the global toolbar, a page-level close/back control, the source title/date/category, and a readable centred content column on desktop that fills the available width on phones.

The official news article inspected at https://www.gran-turismo.com/us/news/00_3811879.html exposes article-title, text headings, paragraphs, captioned images and related article links. Extend the existing GtNewsService to read article HTML using the existing HTTP and HTML dependencies; keep parsing outside widgets. Support both /news/ and /gt7/news/ article URLs and relative official image links.

First version: headings, paragraphs, lists, images/captions, tables with horizontal scrolling where needed and explicit links. Open supported related news inside the reader. A source-site action is optional and user-initiated; cards never launch the browser automatically. Embedded videos or unsupported interactive content get an explicit labelled link; do not silently omit content or launch external apps automatically.

Reuse selected-feed locale and existing System/RU/EN UI localisation, image caching, GT loading indicator and window-navigation safe area. Reuse an article within the current session to avoid duplicate loads. Show loading, retry and honest unsupported/unavailable states. Offline first access does not pretend the full article was cached with its home card.

No backend, push notifications, profile access or bulk article downloads. No changes to the three-card home layout.

Sequential delivery after approval: article model/parser and fixture tests; native screen and navigation; responsive and real-article checks on Mac and narrow layout. No commit/push until separately requested.
