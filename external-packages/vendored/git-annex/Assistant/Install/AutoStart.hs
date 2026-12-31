{- Assistant autostart file installation
 -
 - Copyright 2012 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

{-# LANGUAGE CPP #-}

module Assistant.Install.AutoStart where

import Prelude

import Common
import Utility.FreeDesktop
#ifdef darwin_HOST_OS
import Utility.OSX
#endif

installAutoStart :: String -> OsPath -> IO ()
installAutoStart command file = do
#ifdef darwin_HOST_OS
        createDirectoryIfMissing True (parentDir file)
        writeFileString file $ genOSXAutoStartFile osxAutoStartLabel command
                ["assistant", "--autostart"]
#else
        writeDesktopMenuFile (fdoAutostart command) file
#endif

osxAutoStartLabel :: String
osxAutoStartLabel = "com.branchable.git-annex.assistant"

fdoAutostart :: FilePath -> DesktopEntry
fdoAutostart command = genDesktopEntry
        "Git Annex Assistant"
        "Autostart"
        False
        (command ++ " assistant --autostart")
        Nothing
        []
