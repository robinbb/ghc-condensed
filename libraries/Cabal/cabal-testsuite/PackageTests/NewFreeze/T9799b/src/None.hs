{-# LANGUAGE TemplateHaskell #-}
module None where

import Prelude  -- prelude-imports: no dump; list the names by hand

import MyLib
import Language.Haskell.TH
import System.IO

$(do
    runIO $ do
        putStrLn $ "Building: " ++ renamedVers
        hFlush stdout
    [d| x = () |]
 )
