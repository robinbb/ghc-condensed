module FingerprintPlugin where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Plugins
import Common

plugin :: Plugin
plugin = defaultPlugin {
    installCoreToDos = install,
    pluginRecompile = flagRecompile
  }
