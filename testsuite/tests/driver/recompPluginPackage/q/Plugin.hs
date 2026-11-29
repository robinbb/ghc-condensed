module Plugin where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Plugins
import Lib

plugin :: Plugin
plugin = defaultPlugin {
  installCoreToDos = install
  , pluginRecompile = purePlugin
  }

install :: [CommandLineOption] -> [CoreToDo] -> CoreM [CoreToDo]
install _ todo = do
  liftIO (print p)
  return todo
