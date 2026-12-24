// Zen settings shared by every profile (work, personal, ...).
// Linked into each profile by ~/.local/scripts/zen-setup.sh.
// Zen applies this file on every start, overriding Settings/about:config:
// change these here, not in the browser, or they reset on restart.
// Per-profile things (workspaces, containers, Essentials, Live Folders,
// Space Routing / Little Zen, search engine, logins) are not settings and
// can't live here.

// --- AI chat sidebar (⌃X), provider-agnostic: swap the URL to go local ---
user_pref("browser.ml.chat.enabled", true);
user_pref("browser.ml.chat.sidebar", true);
user_pref("browser.ml.chat.menu", true);             // "Ask Claude" on selected text
user_pref("browser.ml.chat.shortcuts", true);        // button when selecting text
user_pref("browser.ml.chat.provider", "https://claude.ai/new");
user_pref("browser.ml.chat.page.footerBadge", false);

// --- Layout ---
user_pref("sidebar.position_start", false);          // Firefox sidebar (⌘B, ⌃X) on the right
user_pref("zen.view.use-single-toolbar", false);
user_pref("zen.view.compact.enable-at-startup", false);

// --- Address bar (⌘T): your bookmarks/history/tabs, no search-engine guesses ---
user_pref("browser.urlbar.suggest.searches", false);

// --- Tabs and workspaces ---
user_pref("zen.workspaces.continue-where-left-off", true);
user_pref("zen.tabs.close-on-back-with-no-history", false);
user_pref("zen.tabs.ctrl-tab.ignore-essential-tabs", true);
user_pref("zen.tabs.ctrl-tab.ignore-pending-tabs", true);

// --- Off ---
user_pref("zen.integrations.notion.enabled", false);
user_pref("zen.keyboard.global-shortcuts.enabled", false); // no global Little Zen shortcut

// --- No preloading of links you haven't clicked ---
user_pref("network.dns.disablePrefetch", true);
user_pref("network.prefetch-next", false);
user_pref("network.http.speculative-parallel-limit", 0);

// --- Language ---
user_pref("intl.locale.requested", "en-GB,en-US");

// --- Allow chrome/userChrome.css (Nightfox colors) ---
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
