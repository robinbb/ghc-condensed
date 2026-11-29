{-# LANGUAGE QuasiQuotes #-}

import Data.String (String)
import System.IO (putStrLn)
import T14028Quote

s :: String
s = [here|goes nothing|]

main = putStrLn s
