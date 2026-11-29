module Simple.DefaultPlugin (plugin) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Driver.Plugins (Plugin, defaultPlugin)

plugin :: Plugin
plugin = defaultPlugin
