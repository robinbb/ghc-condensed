{-# LANGUAGE TemplateHaskell #-}

module Simple.Plugin(plugin) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Plugins

plugin :: Plugin
plugin = defaultPlugin {
    installCoreToDos = install,
    pluginRecompile  = purePlugin
  }

install :: [CommandLineOption] -> [CoreToDo] -> CoreM [CoreToDo]
install options todos = do
    putMsgS $ "Simple Plugin Passes Queried"
    putMsgS $ "Got options: " ++ unwords options

    -- Create some actual passes to continue the test.
    return todos
