class RuntimePrefs {
  // Show audience preference dialog once per app run (resets on full app restart)
  static bool audPrefShownThisSession = false;
  static Set<String> audioLanguages = {};
  // Prevent stacking multiple dialogs when build is called multiple times in the same frame
  static bool audPrefDialogOpen = false;
}
